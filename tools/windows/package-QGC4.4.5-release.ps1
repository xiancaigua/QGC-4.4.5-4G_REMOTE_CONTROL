param(
    [string]$Staging = 'D:\ROS2Android\QGC_modification\build-QGC4.4.5-current\staging',
    [string]$Destination = 'D:\ROS2Android\QGC_modification\QGC-4.4.5-4G-Release-Win64',
    [string]$QtRoot = 'D:\Qt\5.15.2\msvc2019_64',
    [string]$GstRoot = 'D:\gstreamer\1.0\msvc_x86_64'
)

$ErrorActionPreference = 'Stop'
$repo = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$exe = Join-Path $Staging 'QGroundControl.exe'
$windeployqt = Join-Path $QtRoot 'bin\windeployqt.exe'
$pluginSource = Join-Path $GstRoot 'lib\gstreamer-1.0'
$scanner = Join-Path $GstRoot 'libexec\gstreamer-1.0\gst-plugin-scanner.exe'
foreach ($required in @($exe, $windeployqt, $pluginSource, $scanner)) {
    if (-not (Test-Path -LiteralPath $required)) { throw "Missing prerequisite: $required" }
}
if (Test-Path -LiteralPath $Destination) {
    throw "Destination already exists; select a new directory to preserve existing files: $Destination"
}

New-Item -ItemType Directory -Path $Destination | Out-Null
try {
    Copy-Item -LiteralPath $exe -Destination $Destination
    # The QGC post-link step already stages runtime DLLs (Qt, GStreamer, SDL2 and MSVC).
    # Copy DLLs only: no headers, .lib, PDB, redistributable installer, or source tree.
    Get-ChildItem -LiteralPath $Staging -Filter '*.dll' -File |
        Copy-Item -Destination $Destination

    $pluginDestination = Join-Path $Destination 'gstreamer-plugins'
    New-Item -ItemType Directory -Path $pluginDestination | Out-Null
    Get-ChildItem -LiteralPath $pluginSource -Filter '*.dll' -File |
        Copy-Item -Destination $pluginDestination
    Copy-Item -LiteralPath $scanner -Destination (Join-Path $Destination 'gst-plugin-scanner.exe')

    $env:PATH = "$($QtRoot)\bin;$($GstRoot)\bin;$env:PATH"
    & $windeployqt --release --compiler-runtime --verbose 0 --qmldir (Join-Path $repo 'src') --dir $Destination (Join-Path $Destination 'QGroundControl.exe')
    if ($LASTEXITCODE -ne 0) { throw "windeployqt failed with exit code $LASTEXITCODE" }

    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'Start_QGC.bat') -Destination $Destination
    Copy-Item -LiteralPath (Join-Path $repo 'COPYING.md') -Destination $Destination
    Copy-Item -LiteralPath (Join-Path $repo 'docs\WINDOWS_RELEASE_DEPLOYMENT.md') -Destination (Join-Path $Destination 'README_RELEASE.md')
    @('[Paths]', 'Prefix=.', 'Plugins=.', 'Qml2Imports=.') |
        Set-Content -LiteralPath (Join-Path $Destination 'qt.conf') -Encoding Ascii

    foreach ($requiredName in @('QGroundControl.exe', 'Qt5Core.dll', 'Qt5Quick.dll',
        'SDL2.dll', 'gstreamer-1.0-0.dll', 'vcruntime140.dll', 'msvcp140.dll',
        'gst-plugin-scanner.exe', 'gstreamer-plugins\gstcoreelements.dll',
        'platforms\qwindows.dll', 'Start_QGC.bat')) {
        if (-not (Test-Path -LiteralPath (Join-Path $Destination $requiredName))) {
            throw "Deployment missing required runtime: $requiredName"
        }
    }

    $manifest = Join-Path $Destination 'FILE_MANIFEST.csv'
    Get-ChildItem -LiteralPath $Destination -Recurse -File |
        Where-Object { $_.FullName -ne $manifest } |
        Sort-Object FullName |
        ForEach-Object {
            [pscustomobject]@{
                RelativePath = $_.FullName.Substring($Destination.Length).TrimStart('\')
                Bytes = $_.Length
                SHA256 = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash
            }
        } | Export-Csv -LiteralPath $manifest -NoTypeInformation -Encoding UTF8
    $files = @(Get-ChildItem -LiteralPath $Destination -Recurse -File)
    $bytes = ($files | Measure-Object -Property Length -Sum).Sum
    Write-Host "Portable deployment: $Destination"
    Write-Host "Files: $($files.Count); bytes: $bytes"
    Write-Host "Manifest: $manifest"
} catch {
    Write-Error "Packaging stopped. Partial destination is preserved for inspection: $Destination. $_"
    exit 1
}
