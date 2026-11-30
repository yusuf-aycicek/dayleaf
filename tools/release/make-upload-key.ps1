# Creates the Google Play upload key and android/key.properties.
#
#   powershell -ExecutionPolicy Bypass -File tools\release\make-upload-key.ps1
#
# The password is generated here, on this machine, from the system's
# cryptographic random generator. It is written only to android/key.properties
# (git-ignored) and printed once in this terminal: copy it to your password
# manager, then clear the terminal. It is never stored anywhere else.
#
# Key: C:\dev\keys\dayleaf-upload.jks, RSA 2048, 10000 days, alias "upload".

$ErrorActionPreference = 'Stop'

$repo = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$keyDir = 'C:\dev\keys'
$keyFile = Join-Path $keyDir 'dayleaf-upload.jks'
$props = Join-Path $repo 'android\key.properties'
$keytool = 'C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe'

if (Test-Path $keyFile) { throw "$keyFile already exists. Not overwriting it." }
if (Test-Path $props) { throw "$props already exists. Not overwriting it." }
if (-not (Test-Path $keytool)) { throw "keytool not found at $keytool" }

# 32 characters from letters and digits (about 190 bits), no symbols, so the
# password is safe in a .properties file and on any keyboard.
$alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789'.ToCharArray()
$bytes = New-Object byte[] 32
[System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
$password = -join ($bytes | ForEach-Object { $alphabet[$_ % $alphabet.Length] })

New-Item -ItemType Directory -Force $keyDir | Out-Null

# The password goes to keytool through environment variables, so it does not
# appear in the process list or the shell history.
$env:DAYLEAF_KS_PASS = $password
try {
  & $keytool -genkeypair -keystore $keyFile -storetype JKS `
    -keyalg RSA -keysize 2048 -validity 10000 -alias upload `
    -dname 'CN=Yusuf Aycicek, C=TR' `
    -storepass:env DAYLEAF_KS_PASS -keypass:env DAYLEAF_KS_PASS
  if ($LASTEXITCODE -ne 0) { throw "keytool failed ($LASTEXITCODE)" }
} finally {
  Remove-Item Env:\DAYLEAF_KS_PASS -ErrorAction SilentlyContinue
}

$content = @"
storeFile=C:/dev/keys/dayleaf-upload.jks
storePassword=$password
keyAlias=upload
keyPassword=$password
"@
[System.IO.File]::WriteAllText($props, $content + "`n", (New-Object System.Text.UTF8Encoding $false))

Write-Host ''
Write-Host "Created $keyFile and android\key.properties."
Write-Host 'Password (store and key, the same). Save it in your password manager now:'
Write-Host ''
Write-Host "    $password"
Write-Host ''
Write-Host 'Then clear this terminal (cls).'
