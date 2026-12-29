param(
  [switch]$SkipFlutter
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$adminDir = Join-Path $root "Sport-Buddy-Project-transfer"
$appDir = Join-Path $root "sport_buddy_app"
$outDir = Join-Path $root "dist-site"

function Read-DotEnvFile {
  param([string]$Path)
  $map = @{}
  if (Test-Path $Path) {
    Get-Content $Path | ForEach-Object {
      $line = $_.Trim()
      if ($line -and -not $line.StartsWith("#") -and $line -match '^([A-Za-z_][A-Za-z0-9_]*)=(.*)$') {
        $map[$matches[1]] = $matches[2].Trim()
      }
    }
  }
  return $map
}

Write-Host "Building Admin Dashboard (Vite -> /admin/)..."
Push-Location $adminDir
try {
  npm.cmd run build
  if ($LASTEXITCODE -ne 0) { throw "Admin Vite build failed." }
} finally {
  Pop-Location
}

if (-not $SkipFlutter) {
  Write-Host "Building Flutter User App (Flutter Web -> /app/)..."
  $flutterEnv = Read-DotEnvFile (Join-Path $appDir ".env.local")
  $sbUrl = $flutterEnv["SUPABASE_URL"]
  $sbAnon = $flutterEnv["SUPABASE_ANON_KEY"]
  $mapsFlag = if ($flutterEnv["ENABLE_GOOGLE_MAPS"] -eq "true" -and $flutterEnv["GOOGLE_MAPS_API_KEY"]) { "true" } else { "false" }
  $mapsKey = if ($mapsFlag -eq "true") { $flutterEnv["GOOGLE_MAPS_API_KEY"] } else { "" }

  Push-Location $appDir
  try {
    flutter build web --release --base-href=/app/ `
      "--dart-define=SUPABASE_URL=$sbUrl" `
      "--dart-define=SUPABASE_ANON_KEY=$sbAnon" `
      "--dart-define=ENABLE_GOOGLE_MAPS=$mapsFlag" `
      "--dart-define=GOOGLE_MAPS_API_KEY=$mapsKey"
    if ($LASTEXITCODE -ne 0) { throw "Flutter web build failed." }
  } finally {
    Pop-Location
  }
}

Write-Host "Assembling combined site in $outDir..."
if (Test-Path $outDir) { Remove-Item -Recurse -Force $outDir }
New-Item -ItemType Directory -Force -Path (Join-Path $outDir "admin"), (Join-Path $outDir "app") | Out-Null

Copy-Item (Join-Path $root "index.html") (Join-Path $outDir "index.html") -Force
Copy-Item (Join-Path $root "img") (Join-Path $outDir "img") -Recurse -Force
Copy-Item (Join-Path $root "vercel.json") (Join-Path $outDir "vercel.json") -Force
Copy-Item (Join-Path $adminDir "dist\*") (Join-Path $outDir "admin") -Recurse -Force
if (Test-Path (Join-Path $appDir "build\web")) {
  Copy-Item (Join-Path $appDir "build\web\*") (Join-Path $outDir "app") -Recurse -Force
} else {
  throw "Flutter build output not found at $appDir\build\web."
}

Write-Host "Done! Combined bundle ready at: $outDir"
