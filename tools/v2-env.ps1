# Dot-source in a PowerShell session. No machine or user settings are changed.
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$local = Join-Path $projectRoot '.local'
$toolsDir = Join-Path $projectRoot '.local-tools'
$env:TEMP = Join-Path $local 'tmp'
$env:TMP = $env:TEMP
$env:APPDATA = Join-Path $local 'appdata'
New-Item -ItemType Directory -Force -Path $env:APPDATA | Out-Null
$env:npm_config_cache = Join-Path $local 'npm'
$env:PIP_CACHE_DIR = Join-Path $local 'pip'
$env:PUB_CACHE = Join-Path $local 'pub'
$env:GRADLE_USER_HOME = Join-Path $local 'gradle'
$env:ANDROID_USER_HOME = Join-Path $local 'android'
$env:ANDROID_AVD_HOME = Join-Path $local 'avd'
$env:PYTHONUTF8 = '1'
$env:FASTLANE_OPT_OUT = '1'
$env:FASTLANE_SKIP_UPDATE_CHECK = '1'
$env:BUNDLE_PATH = Join-Path $local 'gems'
$env:BUNDLE_USER_HOME = Join-Path $local 'bundle'
$env:BUNDLE_APP_CONFIG = Join-Path $local 'bundler'
$env:GEM_SPEC_CACHE = Join-Path $local 'gem-cache'
$env:FASTLANE_USER_DIR = Join-Path $local 'fastlane'
New-Item -ItemType Directory -Force -Path $env:TEMP,$env:GRADLE_USER_HOME,$env:ANDROID_USER_HOME | Out-Null
if (Test-Path -LiteralPath "$toolsDir\android-sdk\platform-tools\adb.exe") {
    $env:ANDROID_HOME = "$toolsDir\android-sdk"
    $env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
}
if (Test-Path -LiteralPath "$toolsDir\rubyinstaller-3.3.14-1-x64\bin\ruby.exe") {
    $env:Path = "$toolsDir\rubyinstaller-3.3.14-1-x64\bin;$env:Path"
    $env:MSYS2_PATH = "$toolsDir\msys64"
}
if (Test-Path -LiteralPath "$toolsDir\python\python.exe") {
    $env:FIRSTAID_PYTHON = "$toolsDir\python\python.exe"
}
if ($env:JAVA_HOME -and !(Test-Path -LiteralPath "$env:GRADLE_USER_HOME\gradle.properties")) {
    $jdk = $env:JAVA_HOME.Replace('\','/')
    Set-Content -Encoding ASCII -LiteralPath "$env:GRADLE_USER_HOME\gradle.properties" -Value "org.gradle.java.home=$jdk"
}
