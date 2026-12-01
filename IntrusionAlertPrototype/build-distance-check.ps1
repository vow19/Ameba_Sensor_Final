# Compile only. Reuse the existing isolated SDK; never flash a board here.
$ErrorActionPreference = 'Stop'
$project = $PSScriptRoot
$sdkStorage = Join-Path (Split-Path -Parent $project) '.amb82'
$config = Join-Path $sdkStorage 'arduino-cli.yaml'
if (-not (Test-Path -LiteralPath $config)) { throw 'Run build.ps1 once to prepare the isolated SDK.' }
$sketch = Join-Path $project 'examples\UltrasonicDistanceCheck'
$output = Join-Path $project '.build\distance-check'
New-Item -ItemType Directory -Force -Path $output | Out-Null
$fqbn = 'realtek:AmebaPro2:Ameba_AMB82-MINI'
$options = '01_AutoUploadMode=Disable,02_UploadBaudrate=2M,03_EraseFlash=Disable,04_CameraOption=f37,05_FCSMode=Disable,06_LoadNNModelSource=flash,07_SHOWNNLOGS=Disable,08_OTAMode=Disable,09_StdLibInit=Enable'
$previousLocale = @{}
foreach ($key in @('LANG','LC_ALL','LC_CTYPE')) {
    $previousLocale[$key] = [Environment]::GetEnvironmentVariable($key,'Process')
    [Environment]::SetEnvironmentVariable($key,'C','Process')
}
$compileExit = 1
try {
    $properties = & arduino-cli --config-file $config compile --fqbn $fqbn --board-options $options --show-properties=expanded $sketch
    if ($LASTEXITCODE -ne 0) { throw 'Cannot read Arduino build properties.' }
    $line = $properties | Where-Object { $_.StartsWith('compiler.ameba.c.include=') } | Select-Object -First 1
    if (-not $line) { throw 'SDK include flags missing.' }
    $response = Join-Path $output 'includes.rsp'
    [IO.File]::WriteAllText($response,$line.Substring('compiler.ameba.c.include='.Length).Replace('\','/'),[Text.UTF8Encoding]::new($false))
    $includeProperty = 'compiler.ameba.c.include=@"' + $response.Replace('\','/') + '"'
    $ErrorActionPreference = 'Continue'
    & arduino-cli --config-file $config compile --fqbn $fqbn --board-options $options --build-property $includeProperty --build-path $output $sketch 2>&1 | Tee-Object (Join-Path $output 'compile.log')
    $compileExit = $LASTEXITCODE
} finally {
    $ErrorActionPreference = 'Stop'
    foreach ($key in $previousLocale.Keys) { [Environment]::SetEnvironmentVariable($key,$previousLocale[$key],'Process') }
}
@{exitCode=$compileExit; sketchSHA256=(Get-FileHash -LiteralPath (Join-Path $sketch 'UltrasonicDistanceCheck.ino')).Hash; compiledAt=(Get-Date).ToString('o'); uploaded=$false} | ConvertTo-Json | Set-Content -Encoding UTF8 (Join-Path $output 'verification.json')
exit $compileExit
