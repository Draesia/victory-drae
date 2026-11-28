# Fetches Microsoft's D3D12 Agility SDK runtime (D3D12Core.dll, d3d12SDKLayers.dll) from its NuGet package
# (about 35 MB) into target\release\D3D12 and target\diag\D3D12, where victory.exe asks d3d12.dll to load it
# from (apps/victory/src/agility.rs). Windows 10's own D3D12 runtime refuses the root signatures every translated
# shader needs (Shader Model 6.6 directly indexed heaps); with this, Windows 10 19041 and later run them.
# On Windows 11 it is not needed. The files are Microsoft's, under Microsoft's licence (saved beside them as
# LICENSE.txt); this repository does not carry them. Get-D3D12-Agility.cmd in the repository's folder runs this.
param(
    # Keep equal to D3D12SDKVersion in apps/victory/src/agility.rs (1.620.2 is 620).
    [string]$Version = '1.620.2'
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$store = Join-Path $root 'd3d12-agility'
$files = 'D3D12Core.dll', 'd3d12SDKLayers.dll'
$have = Join-Path $store $Version

Write-Host "D3D12 Agility SDK $Version from nuget.org (Microsoft.Direct3D.D3D12, about 35 MB):"
if (@($files | Where-Object { -not (Test-Path (Join-Path $have $_)) })) {
    $url = "https://api.nuget.org/v3-flatcontainer/microsoft.direct3d.d3d12/$Version/microsoft.direct3d.d3d12.$Version.nupkg"
    $pkg = Join-Path $store "microsoft.direct3d.d3d12.$Version.zip"
    New-Item -ItemType Directory -Force $store | Out-Null
    if (Get-Command curl.exe -ErrorAction SilentlyContinue) {
        & curl.exe --location --fail --silent --show-error --progress-bar --output "$pkg.part" $url
        if ($LASTEXITCODE -ne 0) { Remove-Item "$pkg.part" -ErrorAction SilentlyContinue; throw "could not get $url" }
    } else {
        Invoke-WebRequest -Uri $url -OutFile "$pkg.part" -UseBasicParsing
    }
    Move-Item "$pkg.part" $pkg -Force
    $into = Join-Path $store 'unpacked'
    Remove-Item $into -Recurse -Force -ErrorAction SilentlyContinue
    Expand-Archive -Path $pkg -DestinationPath $into -Force
    New-Item -ItemType Directory -Force $have | Out-Null
    foreach ($f in $files) { Copy-Item (Join-Path $into "build\native\bin\x64\$f") $have -Force }
    $licence = Get-ChildItem $into -File | Where-Object { $_.Name -match '^licen[cs]e' } | Select-Object -First 1
    if ($licence) { Copy-Item $licence.FullName (Join-Path $have 'LICENSE.txt') -Force }
    Remove-Item $into -Recurse -Force
    Remove-Item $pkg -Force
}

foreach ($build in 'release', 'diag') {
    $dir = Join-Path $root "target\$build"
    if (-not (Test-Path $dir)) { continue }
    $to = Join-Path $dir 'D3D12'
    New-Item -ItemType Directory -Force $to | Out-Null
    Get-ChildItem $have -File | Copy-Item -Destination $to -Force
    Write-Host "  $to"
}
Write-Host ''
Write-Host 'Done. victory.exe loads it from its next start (rebuild victory first if it was built before the change).'
