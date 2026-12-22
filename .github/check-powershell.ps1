param([string]$Batch = 'All in One.cmd', [string]$Launcher = 'launcher.ps1')
$ErrorActionPreference = 'Stop'
$lines = [IO.File]::ReadAllLines($Batch); $payloads = [ordered]@{}; $failed = 0; $inline = 0

function Test-Script([string]$Name, [string]$Code) {
    $errors = $null
    [void][Management.Automation.Language.Parser]::ParseInput($Code, [ref]$null, [ref]$errors)
    foreach ($e in $errors) { Write-Host "[ERREUR] $Name, ligne $($e.Extent.StartLineNumber) : $($e.Message)"; $script:failed++ }
}

for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -match '^::([A-Z]+) (.*)$') {
        if (-not $payloads.Contains($Matches[1])) { $payloads[$Matches[1]] = New-Object Collections.Generic.List[string] }
        $payloads[$Matches[1]].Add($Matches[2])
    } elseif ($lines[$i] -match '(?i)powershell(?:\.exe)?"?(?: -\w+(?: (?:Bypass|Hidden))?)*? -Command "(.*)$') {
        $code = $Matches[1]; $end = $code.Length
        for ($q = 0; $q -lt $code.Length; $q++) {  # cmd closes at the first quote that is not \"
            if ($code[$q] -eq '\' -and $q + 1 -lt $code.Length -and $code[$q + 1] -eq '"') { $q++; continue }
            if ($code[$q] -eq '"') { $end = $q; break }
        }
        $code = $code.Substring(0, $end).Replace('\"', '"').Replace('%%', '%') -replace '%~?\d|%~\w+\d|%[A-Za-z_]\w*(:[^%]*)?%|![A-Za-z_]\w*(:[^!]*)?!', '0'
        $inline++; Test-Script "$Batch`:$($i + 1)" $code
    }
}
foreach ($name in $payloads.Keys) { Test-Script "bloc ::$name" ($payloads[$name] -join "`n") }
Test-Script $Launcher ([IO.File]::ReadAllText($Launcher))
Write-Host "[$(if ($failed) { 'ERREUR' } else { 'OK' })] PowerShell : $($payloads.Count) blocs ($($payloads.Keys -join ', ')), $inline commandes, $failed erreurs"
exit [int]($failed -gt 0)
