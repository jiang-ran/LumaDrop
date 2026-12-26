$ErrorActionPreference = 'Stop'
Push-Location "$PSScriptRoot/example"
try {
    $sdk = Split-Path (Split-Path (Get-Command flutter).Source)
    flutter build web -t lib/studio.dart --release --no-web-resources-cdn --pwa-strategy=none
    if ($LASTEXITCODE) { throw 'Flutter web build failed' }
    Copy-Item studio.html build/web/studio.html -Force
    Copy-Item "$sdk/bin/cache/artifacts/material_fonts/roboto-regular.ttf" build/web/assets/fonts/roboto-regular.ttf -Force
    $manifest = (Resolve-Path build/web/assets/FontManifest.json).Path
    $fonts = @(Get-Content $manifest -Raw | ConvertFrom-Json | Where-Object family -ne 'Roboto')
    $fonts += @{family='Roboto';fonts=@(@{asset='fonts/roboto-regular.ttf'})}
    [IO.File]::WriteAllText($manifest,(ConvertTo-Json -InputObject $fonts -Depth 6 -Compress))
} finally {Pop-Location}
