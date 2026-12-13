param([string]$FlutterExecutable)
$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$coverageDir = Join-Path $projectRoot 'coverage'
$rawReport = Join-Path $coverageDir 'lcov.info'
$handwrittenReport = Join-Path $coverageDir 'lcov_handwritten.info'

if (-not $FlutterExecutable) {
    $flutterOnPath = Get-Command flutter -ErrorAction SilentlyContinue
    if ($flutterOnPath) {
        $FlutterExecutable = $flutterOnPath.Source
    } else {
        $flutterSdk = Get-Content (Join-Path $projectRoot 'android/local.properties') |
            Where-Object { $_ -match '^flutter\.sdk=' } |
            Select-Object -First 1
        if ($flutterSdk -match '^flutter\.sdk=(.+)$') {
            $FlutterExecutable = ($Matches[1] -replace '\\\\', '\') + '/bin/flutter.bat'
        } else {
            throw 'Flutter belum ditemukan. Pass -FlutterExecutable atau tambahkan flutter ke PATH.'
        }
    }
}

Push-Location $projectRoot
try {
    & $FlutterExecutable test --coverage
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} finally {
    Pop-Location
}

$filteredLines = [System.Collections.Generic.List[string]]::new()
$excludeCurrentFile = $false
foreach ($line in Get-Content -LiteralPath $rawReport) {
    if ($line.StartsWith('SF:')) {
        $excludeCurrentFile = $line.EndsWith('.g.dart')
    }
    if (-not $excludeCurrentFile) { $filteredLines.Add($line) }
}
Set-Content -LiteralPath $handwrittenReport -Value $filteredLines -Encoding utf8

$total = 0
$covered = 0
foreach ($line in $filteredLines) {
    if ($line -match '^DA:\d+,(\d+)') {
        $total++
        if ([int]$Matches[1] -gt 0) { $covered++ }
    }
}
if ($total -eq 0) { throw 'No executable lines were found in the coverage report.' }

$percentage = [math]::Round(100 * $covered / $total, 2)
Write-Output "Handwritten Dart line coverage: $percentage% ($covered/$total)"
Write-Output "Generated *.g.dart files excluded. Report: $handwrittenReport"
if ($percentage -lt 80) { exit 1 }
