# প্রবাসী বন্ধু — APK বিল্ড (Gemini কী dart-define দিয়ে)
# ব্যবহার:
#   $env:GEMINI_API_KEY = "your_key"
#   .\scripts\build_apk.ps1
# অথবা:
#   .\scripts\build_apk.ps1 -GeminiApiKey "your_key"

param(
  [string] $GeminiApiKey = $env:GEMINI_API_KEY
)

$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)

if (-not $GeminiApiKey -or $GeminiApiKey.Trim().Length -eq 0) {
  Write-Error "GEMINI_API_KEY খালি। `$env:GEMINI_API_KEY সেট করুন অথবা -GeminiApiKey দিন।"
}

flutter build apk --dart-define=GEMINI_API_KEY=$GeminiApiKey
