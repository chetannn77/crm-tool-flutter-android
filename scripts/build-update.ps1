param(
  [string]$Version = ""
)

$ErrorActionPreference = "Stop"
$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $RepoRoot

# Read-only lookup for Supabase credentials (never committed to Git).
$CandidateEnvPaths = @(
  "C:\harva-crm\.env",
  (Join-Path $RepoRoot "harva-crm\.env")
)
$HarvaEnvPath = $CandidateEnvPaths | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $HarvaEnvPath) {
  throw "Could not find harva-crm .env in C:\harva-crm\.env or $RepoRoot\harva-crm\.env."
}
Write-Host "==> Reading Supabase config read-only from: $HarvaEnvPath" -ForegroundColor DarkGray

$EnvLines = Get-Content $HarvaEnvPath
$SupabaseUrl = (($EnvLines | Where-Object { $_ -match '^(VITE_)?SUPABASE_URL=' }) -replace '^(VITE_)?SUPABASE_URL=', '' | Select-Object -First 1).Trim()
$SupabaseKey = (($EnvLines | Where-Object { $_ -match '^(VITE_)?SUPABASE_ANON_KEY=' }) -replace '^(VITE_)?SUPABASE_ANON_KEY=', '' | Select-Object -First 1).Trim()

if ([string]::IsNullOrWhiteSpace($SupabaseUrl) -or [string]::IsNullOrWhiteSpace($SupabaseKey)) {
  throw "Missing SUPABASE_URL or SUPABASE_ANON_KEY in $HarvaEnvPath."
}

$Manifest = Get-Content (Join-Path $RepoRoot "version.json") -Raw | ConvertFrom-Json
if ([string]::IsNullOrWhiteSpace($Version)) {
  $Version = [string]$Manifest.latestVersion
}
if ([string]::IsNullOrWhiteSpace($Version)) {
  throw "Could not determine version. Pass -Version 1.1.0 or set latestVersion in version.json."
}

$AppConfigContent = Get-Content (Join-Path $RepoRoot "lib\core\config\app_config.dart") -Raw
if ($AppConfigContent -match "appVersion\s*=\s*'([^']+)'") {
  $CompiledVersion = $Matches[1]
  if ($CompiledVersion -ne $Version) {
    Write-Warning "lib\core\config\app_config.dart has appVersion='$CompiledVersion', differing from target '$Version'."
  }
}

$FlutterBat = "C:\flutter\bin\flutter.bat"
if (!(Test-Path $FlutterBat)) {
  $FlutterCmd = Get-Command flutter.bat -ErrorAction SilentlyContinue
  if ($FlutterCmd) { $FlutterBat = $FlutterCmd.Source } else { throw "flutter.bat not found at C:\flutter\bin\flutter.bat or in PATH." }
}

$UpdateManifestUrl = "https://raw.githubusercontent.com/chetannn77/crm-tool-flutter-android/main/version.json"
$ReleasesDir = Join-Path $RepoRoot "releases"
New-Item -ItemType Directory -Force -Path $ReleasesDir | Out-Null

Write-Host "==> 1/5 Running flutter analyze..." -ForegroundColor Cyan
& $FlutterBat analyze lib test
if ($LASTEXITCODE -ne 0) { throw "flutter analyze failed." }

Write-Host "==> 2/5 Running flutter test..." -ForegroundColor Cyan
& $FlutterBat test
if ($LASTEXITCODE -ne 0) { throw "flutter test failed." }

Write-Host "==> 3/5 Building Android release APK for v$Version..." -ForegroundColor Cyan
& $FlutterBat build apk --release `
  --dart-define=SUPABASE_URL=$SupabaseUrl `
  --dart-define=SUPABASE_ANON_KEY=$SupabaseKey `
  --dart-define=UPDATE_MANIFEST_URL=$UpdateManifestUrl
if ($LASTEXITCODE -ne 0) { throw "flutter build apk --release failed." }

$BuiltApk = Join-Path $RepoRoot "build\app\outputs\flutter-apk\app-release.apk"
$ArchivedApk = Join-Path $ReleasesDir "CRM-TOOL-v$Version.apk"
Copy-Item $BuiltApk $ArchivedApk -Force

Write-Host "==> 4/5 Building Windows release bundle for v$Version..." -ForegroundColor Cyan
& $FlutterBat build windows --release `
  --dart-define=SUPABASE_URL=$SupabaseUrl `
  --dart-define=SUPABASE_ANON_KEY=$SupabaseKey `
  --dart-define=UPDATE_MANIFEST_URL=$UpdateManifestUrl
if ($LASTEXITCODE -ne 0) { throw "flutter build windows --release failed." }

$WinReleaseDir = Join-Path $RepoRoot "build\windows\x64\runner\Release"
if (!(Test-Path (Join-Path $WinReleaseDir "CRM TOOL.exe"))) {
  throw "Expected Windows executable not found at $WinReleaseDir\CRM TOOL.exe"
}

$PortableZip = Join-Path $ReleasesDir "CRM-TOOL-Windows-v$Version-portable.zip"
if (Test-Path $PortableZip) { Remove-Item $PortableZip -Force }
Compress-Archive -Path (Join-Path $WinReleaseDir "*") -DestinationPath $PortableZip -CompressionLevel Optimal

Write-Host "==> 5/5 Building Windows Setup Installer (Inno Setup)..." -ForegroundColor Cyan
$IsccCandidates = @(
  (Get-Command iscc.exe -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source),
  "C:\Program Files (x86)\Inno Setup 6\ISCC.exe",
  "C:\Program Files\Inno Setup 6\ISCC.exe",
  "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
)
$IsccExe = $IsccCandidates | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
$SetupExe = Join-Path $ReleasesDir "CRM-TOOL-Setup-v$Version.exe"

if (-not $IsccExe) {
  $WingetCmd = Get-Command winget -ErrorAction SilentlyContinue
  if ($WingetCmd) {
    Write-Host "    Installing Inno Setup 6 silently via winget..." -ForegroundColor Yellow
    & $WingetCmd.Source install --id JRSoftware.InnoSetup -e --silent --accept-package-agreements --accept-source-agreements
    $IsccExe = @(
      "C:\Program Files (x86)\Inno Setup 6\ISCC.exe",
      "C:\Program Files\Inno Setup 6\ISCC.exe",
      "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
  }
}

if ($IsccExe) {
  $IssFile = Join-Path $RepoRoot "installer\crm_tool.iss"
  if (Test-Path $SetupExe) { Remove-Item $SetupExe -Force }
  & $IsccExe "/DMyAppVersion=$Version" "/DSourceDir=$WinReleaseDir" "/DOutputDir=$ReleasesDir" $IssFile
  if ($LASTEXITCODE -ne 0) { throw "Inno Setup compilation failed." }
} else {
  Write-Warning "ISCC.exe not found; skipped Setup EXE. Portable zip was still produced cleanly."
}

Write-Host ""
Write-Host "==> Build complete for CRM TOOL v$Version!" -ForegroundColor Green
$Artifacts = @($ArchivedApk, $PortableZip)
if (Test-Path $SetupExe) { $Artifacts += $SetupExe }

foreach ($item in $Artifacts) {
  $fi = Get-Item $item
  $hash = (Get-FileHash $item -Algorithm SHA256).Hash.ToLowerInvariant()
  $mb = [math]::Round($fi.Length / 1MB, 2)
  Write-Host ("    {0} ({1} MB, {2} bytes)" -f $fi.Name, $mb, $fi.Length)
  Write-Host ("      SHA-256: {0}" -f $hash)
}
Write-Host ""
Write-Host "Release upload checklist:" -ForegroundColor Yellow
Write-Host "  1. Create GitHub Release 'v$Version-stable' attaching:"
Write-Host "     - app-release.apk (copied from $ArchivedApk)"
if (Test-Path $SetupExe) { Write-Host "     - CRM-TOOL-Setup-v$Version.exe" }
Write-Host "     - CRM-TOOL-Windows-v$Version-portable.zip"
Write-Host "  2. Verify all asset URLs return HTTP 200."
Write-Host "  3. Commit and push updated version.json (with matching SHA-256 hashes) to main."
