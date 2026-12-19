param(
  [string]$Version = ""
)

$ErrorActionPreference = "Stop"
$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $RepoRoot

$HarvaEnvPath = "C:\harva-crm\.env"
if (!(Test-Path $HarvaEnvPath)) {
  throw "Could not find $HarvaEnvPath. Live Supabase credentials stay in C:\harva-crm\.env and are never committed to this repo."
}

$EnvLines = Get-Content $HarvaEnvPath
$SupabaseUrl = (($EnvLines | Where-Object { $_ -match '^VITE_SUPABASE_URL=' }) -replace '^VITE_SUPABASE_URL=', '').Trim()
$SupabaseKey = (($EnvLines | Where-Object { $_ -match '^VITE_SUPABASE_ANON_KEY=' }) -replace '^VITE_SUPABASE_ANON_KEY=', '').Trim()

if ([string]::IsNullOrWhiteSpace($SupabaseUrl) -or [string]::IsNullOrWhiteSpace($SupabaseKey)) {
  throw "Missing VITE_SUPABASE_URL or VITE_SUPABASE_ANON_KEY in $HarvaEnvPath."
}

$Manifest = Get-Content (Join-Path $RepoRoot "version.json") -Raw | ConvertFrom-Json
if ([string]::IsNullOrWhiteSpace($Version)) {
  $Version = [string]$Manifest.latestVersion
}
if ([string]::IsNullOrWhiteSpace($Version)) {
  throw "Could not determine version. Pass -Version 1.0.1 or set latestVersion in version.json."
}

$AppConfigContent = Get-Content (Join-Path $RepoRoot "lib\core\config\app_config.dart") -Raw
if ($AppConfigContent -match "appVersion\s*=\s*'([^']+)'") {
  $CompiledVersion = $Matches[1]
  if ($CompiledVersion -ne $Version) {
    Write-Warning "lib\core\config\app_config.dart has appVersion='$CompiledVersion', which differs from target '$Version'. Update AppConfig.appVersion before releasing so in-app update checks compare accurately."
  }
}

$UpdateManifestUrl = "https://raw.githubusercontent.com/chetannn77/crm-tool-flutter-android/main/version.json"

Write-Host "==> 1/4 Running flutter analyze..." -ForegroundColor Cyan
& C:\flutter\bin\flutter.bat analyze
if ($LASTEXITCODE -ne 0) { throw "flutter analyze failed." }

Write-Host "==> 2/4 Running flutter test..." -ForegroundColor Cyan
& C:\flutter\bin\flutter.bat test
if ($LASTEXITCODE -ne 0) { throw "flutter test failed." }

Write-Host "==> 3/4 Building signed release APK for v$Version..." -ForegroundColor Cyan
& C:\flutter\bin\flutter.bat build apk --release `
  --dart-define=SUPABASE_URL=$SupabaseUrl `
  --dart-define=SUPABASE_ANON_KEY=$SupabaseKey `
  --dart-define=UPDATE_MANIFEST_URL=$UpdateManifestUrl
if ($LASTEXITCODE -ne 0) { throw "flutter build apk --release failed." }

$BuiltApk = Join-Path $RepoRoot "build\app\outputs\flutter-apk\app-release.apk"
$ReleasesDir = Join-Path $RepoRoot "releases"
New-Item -ItemType Directory -Force -Path $ReleasesDir | Out-Null
$ArchivedApk = Join-Path $ReleasesDir "CRM-TOOL-v$Version.apk"
Copy-Item $BuiltApk $ArchivedApk -Force

$SizeMb = [math]::Round((Get-Item $ArchivedApk).Length / 1MB, 2)
Write-Host ""
Write-Host "==> 4/4 Build complete! ($SizeMb MB)" -ForegroundColor Green
Write-Host "    Release APK : $BuiltApk"
Write-Host "    Archived Copy: $ArchivedApk"
Write-Host ""
Write-Host "Next steps to push In-App Update v${Version}:" -ForegroundColor Yellow
Write-Host "  1. Create GitHub Release tag 'v$Version' in chetannn77/crm-tool-flutter-android"
Write-Host "     and upload '$BuiltApk' keeping the asset filename exactly 'app-release.apk'."
Write-Host "  2. Verify 'version.json' has `"latestVersion`": `"$Version`" and clean changelog notes."
Write-Host "  3. Commit and push to main:"
Write-Host "       git add -A && git commit -m `"release: v$Version`" && git push origin main"
Write-Host "  4. Existing phones will automatically show 'Update Available (v$Version)'."
