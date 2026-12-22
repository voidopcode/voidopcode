# build.ps1: renders every panel of profile.html into ..\img as a PNG at twice its size, with see-through corners.
# Needs Chrome's headless shell, as installed by hyperframes (~\.cache\hyperframes\chrome).
$ErrorActionPreference = 'Stop'
$chrome = Get-ChildItem "$env:USERPROFILE\.cache\hyperframes\chrome" -Recurse -Filter chrome-headless-shell.exe |
    Select-Object -First 1 -ExpandProperty FullName
if (-not $chrome) { throw 'No chrome-headless-shell under ~\.cache\hyperframes\chrome (run any hyperframes render once).' }
$page = 'file:///' + ((Join-Path $PSScriptRoot 'profile.html') -replace '\\', '/')
$out = Join-Path (Split-Path $PSScriptRoot) 'img'
New-Item -ItemType Directory -Force $out | Out-Null

# Panel id = size in CSS pixels; the README shows the big ones at width 100% and the buttons at height 44.
$panels = [ordered]@{
    'hero' = '880,330'; 'vilocity' = '880,352'; 'build' = '880,330'
    'btn-site' = '148,44'; 'btn-code' = '176,44'; 'btn-release' = '176,44'; 'btn-discord' = '132,44'; 'btn-fluxer' = '132,44'; 'btn-x' = '176,44'; 'btn-tip' = '148,44'
}
foreach ($p in $panels.GetEnumerator()) {
    $png = Join-Path $out "$($p.Key).png"
    & $chrome --headless --disable-gpu --hide-scrollbars --force-device-scale-factor=2 --default-background-color=00000000 `
        "--window-size=$($p.Value)" "--screenshot=$png" "$page#$($p.Key)" 2>&1 | Out-Null
    if (-not (Test-Path $png)) { throw "No picture made for $($p.Key)." }
    '{0,-12} {1,7:N0} bytes' -f $p.Key, (Get-Item $png).Length
}
