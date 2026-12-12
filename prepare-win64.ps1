# Fetch official redistributables locally. Never overwrite the legacy x86 files.
$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot 'win64'
$valve = 'https://raw.githubusercontent.com/ValveSoftware/source-sdk-2013/80092f45d567dd680e798f1f9245e719f5fe2155'
$d3dx = 'https://api.nuget.org/v3-flatcontainer/microsoft.dxsdk.d3dx/9.29.952.8/microsoft.dxsdk.d3dx.9.29.952.8.nupkg'

function Get-VerifiedDependency($Url, $RelativePath, $Hash) {
    $file = Join-Path $root $RelativePath
    if ((Test-Path -LiteralPath $file) -and (Get-FileHash -LiteralPath $file).Hash -eq $Hash) {
        return
    }
    $tmp = "$file.$([guid]::NewGuid()).part"
    try {
        Invoke-WebRequest -UseBasicParsing -Uri $Url -OutFile $tmp
        if ((Get-FileHash -LiteralPath $tmp).Hash -ne $Hash) {
            throw "SHA256 mismatch for $RelativePath"
        }
        Move-Item -LiteralPath $tmp -Destination $file -Force
    } finally {
        if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp }
    }
}

foreach ($dir in 'lib', 'bin', 'include', 'licenses', 'cache') {
    New-Item -ItemType Directory -Force -Path (Join-Path $root $dir) | Out-Null
}
Get-VerifiedDependency "$valve/LICENSE" 'licenses/Valve-LICENSE.txt' '0B5E31E476514BED810D04E5A79D2E7F4E17E7E99F4F4F1A8FE7D7505C6DA4AF'
Get-VerifiedDependency "$valve/thirdpartylegalnotices.txt" 'licenses/thirdpartylegalnotices.txt' '21319CF7B185D8676801680BC394655A028BC84E257ED844023C8BBED66D3A9E'
Get-VerifiedDependency "$valve/src/lib/public/x64/steam_api64.lib" 'lib/steam_api64.lib' '6E31C035783B63BD0865FD0BBE32F850DE100B8CC04635955D7C5D331A5C5398'
Get-VerifiedDependency "$valve/game/bin/x64/steam_api64.dll" 'bin/steam_api64.dll' 'A44E5537939AE4EEBC69000589AA9B2437A667813A1657CC779198BAE9B815A9'
Get-VerifiedDependency $d3dx 'cache/d3dx.nupkg' 'EAD0906AE8A26C18A7525DA7490127A2110F7C58F18293738283E30E97C6EA4B'

Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [IO.Compression.ZipFile]::OpenRead((Join-Path $root 'cache/d3dx.nupkg'))
try {
    $entries = @{
        'LICENSE.txt' = 'licenses/Microsoft-D3DX.txt'
        'build/native/release/lib/x64/d3dx9.lib' = 'lib/d3dx9.lib'
        'build/native/release/bin/x64/D3DX9_43.dll' = 'bin/D3DX9_43.dll'
    }
    foreach ($entry in $zip.Entries) {
        if ($entry.FullName -match '^build/native/include/[^/]+\.(h|inl)$') {
            $entries[$entry.FullName] = "include/$($entry.Name)"
        }
    }
    foreach ($key in $entries.Keys) {
        $out = Join-Path $root $entries[$key]
        [IO.Compression.ZipFileExtensions]::ExtractToFile($zip.GetEntry($key), $out, $true)
    }
} finally {
    $zip.Dispose()
}
Write-Host "Ready: $root"
