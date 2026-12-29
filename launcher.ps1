param(
    [string]$BaseUrl = "https://raw.githubusercontent.com/kaylerberserk/WindowsOptimizer/main",
    [switch]$VerifyOnly
)

[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
$ProgressPreference = "SilentlyContinue"
function Stop-Launcher([string]$Message, [switch]$Cleanup, [switch]$NoPause) {
    if ($Cleanup -and $scriptRoot -and (Test-Path -LiteralPath $scriptRoot)) {
        Remove-Item -LiteralPath $scriptRoot -Recurse -Force -ErrorAction SilentlyContinue
    } elseif ($Cleanup -and $scriptPath) {
        Remove-Item -LiteralPath $scriptPath -Force -ErrorAction SilentlyContinue
    }
    Write-Host "[ERREUR] $Message" -ForegroundColor Red
    if (!$NoPause -and !$VerifyOnly) { Read-Host "Appuyez sur Entree pour quitter" }
    exit 1
}

try {
    $baseUri = [Uri]$BaseUrl
    if (!$baseUri.IsAbsoluteUri) { throw "URI relative" }
    $segments = $baseUri.AbsolutePath.Trim("/").Split("/")
} catch {
    Stop-Launcher "URL de base invalide." -NoPause
}
if ($baseUri.Scheme -ne "https" -or
    $baseUri.Host -ne "raw.githubusercontent.com" -or !$baseUri.IsDefaultPort -or
    $baseUri.UserInfo -or $baseUri.Query -or $baseUri.Fragment -or $segments.Count -ne 3 -or
    $segments[0] -ne "kaylerberserk" -or $segments[1] -ne "WindowsOptimizer" -or
    $segments[2] -notmatch '^(main|[0-9a-fA-F]{40})$') {
    Stop-Launcher "La source doit etre la branche 'main' ou un commit SHA-1 complet du depot officiel WindowsOptimizer." -NoPause
}
$revision = $segments[2]
if ($revision -eq 'main') {
    try {
        $revision = (Invoke-RestMethod -Uri 'https://api.github.com/repos/kaylerberserk/WindowsOptimizer/commits/main' -TimeoutSec 20 -ErrorAction Stop).sha
        if ($revision -notmatch '^[0-9a-f]{40}$') { throw 'Revision invalide' }
    } catch {
        $revision = 'main'
    }
}
$BaseUrl = "https://raw.githubusercontent.com/kaylerberserk/WindowsOptimizer/$revision"

$runId = [guid]::NewGuid().ToString("N")
$scriptRoot = Join-Path $env:TEMP ("WindowsOptimizer_aio_{0}" -f $runId)
$scriptPath = Join-Path $scriptRoot "All in One.cmd"
$timerDir = Join-Path $scriptRoot "Tools\Timer & Interrupt"
$timerPath = Join-Path $timerDir "SetTimerResolution.exe"
try {
    New-Item -ItemType Directory -Path $timerDir -Force -ErrorAction Stop | Out-Null
} catch {
    Stop-Launcher "Impossible de preparer le dossier temporaire du launcher : $($_.Exception.Message)" -Cleanup
}
$scriptOrigin = "$BaseUrl/All%20in%20One.cmd"
$timerTemp = "$timerPath.download"
$timerOrigin = "$BaseUrl/Tools/Timer%20%26%20Interrupt/SetTimerResolution.exe"
$timerClient = $null
$timerTask = $null
if (!$VerifyOnly) {
    try {
        $timerClient = New-Object Net.WebClient
        $timerTask = $timerClient.DownloadFileTaskAsync([Uri]$timerOrigin, $timerTemp)
    } catch {
        if ($timerClient) { $timerClient.Dispose(); $timerClient = $null }
        $timerTask = $null
    }
}
try {
    Invoke-RestMethod -Uri $scriptOrigin -OutFile $scriptPath -TimeoutSec 60 -ErrorAction Stop
} catch {
    if ($timerClient) { try { $timerClient.CancelAsync() } catch {}; $timerClient.Dispose() }
    Stop-Launcher "Echec du telechargement du script : $($_.Exception.Message)" -Cleanup
}

if (!(Test-Path -LiteralPath $scriptPath) -or (Get-Item -LiteralPath $scriptPath).Length -eq 0) {
    Stop-Launcher "Le script est vide ou introuvable." -Cleanup
}

try {
    $scriptBytes = [IO.File]::ReadAllBytes($scriptPath)
} catch {
    Stop-Launcher "Impossible de lire le script." -Cleanup
}

$scriptRaw = [Text.Encoding]::GetEncoding(28591).GetString($scriptBytes)
if ($scriptRaw -match '[\x00\x80-\xFF]') {
    Stop-Launcher "Le script doit etre en ASCII sans BOM." -Cleanup
}

$scriptContent = $scriptRaw
try {
    $scriptContent = [regex]::Replace($scriptContent, "\r\n|\r|\n", "`r`n")
    [IO.File]::WriteAllText($scriptPath, $scriptContent, [Text.Encoding]::ASCII)
} catch {
    Stop-Launcher "Impossible de preparer le script telecharge en CRLF." -Cleanup
}
$firstLine = ($scriptContent -split "\r\n|\r|\n", 2)[0]
if ($firstLine -notmatch '^@echo off\s*$' -or
    $scriptContent -notmatch '(?m)^:MENU_PRINCIPAL\s*$' -or
    $scriptContent -notmatch '(?m)^:END_SCRIPT\s*$' -or
    !$scriptContent.TrimEnd().EndsWith("`n::PSHOST #PSHOST_END", [StringComparison]::Ordinal)) {
    Stop-Launcher "Le fichier recu est incomplet ou n'est pas un script WindowsOptimizer valide. Relancez la commande." -Cleanup
}

if ($VerifyOnly) {
    $sha256 = [Security.Cryptography.SHA256]::Create()
    try {
        $hash = ($sha256.ComputeHash([Text.Encoding]::ASCII.GetBytes($scriptContent)) |
            ForEach-Object { $_.ToString("x2") }) -join ""
    } finally {
        $sha256.Dispose()
    }
    Write-Host "[OK] Launcher et batch valides." -ForegroundColor Green
    Write-Host "     Batch : $scriptOrigin"
    Write-Host "     Racine de publication : $BaseUrl"
    Write-Host "     SHA-256 du batch prepare : $hash"
    Remove-Item -LiteralPath $scriptRoot -Recurse -Force -ErrorAction SilentlyContinue
    exit 0
}

try {
    if ($timerTask) {
        if (!$timerTask.Wait(45000)) {
            try { $timerClient.CancelAsync() } catch {}
            throw "delai depasse"
        }
    } else {
        Invoke-WebRequest -Uri $timerOrigin -OutFile $timerTemp -UseBasicParsing -TimeoutSec 45 -ErrorAction Stop
    }
    $timerBytes = [IO.File]::ReadAllBytes($timerTemp)
    if ($timerBytes.Length -lt 10000 -or $timerBytes[0] -ne 77 -or $timerBytes[1] -ne 90) {
        throw "binaire PE invalide"
    }
    $peOffset = [BitConverter]::ToInt32($timerBytes, 60)
    if ($peOffset -lt 64 -or $peOffset + 24 -gt $timerBytes.Length -or [BitConverter]::ToUInt32($timerBytes, $peOffset) -ne 17744) {
        throw "binaire PE invalide"
    }
    $secOffset = $peOffset + 24 + [BitConverter]::ToUInt16($timerBytes, $peOffset + 20)
    $secCount = [BitConverter]::ToUInt16($timerBytes, $peOffset + 6)
    if (-not $secCount -or $secOffset + 40 * $secCount -gt $timerBytes.Length) {
        throw "binaire PE invalide"
    }
    for ($i = $secCount; $i -gt 0; $i--) {
        if ([long][BitConverter]::ToUInt32($timerBytes, $secOffset + 16) + [BitConverter]::ToUInt32($timerBytes, $secOffset + 20) -gt $timerBytes.Length) {
            throw "binaire PE invalide"
        }
        $secOffset += 40
    }
    Move-Item -LiteralPath $timerTemp -Destination $timerPath -Force -ErrorAction Stop
} catch {
    Remove-Item -LiteralPath $timerTemp -Force -ErrorAction SilentlyContinue
    Write-Host "[INFO] Prechargement de SetTimerResolution impossible ; le batch tentera curl, BITS puis PowerShell." -ForegroundColor Yellow
} finally {
    if ($timerClient) { $timerClient.Dispose() }
}

$exitCode = 1
try {
    $env:WINOPT_RELEASE_BASE_URL = $BaseUrl
    $quote = [char]34
    $cmdArguments = "/d /e:on /v:off /s /c ${quote}set ${quote}WINOPT_RELEASE_BASE_URL=$BaseUrl$quote && $quote$scriptPath$quote$quote"
    $start = @{
        FilePath = $env:ComSpec
        ArgumentList = $cmdArguments
        WindowStyle = "Normal"
        Wait = $true
        PassThru = $true
        ErrorAction = "Stop"
    }
    if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        $start.Verb = "RunAs"
    }
    $process = Start-Process @start
    $exitCode = $process.ExitCode
} catch {
    Write-Host "[ERREUR] Lancement administrateur annule ou impossible : $($_.Exception.Message)" -ForegroundColor Red
    if (!$VerifyOnly) { Read-Host "Appuyez sur Entree pour quitter" }
} finally {
    Remove-Item -LiteralPath $scriptRoot -Recurse -Force -ErrorAction SilentlyContinue
}
exit $exitCode
