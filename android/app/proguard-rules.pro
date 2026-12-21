-keep class com.crmtool.app.crm_tool.** { *; }
-keep class com.dexterous.flutterlocalnotifications.** { *; }
-keep class io.flutter.plugins.localauth.** { *; }
-keep class androidx.core.content.FileProvider { *; }

-keepattributes Signature
-keepattributes *Annotation*
-dontwarn com.google.errorprone.annotations.**
-dontwarn javax.annotation.**
-dontwarn com.google.crypto.tink.**
