@echo off
setlocal EnableExtensions DisableDelayedExpansion
if not defined WINOPT_SOURCE_DIR set "WINOPT_SOURCE_DIR=%~dp0"
if not defined WINOPT_RELEASE_BASE_URL set "WINOPT_RELEASE_BASE_URL=https://raw.githubusercontent.com/kaylerberserk/WindowsOptimizer/5a5796ac3d187889ff1efda0741d5f7180330da3"
set "WINOPT_SELF=%~f0"
set "WINOPT_SELF_BACKUP_SOURCE=%~f0"

set "WINOPT_PS_MISSING=0"
set "WINOPT_PS_EXE=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%WINOPT_PS_EXE%" (
    set "WINOPT_PS_EXE=powershell.exe"
    where powershell.exe >nul 2>&1
    if errorlevel 1 set "WINOPT_PS_MISSING=1"
)
if "%WINOPT_PS_MISSING%"=="1" echo [ERREUR] PowerShell est introuvable. Le script ne peut pas continuer.
if "%WINOPT_PS_MISSING%"=="1" pause
if "%WINOPT_PS_MISSING%"=="1" exit /b 1

"%WINOPT_PS_EXE%" -NoProfile -Command "try{$s=[Text.Encoding]::GetEncoding(28591).GetString([IO.File]::ReadAllBytes($env:WINOPT_SELF));if($s-match'[\x00\x80-\xFF]'){exit 44};if($s-match'(?<!\r)\n|\r(?!\n)'){exit 42};exit 0}catch{exit 43}" >nul 2>&1
set "WINOPT_FORMAT_RC=%errorlevel%"
if "%WINOPT_FORMAT_RC%"=="43" echo [ERREUR] Impossible de lire ou verifier le format du script.
if "%WINOPT_FORMAT_RC%"=="43" pause
if "%WINOPT_FORMAT_RC%"=="43" exit /b 1
if "%WINOPT_FORMAT_RC%"=="44" echo [ERREUR] Le script doit etre en ASCII sans BOM.
if "%WINOPT_FORMAT_RC%"=="44" pause
if "%WINOPT_FORMAT_RC%"=="44" exit /b 1
if not "%WINOPT_FORMAT_RC%"=="0" if not "%WINOPT_FORMAT_RC%"=="42" echo [ERREUR] Verification du format terminee avec le code %WINOPT_FORMAT_RC%.
if not "%WINOPT_FORMAT_RC%"=="0" if not "%WINOPT_FORMAT_RC%"=="42" pause
if not "%WINOPT_FORMAT_RC%"=="0" if not "%WINOPT_FORMAT_RC%"=="42" exit /b 1
if "%WINOPT_FORMAT_RC%"=="42" powershell -NoProfile -Command "$tmp=Join-Path $env:TEMP ('WindowsOptimizer_crlf_'+[guid]::NewGuid().ToString('N')+'.cmd');try{$b=[IO.File]::ReadAllBytes($env:WINOPT_SELF);$c=[Text.Encoding]::ASCII.GetString($b);$crlf=[string][char]13+[char]10;$c=[regex]::Replace($c,'\r\n|\r|\n',$crlf);[IO.File]::WriteAllText($tmp,$c,[Text.Encoding]::ASCII);$q=[char]34;$a='/d /e:on /v:off /s /c '+$q+$q+$tmp+$q+$q;$p=Start-Process -FilePath $env:ComSpec -ArgumentList $a -Wait -PassThru -NoNewWindow;exit $p.ExitCode}catch{Write-Host '[ERREUR] Impossible de preparer la copie CRLF du script.' -ForegroundColor Red;exit 1}finally{Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue}"
if not "%WINOPT_FORMAT_RC%"=="42" goto :WINOPT_FORMAT_READY
set "WINOPT_RELAUNCH_RC=%errorlevel%"
exit /b %WINOPT_RELAUNCH_RC%

:WINOPT_FORMAT_READY

set "WINOPT_SELF="
set "WINOPT_PS_MISSING="
set "WINOPT_FORMAT_RC="
set "WINOPT_RELAUNCH_RC="
setlocal EnableDelayedExpansion
if /i "%~1"=="--runtime-worker" if defined AIO_RUNTIME_JOB goto :AIO_RUNTIME_WORKER
cls
cd /d "%SystemDrive%"

reg add "HKCU\Console" /v VirtualTerminalLevel /t REG_DWORD /d 1 /f >nul 2>&1

title Script d'Optimisation Windows - All in One

for /f %%a in ('"prompt $E ^& echo on & for %%b in (1) do rem"') do set "ESC=%%a"

if not defined ESC (
    for /f "delims=" %%a in ('powershell -NoProfile -Command "$([char]27)"') do set "ESC=%%a"
)

if not defined ESC set "ESC="

if not "%ESC%"=="" (
    set "COLOR_GREEN=%ESC%[32m" & set "COLOR_YELLOW=%ESC%[33m" & set "COLOR_RED=%ESC%[31m"
    set "COLOR_CYAN=%ESC%[36m"  & set "COLOR_WHITE=%ESC%[37m"  & set "COLOR_BLUE=%ESC%[34m"
    set "COLOR_MAGENTA=%ESC%[35m" & set "COLOR_RESET=%ESC%[0m" & set "STYLE_BOLD=%ESC%[1m"
) else (
    set "COLOR_GREEN=" & set "COLOR_YELLOW=" & set "COLOR_RED="
    set "COLOR_CYAN="  & set "COLOR_WHITE="  & set "COLOR_BLUE="
    set "COLOR_MAGENTA=" & set "COLOR_RESET=" & set "STYLE_BOLD="
)

set "HAS_INTERNET=0"
set "PROFIL_USAGE=0"
set "PROFIL_POWER=0"
set "IS_GAMING_ECO=0"
set "IS_NORMAL_ECO_LAPTOP=0"
set "DETECTE_PORTABLE=0"
set "HAS_NVIDIA=0"
set "APPLIQUER_SECURITE=0"
set "DESACTIVER_DEFENDER=0"
set "DESACTIVER_ANIMATIONS=0"
set "DESACTIVER_IA=0"
set "DESACTIVER_IA_NAV=0"
set "DESACTIVER_UAC=0"
set "SKIP_PAUSE=0"
set "AIO_MODE=0"
set "STEP_ERRORS=0"

set "WINOPT_QUERY_GPU_CLASS=reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}" /f "" /k 2^>nul ^| findstr /r "\\[0-9][0-9][0-9][0-9]$""
set "WINOPT_QUERY_PCIE_CLASS=reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e97d-e325-11ce-bfc1-08002be10318}" /f "" /k 2^>nul ^| findstr /r "\\[0-9][0-9][0-9][0-9]$""

set "HW_OS=Detection..."
set "HW_CPU=Detection..."
set "HW_GPU=Detection..."
set "HW_RAM=Detection..."




call :SCREEN_HEADER "                     INITIALISATION DU SCRIPT D'OPTIMISATION                     "

set /a "LOAD_TOTAL=5"
set /a "LOAD_STEP=0"

set /a "LOAD_STEP+=1"
call :PROGRESS_BAR %LOAD_STEP% %LOAD_TOTAL% "Verification des privileges administrateur"
whoami /groups 2>nul | findstr /c:"S-1-16-12288" /c:"S-1-16-16384" >nul 2>&1
if !errorlevel! NEQ 0 (
    echo.
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Le script n'est pas execute avec une elevation suffisante.%COLOR_RESET%
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Verifiez que l'UAC est active et reexecutez en tant qu'administrateur.%COLOR_RESET%
    pause
    exit /b 1
)

set "WINOPT_BACKUP_DIR=%ProgramData%\WindowsOptimizer\Backups"
set "WINOPT_SECURITY_BACKUP=%WINOPT_BACKUP_DIR%\security-baseline.reg"
set "WINOPT_SECURITY_BCD_BACKUP=%WINOPT_BACKUP_DIR%\security-hypervisorlaunchtype.txt"
set "WINOPT_FTH_BACKUP=%WINOPT_BACKUP_DIR%\fth-state.json"
set "WINOPT_RUNAS_BACKUP=%WINOPT_BACKUP_DIR%\runas-file-verb.reg"
set "WINOPT_DIR_RUNAS_BACKUP=%WINOPT_BACKUP_DIR%\runas-dir-verb.reg"
call :PS_START
call :BACKUP_SELF_BEFORE_EXECUTION
if !errorlevel! NEQ 0 (
    call :PS_STOP
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% Impossible de sauvegarder All in One.cmd avant execution.
    pause
    exit /b 1
)

set /a "LOAD_STEP+=1"
call :PROGRESS_BAR %LOAD_STEP% %LOAD_TOTAL% "Verification de PowerShell"

set /a "LOAD_STEP+=1"
call :PROGRESS_BAR %LOAD_STEP% %LOAD_TOTAL% "Verification de la connexion Internet"
if defined WINOPT_PS_PIPE (set "HAS_INTERNET=pending") else call :REFRESH_INTERNET_STATUS

set /a "LOAD_STEP+=1"
call :PROGRESS_BAR %LOAD_STEP% %LOAD_TOTAL% "Analyse des composants systeme"
call :DETECT_HARDWARE

set /a "LOAD_STEP+=1"
call :PROGRESS_BAR %LOAD_STEP% %LOAD_TOTAL% "Preparation de l'interface"
set "LOAD_STEP="
set "LOAD_TOTAL="

goto :MENU_PRINCIPAL

:TOUT_OPTIMISER
set "PROFIL_USAGE=1"
set "PROFIL_POWER=1"
if defined AIO_SAVED (
    set "PROFIL_USAGE=!AIO_SAVED:~0,1!"
    set "PROFIL_POWER=!AIO_SAVED:~1,1!"
)
goto :AIO_PROPOSITION

:AIO_JEU
set "PROFIL_USAGE=0"
set "PROFIL_POWER=1"
if "!AIO_DESKTOP!"=="1" set "PROFIL_POWER=0"
goto :AIO_PROPOSITION

:AIO_QUOTIDIEN
set "PROFIL_USAGE=1"
set "PROFIL_POWER=1"

:AIO_PROPOSITION
call :INIT_PROFILS
call :AIO_CHOIX_NEUTRES
goto :TOUT_OPTIMISER_RECAPITULATIF

:AIO_ENERGIE
set /a "PROFIL_POWER=1-PROFIL_POWER"
goto :AIO_PROPOSITION

:BACKUP_SELF_BEFORE_EXECUTION
if defined WINOPT_STARTUP_BACKUP_RC exit /b !WINOPT_STARTUP_BACKUP_RC!
call :PS_CALL SELF_BACKUP
exit /b !errorlevel!

:CLEAN_PROGRESS
set /a "CLEAN_STEP+=1"
call :PROGRESS_BAR %CLEAN_STEP% %CLEAN_TOTAL% "%~1"
exit /b 0

:PROGRESS_BAR
setlocal EnableDelayedExpansion
set "PCURRENT=%~1"
set "PTOTAL=%~2"
set "PDESC=%~3"

set /a "PCALC=0"
set /a "PFILL=0"
if not "%PTOTAL%"=="" if not "%PTOTAL%"=="0" (
    set /a "PCALC=%PCURRENT%*100/%PTOTAL%" 2>nul
)
set /a "PFILL=PCALC*20/100" 2>nul

if !PFILL! GTR 20 set PFILL=20
if !PFILL! LSS 0 set PFILL=0

set "PBAR=####################...................."
set /a "PSTART=20-PFILL"
set "PBAR=!PBAR:~%PSTART%,20!"

<nul set /p ="!ESC![2K!ESC![1G!COLOR_CYAN![!PBAR!] !COLOR_YELLOW!!PCALC!%% !COLOR_CYAN!!PCURRENT!/!PTOTAL! !COLOR_WHITE!!PDESC!!COLOR_RESET!"
endlocal
exit /b

:DETECT_HARDWARE
set "AIO_SAVED="
set "AIO_DESKTOP="
set "HW_OS=Windows" & set "HW_CPU=Inconnu" & set "HW_GPU=Inconnu" & set "HW_RAM=?" & set "HAS_NVIDIA=0"
if not "%~1"=="1" (
    set "PROFIL_USAGE=0"
    set "PROFIL_POWER=0"
    set "DETECTE_PORTABLE=0"
)
if defined WINOPT_STARTUP_HW_FILE if exist "!WINOPT_STARTUP_HW_FILE!" (
    set "WINOPT_HW_FILE=!WINOPT_STARTUP_HW_FILE!"
    set "WINOPT_STARTUP_HW_FILE="
    goto :DETECT_HARDWARE_PARSE
)
set "WINOPT_HW_FILE=%TEMP%\hw_info_%RANDOM%_%RANDOM%.tmp"
set "WINOPT_PS_ARG1=!WINOPT_HW_FILE!"
call :PS_CALL DETECT_HARDWARE
if !errorlevel! NEQ 0 (
    echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Detection du materiel impossible.%COLOR_RESET%
    echo %COLOR_WHITE%Les valeurs par defaut seront utilisees.%COLOR_RESET%
)
:DETECT_HARDWARE_PARSE
if exist "%WINOPT_HW_FILE%" (
    for /f "usebackq tokens=1* delims=:" %%a in ("%WINOPT_HW_FILE%") do (
        if /i "%%a"=="OS" set "HW_OS=%%b"
        if /i "%%a"=="CPU" set "HW_CPU=%%b"
        if /i "%%a"=="GPU" set "HW_GPU=%%b"
        if /i "%%a"=="RAM" set "HW_RAM=%%b"
        if /i "%%a"=="NVIDIA" set "HAS_NVIDIA=%%b"
        if /i "%%a"=="SAVED" for %%s in (00 01 10 11) do if "%%b"=="%%s" set "AIO_SAVED=%%s"
        if /i "%%a"=="LAPTOP" (
            if "%%b"=="0" set "AIO_DESKTOP=1"
            if not "%~1"=="1" (
                if "%%b"=="1" set "PROFIL_POWER=1"
            )
            set "DETECTE_PORTABLE=%%b"
        )
    )
    del "%WINOPT_HW_FILE%" >nul 2>&1
)
set "WINOPT_HW_FILE="
if not "!HAS_NVIDIA!"=="1" set "HAS_NVIDIA=0"
if /i "%HW_OS%"=="Windows" for /f "tokens=2 delims=[]" %%i in ('ver') do set "HW_OS=%%i"
exit /b

:APPLIQUER_PACING_TCP
if "!PROFIL_USAGE!"=="0" (
    netsh int tcp set global pacingprofile=always >nul 2>&1
) else if "!IS_NORMAL_ECO_LAPTOP!"=="1" (
    netsh int tcp set global pacingprofile=always >nul 2>&1
) else (
    netsh int tcp set global pacingprofile=off >nul 2>&1
)
exit /b 0

:CHOISIR_PROFILS
call :INIT_PROFILS
set "PROFILE_PROMPT=%~2"
if not defined PROFILE_PROMPT set "PROFILE_PROMPT=BOTH"
if /i "!PROFILE_PROMPT!"=="POWER" goto :CHOISIR_PROFILS_POWER
cls
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo %STYLE_BOLD%%COLOR_WHITE% %~1%COLOR_RESET%
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_WHITE%Utilisez-vous ce PC pour jouer ?%COLOR_RESET%
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
echo %COLOR_YELLOW%[1]%COLOR_RESET% %COLOR_GREEN%OUI - JEU%COLOR_RESET% : Jeux, meme avec du travail au quotidien
echo %COLOR_YELLOW%[2]%COLOR_RESET% %COLOR_CYAN%NON - QUOTIDIEN%COLOR_RESET% : Bureautique, multimedia ou creation sans jeu
echo %COLOR_YELLOW%[M]%COLOR_RESET% %COLOR_CYAN%Retour au menu precedent%COLOR_RESET%
echo.
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Les reglages GPU, entrees et reseau suivent ce choix.%COLOR_RESET%
echo.
call :AZCHOICE 12M "%STYLE_BOLD%%COLOR_YELLOW%Choisissez votre usage [1=Jeu / 2=Quotidien / M=Retour] : %COLOR_RESET%"
if !errorlevel! LSS 1 (
    set "PROFILE_PROMPT="
    exit /b 1
)
if !errorlevel! GTR 3 (
    set "PROFILE_PROMPT="
    exit /b 1
)
if !errorlevel! EQU 3 (
    set "PROFILE_PROMPT="
    exit /b 1
)
if !errorlevel! EQU 1 set "PROFIL_USAGE=0"
if !errorlevel! EQU 2 set "PROFIL_USAGE=1"
if /i "!PROFILE_PROMPT!"=="USAGE" goto :CHOISIR_PROFILS_DONE

:CHOISIR_PROFILS_POWER
cls
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo %STYLE_BOLD%%COLOR_WHITE% %~1%COLOR_RESET%
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
if "%DETECTE_PORTABLE%"=="1" (
    echo %COLOR_WHITE%PC portable detecte. Quel mode energie voulez-vous ?%COLOR_RESET%
) else (
    echo %COLOR_WHITE%Quel mode energie voulez-vous ?%COLOR_RESET%
)
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
echo %COLOR_YELLOW%[1]%COLOR_RESET% %COLOR_GREEN%ECO / EQUILIBRE%COLOR_RESET% : Moins de chauffe, autonomie sur portable
echo %COLOR_YELLOW%[2]%COLOR_RESET% %COLOR_RED%PERFORMANCE MAX%COLOR_RESET% : Priorite performance, consommation accrue
echo %COLOR_YELLOW%[M]%COLOR_RESET% %COLOR_CYAN%Retour au menu precedent%COLOR_RESET%
echo.
echo %COLOR_WHITE%Eco utilise le plan Equilibre, aussi adapte a un PC fixe.%COLOR_RESET%
echo %COLOR_WHITE%Performance max modifie l'energie et les pilotes ; gain non garanti.%COLOR_RESET%
echo.
call :AZCHOICE 12M "%STYLE_BOLD%%COLOR_YELLOW%Choisissez l'energie [1=Eco / 2=Performance max / M=Retour] : %COLOR_RESET%"
if !errorlevel! LSS 1 (
    set "PROFILE_PROMPT="
    exit /b 1
)
if !errorlevel! GTR 3 (
    set "PROFILE_PROMPT="
    exit /b 1
)
if !errorlevel! EQU 3 (
    set "PROFILE_PROMPT="
    exit /b 1
)
if !errorlevel! EQU 1 set "PROFIL_POWER=1"
if !errorlevel! EQU 2 set "PROFIL_POWER=0"
goto :CHOISIR_PROFILS_DONE

:CHOISIR_PROFILS_DONE
call :INIT_PROFILS
if /i not "!PROFILE_PROMPT!"=="POWER" if "!IS_GAMING_ECO!"=="1" (
    echo.
    echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Combinaison JEU + ECO selectionnee.%COLOR_RESET%
    echo %COLOR_WHITE%    Les optimisations de latence restent actives et reduiront l'autonomie.%COLOR_RESET%
    echo %COLOR_WHITE%    Si l'autonomie est prioritaire, preferez QUOTIDIEN + ECO.%COLOR_RESET%
    echo.
    call :AZCHOICE ON "%STYLE_BOLD%%COLOR_YELLOW%Continuer quand meme ? [O/N] : %COLOR_RESET%"
    if !errorlevel! NEQ 1 (
        set "PROFILE_PROMPT="
        exit /b 1
    )
)
set "PROFILE_PROMPT="
exit /b 0

:REFRESH_INTERNET_STATUS
set "HAS_INTERNET=0"
where curl.exe >nul 2>&1
if !errorlevel! EQU 0 (
    curl.exe -fs --max-time 3 http://www.msftconnecttest.com/connecttest.txt 2>nul | findstr /c:"Microsoft" >nul 2>&1
    if !errorlevel! EQU 0 (
        set "HAS_INTERNET=1"
        exit /b
    )
    ping -n 1 -w 1000 1.1.1.1 2>nul | findstr /c:"TTL=" >nul
    if !errorlevel! EQU 0 set "HAS_INTERNET=1"
    exit /b
)
ping -n 1 -w 1000 1.1.1.1 2>nul | findstr /c:"TTL=" >nul
if !errorlevel! EQU 0 (
    set "HAS_INTERNET=1"
    exit /b
)
powershell -NoProfile -Command "try { $c=(Invoke-WebRequest -Uri 'http://www.msftconnecttest.com/connecttest.txt' -UseBasicParsing -TimeoutSec 5).Content; if ($c -match 'Microsoft') { exit 0 } else { exit 1 } } catch { exit 1 }" >nul 2>&1
if !errorlevel! EQU 0 set "HAS_INTERNET=1"
exit /b

:FINISH_ACTION
echo.
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo %COLOR_GREEN%[TERMINE]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%Fin de la section : %~1.%COLOR_RESET%
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
if not "!AIO_MODE!"=="1" if not "!SKIP_PAUSE!"=="1" echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Un redemarrage est recommande pour finaliser les changements.%COLOR_RESET%
call :PROMPT_MANUAL_REBOOT
exit /b

:PROMPT_MANUAL_REBOOT
if "!AIO_MODE!"=="1" exit /b 0
if "!SKIP_PAUSE!"=="1" exit /b 0
echo.
call :AZCHOICE ON "%STYLE_BOLD%%COLOR_YELLOW%Voulez-vous redemarrer maintenant ? [O/N] : %COLOR_RESET%"
if !errorlevel! NEQ 1 exit /b 0
shutdown /r /t 10 /c "Redemarrage demande par WindowsOptimizer"
if !errorlevel! EQU 0 (
    cls
    echo.
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Redemarrage programme dans 10 secondes...%COLOR_RESET%
    ping -n 6 127.0.0.1 >nul
    exit /b 0
)
echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Impossible de programmer le redemarrage.%COLOR_RESET%
exit /b 1

:AFFICHER_RESUME_OPTIMISATION
call :SCREEN_HEADER " PARCOURS TERMINE - !AIO_USAGE_NAME! / !AIO_POWER_NAME!"
echo   Systeme, memoire, disques, affichage, reseau et peripheriques traites.
if not "!AIO_SYSTEM_RC!"=="0" echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Section Systeme partielle : voir les erreurs signalees.
if not "!AIO_MEM_RC!"=="0" echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Section Memoire partielle : voir les erreurs signalees.
if not "!AIO_GPU_RC!"=="0" echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Section GPU partielle : voir les erreurs signalees.
if not "!AIO_NETWORK_RC!"=="0" echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Section Reseau partielle : verifiez ncpa.cpl, reconnectez le Wi-Fi ^(SSID^) ou redemarrez le PC.
if not "!AIO_PERIPH_RC!"=="0" echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Section Peripheriques partielle : voir les erreurs signalees.
if "!AIO_RUNTIME_RC!"=="0" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Runtimes Visual C++ et DirectX verifies.%COLOR_RESET%
) else (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Visual C++ ou DirectX non installe ou verifie completement.%COLOR_RESET%
    if defined AIO_RUNTIME_LOG echo %COLOR_WHITE%Journal : !AIO_RUNTIME_LOG!%COLOR_RESET%
)
if not "!AIO_POWER_RC!"=="0" echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Section Energie partielle : voir les erreurs signalees.
echo.

if "!APPLIQUER_SECURITE!!DESACTIVER_DEFENDER!!DESACTIVER_ANIMATIONS!!DESACTIVER_IA!!DESACTIVER_IA_NAV!!DESACTIVER_UAC!"=="000000" echo   Options Windows conservees.
if "!APPLIQUER_SECURITE!"=="1" (
    if "!PROFIL_USAGE!"=="0" (
        echo %COLOR_YELLOW%[DEMANDE]%COLOR_RESET% %COLOR_WHITE%Protections Windows adaptees aux jeux demandees.%COLOR_RESET%
    ) else (
        echo %COLOR_YELLOW%[DEMANDE]%COLOR_RESET% %COLOR_WHITE%Base de protections Windows demandee.%COLOR_RESET%
    )
)
if "!DESACTIVER_DEFENDER!"=="1" (
    echo %COLOR_YELLOW%[DEMANDE]%COLOR_RESET% %COLOR_WHITE%Desactivation de Windows Defender demandee.%COLOR_RESET%
    if not "!AIO_DEFENDER_RC!"=="0" if not defined AIO_DEFENDER_PERF_RC echo %COLOR_YELLOW%[AVERTISSEMENT] Desactivation de Defender non confirmee.%COLOR_RESET%
    if "!AIO_DEFENDER_PERF_RC!"=="0" echo %COLOR_GREEN%[OK]%COLOR_RESET% %COLOR_WHITE%Defender reste actif : ses analyses sont allegees.%COLOR_RESET%
    if "!AIO_DEFENDER_PERF_RC!"=="1" echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Defender reste actif et ses analyses n'ont pas pu etre allegees.%COLOR_RESET%
)
if "!DESACTIVER_UAC!"=="1" (
    echo %COLOR_YELLOW%[DEMANDE]%COLOR_RESET% %COLOR_WHITE%Desactivation de l'UAC demandee.%COLOR_RESET%
)
if "!DESACTIVER_ANIMATIONS!"=="1" (
    echo %COLOR_YELLOW%[DEMANDE]%COLOR_RESET% %COLOR_WHITE%Reduction des animations et effets visuels demandee.%COLOR_RESET%
)
if "!DESACTIVER_IA!"=="1" (
    if "!AIO_IA_RC!"=="0" echo %COLOR_GREEN%[OK]%COLOR_RESET% Controles de la section IA confirmes ; prise en compte selon Windows.
    if not "!AIO_IA_RC!"=="0" echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Restrictions IA incompletes ou refusees : voir les erreurs.
)
if "!DESACTIVER_IA_NAV!"=="1" (
    if "!AIO_IA_NAV_RC!"=="0" echo %COLOR_GREEN%[OK]%COLOR_RESET% IA d'Edge et de Chrome coupee ; redemarrez les navigateurs.
    if not "!AIO_IA_NAV_RC!"=="0" echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Strategies IA des navigateurs non confirmees.
)
echo.

echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo.
call :SUIVI_PROFIL save
if !errorlevel! GEQ 100 (
    set "AIO_SAVED=!PROFIL_USAGE!!PROFIL_POWER!"
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Profil enregistre : [V] au menu principal verifie qu'il reste en place.%COLOR_RESET%
) else (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Profil non enregistre : ouvrez [V] au menu principal.%COLOR_RESET%
)
if not defined AIO_PRECLEAN_RC set "AIO_PRECLEAN_RC=0"
set /a "HISTORY_FOUND=!AIO_PRECLEAN_RC!-100"
if !HISTORY_FOUND! LSS 0 (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Restes des anciennes versions non verifies : ouvrez [V] au menu principal.%COLOR_RESET%
    set "HISTORY_FOUND=0"
)
set /a "HISTORY_KO=HISTORY_FOUND/1000000, HISTORY_PREF=(HISTORY_FOUND/1000)%%1000, HISTORY_FOUND=HISTORY_FOUND%%1000"
if !HISTORY_FOUND! EQU 999 set "HISTORY_FOUND=999 ou plus"
if not "!HISTORY_FOUND!"=="0" echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Restes d'anciennes versions nettoyes avant optimisation : !HISTORY_FOUND!. Annulable avec [V] puis [4].%COLOR_RESET%
if !HISTORY_KO! GTR 0 echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Certains restes n'ont pas pu etre nettoyes : ouvrez [V].%COLOR_RESET%
if !HISTORY_PREF! GTR 0 echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Anciennes preferences revenues conservees : !HISTORY_PREF!. Ouvrez [V] pour revoir.%COLOR_RESET%
set "HISTORY_KO="
set "HISTORY_PREF="
set "HISTORY_FOUND="
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Un redemarrage est recommande pour finaliser les reglages.%COLOR_RESET%
echo.
call :AZCHOICE ON "%STYLE_BOLD%%COLOR_YELLOW%Voulez-vous redemarrer maintenant ? [O/N] : %COLOR_RESET%"
if !errorlevel! EQU 1 (
    shutdown /r /t 3 /c "Redemarrage demande par WindowsOptimizer"
    if !errorlevel! EQU 0 (
        echo.
        echo %COLOR_GREEN%[OK]%COLOR_RESET% %COLOR_WHITE%Redemarrage dans 3 secondes...%COLOR_RESET%
        ping -n 3 127.0.0.1 >nul
    ) else (
        echo.
        echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Echec de la demande de redemarrage. Veuillez redemarrer manuellement.%COLOR_RESET%
        pause
    )
)
exit /b

:ASK_CONFIRM
call :AZCHOICE ON "%~1"
if !errorlevel! NEQ 1 exit /b 1
exit /b 0

:ASK_IF_INTERACTIVE
if not "!SKIP_PAUSE!"=="0" exit /b 0
call :ASK_CONFIRM "%~1"
if !errorlevel! EQU 1 exit /b 1
exit /b 0

:DO_PERIPHERIQUES
call :CONFIRMER_REGLAGES_AVANCES
if !errorlevel! NEQ 0 goto :MENU_PRINCIPAL
call :CHOISIR_PROFILS "CONFIGURATION PROFILS : PERIPHERIQUES" "USAGE"
if !errorlevel! NEQ 0 goto :MENU_PRINCIPAL
call :OPTIMISATIONS_PERIPHERIQUES
call :SUIVI_PROFIL suivi
goto :MENU_PRINCIPAL

:DO_RESEAU
call :CONFIRMER_REGLAGES_AVANCES
if !errorlevel! NEQ 0 goto :MENU_PRINCIPAL
call :CHOISIR_PROFILS "CONFIGURATION PROFILS : RESEAU" "BOTH"
if !errorlevel! NEQ 0 goto :MENU_PRINCIPAL
call :OPTIMISATIONS_RESEAU
call :SUIVI_PROFIL suivi
goto :MENU_PRINCIPAL

:DO_GPU
call :CONFIRMER_REGLAGES_AVANCES
if !errorlevel! NEQ 0 goto :MENU_PRINCIPAL
call :CHOISIR_PROFILS "CONFIGURATION PROFILS : GPU" "USAGE"
if !errorlevel! NEQ 0 goto :MENU_PRINCIPAL
call :OPTIMISATIONS_GPU
call :SUIVI_PROFIL suivi
goto :MENU_PRINCIPAL

:DO_DISQUES
call :CONFIRMER_REGLAGES_AVANCES
if !errorlevel! NEQ 0 goto :MENU_PRINCIPAL
call :CHOISIR_PROFILS "CONFIGURATION PROFILS : DISQUES" "USAGE"
if !errorlevel! NEQ 0 goto :MENU_PRINCIPAL
call :OPTIMISATIONS_DISQUES
call :SUIVI_PROFIL suivi
goto :MENU_PRINCIPAL

:DO_MEMOIRE
call :CONFIRMER_REGLAGES_AVANCES
if !errorlevel! NEQ 0 goto :MENU_PRINCIPAL
call :CHOISIR_PROFILS "CONFIGURATION PROFILS : MEMOIRE" "BOTH"
if !errorlevel! NEQ 0 goto :MENU_PRINCIPAL
call :OPTIMISATIONS_MEMOIRE
call :SUIVI_PROFIL suivi
goto :MENU_PRINCIPAL

:DO_SYSTEME
call :CONFIRMER_REGLAGES_AVANCES
if !errorlevel! NEQ 0 goto :MENU_PRINCIPAL
call :CHOISIR_PROFILS "CONFIGURATION PROFILS : SYSTEME" "USAGE"
if !errorlevel! NEQ 0 goto :MENU_PRINCIPAL
call :OPTIMISATIONS_SYSTEME
call :SUIVI_PROFIL suivi
goto :MENU_PRINCIPAL

:MENU_GESTION_WINDOWS
set "SKIP_PAUSE=0"
call :SCREEN_HEADER " GESTION DES COMPOSANTS WINDOWS"
echo %STYLE_BOLD%%COLOR_BLUE%--- SECURITE ---%COLOR_RESET%
echo %COLOR_YELLOW%[1]%COLOR_RESET% %COLOR_GREEN%Gerer Windows Defender%COLOR_RESET%
echo %COLOR_YELLOW%[2]%COLOR_RESET% %COLOR_GREEN%Gerer UAC, le controle du compte utilisateur%COLOR_RESET%
echo.
echo %STYLE_BOLD%%COLOR_BLUE%--- INTERFACE ---%COLOR_RESET%
echo %COLOR_YELLOW%[3]%COLOR_RESET% %COLOR_GREEN%Gerer les animations Windows%COLOR_RESET%
echo %COLOR_YELLOW%[4]%COLOR_RESET% %COLOR_GREEN%Gerer Copilot, Widgets et Recall sous Windows 11%COLOR_RESET%
echo.
echo %STYLE_BOLD%%COLOR_BLUE%--- APPLICATIONS ET COMPOSANTS ---%COLOR_RESET%
echo %COLOR_YELLOW%[5]%COLOR_RESET% %COLOR_RED%Desinstaller OneDrive%COLOR_RESET%
echo %COLOR_YELLOW%[6]%COLOR_RESET% %COLOR_RED%Desinstaller Edge%COLOR_RESET%
echo %COLOR_YELLOW%[7]%COLOR_RESET% %COLOR_GREEN%Verifier/installer Visual C++ et DirectX pour les jeux%COLOR_RESET%
echo %COLOR_YELLOW%[8]%COLOR_RESET% %COLOR_RED%Choisir les applications Windows a desinstaller%COLOR_RESET%
echo.
echo %STYLE_BOLD%%COLOR_BLUE%--- RECUPERATION ET JEUX ---%COLOR_RESET%
echo %COLOR_YELLOW%[9]%COLOR_RESET% %COLOR_CYAN%Annuler les reglages ou corriger une ancienne optimisation%COLOR_RESET%
echo %COLOR_YELLOW%[V]%COLOR_RESET% %COLOR_MAGENTA%Profil Valorant : appliquer ou restaurer%COLOR_RESET%
echo %COLOR_YELLOW%[P]%COLOR_RESET% %COLOR_CYAN%Confidentialite, navigateurs et Widgets : choix avec sauvegarde%COLOR_RESET%
echo %COLOR_YELLOW%[E]%COLOR_RESET% %COLOR_CYAN%Recuperer Shopping, Rewards et le nouvel onglet Edge%COLOR_RESET%
call :SUBMENU_CHOICE "principal" "Choisissez une option [1-9, V, P, E, M] : " 123456789VPEM
if !errorlevel! EQU 13 goto :MENU_PRINCIPAL
if !errorlevel! EQU 12 goto :RECUPERATION_EDGE
if !errorlevel! EQU 11 goto :PARCOURS_RECOMMANDE
if !errorlevel! EQU 10 goto :MENU_VALORANT
if !errorlevel! EQU 9 goto :MENU_RECUPERATION
if !errorlevel! EQU 8  goto :SUPPRIMER_BLOATWARES
if !errorlevel! EQU 7  goto :DO_INSTALLER_VISUAL_REDIST
if !errorlevel! EQU 6  goto :DESINSTALLER_EDGE
if !errorlevel! EQU 5  goto :DESINSTALLER_ONEDRIVE
if !errorlevel! EQU 4  goto :MENU_IA_WIDGETS_RECALL
if !errorlevel! EQU 3  goto :TOGGLE_ANIMATIONS
if !errorlevel! EQU 2  goto :TOGGLE_UAC
if !errorlevel! EQU 1  goto :TOGGLE_DEFENDER
if !errorlevel! GEQ 250 (
    goto :END_SCRIPT
)
goto :MENU_GESTION_WINDOWS

:SUBMENU_CHOICE
echo.
echo %COLOR_YELLOW%[M]%COLOR_RESET% %COLOR_CYAN%Retour au menu %~1%COLOR_RESET%
echo.
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo.
call :AZCHOICE %~3 "%STYLE_BOLD%%COLOR_YELLOW%%~2%COLOR_RESET%"
exit /b !errorlevel!

:RECUPERATION_EDGE
echo Restaure les trois preferences Edge sauvegardees si elles sont encore forcees a zero.
echo Les strategies machine concernent tous les comptes. Une valeur sans sauvegarde est conservee.
call :ASK_CONFIRM "Restaurer les preferences Edge sauvegardees ? [O/N] : "
if !errorlevel! NEQ 0 goto :MENU_GESTION_WINDOWS
call :SAFE_SETTINGS edge
if errorlevel 1 echo [ERREUR] Recuperation Edge incomplete. Verifiez la sauvegarde.
pause
goto :MENU_GESTION_WINDOWS

:DO_INSTALLER_VISUAL_REDIST
call :INSTALLER_VISUAL_REDIST
goto :MENU_GESTION_WINDOWS

:CONFIRMER_REGLAGES_AVANCES
call :SCREEN_HEADER " UNE SECTION SEULE"
echo Vous allez appliquer une seule partie des reglages.
echo [O] Tout optimiser, au menu principal, les applique toutes dans le bon ordre.
echo.
echo Internet peut se couper quelques instants. Gain de FPS non garanti.
echo Le retour arriere est partiel : creez d'abord un point de restauration avec [R].
echo.
call :ASK_CONFIRM "Continuer avec les reglages avances ? [O=Continuer / N=Annuler] : "
exit /b !errorlevel!

:PARCOURS_RECOMMANDE
set "SAFE_PRIVACY=1"
set "SAFE_BACKGROUND=1"
set "SAFE_WIDGETS=0"
set "SAFE_RUNTIMES=0"
goto :PERSONNALISER_RECOMMANDE

:PERSONNALISER_RECOMMANDE
call :SCREEN_HEADER " PREFERENCES WINDOWS - ETAPE 1 / 4"
echo Repondez aux quatre questions, puis validez le recapitulatif.
echo Sauvegarde automatique ; retour arriere dans [G] puis [9].
echo Chaque reglage garde sa premiere sauvegarde, meme apres plusieurs passages.
echo Certains reglages et leur restauration concernent tous les comptes Windows.
echo Des sauvegardes de plusieurs comptes peuvent se contredire.
echo Compte concerne pour les reglages personnels :
whoami
echo Si l'UAC utilise un autre compte, c'est son profil qui sera modifie.
echo Sur un PC deja optimise, la sauvegarde inclut les anciens reglages.
echo Securite, pilotes, reseau et veille preserves. Details dans le README.
echo.
echo [1/4] Reduire diagnostics facultatifs, publicites et suggestions Windows ?
echo Les diagnostics requis peuvent rester actifs selon l'edition Windows.
echo Shopping, Rewards et le contenu du nouvel onglet Edge sont conserves.
call :COMMON_YES_NO "%STYLE_BOLD%%COLOR_YELLOW%Confidentialite [O=Appliquer / N=Conserver / M=Annuler] : %COLOR_RESET%" SAFE_PRIVACY
if !errorlevel! EQU 2 goto :MENU_PRINCIPAL
call :SCREEN_HEADER " PREFERENCES WINDOWS - ETAPE 2 / 4"
echo [2/4] Limiter Edge et Chrome apres fermeture et les prechargements Edge ?
echo Les extensions et notifications de ces navigateurs seront suspendues.
echo Une prochaine ouverture peut etre plus lente. WebView2 reste disponible.
call :COMMON_YES_NO "%STYLE_BOLD%%COLOR_YELLOW%Navigateurs [O=Limiter / N=Conserver / M=Annuler] : %COLOR_RESET%" SAFE_BACKGROUND
if !errorlevel! EQU 2 goto :MENU_PRINCIPAL
call :SCREEN_HEADER " PREFERENCES WINDOWS - ETAPE 3 / 4"
echo [3/4] Desactiver le panneau Widgets de Windows 11 ?
echo Meteo/actualites du panneau seront indisponibles jusqu'a restauration.
call :COMMON_YES_NO "%STYLE_BOLD%%COLOR_YELLOW%Widgets [O=Desactiver / N=Conserver / M=Annuler] : %COLOR_RESET%" SAFE_WIDGETS
if !errorlevel! EQU 2 goto :MENU_PRINCIPAL
call :SCREEN_HEADER " PREFERENCES WINDOWS - ETAPE 4 / 4"
echo [4/4] Installer/verifier Visual C++ et DirectX pour les jeux ?
echo Telechargements Microsoft signes ; les runtimes installes ne sont pas annules.
call :COMMON_YES_NO "%STYLE_BOLD%%COLOR_YELLOW%Runtimes [O=Verifier / N=Ignorer / M=Annuler] : %COLOR_RESET%" SAFE_RUNTIMES
if !errorlevel! EQU 2 goto :MENU_PRINCIPAL

:RECAP_RECOMMANDE
call :SCREEN_HEADER " PREFERENCES WINDOWS - PRET A APPLIQUER"
echo Aucun reglage applique avant validation. Personnalisez si besoin.
echo.
echo %STYLE_BOLD%%COLOR_CYAN%VOS CHOIX :%COLOR_RESET%
if "!SAFE_PRIVACY!"=="1" echo   Confidentialite : reduire diagnostics facultatifs et suggestions
if not "!SAFE_PRIVACY!"=="1" echo   Confidentialite : conserver vos reglages
if "!SAFE_BACKGROUND!"=="1" echo   Navigateurs : limiter l'activite apres fermeture
if not "!SAFE_BACKGROUND!"=="1" echo   Navigateurs : conserver vos reglages
if "!SAFE_WIDGETS!"=="1" echo   Widgets / Actualites : desactiver
if not "!SAFE_WIDGETS!"=="1" echo   Widgets / Actualites : conserver vos reglages
if "!SAFE_RUNTIMES!"=="1" echo   Composants pour les jeux : verifier et installer si besoin
if not "!SAFE_RUNTIMES!"=="1" echo   Composants pour les jeux : ignorer
echo.
if "!SAFE_BACKGROUND!"=="1" echo Apres fermeture : extensions/notifications coupees, reouverture moins rapide.
if "!SAFE_RUNTIMES!"=="1" echo Telechargements Microsoft signes ; installations non annulees au retour.
echo Securite, pilotes, reseau, veille et applications conserves.
echo.
echo Premiere sauvegarde de chaque reglage conservee ; retour : [G], [9] puis [1].
echo Elle capture votre etat actuel, meme s'il a deja ete optimise.
echo Certaines strategies et leur restauration touchent tous les comptes.
echo Compte personnel cible - celui de l'administrateur si l'UAC en utilise un :
whoami
echo Des sauvegardes de plusieurs comptes peuvent se contredire.
echo.
call :AZCHOICE OPNM "%COLOR_YELLOW%[O]%COLOR_RESET% %COLOR_GREEN%Appliquer%COLOR_RESET% / %COLOR_YELLOW%[P]%COLOR_RESET% %COLOR_CYAN%Personnaliser%COLOR_RESET% / %COLOR_YELLOW%[N]%COLOR_RESET% Annuler / %COLOR_YELLOW%[M]%COLOR_RESET% Retour : "
if !errorlevel! EQU 2 goto :PERSONNALISER_RECOMMANDE
if !errorlevel! NEQ 1 goto :MENU_PRINCIPAL
set "WINOPT_SAFE_GROUPS="
if "!SAFE_PRIVACY!"=="1" set "WINOPT_SAFE_GROUPS=!WINOPT_SAFE_GROUPS! privacy"
if "!SAFE_BACKGROUND!"=="1" set "WINOPT_SAFE_GROUPS=!WINOPT_SAFE_GROUPS! background"
if "!SAFE_WIDGETS!"=="1" set "WINOPT_SAFE_GROUPS=!WINOPT_SAFE_GROUPS! widgets"
call :SAFE_SETTINGS apply
set "SAFE_RC=!errorlevel!"
if not "!SAFE_RC!"=="0" if "!SAFE_RUNTIMES!"=="1" (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Reglages partiels ou sauvegarde impossible. Voir les erreurs.
    pause
)
set "SKIP_PAUSE=1"
if "!SAFE_RUNTIMES!"=="1" call :INSTALLER_VISUAL_REDIST
set "SKIP_PAUSE=0"
echo.
if "!SAFE_RC!"=="0" (
    echo %COLOR_GREEN%[OK]%COLOR_RESET% Valeurs selectionnees sauvegardees et relues dans le registre.
) else (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Reglages partiels ou sauvegarde impossible. Voir les erreurs.
)
echo Fermez et rouvrez les navigateurs pour leur prise en compte.
echo Une deconnexion/reconnexion ou un redemarrage peut etre requis pour Widgets.
echo La relecture des valeurs ne prouve pas un gain de performances.
echo Retour arriere : [G] Gestion Windows, [9] Recuperation, puis [1].
pause
goto :MENU_PRINCIPAL

:MENU_RECUPERATION
call :SCREEN_HEADER " SAUVEGARDES ET RECUPERATION"
echo %COLOR_YELLOW%[1]%COLOR_RESET% %COLOR_GREEN%Annuler les preferences Windows sauvegardees%COLOR_RESET%
echo     Certaines strategies et leur restauration touchent tous les comptes.
echo     Restaure la sauvegarde initiale de ce compte, conservee pour reessai.
echo %COLOR_YELLOW%[2]%COLOR_RESET% %COLOR_GREEN%Corriger les anciens blocages Store et taches fonctionnelles%COLOR_RESET%
echo     Retire le refus Everyone ajoute par l'ancien script sur store.db.
echo     Reactive famille, synchro, licences et diagnostics fonctionnels presents.
echo     Ce sont des corrections ciblees, pas la restauration de leur etat initial.
echo %COLOR_YELLOW%[3]%COLOR_RESET% %COLOR_GREEN%Restaurer les protections noyau et les anciennes analyses Defender%COLOR_RESET%
echo %COLOR_YELLOW%[4]%COLOR_RESET% %COLOR_GREEN%Reactiver Defender et SmartScreen - action distincte de la restauration%COLOR_RESET%
echo %COLOR_YELLOW%[5]%COLOR_RESET% %COLOR_GREEN%Reactiver UAC - redemarrage requis%COLOR_RESET%
echo %COLOR_YELLOW%[H]%COLOR_RESET% %COLOR_GREEN%Verifier mon PC et corriger les restes des anciennes versions%COLOR_RESET%
echo %COLOR_YELLOW%[6]%COLOR_RESET% %COLOR_GREEN%Retirer l'exclusion Defender du fichier hosts%COLOR_RESET%
echo %COLOR_YELLOW%[7]%COLOR_RESET% %COLOR_GREEN%Retirer le bloc de telemetrie du fichier hosts%COLOR_RESET%
call :SUBMENU_CHOICE "Gestion Windows" "Recuperation [1-7, H, M] : " 1234567HM
if !errorlevel! EQU 9 goto :MENU_GESTION_WINDOWS
if !errorlevel! EQU 8 goto :VERIFIER_PC
if !errorlevel! EQU 7 goto :RECUPERATION_HOSTS_BLOCK
if !errorlevel! EQU 6 goto :RECUPERATION_HOSTS
if !errorlevel! EQU 5 goto :RECUPERATION_UAC
if !errorlevel! EQU 4 goto :RECUPERATION_DEFENDER
if !errorlevel! EQU 3 goto :RECUPERATION_PROTECTIONS
if !errorlevel! EQU 2 goto :RECUPERATION_LEGACY
if !errorlevel! NEQ 1 goto :MENU_GESTION_WINDOWS
call :ASK_CONFIRM "%STYLE_BOLD%%COLOR_YELLOW%Restaurer les preferences Windows sauvegardees ? [O/N] : %COLOR_RESET%"
if !errorlevel! NEQ 0 goto :MENU_RECUPERATION
call :SAFE_SETTINGS restore
if !errorlevel! EQU 0 echo %COLOR_GREEN%[OK]%COLOR_RESET% Valeurs capturees restaurees et relues.
if !errorlevel! NEQ 0 echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Restauration incomplete ou sans capture. Sauvegarde conservee.
pause
goto :MENU_RECUPERATION

:SUIVI_PROFIL
set "WINOPT_PS_ARG1=%~1"
call :PS_CALL SUIVI_PROFIL
exit /b !errorlevel!

:VERIFIER_PC
call :SCREEN_HEADER " VERIFIER MON PC ET CORRIGER"
echo Analyse en cours. Rien n'est modifie sans votre accord.
echo.
set "WINOPT_HISTORY_MODE=bilan"
call :EXECUTER_HISTORIQUE
set "VERIF_RC=!errorlevel!"
if !VERIF_RC! LSS 100 set "VERIF_RC=101"
set /a "VERIF_RC-=100"
set /a "VERIF_RESTES=VERIF_RC&1"
set /a "VERIF_ECARTS=(VERIF_RC>>1)&1"
set /a "VERIF_USAGE=(VERIF_RC>>2)&1"
set /a "VERIF_ENERGIE=(VERIF_RC>>3)&1"
if "!VERIF_RESTES!!VERIF_ECARTS!"=="00" (
    echo %COLOR_GREEN%[OK] Votre PC est a jour. Vous n'avez rien a faire.%COLOR_RESET%
) else (
    echo %COLOR_YELLOW%[CONSEIL] Appuyez sur [1] pour tout corriger automatiquement.%COLOR_RESET%
)
echo.
echo %COLOR_YELLOW%[1]%COLOR_RESET% %STYLE_BOLD%%COLOR_GREEN%Tout corriger automatiquement - conseille%COLOR_RESET%
echo %COLOR_YELLOW%[2]%COLOR_RESET% %COLOR_GREEN%Remettre aussi les anciennes preferences comme Windows%COLOR_RESET%
echo %COLOR_YELLOW%[3]%COLOR_RESET% %COLOR_GREEN%Choisir un par un - avec explications et conseils%COLOR_RESET%
echo %COLOR_YELLOW%[4]%COLOR_RESET% %COLOR_GREEN%Annuler la derniere correction%COLOR_RESET%
echo %COLOR_YELLOW%[5]%COLOR_RESET% %COLOR_GREEN%Voir le detail complet, NVIDIA compris%COLOR_RESET%
call :SUBMENU_CHOICE "principal" "Verifier mon PC [1-5, M] : " 12345M
set "VERIF_CHOIX=!errorlevel!"
if !VERIF_CHOIX! LSS 1 goto :MENU_PRINCIPAL
if !VERIF_CHOIX! GEQ 6 goto :MENU_PRINCIPAL
echo.
if not "!VERIF_CHOIX!"=="1" goto :VERIFIER_PC_ACTION
if "!VERIF_RESTES!!VERIF_ECARTS!"=="00" (
    echo %COLOR_GREEN%[OK]%COLOR_RESET% Rien a corriger.
    pause
    goto :VERIFIER_PC
)
if "!VERIF_RESTES!"=="0" goto :VERIFIER_PC_PROFIL
:VERIFIER_PC_ACTION
for /f "tokens=%VERIF_CHOIX%" %%A in ("clean all one restore audit") do set "WINOPT_HISTORY_MODE=%%A"
if not "!WINOPT_HISTORY_MODE!"=="audit" goto :VERIFIER_PC_LANCER
for /f "tokens=*" %%K in ('%WINOPT_QUERY_GPU_CLASS%') do reg query "%%K" /v ProviderName 2>nul | findstr /i "NVIDIA" >nul 2>&1 && set "WINOPT_HISTORY_NV=1"
if defined WINOPT_HISTORY_NV call :PREPARER_NPI ""
:VERIFIER_PC_LANCER
call :EXECUTER_HISTORIQUE
if defined WINOPT_HISTORY_NV call :NETTOYER_NPI
set "WINOPT_HISTORY_NV="
if not "!VERIF_CHOIX!!VERIF_ECARTS!"=="11" (
    pause
    goto :VERIFIER_PC
)
:VERIFIER_PC_PROFIL
echo.
echo Des reglages de votre profil ont change. Le reappliquer les remet en place.
echo Defender, UAC, protections, animations et IA ne seront pas modifies.
call :ASK_CONFIRM "%STYLE_BOLD%%COLOR_YELLOW%Reappliquer mon profil ? [O/N] : %COLOR_RESET%"
if !errorlevel! NEQ 0 goto :VERIFIER_PC
set "PROFIL_USAGE=!VERIF_USAGE!"
set "PROFIL_POWER=!VERIF_ENERGIE!"
call :INIT_PROFILS
call :AIO_CHOIX_NEUTRES
goto :TOUT_OPTIMISER_RECAPITULATIF

:EXECUTER_HISTORIQUE
if "!WINOPT_HISTORY_MODE!"=="bilan" goto :HISTORIQUE_LECTURE
if "!WINOPT_HISTORY_MODE!!WINOPT_HISTORY_NV!"=="audit" goto :HISTORIQUE_LECTURE
setlocal DisableDelayedExpansion
powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{$c=@([IO.File]::ReadAllLines($env:WINOPT_SELF_BACKUP_SOURCE)|Where-Object{$_.StartsWith('::HISTPS ')}|ForEach-Object{$_.Substring(9)});if($c[-1] -cne 'exit $bilan.Code'){throw 'Inventaire incomplet'};& ([scriptblock]::Create($c-join[Environment]::NewLine))}catch{Write-Host ('[ERREUR] '+$_.Exception.Message);exit 1}"
set "HISTORY_RC=%errorlevel%"
if "%HISTORY_RC%"=="1" echo [ERREUR] Operation interrompue. Les sauvegardes deja creees sont conservees.
endlocal & set "WINOPT_HISTORY_MODE=" & exit /b %HISTORY_RC%

:HISTORIQUE_LECTURE
set "WINOPT_PS_ARG1=!WINOPT_HISTORY_MODE!"
set "WINOPT_HISTORY_MODE="
call :PS_CALL HISTORIQUE SHOW
exit /b !errorlevel!

:RECUPERATION_PROTECTIONS
echo Restaure la capture des protections ou applique la base Windows mesuree.
call :ASK_CONFIRM "%STYLE_BOLD%%COLOR_YELLOW%Restaurer les protections Windows ? [O/N] : %COLOR_RESET%"
if !errorlevel! NEQ 0 goto :MENU_RECUPERATION
call :RESTAURER_PROTECTIONS_SECURITE
call :RESTORE_DEFENDER_PERF_SECTION
call :FINISH_ACTION "Mode Defaut Windows"
goto :MENU_RECUPERATION

:RECUPERATION_HOSTS
echo Cette action retire aussi une exclusion personnelle du fichier hosts.
call :ASK_CONFIRM "%STYLE_BOLD%%COLOR_YELLOW%Retirer cette exclusion et laisser Defender analyser le fichier hosts ? [O/N] : %COLOR_RESET%"
if !errorlevel! NEQ 0 goto :MENU_RECUPERATION
powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{$h=Join-Path $env:SystemRoot 'System32\drivers\etc\hosts';if((Get-MpPreference).ExclusionPath -contains $h){Remove-MpPreference -ExclusionPath $h;if((Get-MpPreference).ExclusionPath -contains $h){exit 1}};exit 0}catch{exit 1}" >nul 2>&1
if !errorlevel! EQU 0 (
    echo %COLOR_GREEN%[OK]%COLOR_RESET% Aucune exclusion Defender pour ce chemin exact.
) else (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Retrait de l'exclusion non confirme.
)
pause
goto :MENU_RECUPERATION

:RECUPERATION_HOSTS_BLOCK
echo Cette action retire uniquement le bloc delimite par # Telemetry Block Start/End.
echo Vos autres entrees du fichier hosts sont conservees.
call :ASK_CONFIRM "%STYLE_BOLD%%COLOR_YELLOW%Retirer le bloc de telemetrie du fichier hosts ? [O/N] : %COLOR_RESET%"
if !errorlevel! NEQ 0 goto :MENU_RECUPERATION
set "HOSTS=%SystemRoot%\System32\drivers\etc\hosts"
call :PS_CALL HOSTS_UNBLOCK
set "HOSTS_RC=!errorlevel!"
set "HOSTS="
if "!HOSTS_RC!"=="0" (
    ipconfig /flushdns >nul 2>&1
    echo %COLOR_GREEN%[OK]%COLOR_RESET% Bloc de telemetrie retire du fichier hosts.
) else if "!HOSTS_RC!"=="3" (
    echo %COLOR_GREEN%[OK]%COLOR_RESET% Aucun bloc de telemetrie trouve dans le fichier hosts.
) else if "!HOSTS_RC!"=="2" (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Backup hosts impossible : le fichier n'a pas ete modifie.
) else (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Retrait du bloc de telemetrie non confirme.
)
set "HOSTS_RC="
pause
goto :MENU_RECUPERATION

:RECUPERATION_UAC
call :ASK_CONFIRM "%STYLE_BOLD%%COLOR_YELLOW%Reactiver UAC ? [O/N] : %COLOR_RESET%"
if !errorlevel! NEQ 0 goto :MENU_RECUPERATION
call :ACTIVER_UAC_SECTION
goto :MENU_RECUPERATION

:RECUPERATION_DEFENDER
call :ASK_CONFIRM "%STYLE_BOLD%%COLOR_YELLOW%Reactiver Defender et SmartScreen ? [O/N] : %COLOR_RESET%"
if !errorlevel! NEQ 0 goto :MENU_RECUPERATION
call :ACTIVER_DEFENDER_SECTION
goto :MENU_RECUPERATION

:RECUPERATION_LEGACY
echo L'etat d'avant l'ancien script n'a pas ete capture pour ces reglages.
echo Des refus Everyone personnalises sur store.db seraient aussi retires.
call :ASK_CONFIRM "%STYLE_BOLD%%COLOR_YELLOW%Appliquer ces corrections ciblees ? [O/N] : %COLOR_RESET%"
if !errorlevel! NEQ 0 goto :MENU_RECUPERATION
set "LEGACY_ERRORS=0"
powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{$f=Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsStore_8wekyb3d8bbwe\LocalState\store.db';if(Test-Path -LiteralPath $f){$a=Get-Acl -LiteralPath $f;$sid='S-1-1-0';foreach($r in @($a.Access)){if($r.IdentityReference.Translate([Security.Principal.SecurityIdentifier]).Value-eq$sid-and$r.AccessControlType-eq'Deny'-and-not$r.IsInherited){[void]$a.RemoveAccessRuleSpecific($r)}};Set-Acl -LiteralPath $f -AclObject $a;$a=Get-Acl -LiteralPath $f;if(@($a.Access|Where-Object{$_.IdentityReference.Translate([Security.Principal.SecurityIdentifier]).Value-eq$sid-and$_.AccessControlType-eq'Deny'-and-not$_.IsInherited}).Count){exit 1}};exit 0}catch{Write-Host $_.Exception.Message;exit 1}"
if !errorlevel! NEQ 0 set /a "LEGACY_ERRORS+=1"
set "WINOPT_LEGACY_TASKS="
for %%U in (
    "Microsoft\Windows\CloudExperienceHost\CreateObjectTask"
    "Microsoft\Windows\DiskFootprint\Diagnostics"
    "Microsoft\Windows\NetTrace\GatherNetworkInfo"
    "Microsoft\Windows\Shell\FamilySafetyMonitor"
    "Microsoft\Windows\Shell\FamilySafetyRefreshTask"
    "Microsoft\Windows\WDI\ResolutionHost"
    "Microsoft\Windows\SettingSync\BackgroundUploadTask"
    "Microsoft\Windows\SettingSync\NetworkStateChangeTask"
    "Microsoft\Windows\SkyDrive\Idle Sync Maintenance Task"
    "Microsoft\Windows\Work Folders\Work Folders Logon Synchronization"
    "Microsoft\Windows\Work Folders\Work Folders Maintenance Work"
    "Microsoft\Windows\PushToInstall\Registration"
    "Microsoft\Windows\Subscription\EnableLicenseAcquisition"
) do set "WINOPT_LEGACY_TASKS=!WINOPT_LEGACY_TASKS!;%%~U"
call :SET_TASK_ENABLED "!WINOPT_LEGACY_TASKS!" true
if !errorlevel! NEQ 0 set /a "LEGACY_ERRORS+=1"
set "WINOPT_LEGACY_TASKS="
if "!LEGACY_ERRORS!"=="0" (
    echo %COLOR_GREEN%[OK]%COLOR_RESET% Corrections verifiees pour les elements presents.
) else (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Corrections incompletes : voir les refus et erreurs ci-dessus.
)
echo Les autres anciens reglages ne sont pas annules par cette action.
pause
goto :MENU_RECUPERATION

:MENU_VALORANT
call :SCREEN_HEADER " PROFIL VALORANT - ACTION EXPLICITE"
echo Compte Windows cible pour les configurations Valorant :
whoami
echo Si l'UAC a utilise un autre compte, ses fichiers sont cibles.
echo Fermez le jeu. Tous les comptes Valorant de ce profil Windows sont concernes.
echo %COLOR_YELLOW%[1]%COLOR_RESET% %COLOR_GREEN%Appliquer le profil fourni - plein ecran, qualite minimale, VSync/HDR OFF%COLOR_RESET%
echo %COLOR_YELLOW%[2]%COLOR_RESET% %COLOR_RED%Restaurer les fichiers .winopt-backup - reglages ulterieurs remplaces%COLOR_RESET%
call :SUBMENU_CHOICE "Gestion Windows" "Valorant [1=Appliquer / 2=Restaurer / M=Retour] : " 12M
if !errorlevel! EQU 3 goto :MENU_GESTION_WINDOWS
if !errorlevel! EQU 2 goto :RESTAURER_VALORANT
if !errorlevel! NEQ 1 goto :MENU_GESTION_WINDOWS
if exist "%LOCALAPPDATA%\VALORANT\Saved\Config\" (
    call :APPLIQUER_VALORANT
) else (
    echo %COLOR_CYAN%[IGNORE]%COLOR_RESET% %COLOR_WHITE%Valorant n'a pas encore ete lance avec ce compte Windows.%COLOR_RESET%
)
pause
goto :MENU_VALORANT

:RESTAURER_VALORANT
call :ASK_CONFIRM "%STYLE_BOLD%%COLOR_YELLOW%Remplacer les configurations par leur sauvegarde initiale ? [O/N] : %COLOR_RESET%"
if !errorlevel! NEQ 0 goto :MENU_VALORANT
powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{if(Get-Process -Name 'VALORANT','VALORANT-Win64-Shipping' -EA SilentlyContinue){throw 'Fermez Valorant avant restauration'};$d=Join-Path $env:LOCALAPPDATA 'VALORANT\Saved\Config';$fs=@(Get-ChildItem -LiteralPath $d -Filter 'GameUserSettings.ini.winopt-backup' -Recurse -File -EA SilentlyContinue);if(-not$fs.Count){throw 'Aucune sauvegarde Valorant'};foreach($f in $fs){$t=$f.FullName.Substring(0,$f.FullName.Length-14);Copy-Item -LiteralPath $f.FullName -Destination $t -Force;if((Get-FileHash -LiteralPath $t).Hash-ne(Get-FileHash -LiteralPath $f.FullName).Hash){throw 'Verification de restauration echouee'}};Write-Host ('[OK] Configurations restaurees : '+$fs.Count);exit 0}catch{Write-Host ('[ERREUR] '+$_.Exception.Message);exit 1}"
pause
goto :MENU_VALORANT

:SAFE_SETTINGS
setlocal DisableDelayedExpansion
set "WINOPT_SAFE_ACTION=%~1"
set "WINOPT_SAFE_SOURCE=%~f0"
powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{$c=@(foreach($line in [IO.File]::ReadAllLines($env:WINOPT_SAFE_SOURCE)){if($line.StartsWith('::SAFEPS ')){$line.Substring(9)}});if($c.Count-lt 50){throw 'Helper incomplet'};& ([scriptblock]::Create($c-join[Environment]::NewLine))}catch{Write-Host ('[ERREUR] '+$_.Exception.Message);exit 1}"
endlocal & exit /b %errorlevel%

:TOUT_OPTIMISER_QUESTIONS
call :SCREEN_HEADER " OPTIONS WINDOWS"
echo   Ouvrez uniquement les options a changer. Rien ne sera applique ici.
echo.
echo   [1] Protections Windows             [2] Defender et SmartScreen
echo   [3] Animations                      [4] Copilot, Widgets et Recall
echo   [5] IA dans Edge et Chrome          [6] Confirmations administrateur
echo.
echo   [R] Conserver toutes les options actuelles
echo   [M] Revenir au resume
echo.
call :AZCHOICE 123456RM "%COLOR_YELLOW%Option Windows [1-6/R/M] : %COLOR_RESET%"
if !errorlevel! EQU 1 goto :AIO_PROTECTIONS
if !errorlevel! EQU 2 goto :AIO_DEFENDER
if !errorlevel! EQU 3 goto :AIO_ANIMATIONS
if !errorlevel! EQU 4 goto :AIO_IA
if !errorlevel! EQU 5 goto :AIO_IA_NAV
if !errorlevel! EQU 6 goto :AIO_UAC
if !errorlevel! EQU 7 call :AIO_CHOIX_NEUTRES
goto :TOUT_OPTIMISER_RECAPITULATIF

:AIO_PROTECTIONS
call :AIO_QUESTION_HEADER 1 "PROTECTIONS WINDOWS"
if "!PROFIL_USAGE!"=="0" (
    echo %COLOR_WHITE% Vous avez choisi JEU pour privilegier les jeux et la reactivite.%COLOR_RESET%
    echo %COLOR_WHITE% Le script peut adapter les protections Windows a cet usage :%COLOR_RESET%
    echo %COLOR_WHITE% il active VBS et HVCI, utiles aux anti-cheats modernes, et reduit%COLOR_RESET%
    echo %COLOR_WHITE% les mitigations CPU et la protection des pilotes.%COLOR_RESET%
    echo.
    echo %COLOR_RED% [AVANCE]%COLOR_RESET% %COLOR_WHITE%Protection reduite ; compatibilite et gain non garantis.%COLOR_RESET%
    echo %COLOR_YELLOW% [INFO]%COLOR_RESET% %COLOR_WHITE%Modifiable ensuite depuis Gerer les protections Windows.%COLOR_RESET%
    echo.
    echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
    echo %COLOR_GREEN% [O] APPLIQUER%COLOR_RESET%        - Adapter les protections Windows aux jeux
) else (
    echo %COLOR_WHITE% Vous avez choisi QUOTIDIEN pour un usage quotidien et stable.%COLOR_RESET%
    echo %COLOR_WHITE% Le script peut appliquer sa base de protections Windows,%COLOR_RESET%
    echo %COLOR_WHITE% en conservant l'isolation memoire ^(HVCI^) et l'hyperviseur actuels,%COLOR_RESET%
    echo %COLOR_WHITE% et en reactivant le blocage des pilotes vulnerables.%COLOR_RESET%
    echo.
    echo %COLOR_GREEN% [RECOMMANDE]%COLOR_RESET% %COLOR_WHITE%Adapte a un usage quotidien, stable et polyvalent.%COLOR_RESET%
    echo %COLOR_YELLOW% [INFO]%COLOR_RESET% %COLOR_WHITE%Modifiable ensuite depuis Gerer les protections Windows.%COLOR_RESET%
    echo.
    echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
    echo %COLOR_GREEN% [O] APPLIQUER%COLOR_RESET%        - Utiliser la base de protections Windows
)
if "!PROFIL_USAGE!"=="0" (
    echo %COLOR_GREEN% [N] NE PAS MODIFIER%COLOR_RESET% - Garder les reglages actuels - conseille
) else (
    echo %COLOR_GREEN% [N] NE PAS MODIFIER%COLOR_RESET% - Garder les reglages actuels
)
echo %COLOR_YELLOW% [M] RETOUR%COLOR_RESET%          - Revenir aux options sans rien changer
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
call :COMMON_YES_NO "%STYLE_BOLD%%COLOR_YELLOW% Votre choix [O/N/M] : %COLOR_RESET%" APPLIQUER_SECURITE
if !errorlevel! EQU 2 goto :TOUT_OPTIMISER_QUESTIONS
goto :TOUT_OPTIMISER_RECAPITULATIF

:AIO_DEFENDER
call :AIO_QUESTION_HEADER 2 "WINDOWS DEFENDER"
call :AIO_ETAT "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" DisableRealtimeMonitoring 0x1 "les reglages qui coupent Defender sont en place. N les laisse."
echo %COLOR_WHITE% Defender est l'antivirus integre de Windows.%COLOR_RESET%
echo %COLOR_WHITE% Le desactiver coupe l'analyse en temps reel et SmartScreen.%COLOR_RESET%
echo.
echo %COLOR_RED% [ATTENTION]%COLOR_RESET% %COLOR_WHITE%Ne le desactivez que si un autre antivirus protege le PC.%COLOR_RESET%
echo %COLOR_YELLOW% [INFO]%COLOR_RESET% %COLOR_WHITE%Vous pourrez reactiver Defender depuis Gestion Windows.%COLOR_RESET%
echo %COLOR_WHITE% Avec [O], si Windows bloque l'arret, Performance max allege les analyses.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_RED% [O] DESACTIVER%COLOR_RESET%        - Couper Defender et les protections associees
echo %COLOR_GREEN% [N] NE PAS DESACTIVER%COLOR_RESET% - Laisser Defender tel quel %COLOR_GREEN%[RECOMMANDE]%COLOR_RESET%
echo %COLOR_YELLOW% [M] RETOUR%COLOR_RESET%           - Revenir aux options sans rien changer
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
call :COMMON_YES_NO "%STYLE_BOLD%%COLOR_YELLOW% Votre choix [O/N/M] : %COLOR_RESET%" DESACTIVER_DEFENDER
if !errorlevel! EQU 2 goto :TOUT_OPTIMISER_QUESTIONS
goto :TOUT_OPTIMISER_RECAPITULATIF

:AIO_ANIMATIONS
call :AIO_QUESTION_HEADER 3 "ANIMATIONS WINDOWS"
call :AIO_ETAT "HKCU\Control Panel\Desktop\WindowMetrics" MinAnimate "REG_SZ    0" "les animations sont coupees. N les laisse coupees."
echo %COLOR_WHITE% Les animations rendent l'interface plus fluide visuellement.%COLOR_RESET%
echo %COLOR_WHITE% Les retirer peut rendre un PC limite plus reactif.%COLOR_RESET%
echo.
echo %COLOR_YELLOW% [INFO]%COLOR_RESET% %COLOR_WHITE%Ce reglage est reversible depuis le menu Gestion Windows.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_CYAN% [O] DESACTIVER%COLOR_RESET%      - Retirer les animations et la transparence
echo %COLOR_GREEN% [N] NE PAS MODIFIER%COLOR_RESET% - Garder les effets visuels actuels
echo %COLOR_YELLOW% [M] RETOUR%COLOR_RESET%         - Revenir aux options sans rien changer
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
call :COMMON_YES_NO "%STYLE_BOLD%%COLOR_YELLOW% Votre choix [O/N/M] : %COLOR_RESET%" DESACTIVER_ANIMATIONS
if !errorlevel! EQU 2 goto :TOUT_OPTIMISER_QUESTIONS
goto :TOUT_OPTIMISER_RECAPITULATIF

:AIO_IA
call :AIO_QUESTION_HEADER 4 "COPILOT, WIDGETS ET RECALL"
call :AIO_ETAT "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" TurnOffWindowsCopilot 0x1 "Copilot est bloque. N le laisse bloque."
echo %COLOR_WHITE% Cette option vise l'ancien Copilot, l'IA du Bloc-notes, les Widgets et Recall.%COLOR_RESET%
echo %COLOR_WHITE% L'application Copilot moderne demande un retrait separe via Gestion Windows.%COLOR_RESET%
echo %COLOR_WHITE% Elle utilise les reglages disponibles sur votre version de Windows.%COLOR_RESET%
echo.
echo %COLOR_RED% [AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Les instantanes deja enregistres seront SUPPRIMES du PC.%COLOR_RESET%
echo %COLOR_WHITE%        C'est le comportement documente de Windows, pas un choix de ce script.%COLOR_RESET%
echo %COLOR_YELLOW% [INFO]%COLOR_RESET% %COLOR_WHITE%Chaque fonction disponible sera reactivable dans Gestion Windows.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_CYAN% [O] DESACTIVER%COLOR_RESET%      - Bloquer Copilot, Widgets et Recall
echo %COLOR_GREEN% [N] NE PAS MODIFIER%COLOR_RESET% - Garder ces fonctions telles quelles
echo %COLOR_YELLOW% [M] RETOUR%COLOR_RESET%         - Revenir aux options sans rien changer
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
call :COMMON_YES_NO "%STYLE_BOLD%%COLOR_YELLOW% Votre choix [O/N/M] : %COLOR_RESET%" DESACTIVER_IA
if !errorlevel! EQU 2 goto :TOUT_OPTIMISER_QUESTIONS
goto :TOUT_OPTIMISER_RECAPITULATIF

:AIO_IA_NAV
call :AIO_QUESTION_HEADER 5 "IA DES NAVIGATEURS"
echo %COLOR_WHITE% Edge et Chrome : Gemini, mode IA, aide a l'ecriture, themes IA.%COLOR_RESET%
echo %COLOR_WHITE% Leurs modeles IA locaux ne sont plus telecharges ; Chrome efface le sien.%COLOR_RESET%
call :COMMON_YES_NO "%STYLE_BOLD%%COLOR_YELLOW% IA des navigateurs [O=Couper / N=Conserver / M=Retour] : %COLOR_RESET%" DESACTIVER_IA_NAV
if !errorlevel! EQU 2 goto :TOUT_OPTIMISER_QUESTIONS
goto :TOUT_OPTIMISER_RECAPITULATIF

:AIO_UAC
call :AIO_QUESTION_HEADER 6 "CONFIRMATIONS ADMINISTRATEUR - UAC"
call :AIO_ETAT "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" EnableLUA 0x0 "l'UAC est coupe. N le laisse coupe."
echo %COLOR_WHITE% L'UAC demande votre accord avant une action administrateur.%COLOR_RESET%
echo %COLOR_WHITE% Le desactiver permet aux applications d'agir sans cette demande.%COLOR_RESET%
echo.
echo %COLOR_RED% [ATTENTION]%COLOR_RESET% %COLOR_WHITE%Cela facilite aussi les actions non souhaitees.%COLOR_RESET%
echo %COLOR_YELLOW% [INFO]%COLOR_RESET% %COLOR_WHITE%Vous pourrez reactiver l'UAC depuis Gestion Windows.%COLOR_RESET%
echo %COLOR_YELLOW% [INFO]%COLOR_RESET% %COLOR_WHITE%Defender et SmartScreen ne seront pas modifies.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_RED% [O] DESACTIVER%COLOR_RESET%        - Supprimer les confirmations apres redemarrage
echo %COLOR_GREEN% [N] NE PAS DESACTIVER%COLOR_RESET% - Laisser l'UAC tel quel %COLOR_GREEN%[RECOMMANDE]%COLOR_RESET%
echo %COLOR_YELLOW% [M] RETOUR%COLOR_RESET%           - Revenir aux options sans rien changer
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
call :COMMON_YES_NO "%STYLE_BOLD%%COLOR_YELLOW% Votre choix [O/N/M] : %COLOR_RESET%" DESACTIVER_UAC
if !errorlevel! EQU 2 goto :TOUT_OPTIMISER_QUESTIONS
goto :TOUT_OPTIMISER_RECAPITULATIF

:TOUT_OPTIMISER_RECAPITULATIF
call :SCREEN_HEADER " TOUT OPTIMISER"
echo %STYLE_BOLD%%COLOR_GREEN%   !AIO_USAGE_NAME!   /   !AIO_POWER_NAME!%COLOR_RESET%
if "!AIO_SAVED!"=="!PROFIL_USAGE!!PROFIL_POWER!" echo    Dernier profil enregistre pour ce compte.
if "!PROFIL_POWER!"=="0" echo    Plus de consommation et de chaleur possibles.
if "!IS_GAMING_ECO!"=="1" echo    Jeu : les reglages de latence peuvent reduire l'autonomie.
if "!PROFIL_USAGE!"=="0" echo    Jeu : VRR et Auto HDR modifies. Gain de FPS non garanti.
echo.
echo    Nettoie les anciens reglages, puis optimise Windows et les pilotes.
echo    Internet peut se couper quelques instants. Un redemarrage termine le travail.
echo    Pour remettre les anciens reglages nettoyes : [V] puis [4].
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\SessionInfo" >nul 2>&1
if !errorlevel! NEQ 0 (
    echo %COLOR_YELLOW% [ATTENTION]%COLOR_RESET% %COLOR_WHITE%Le compte !USERNAME! n'est pas celui de la session ouverte.%COLOR_RESET%
    echo %COLOR_WHITE% Ses preferences changeront, pas celles de votre session.%COLOR_RESET%
)
echo.
if "!APPLIQUER_SECURITE!!DESACTIVER_DEFENDER!!DESACTIVER_ANIMATIONS!!DESACTIVER_IA!!DESACTIVER_IA_NAV!!DESACTIVER_UAC!"=="000000" (
    echo %COLOR_CYAN%   Protections, Defender, UAC, animations et IA : choix conserves.%COLOR_RESET%
    goto :AIO_COMMANDES
)
if "!APPLIQUER_SECURITE!"=="1" (
    if "!PROFIL_USAGE!"=="0" (
        echo %COLOR_CYAN% [APPLIQUER]%COLOR_RESET% %COLOR_WHITE%Protections Windows adaptees aux jeux%COLOR_RESET%
    ) else (
        echo %COLOR_CYAN% [APPLIQUER]%COLOR_RESET% %COLOR_WHITE%Base de protections Windows%COLOR_RESET%
    )
) else (
    echo %COLOR_GREEN% [INCHANGE]%COLOR_RESET% %COLOR_WHITE%Reglages de securite actuels%COLOR_RESET%
)
if "!DESACTIVER_DEFENDER!"=="1" (
    echo %COLOR_RED% [DESACTIVER]%COLOR_RESET% %COLOR_WHITE%Windows Defender%COLOR_RESET%
    if "!PROFIL_POWER!"=="0" echo    Si Windows bloque l'arret : analyses allegees.
) else (
    echo %COLOR_GREEN% [INCHANGE]%COLOR_RESET% %COLOR_WHITE%Windows Defender et SmartScreen%COLOR_RESET%
)
if "!DESACTIVER_ANIMATIONS!"=="1" (
    echo %COLOR_YELLOW% [DESACTIVER]%COLOR_RESET% %COLOR_WHITE%Animations Windows%COLOR_RESET%
) else (
    echo %COLOR_GREEN% [INCHANGE]%COLOR_RESET% %COLOR_WHITE%Animations Windows%COLOR_RESET%
)
if "!DESACTIVER_IA!"=="1" (
    echo %COLOR_CYAN% [DESACTIVER]%COLOR_RESET% %COLOR_WHITE%Copilot, Widgets et Recall%COLOR_RESET%
) else (
    echo %COLOR_GREEN% [INCHANGE]%COLOR_RESET% %COLOR_WHITE%Copilot, Widgets et Recall%COLOR_RESET%
)
if "!DESACTIVER_IA_NAV!"=="1" (
    echo %COLOR_CYAN% [DESACTIVER]%COLOR_RESET% %COLOR_WHITE%IA d'Edge et de Chrome%COLOR_RESET%
) else (
    echo %COLOR_GREEN% [INCHANGE]%COLOR_RESET% %COLOR_WHITE%IA d'Edge et de Chrome%COLOR_RESET%
)
if "!DESACTIVER_UAC!"=="1" (
    echo %COLOR_RED% [DESACTIVER]%COLOR_RESET% %COLOR_WHITE%Confirmations UAC%COLOR_RESET%
) else (
    echo %COLOR_GREEN% [INCHANGE]%COLOR_RESET% %COLOR_WHITE%Confirmations UAC%COLOR_RESET%
)
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
:AIO_COMMANDES
echo.
echo %COLOR_GREEN% [O] Lancer%COLOR_RESET%             [M] Annuler
echo %COLOR_CYAN% [J] Jeu    [B] Quotidien    [E] Changer d'energie%COLOR_RESET%
echo %COLOR_CYAN% [P] Personnaliser les options Windows%COLOR_RESET%
echo    Changer de profil ou d'energie efface vos choix d'options.
echo.
call :AZCHOICE OPMJBE "%STYLE_BOLD%%COLOR_YELLOW% Votre choix [O/P/M/J/B/E] : %COLOR_RESET%"
if !errorlevel! EQU 6 goto :AIO_ENERGIE
if !errorlevel! EQU 5 goto :AIO_QUOTIDIEN
if !errorlevel! EQU 4 goto :AIO_JEU
if !errorlevel! EQU 3 goto :MENU_PRINCIPAL
if !errorlevel! EQU 2 goto :TOUT_OPTIMISER_QUESTIONS
if !errorlevel! NEQ 1 goto :MENU_PRINCIPAL

cls
set "SKIP_PAUSE=1"
set "AIO_MODE=1"
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Demarrage de Tout optimiser avec les choix du recapitulatif.%COLOR_RESET%
echo %COLOR_WHITE%       Les options non selectionnees restent inchangees.%COLOR_RESET%
echo.
set "AIO_POWER_PRESELECTED=0"
call :SELECT_TARGET_POWER_SCHEME !PROFIL_POWER!
if !errorlevel! NEQ 0 (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Plan d'alimentation cible non active. Aucune optimisation appliquee.%COLOR_RESET%
    set "SKIP_PAUSE=0"
    set "AIO_MODE=0"
    set "AIO_POWER_PRESELECTED="
    pause
    goto :MENU_PRINCIPAL
)
set "AIO_POWER_PRESELECTED=1"
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Nettoyage automatique des anciens reglages avant optimisation...%COLOR_RESET%
call :SUIVI_PROFIL pre
set "AIO_PRECLEAN_RC=!errorlevel!"
if !AIO_PRECLEAN_RC! GEQ 100 (
    set /a "AIO_PRECLEAN_OK=(!AIO_PRECLEAN_RC!-100)%%1000"
    if !AIO_PRECLEAN_OK! GTR 0 echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Anciens reglages nettoyes avant optimisation : !AIO_PRECLEAN_OK!.%COLOR_RESET%
    set "AIO_PRECLEAN_OK="
)
set "AIO_TRIM_IN_PSHOST="
set "AIO_HOSTS_ASYNC=0"
set "AIO_BG_JOBS=0"
if defined WINOPT_PS_PIPE (
    call :INIT_PROFILS
    set "RAM_GB=0"
    for /f "delims=0123456789" %%X in ("x!HW_RAM!") do if "%%X"=="x" if defined HW_RAM set "RAM_GB=!HW_RAM!"
    set "HOSTS=%SystemRoot%\System32\drivers\etc\hosts"
    call :PS_ASYNC HOSTS_BLOCK AIO_HOSTS
    if !errorlevel! EQU 0 set "AIO_HOSTS_ASYNC=1"
    call :PS_ASYNC MEM MEM_PROFILE
    if "!PROFIL_POWER!"=="0" (
        set "STR_DIR=%ProgramFiles%\SetTimerResolution"
        set "STR_EXE=%ProgramFiles%\SetTimerResolution\SetTimerResolution.exe"
        call :PS_ASYNC STR_FILE AIO_STR_FILE
        call :PREPARE_TIMER
    )
    call :PS_ASYNC TRIM TRIM_VOLUMES
    if !errorlevel! EQU 0 set "AIO_TRIM_IN_PSHOST=1"
    call :PS_ASYNC RESV RESV_STORAGE
    set "AIO_BG_JOBS=1"
)
call :START_AIO_RUNTIMES
set "AIO_TCP_ASYNC="
if "!AIO_BG_JOBS!!AIO_RUNTIME_FALLBACK_RC!"=="10" (
    call :INIT_PROFILS
    call :PS_ASYNC TCP NETSH_TCP
    if !errorlevel! EQU 0 set "AIO_TCP_ASYNC=1"
)
set "AIO_RECALL_ASYNC="
if "!AIO_BG_JOBS!!DESACTIVER_IA!"=="11" (
    call :PS_ASYNC RECALL RECALL_OFF
    if !errorlevel! EQU 0 set "AIO_RECALL_ASYNC=1"
)
call :OPTIMISATIONS_SYSTEME
set "AIO_SYSTEM_RC=!errorlevel!"
call :OPTIMISATIONS_MEMOIRE
set "AIO_MEM_RC=!errorlevel!"
call :OPTIMISATIONS_DISQUES
call :OPTIMISATIONS_GPU
set "AIO_GPU_RC=!errorlevel!"
call :WAIT_AIO_RUNTIMES
set "AIO_RUNTIME_RC=!errorlevel!"
call :OPTIMISATIONS_RESEAU
set "AIO_NETWORK_RC=!errorlevel!"
call :OPTIMISATIONS_PERIPHERIQUES
set "AIO_PERIPH_RC=!errorlevel!"
if "!PROFIL_POWER!"=="0" (
    call :DESACTIVER_ECONOMIES_ENERGIE
    set "AIO_POWER_RC=!errorlevel!"
) else (
    if "!AIO_BG_JOBS!!AIO_NIC_ASYNC!"=="11" (
        call :PS_AWAIT NIC_CHAIN
        if !errorlevel! NEQ 0 if defined WINOPT_PS_PIPE (set "AIO_NETWORK_RC=1") else (
            call :SET_NIC_PROFILE !PROFIL_POWER! !PROFIL_USAGE!
            if !errorlevel! NEQ 0 set "AIO_NETWORK_RC=1"
            call :PS_CALL NIC_BINDINGS
        )
        set "AIO_NIC_ASYNC=0"
    )
    call :RESTAURER_ECONOMIES_ENERGIE
    set "AIO_POWER_RC=!errorlevel!"
)
if "!APPLIQUER_SECURITE!"=="1" (
    call :APPLIQUER_PROFIL_SECURITE
)
set "AIO_DEFENDER_PERF_RC="
if "!DESACTIVER_DEFENDER!"=="1" (
    call :DESACTIVER_DEFENDER_SECTION
    set "AIO_DEFENDER_RC=!errorlevel!"
    if not "!AIO_DEFENDER_RC!"=="0" if "!PROFIL_POWER!"=="0" (
        call :ALLEGER_DEFENDER_SECTION
        set "AIO_DEFENDER_PERF_RC=!errorlevel!"
    )
)
if "!DESACTIVER_ANIMATIONS!"=="1" (
    call :DESACTIVER_ANIMATIONS_SECTION
)
set "AIO_IA_RC="
if "!DESACTIVER_IA!"=="1" (
  call :DESACTIVER_IA_SECTION
  set "AIO_IA_RC=!errorlevel!"
)
set "AIO_IA_NAV_RC="
if "!DESACTIVER_IA_NAV!"=="1" (
  call :CORE_DESACTIVER_IA_NAVIGATEURS
  set "AIO_IA_NAV_RC=!errorlevel!"
)
if "!DESACTIVER_UAC!"=="1" (
  call :DESACTIVER_UAC_SECTION
)
if "!AIO_BG_JOBS!"=="1" (
    if "!AIO_NIC_ASYNC!"=="1" (
        call :PS_AWAIT NIC_CHAIN
        if !errorlevel! NEQ 0 if defined WINOPT_PS_PIPE (set "AIO_NETWORK_RC=1") else (
            call :SET_NIC_PROFILE !PROFIL_POWER! !PROFIL_USAGE!
            if !errorlevel! NEQ 0 set "AIO_NETWORK_RC=1"
            call :PS_CALL NIC_BINDINGS
        )
    )
    if "!AIO_HOSTS_ASYNC!"=="1" if defined WINOPT_PS_PIPE call :PS_AWAIT HOSTS_BLOCK
    call :PS_AWAIT RESV RESV_STORAGE
    if "!AIO_TRIM_IN_PSHOST!"=="1" (
        call :PS_AWAIT TRIM
        if !errorlevel! NEQ 0 if not defined WINOPT_PS_PIPE call :TRIM_SSD_VOLUMES
        call :SHOW_TRIM_RESULT !errorlevel!
    )
)
set "AIO_NIC_ASYNC="
set "AIO_TCP_ASYNC="
set "AIO_RECALL_ASYNC="
set "AIO_HOSTS_ASYNC="
set "AIO_TRIM_IN_PSHOST="
call :AFFICHER_RESUME_OPTIMISATION
set "AIO_MODE=0"
set "AIO_BG_JOBS="
set "SKIP_PAUSE=0"
set "AIO_POWER_PRESELECTED="
set "AIO_PRECLEAN_RC="
set "AIO_USAGE_NAME="
set "AIO_POWER_NAME="
set "APPLIQUER_SECURITE="
set "DESACTIVER_DEFENDER="
set "DESACTIVER_ANIMATIONS="
set "DESACTIVER_IA="
set "DESACTIVER_IA_NAV="
set "AIO_IA_NAV_RC="
set "DESACTIVER_UAC="
set "AIO_RUNTIME_RC="
set "AIO_RUNTIME_LOG="
set "AIO_IA_RC="
set "AIO_SYSTEM_RC="
set "AIO_MEM_RC="
set "AIO_NETWORK_RC="
set "AIO_POWER_RC="
set "AIO_GPU_RC="
set "AIO_PERIPH_RC="
goto :MENU_PRINCIPAL

:SELECT_TARGET_POWER_SCHEME
if "%~1"=="1" (
    powercfg /setactive 381b4222-f694-41f0-9685-ff5bb260df2e >nul 2>&1
    if errorlevel 1 exit /b 1
    exit /b 0
)
set "AIO_TARGET_GUID="
for /f "tokens=2 delims=:()" %%G in ('powercfg -list 2^>nul ^| findstr /i "99999999-9999-9999-9999-999999999999"') do (set "AIO_TARGET_GUID=%%G" & set "AIO_TARGET_GUID=!AIO_TARGET_GUID: =!")
if not defined AIO_TARGET_GUID (
    powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 99999999-9999-9999-9999-999999999999 >nul 2>&1
    if errorlevel 1 exit /b 1
    set "AIO_TARGET_GUID=99999999-9999-9999-9999-999999999999"
)
powercfg /setactive !AIO_TARGET_GUID! >nul 2>&1
if errorlevel 1 (
    set "AIO_TARGET_GUID="
    exit /b 1
)
set "AIO_TARGET_GUID="
exit /b 0

:AIO_CHOIX_NEUTRES
set "APPLIQUER_SECURITE=0"
set "DESACTIVER_DEFENDER=0"
set "DESACTIVER_ANIMATIONS=0"
set "DESACTIVER_IA=0"
set "DESACTIVER_IA_NAV=0"
set "DESACTIVER_UAC=0"
set "AIO_USAGE_NAME=QUOTIDIEN"
set "AIO_POWER_NAME=ECO"
if "!PROFIL_USAGE!"=="0" set "AIO_USAGE_NAME=JEU"
if "!PROFIL_POWER!"=="0" set "AIO_POWER_NAME=PERFORMANCE MAX"
exit /b 0

:AIO_ETAT
reg query "%~1" /v %~2 2>nul | findstr /R /C:"%~3 *$" >nul
if !errorlevel! NEQ 0 exit /b 0
echo %COLOR_CYAN% [ETAT ACTUEL]%COLOR_RESET% %COLOR_WHITE%Sur ce PC, %~4%COLOR_RESET%
echo %COLOR_WHITE% Pour revenir en arriere : Gestion Windows, au menu principal.%COLOR_RESET%
echo.
exit /b 0

:AIO_QUESTION_HEADER
cls
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo %STYLE_BOLD%%COLOR_WHITE% TOUT OPTIMISER - OPTION %~1 / 6%COLOR_RESET%
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo.
echo %STYLE_BOLD%%COLOR_CYAN% %~2%COLOR_RESET%
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
exit /b 0

:COMMON_YES_NO
call :AZCHOICE ONM "%~1"
set "COMMON_CHOICE=!errorlevel!"
if "!COMMON_CHOICE!"=="3" (
    set "COMMON_CHOICE="
    cls
    exit /b 2
)
if "!COMMON_CHOICE!"=="2" (
    set "%~2=0"
    set "COMMON_CHOICE="
    exit /b 0
)
if "!COMMON_CHOICE!"=="1" (
    set "%~2=1"
    set "COMMON_CHOICE="
    exit /b 0
)
set "COMMON_CHOICE="
exit /b 2

:MENU_PRINCIPAL
set "AIO_MODE=0"
set "SKIP_PAUSE=0"
call :SCREEN_HEADER " WINDOWS OPTIMIZER"
echo    !HW_OS!   /   !HW_RAM! Go de RAM
if "!DETECTE_PORTABLE!"=="1" echo    PC portable - autonomie prise en compte
if defined WINOPT_PS_PIPE if exist "!WINOPT_PS_DIR!\offline" set "HAS_INTERNET=0"
if defined WINOPT_PS_PIPE if exist "!WINOPT_PS_DIR!\online" set "HAS_INTERNET=1"
if "!HAS_INTERNET!"=="0" echo %COLOR_YELLOW%   Hors ligne : certains telechargements seront indisponibles.%COLOR_RESET%
echo.
echo %STYLE_BOLD%%COLOR_GREEN%   [O]  Tout optimiser%COLOR_RESET%
echo         Voir le profil propose avant de lancer.
echo.
echo %COLOR_CYAN%   [V]  Verifier mon PC et annuler une correction%COLOR_RESET%
echo %COLOR_CYAN%   [A]  Outils, restauration et reglages avances%COLOR_RESET%
echo    [Q]  Quitter
echo.
echo    Une touche suffit, sans Entree. [R] Creer un point de restauration.
echo.
call :AZCHOICE 12345678ONRGWTQVA "%STYLE_BOLD%%COLOR_YELLOW%Choisissez une option [O, V, A, Q] : %COLOR_RESET%"

if !errorlevel! EQU 17 goto :MENU_SECTIONS_AVANCEES
if !errorlevel! EQU 16 goto :VERIFIER_PC
if !errorlevel! EQU 15 goto :END_SCRIPT
if !errorlevel! EQU 14 goto :OUTIL_CHRIS_TITUS
if !errorlevel! EQU 13 goto :OUTIL_ACTIVATION
if !errorlevel! EQU 12 goto :MENU_GESTION_WINDOWS
if !errorlevel! EQU 11 goto :CREER_POINT_RESTAURATION
if !errorlevel! EQU 10 goto :NETTOYAGE_AVANCE_WINDOWS
if !errorlevel! EQU 9  goto :TOUT_OPTIMISER
if !errorlevel! EQU 8  goto :TOGGLE_PROTECTIONS_NOYAU
if !errorlevel! EQU 7  goto :TOGGLE_ECONOMIES_ENERGIE
if !errorlevel! EQU 6  goto :DO_PERIPHERIQUES
if !errorlevel! EQU 5  goto :DO_RESEAU
if !errorlevel! EQU 4  goto :DO_GPU
if !errorlevel! EQU 3  goto :DO_DISQUES
if !errorlevel! EQU 2  goto :DO_MEMOIRE
if !errorlevel! EQU 1  goto :DO_SYSTEME
if !errorlevel! GEQ 250 (
    goto :END_SCRIPT
)
goto :MENU_PRINCIPAL

:MENU_SECTIONS_AVANCEES
set "AIO_MODE=0"
set "SKIP_PAUSE=0"
call :SCREEN_HEADER " OUTILS ET REGLAGES AVANCES"
echo    !HW_CPU!
echo    !HW_GPU!
echo.
echo %COLOR_CYAN% [R] Point de restauration     [N] Nettoyage des fichiers%COLOR_RESET%
echo %COLOR_CYAN% [G] Gestion Windows, applications, preferences et recuperation%COLOR_RESET%
echo    [W] Activation via MAS        [T] WinUtil
echo.
echo %STYLE_BOLD%%COLOR_BLUE%--- OPTIMISATIONS PAR SECTION ---%COLOR_RESET%
echo %COLOR_YELLOW%[1]%COLOR_RESET% %COLOR_GREEN%Optimisations Systeme%COLOR_RESET%    %COLOR_YELLOW%[2]%COLOR_RESET% %COLOR_GREEN%Optimisations Memoire%COLOR_RESET%
echo %COLOR_YELLOW%[3]%COLOR_RESET% %COLOR_GREEN%Optimisations Disques%COLOR_RESET%    %COLOR_YELLOW%[4]%COLOR_RESET% %COLOR_GREEN%Optimisations GPU%COLOR_RESET%
echo %COLOR_YELLOW%[5]%COLOR_RESET% %COLOR_GREEN%Optimisations Reseau%COLOR_RESET%     %COLOR_YELLOW%[6]%COLOR_RESET% %COLOR_GREEN%Optimisations Clavier/Souris%COLOR_RESET%
echo.
echo %STYLE_BOLD%%COLOR_BLUE%--- ENERGIE ET PROTECTIONS ---%COLOR_RESET%
echo %COLOR_YELLOW%[7]%COLOR_RESET% %COLOR_RED%Gerer les economies d'energie%COLOR_RESET%   %COLOR_YELLOW%[8]%COLOR_RESET% %COLOR_RED%Gerer les protections Windows%COLOR_RESET%
call :SUBMENU_CHOICE "principal" "Sections manuelles [1-8, M] ou outil [R/N/G/W/T] : " 12345678MRNGWT
if !errorlevel! EQU 14 goto :OUTIL_CHRIS_TITUS
if !errorlevel! EQU 13 goto :OUTIL_ACTIVATION
if !errorlevel! EQU 12 goto :MENU_GESTION_WINDOWS
if !errorlevel! EQU 11 goto :NETTOYAGE_AVANCE_WINDOWS
if !errorlevel! EQU 10 goto :CREER_POINT_RESTAURATION
if !errorlevel! EQU 9 goto :MENU_PRINCIPAL
if !errorlevel! EQU 8 goto :TOGGLE_PROTECTIONS_NOYAU
if !errorlevel! EQU 7 goto :TOGGLE_ECONOMIES_ENERGIE
if !errorlevel! EQU 6 goto :DO_PERIPHERIQUES
if !errorlevel! EQU 5 goto :DO_RESEAU
if !errorlevel! EQU 4 goto :DO_GPU
if !errorlevel! EQU 3 goto :DO_DISQUES
if !errorlevel! EQU 2 goto :DO_MEMOIRE
if !errorlevel! EQU 1 goto :DO_SYSTEME
if !errorlevel! GEQ 250 goto :END_SCRIPT
goto :MENU_SECTIONS_AVANCEES

:AZCHOICE
choice /c %~1 /n /m "%~2"
if not errorlevel 1 exit 255
if errorlevel 250 (
    echo.
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Saisie clavier indisponible : arret du script.%COLOR_RESET%
    exit 255
)
exit /b !errorlevel!

:OPTIMISATIONS_SYSTEME
set "SYSTEM_SECTION_ERROR=0"
cls
call :INIT_PROFILS
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo %STYLE_BOLD%%COLOR_WHITE% SECTION 1 : OPTIMISATIONS SYSTEME%COLOR_RESET%
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo.
echo %COLOR_WHITE%  Ajuste la reactivite, l'interface et la confidentialite,%COLOR_RESET%
echo %COLOR_WHITE%  les services et le demarrage de Windows.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
if "!PROFIL_USAGE!"=="0" (
    echo %COLOR_WHITE%  Profil actif : %STYLE_BOLD%JEU%COLOR_RESET%%COLOR_WHITE% : Reactivite maximale%COLOR_RESET%
) else (
    echo %COLOR_WHITE%  Profil actif : %STYLE_BOLD%QUOTIDIEN%COLOR_RESET%%COLOR_WHITE% : Usage quotidien, stabilite et confort%COLOR_RESET%
)
echo.

REM  1.0 - Surcharges BCD des timers : suppression pour tous les profils.
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Suppression des surcharges BCD de diagnostic des timers...%COLOR_RESET%
call :RESET_BCD_TIMER_OVERRIDES
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Horloges platform et synchronisation TSC rendues a Windows.%COLOR_RESET%

REM  1.1 - Priorites CPU et planification
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Reglage de la reactivite du systeme...%COLOR_RESET%
call :REG_BLOCK RBLK_19 && goto :REG_DONE_RBLK_19
REM WINOPT_REG_START RBLK_19
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\csrss.exe\PerfOptions" /v CpuPriorityClass /t REG_DWORD /d 3 /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\csrss.exe\PerfOptions" /v IoPriority /t REG_DWORD /d 3 /f >nul 2>&1
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v "Win32PrioritySeparation" /t REG_DWORD /d 38 /f >nul 2>&1
) else (
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v "Win32PrioritySeparation" /t REG_DWORD /d 2 /f >nul 2>&1
    for %%V in (CpuPriorityClass IoPriority) do reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\csrss.exe\PerfOptions" /v "%%V" /f >nul 2>&1
)
for %%E in (MsMpEng.exe MsMpEngCP.exe) do reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\%%E\PerfOptions" /v CpuPriorityClass /f >nul 2>&1
REM WINOPT_REG_END RBLK_19
:REG_DONE_RBLK_19
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Reglages de reactivite appliques%COLOR_RESET%

REM  1.2 - Profil Gaming MMCSS SystemProfile\Tasks\Games
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Configuration du profil de jeu et de la reactivite multimedia...%COLOR_RESET%
call :REG_BLOCK RBLK_20 && goto :REG_DONE_RBLK_20
REM WINOPT_REG_START RBLK_20
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Scheduling Category" /t REG_SZ /d "High" /f >nul 2>&1
) else (
    reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Scheduling Category" /t REG_SZ /d "Medium" /f >nul 2>&1
)
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Priority" /t REG_DWORD /d 2 /f >nul 2>&1
REM WINOPT_REG_END RBLK_20
:REG_DONE_RBLK_20
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Profil de jeu et reactivite multimedia configures%COLOR_RESET%

REM  1.3 - Interface Windows
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Optimisation de l'interface Windows...%COLOR_RESET%
call :REG_BLOCK RBLK_21 && goto :REG_DONE_RBLK_21
REM WINOPT_REG_START RBLK_21
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "ShowTaskViewButton" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "TaskbarMn" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "HideFileExt" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "ShowSyncProviderNotifications" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "DontPrettyPath" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "IconsOnly" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "SeparateProcess" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Chat" /v ChatIcon /t REG_DWORD /d 3 /f >nul 2>&1
reg add "HKCU\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v DisableSearchBoxSuggestions /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" /ve /t REG_SZ /d "" /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v Start_IrisRecommendations /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Start" /v ShowRecentList /t REG_DWORD /d 0 /f >nul 2>&1
if "!PROFIL_USAGE!"=="0" (
    reg add "HKCU\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v HideRecommendedSection /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoStartMenuMorePrograms /t REG_DWORD /d 1 /f >nul 2>&1
) else (
    reg delete "HKCU\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v HideRecommendedSection /f >nul 2>&1
    reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoStartMenuMorePrograms /f >nul 2>&1
)
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer" /v ShowFrequent /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer" /v DesktopProcess /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings" /v TaskbarEndTask /t REG_DWORD /d 1 /f >nul 2>&1
REM WINOPT_REG_END RBLK_21
:REG_DONE_RBLK_21

REM  1.4 - Telemetrie et vie privee
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation de la telemetrie et des publicites...%COLOR_RESET%
call :REG_BLOCK RBLK_4 && goto :REG_DONE_RBLK_4
REM WINOPT_REG_START RBLK_4
reg add "HKCU\Software\Microsoft\InputPersonalization" /v "RestrictImplicitInkCollection" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\InputPersonalization" /v "RestrictImplicitTextCollection" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\InputPersonalization\TrainedDataStore" /v HarvestContacts /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Personalization\Settings" /v AcceptedPrivacyPolicy /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Control Panel\International\User Profile" /v HttpAcceptLanguageOptOut /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\SearchSettings" /v IsDeviceSearchHistoryEnabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\AutoplayHandlers" /v DisableAutoplay /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Windows.SystemToast.Suggested" /v Enabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\SystemSettings\AccountNotifications" /v EnableAccountNotifications /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v Start_AccountNotifications /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v Start_RecoPersonalizedSites /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement" /v ScoobeSystemSettingEnabled /t REG_DWORD /d 0 /f >nul 2>&1

reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "Max Cached Icons" /t REG_DWORD /d 8192 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v DisableThumbsDBOnNetworkFolders /t REG_DWORD /d 1 /f >nul 2>&1

reg add "HKCU\Control Panel\Desktop" /v JPEGImportQuality /t REG_DWORD /d 100 /f >nul 2>&1
REM WINOPT_REG_END RBLK_4
:REG_DONE_RBLK_4
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Interface et confidentialite de base optimisees%COLOR_RESET%

REM  1.5 - Telemetrie systeme et vie privee approfondie
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation de la telemetrie et des traceurs...%COLOR_RESET%
call :REG_BLOCK RBLK_5 && goto :REG_DONE_RBLK_5
REM WINOPT_REG_START RBLK_5
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v "AllowTelemetry" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v "MaxTelemetryAllowed" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v "DoNotShowFeedbackNotifications" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" /v "AllowTelemetry" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo" /v "Enabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo" /v "Enabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo" /v "DisabledByGroupPolicy" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\CloudContent" /v "DisableWindowsConsumerFeatures" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\CloudContent" /v "DisableConsumerAccountStateContent" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\CloudContent" /v "DisableSoftLanding" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\SOFTWARE\Policies\Microsoft\Windows\CloudContent" /v "DisableTailoredExperiencesWithDiagnosticData" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Privacy" /v "TailoredExperiencesWithDiagnosticDataEnabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\SOFTWARE\Microsoft\Siuf\Rules" /v "NumberOfSIUFInPeriod" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting" /v "Disabled" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Feedback" /v "AllowTelemetry" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Input\TIPC" /v "Enabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Device Metadata" /v "PreventDeviceMetadataFromNetwork" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "ShowSyncProviderNotifications" /t REG_DWORD /d 0 /f >nul 2>&1

for %%V in (ContentDeliveryAllowed FeatureManagementEnabled OemPreInstalledAppsEnabled PreInstalledAppsEnabled PreInstalledAppsEverEnabled RemediationRequired RotatingLockScreenEnabled RotatingLockScreenOverlayEnabled SilentInstalledAppsEnabled SoftLandingEnabled SubscribedContentEnabled SystemPaneSuggestionsEnabled SubscribedContent-310093Enabled SubscribedContent-314563Enabled SubscribedContent-338380Enabled SubscribedContent-338381Enabled SubscribedContent-338387Enabled SubscribedContent-338388Enabled SubscribedContent-338389Enabled SubscribedContent-338393Enabled SubscribedContent-353694Enabled SubscribedContent-353696Enabled SubscribedContent-353698Enabled) do (
  reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v %%V /t REG_DWORD /d 0 /f >nul 2>&1
)

reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "AllowCortana" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "ShowCortanaButton" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" /v "BingSearchEnabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" /v "CortanaConsent" /t REG_DWORD /d 0 /f >nul 2>&1
REM WINOPT_REG_END RBLK_5
:REG_DONE_RBLK_5
reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Appx\AppxAllUserStore" /s /k /f "Microsoft.549981C3F5F10" 2>nul | findstr /l /i "549981C3F5F10" | findstr /v /l /i "\\Config\\ \\Deprovisioned\\ \\Deleted\\ \\EndOfLife\\" >nul
if !errorlevel! EQU 0 powershell -NoProfile -Command "$ErrorActionPreference='SilentlyContinue'; Get-AppxPackage -AllUsers Microsoft.549981C3F5F10 -ErrorAction SilentlyContinue | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue; Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -eq 'Microsoft.549981C3F5F10' } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue" >nul 2>&1
call :REG_BLOCK RBLK_6 && goto :REG_DONE_RBLK_6
REM WINOPT_REG_START RBLK_6
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "ConnectedSearchUseWeb" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "AllowCloudSearch" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "AllowSearchToUseLocation" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\SearchSettings" /v "SafeSearchMode" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\SearchSettings" /v "IsAADCloudSearchEnabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\SearchSettings" /v "IsMSACloudSearchEnabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\SearchSettings" /v "IsDynamicSearchBoxEnabled" /t REG_DWORD /d 0 /f >nul 2>&1

reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v "EnableActivityFeed" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v "PublishUserActivities" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v "UploadUserActivities" /t REG_DWORD /d 0 /f >nul 2>&1
REM WINOPT_REG_END RBLK_6
:REG_DONE_RBLK_6
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Reduction des diagnostics et suggestions demandee - selon l'edition%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation des taches planifiees de telemetrie...%COLOR_RESET%
set "WINOPT_TELEMETRY_TASKS="
for %%T in (
    "Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser"
    "Microsoft\Windows\Application Experience\ProgramDataUpdater"
    "Microsoft\Windows\Application Experience\AitAgent"
    "Microsoft\Windows\Autochk\Proxy"
    "Microsoft\Windows\Customer Experience Improvement Program\Consolidator"
    "Microsoft\Windows\Customer Experience Improvement Program\UsbCeip"
    "Microsoft\Windows\Customer Experience Improvement Program\Uploader"
    "Microsoft\Windows\Customer Experience Improvement Program\KernelCeipTask"
    "Microsoft\Windows\DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector"
    "Microsoft\Windows\Feedback\Siuf\DmClient"
    "Microsoft\Windows\Feedback\Siuf\DmClientOnScenarioDownload"
    "Microsoft\Windows\Windows Error Reporting\QueueReporting"
    "Microsoft\Windows\PI\Sqm-Tasks"
) do set "WINOPT_TELEMETRY_TASKS=!WINOPT_TELEMETRY_TASKS!;%%~T"
call :SET_TASK_ENABLED "!WINOPT_TELEMETRY_TASKS!" false
if !errorlevel! NEQ 0 (
    set "SYSTEM_SECTION_ERROR=1"
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Certaines taches de diagnostic n'ont pas pu etre desactivees.
) else (
    echo %COLOR_GREEN%[OK]%COLOR_RESET% Taches de diagnostic presentes confirmees desactivees.
)
set "WINOPT_TELEMETRY_TASKS="

for %%L in (AppModel Cellcore SQMLogger Diagtrack-Listener) do (
  reg add "HKLM\SYSTEM\CurrentControlSet\Control\WMI\Autologger\%%~L" /v Start /t REG_DWORD /d 0 /f >nul 2>&1
)
if "!IS_NORMAL_ECO_LAPTOP!"=="1" (
  reg add "HKLM\SYSTEM\CurrentControlSet\Control\WMI\Autologger\DiagLog" /v Start /t REG_DWORD /d 1 /f >nul 2>&1
) else (
  reg add "HKLM\SYSTEM\CurrentControlSet\Control\WMI\Autologger\DiagLog" /v Start /t REG_DWORD /d 0 /f >nul 2>&1
)
reg add "HKLM\SYSTEM\CurrentControlSet\Control\WMI\Autologger\ReadyBoot" /v Start /t REG_DWORD /d 1 /f >nul 2>&1


echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Preparation du blocage de la telemetrie...%COLOR_RESET%
set "HOSTS=%SystemRoot%\System32\drivers\etc\hosts"
if "!AIO_HOSTS_ASYNC!"=="1" if defined WINOPT_PS_PIPE (
    call :PS_CALL AWAIT_HOSTS
    set "HOSTS_RC=!errorlevel!"
    if defined WINOPT_PS_PIPE goto :HOSTS_APPLIED
)
call :PS_CALL HOSTS_BLOCK
set "HOSTS_RC=!errorlevel!"
:HOSTS_APPLIED
if "!HOSTS_RC!"=="2" (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Backup hosts impossible : le fichier ne sera pas modifie.%COLOR_RESET%
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Fichier hosts non modifie. Les autres reglages continuent.%COLOR_RESET%
) else if "!HOSTS_RC!"=="0" (
    echo %COLOR_GREEN%[OK]%COLOR_RESET% %COLOR_WHITE%Bloc de telemetrie ajoute au fichier hosts%COLOR_RESET%
    if not "!AIO_MODE!"=="1" ipconfig /flushdns >nul 2>&1
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Defender peut signaler le bloc de telemetrie du fichier hosts. Retrait : [G], [9], [7].%COLOR_RESET%
) else (
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Fichier hosts non modifie. Les autres reglages continuent.%COLOR_RESET%
)
set "HOSTS_RC="
set "HOSTS="

REM  1.6 - Services optimises
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Preparation du reglage des services Windows...%COLOR_RESET%
set "SERVICE_CONFIG_SKIPPED=0"
set "SERVICE_CONFIG_FAILED="
set "WINOPT_SVC_2=WpnService;SysMain;WpnUserService"
set "WINOPT_SVC_3=W32Time;defragsvc;ALG;AppVClient;BDESVC;CertPropSvc;CscService;GraphicsPerfSvc;icssvc;IKEEXT;lfsvc;MapsBroker;MSDTC;MSiSCSI;NaturalAuthentication;NcaSvc;NcbService;camsvc;NgcSvc;NgcCtnrSvc;PeerDistSvc;PhoneSvc;PNRPAutoReg;PNRPsvc;RpcLocator;SCardSvr;ScDeviceEnum;SstpSvc;stisvc;TroubleshootingSvc;tzautoupdate;WFDSConMgrSvc;WiaRpc;dmwappushservice;WerSvc;SystemSuggestions;uhssvc;CDPUserSvc"
set "WINOPT_SVC_4=AJRouter;AxInstSV;DiagTrack;diagnosticshub.standardcollector.service;DialogBlockingService;Fax;lltdsvc;NetTcpPortSharing;RemoteAccess;RemoteRegistry;RetailDemo;shpamsvc;UevAgentService;WalletService;WMPNetworkSvc"
if "!IS_NORMAL_ECO_LAPTOP!"=="1" (
  set "WINOPT_SVC_3=!WINOPT_SVC_3!;SEMgrSvc"
) else (
  set "WINOPT_SVC_4=!WINOPT_SVC_4!;SEMgrSvc"
)
set "WINOPT_SVC_RES=%TEMP%\winopt_svc_%RANDOM%_%RANDOM%.tmp"
call :PS_CALL SERVICES SHOW
if !errorlevel! NEQ 0 set "SYSTEM_SECTION_ERROR=1"
if exist "%WINOPT_SVC_RES%" (
  for /f "usebackq tokens=1,2 delims=^|" %%A in ("%WINOPT_SVC_RES%") do (
    set "SERVICE_CONFIG_SKIPPED=%%A"
    set "SERVICE_CONFIG_FAILED=%%B"
  )
  del /f /q "%WINOPT_SVC_RES%" >nul 2>&1
)
set "WINOPT_SVC_2="
set "WINOPT_SVC_3="
set "WINOPT_SVC_4="
set "WINOPT_SVC_RES="

if not defined SERVICE_CONFIG_FAILED (
  echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Verification des services indisponible.
  set "SYSTEM_SECTION_ERROR=1"
) else if "!SERVICE_CONFIG_FAILED!"=="0" (
  echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Reglages des services confirmes. Verifiez vos usages avant redemarrage.%COLOR_RESET%
) else (
  echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Services non confirmes : !SERVICE_CONFIG_FAILED!.
  set "SYSTEM_SECTION_ERROR=1"
)
if !SERVICE_CONFIG_SKIPPED! GTR 0 echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Services absents ignores : !SERVICE_CONFIG_SKIPPED!. Aucune entree creee%COLOR_RESET%
set "SERVICE_CONFIG_SKIPPED="
set "SERVICE_CONFIG_FAILED="

REM  1.7 - Optimisations demarrage et systeme
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Optimisations systeme diverses...%COLOR_RESET%
call :REG_BLOCK RBLK_7 && goto :REG_DONE_RBLK_7
REM WINOPT_REG_START RBLK_7
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize" /v "StartupDelayInMSec" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize" /v "WaitForIdleState" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\AppCompat" /v "DisableInventory" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\AppCompat" /v "DisableUAR" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\AppCompat" /v "AITEnable" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Configuration Manager" /v EnablePeriodicBackup /t REG_DWORD /d 1 /f >nul 2>&1
REM WINOPT_REG_END RBLK_7
:REG_DONE_RBLK_7
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Optimisations demarrage et stockage terminees%COLOR_RESET%

REM  1.8 - Utilitaires et Bloatwares (Automatique)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Ajout de l'option Devenir Proprietaire au menu contextuel...%COLOR_RESET%
call :CAPTURE_RUNAS_VERB
set "RUNAS_CAPTURE_RC=!errorlevel!"
if "!RUNAS_CAPTURE_RC!"=="0" (
    set "RUNAS_APPLY_RC=0"
    reg add "HKCR\*\shell\runas" /ve /t REG_SZ /d "Devenir Proprietaire" /f >nul 2>&1 || set "RUNAS_APPLY_RC=1"
    reg add "HKCR\*\shell\runas" /v "NoWorkingDirectory" /t REG_SZ /d "" /f >nul 2>&1 || set "RUNAS_APPLY_RC=1"
    reg add "HKCR\*\shell\runas\command" /ve /t REG_SZ /d "cmd.exe /c takeown /f \"%%1\" /d y || takeown /f \"%%1\" /d o && icacls \"%%1\" /grant *S-1-5-32-544:F" /f >nul 2>&1 || set "RUNAS_APPLY_RC=1"
    reg add "HKCR\*\shell\runas" /v "IsolatedCommand" /t REG_SZ /d "cmd.exe /c takeown /f \"%%1\" /d y || takeown /f \"%%1\" /d o && icacls \"%%1\" /grant *S-1-5-32-544:F" /f >nul 2>&1 || set "RUNAS_APPLY_RC=1"
    reg add "HKCR\Directory\shell\runas" /ve /t REG_SZ /d "Devenir Proprietaire" /f >nul 2>&1 || set "RUNAS_APPLY_RC=1"
    reg add "HKCR\Directory\shell\runas" /v "NoWorkingDirectory" /t REG_SZ /d "" /f >nul 2>&1 || set "RUNAS_APPLY_RC=1"
    reg add "HKCR\Directory\shell\runas\command" /ve /t REG_SZ /d "cmd.exe /c takeown /f \"%%1\" /r /d y || takeown /f \"%%1\" /r /d o && icacls \"%%1\" /grant *S-1-5-32-544:F /t" /f >nul 2>&1 || set "RUNAS_APPLY_RC=1"
    reg add "HKCR\Directory\shell\runas" /v "IsolatedCommand" /t REG_SZ /d "cmd.exe /c takeown /f \"%%1\" /r /d y || takeown /f \"%%1\" /r /d o && icacls \"%%1\" /grant *S-1-5-32-544:F /t" /f >nul 2>&1 || set "RUNAS_APPLY_RC=1"
    if "!RUNAS_APPLY_RC!"=="0" (
        echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Option Devenir Proprietaire ajoutee au menu contextuel.%COLOR_RESET%
    ) else (
        echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Verbe runas : ajout incomplet, capture conservee.%COLOR_RESET%
    )
) else (
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Verbe runas inchange : capture incomplete ou ancien etat inconnu.%COLOR_RESET%
)
set "RUNAS_CAPTURE_RC="
set "RUNAS_APPLY_RC="

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Preparation du reglage des installateurs tiers...%COLOR_RESET%
call :PS_CALL COINSTALLERS_CAPTURE
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Device Installer" /v DisableCoInstallers /t REG_DWORD /d 1 /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Co-installateurs tiers desactives.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Application des reglages de confidentialite complementaires...%COLOR_RESET%
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v AllowDeviceNameInTelemetry /t REG_DWORD /d 0 /f >nul 2>&1

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Application des reglages de confidentialite avances...%COLOR_RESET%
call :REG_BLOCK RBLK_8 && goto :REG_DONE_RBLK_8
REM WINOPT_REG_START RBLK_8
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Handwriting" /v Enabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\TabletPC" /v PreventHandwritingDataSharing /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\PerfTrack" /v Disabled /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Diagnostics\PerfTrack" /v Enabled /t REG_DWORD /d 0 /f >nul 2>&1
REM WINOPT_REG_END RBLK_8
:REG_DONE_RBLK_8
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Reglages de confidentialite avances appliques%COLOR_RESET%

REM  1.9 - Navigateurs
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Optimisation navigateurs...%COLOR_RESET%
call :REG_BLOCK RBLK_9 && goto :REG_DONE_RBLK_9
REM WINOPT_REG_START RBLK_9
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v HideFirstRunExperience /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v DiagnosticData /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v PersonalizationReportingEnabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Policies\Microsoft\Edge" /v UserFeedbackAllowed /t REG_DWORD /d 0 /f >nul 2>&1
REM WINOPT_REG_END RBLK_9
:REG_DONE_RBLK_9
for %%B in ("Microsoft\Edge" "Google\Chrome") do (
    reg query "HKCU\Software\Policies\%%~B" /v DnsOverHttpsTemplates 2>nul | findstr /i /r /c:"REG_SZ  *https://cloudflare-dns\.com/dns-query$" >nul 2>&1
    if !errorlevel! EQU 0 reg delete "HKCU\Software\Policies\%%~B" /v DnsOverHttpsTemplates /f >nul 2>&1
)
call :SET_BROWSER_POLICIES setup
if !errorlevel! EQU 0 (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Optimisation des navigateurs demandee.%COLOR_RESET%
) else (
    echo %COLOR_YELLOW%[ATTENTION]%COLOR_RESET% %COLOR_WHITE%Strategies des navigateurs appliquees partiellement.%COLOR_RESET%
)

REM  1.10 - Desactivation du stockage reserve
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation du stockage reserve Windows...%COLOR_RESET%
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\ReserveManager" /v PassedPolicy /t REG_DWORD /d 0 /f >nul 2>&1
if "!AIO_BG_JOBS!"=="1" if defined WINOPT_PS_PIPE (
    rem RESV runs in parallel and is awaited before AIO summary
) else (
    call :PS_CALL RESV_STORAGE
)
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Desactivation du stockage reserve demandee.%COLOR_RESET%
echo %COLOR_WHITE%Windows appliquera ce reglage selon son etat.%COLOR_RESET%

REM  1.11 - Desactivation P2P Windows Update (Delivery Optimization)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation du P2P Windows Update...%COLOR_RESET%
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" /v DODownloadMode /t REG_DWORD /d 0 /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Mises a jour Windows telechargees depuis Microsoft uniquement%COLOR_RESET%

REM  1.12 - Le Store reste accessible. Ancien refus NTFS retire du profil.

REM  1.13 - Affichage du code erreur BSoD
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation de l'affichage des codes erreur BSoD...%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\CrashControl" /v DisplayParameters /t REG_DWORD /d 1 /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Codes d'erreur BSoD visibles pour faciliter le diagnostic%COLOR_RESET%

REM  1.14 - F1 et les inscriptions COM restent intacts.

REM  1.15 - Optimisations audio (latence)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation de l'attenuation audio Windows...%COLOR_RESET%
reg add "HKCU\Software\Microsoft\Multimedia\Audio" /v UserDuckingPreference /t REG_DWORD /d 3 /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Attenuation audio desactivee, y compris pendant les appels%COLOR_RESET%

REM  1.16 - Desactivation Windows Platform Binary Table (WPBT)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation de WPBT pour limiter les logiciels preinstalles...%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager" /v DisableWpbtExecution /t REG_DWORD /d 1 /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%WPBT desactive%COLOR_RESET%

REM  1.17 - Intel Thread Director / Core Parking
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Configuration de la planification des coeurs du processeur...%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\93b8b6dc-0698-4d1c-9ee4-0644e900c85d" /v Attributes /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318584" /v Attributes /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318583" /v Attributes /t REG_DWORD /d 2 /f >nul 2>&1
set "STEP_ERRORS=0"
if "!PROFIL_USAGE!"=="0" (
    powercfg /setacvalueindex SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 93b8b6dc-0698-4d1c-9ee4-0644e900c85d 2 >nul 2>&1
    if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1"
    if "!DETECTE_PORTABLE!!PROFIL_POWER!"=="11" (
        powercfg /setdcvalueindex SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 93b8b6dc-0698-4d1c-9ee4-0644e900c85d 5 >nul 2>&1
        if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1"
        call :STEP_RESULT "Reglage Gaming : performances favorisees sur secteur" "" "Reglage Gaming sur secteur partiellement applique" "La batterie reste equilibree."
    ) else (
        powercfg /setdcvalueindex SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 93b8b6dc-0698-4d1c-9ee4-0644e900c85d 2 >nul 2>&1
        if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1"
        call :STEP_RESULT "Reglage Gaming : performances favorisees sur secteur et batterie" "" "Reglage Gaming sur secteur et batterie partiellement applique"
    )
) else (
    call :SET_POWERCFG_ACDC "54533251-82be-4824-96c1-47b60b740d00 93b8b6dc-0698-4d1c-9ee4-0644e900c85d 5"
    call :STEP_RESULT "Planification des coeurs reglee pour le profil Normal" "" "Planification des coeurs partiellement reglee pour le profil Normal"
)
if not "!AIO_MODE!"=="1" powercfg /setactive SCHEME_CURRENT >nul 2>&1

call :FINISH_ACTION "Reglages systeme"
exit /b !SYSTEM_SECTION_ERROR!

:OPTIMISATIONS_MEMOIRE
cls
call :INIT_PROFILS
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo %STYLE_BOLD%%COLOR_WHITE% SECTION 2 : OPTIMISATIONS MEMOIRE%COLOR_RESET%
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo.
echo %COLOR_WHITE%  Configure la RAM, le fichier d'echange, Prefetch, FTH et la%COLOR_RESET%
echo %COLOR_WHITE%  compression memoire selon la RAM detectee.%COLOR_RESET%
echo.
if "!PROFIL_POWER!"=="0" (
    echo %COLOR_WHITE%  Energie active : %STYLE_BOLD%Performance max%COLOR_RESET%
) else (
    echo %COLOR_WHITE%  Energie active : %STYLE_BOLD%ECO%COLOR_RESET%
)
echo %COLOR_WHITE%  Compression memoire desactivee si la RAM depasse 8 Go.%COLOR_RESET%
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.

REM  2.1 - Memory Management
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Optimisation de la gestion memoire...%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v "ClearPageFileAtShutdown" /t REG_DWORD /d 0 /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Gestion memoire optimisee%COLOR_RESET%

REM  2.2 - Prefetch/SysMain
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Configuration de Prefetch et SuperFetch...%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" /v EnableSuperfetch /t REG_DWORD /d 3 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" /v EnablePrefetcher /t REG_DWORD /d 3 /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Prefetch et SuperFetch configures pour accelerer le chargement%COLOR_RESET%

call :SET_MEMORY_POWER_PROFILE
set "MEMORY_POWER_PROFILE_RC=!errorlevel!"
if not "!MEMORY_POWER_PROFILE_RC!"=="0" echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Le profil memoire reste partiellement applique.%COLOR_RESET%

call :FINISH_ACTION "Reglages memoire"
exit /b !MEMORY_POWER_PROFILE_RC!

:OPTIMISATIONS_DISQUES
call :INIT_PROFILS
call :SCREEN_HEADER " SECTION 3 : OPTIMISATIONS DISQUES ET STOCKAGE"
echo %COLOR_WHITE%  Cette section conserve le TRIM et la maintenance Windows,%COLOR_RESET%
echo %COLOR_WHITE%  puis adapte NTFS et les chemins longs au profil choisi.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.

REM  3.1 - TRIM et restauration des heuristiques NTFS
set "NTFS_RC=0"
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation du TRIM et reglages NTFS du profil...%COLOR_RESET%
fsutil behavior set disabledeletenotify 0 >nul 2>&1
fsutil behavior set disabledeletenotify refs 0 >nul 2>&1
call :REG_BLOCK RBLK_22 && goto :REG_DONE_RBLK_22
REM WINOPT_REG_START RBLK_22
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v NtfsDisableLastAccessUpdate /t REG_DWORD /d 0x80000001 /f >nul 2>&1 || set "NTFS_RC=1"
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v NtfsDisable8dot3NameCreation /t REG_DWORD /d 1 /f >nul 2>&1 || set "NTFS_RC=1"
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v NtfsMemoryUsage /t REG_DWORD /d 2 /f >nul 2>&1 || set "NTFS_RC=1"
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v NtfsMftZoneReservation /t REG_DWORD /d 2 /f >nul 2>&1 || set "NTFS_RC=1"
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v NtfsDisableCompression /t REG_DWORD /d 1 /f >nul 2>&1 || set "NTFS_RC=1"
) else (
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v NtfsDisableLastAccessUpdate /t REG_DWORD /d 0x80000002 /f >nul 2>&1 || set "NTFS_RC=1"
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v NtfsDisable8dot3NameCreation /t REG_DWORD /d 2 /f >nul 2>&1 || set "NTFS_RC=1"
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v NtfsMemoryUsage /t REG_DWORD /d 0 /f >nul 2>&1 || set "NTFS_RC=1"
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v NtfsMftZoneReservation /t REG_DWORD /d 0 /f >nul 2>&1 || set "NTFS_RC=1"
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v NtfsDisableCompression /t REG_DWORD /d 0 /f >nul 2>&1 || set "NTFS_RC=1"
)
REM WINOPT_REG_END RBLK_22
:REG_DONE_RBLK_22
if not "!NTFS_RC!"=="0" (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Windows a refuse un reglage NTFS.%COLOR_RESET%
) else if "!PROFIL_USAGE!"=="0" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%NTFS allege pour Gaming : dates d'acces, noms courts et compression coupes, caches doubles%COLOR_RESET%
) else (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Reglages NTFS rendus a Windows%COLOR_RESET%
)
set "NTFS_RC="

REM  3.2 - Chemins longs NTFS
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation des chemins longs de plus de 260 caracteres...%COLOR_RESET%
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v LongPathsEnabled /t REG_DWORD /d 1 /f >nul 2>&1
) else (
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v LongPathsEnabled /t REG_DWORD /d 0 /f >nul 2>&1
)
if "!PROFIL_USAGE!"=="0" (echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Support des chemins longs active pour Gaming.%COLOR_RESET%) else (echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Chemins longs rendus au stock Windows.%COLOR_RESET%)

REM  3.3 - TRIM sur volumes SSD
if "!AIO_MODE!"=="1" if "!AIO_TRIM_IN_PSHOST!"=="1" (
    echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%TRIM des SSD en arriere-plan pendant les optimisations.%COLOR_RESET%
    goto :TRIM_DEFERRED
)
if "!AIO_MODE!"=="1" if defined AIO_RUNTIME_PID (
    echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%TRIM des SSD en arriere-plan pendant les optimisations.%COLOR_RESET%
    goto :TRIM_DEFERRED
)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Preparation de la verification du TRIM...%COLOR_RESET%
call :TRIM_SSD_VOLUMES
call :SHOW_TRIM_RESULT !errorlevel!
:TRIM_DEFERRED

REM  3.4 - Pile NVMe prise en charge par Windows
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Nettoyage des forcages NVMe experimentaux...%COLOR_RESET%
call :REG_BLOCK RBLK_12 && goto :REG_DONE_RBLK_12
REM WINOPT_REG_START RBLK_12
reg delete "HKLM\SYSTEM\CurrentControlSet\Policies\Microsoft\FeatureManagement\Overrides" /v 1853569164 /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Policies\Microsoft\FeatureManagement\Overrides" /v 156965516 /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Policies\Microsoft\FeatureManagement\Overrides" /v 735209102 /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Policies\Microsoft\FeatureManagement\Overrides" /v 1176759950 /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Services\storport\Parameters" /v "IoRingEnabled" /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Services\stornvme\Parameters" /v "MaxOutstandingIORequests" /f >nul 2>&1
REM WINOPT_REG_END RBLK_12
:REG_DONE_RBLK_12
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Pile NVMe laissee au pilote pris en charge par Windows%COLOR_RESET%

REM  3.5 - Defragmentation automatique geree par Windows (TRIM automatique)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation de la maintenance automatique des disques...%COLOR_RESET%
schtasks /Change /TN "Microsoft\Windows\Defrag\ScheduledDefrag" /Enable >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Activation demandee : maintenance automatique des disques.%COLOR_RESET%

call :FINISH_ACTION "Reglages disques"
exit /b 0

:TRIM_SSD_VOLUMES
if "%~1"=="worker" (
    fsutil behavior set disabledeletenotify 0 >nul 2>&1
    fsutil behavior set disabledeletenotify refs 0 >nul 2>&1
)
powershell -NoProfile -ExecutionPolicy Bypass -Command "$c=@(foreach($line in [IO.File]::ReadAllLines($env:WINOPT_SELF_BACKUP_SOURCE)){if($line.StartsWith('::TRIMPS ')){$line.Substring(9)}});if($c[-1] -ne 'exit 0'){exit 1};& ([scriptblock]::Create($c-join[Environment]::NewLine))" >nul 2>&1
exit /b !errorlevel!

:SHOW_TRIM_RESULT
if "%~1"=="0" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%TRIM execute sur les volumes SSD. Prochain passage dans 30 jours%COLOR_RESET%
) else if "%~1"=="2" (
    echo %COLOR_CYAN%[IGNORE]%COLOR_RESET% %COLOR_WHITE%TRIM ignore. Passage deja effectue il y a moins de 30 jours%COLOR_RESET%
) else if "%~1"=="3" (
    echo %COLOR_CYAN%[IGNORE]%COLOR_RESET% %COLOR_WHITE%Aucun volume SSD traite par l'operation TRIM%COLOR_RESET%
) else (
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Passage TRIM ignore ; le script continue.%COLOR_RESET%
)
exit /b 0

:PREPARER_NPI
set "NPI_DIR=%SystemRoot%\Temp\NPI_%~1%RANDOM%_%RANDOM%"
if not exist "!NPI_DIR!" mkdir "!NPI_DIR!" >nul 2>&1
powershell -NoProfile -Command "try{$b=Join-Path $env:WINOPT_SOURCE_DIR 'Tools\NVIDIA Inspector';$d=$env:NPI_DIR;$e=Join-Path $d 'nvidiaProfileInspector.exe';$p=Join-Path $d 'Kaylers_profile.nip';if(-not([IO.File]::Exists($e))){$s=Join-Path $b 'nvidiaProfileInspector.exe';if([IO.File]::Exists($s)){Copy-Item -LiteralPath $s -Destination $e -Force}};if(-not([IO.File]::Exists($p))){$s2=Join-Path $b 'Kaylers_profile.nip';if([IO.File]::Exists($s2)){Copy-Item -LiteralPath $s2 -Destination $p -Force}}}catch{}"
if not exist "!NPI_DIR!\nvidiaProfileInspector.exe" curl.exe -fsSL --retry 2 --connect-timeout 15 "!WINOPT_RELEASE_BASE_URL!/Tools/NVIDIA%%20Inspector/nvidiaProfileInspector.exe" -o "!NPI_DIR!\nvidiaProfileInspector.exe" >nul 2>&1
if not exist "!NPI_DIR!\Kaylers_profile.nip" curl.exe -fsSL --retry 2 --connect-timeout 15 "!WINOPT_RELEASE_BASE_URL!/Tools/NVIDIA%%20Inspector/Kaylers_profile.nip" -o "!NPI_DIR!\Kaylers_profile.nip" >nul 2>&1
exit /b 0

:NETTOYER_NPI
del /f /q "!NPI_DIR!\*.*" >nul 2>&1
rmdir "!NPI_DIR!" >nul 2>&1
set "NPI_DIR="
exit /b 0

:APPLIQUER_PROFIL_NPI
setlocal
set "NPI_MODE=%~1"
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Examen du profil de base NVIDIA...%COLOR_RESET%
call :PREPARER_NPI ""
powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{$c=@([IO.File]::ReadAllLines($env:WINOPT_SELF_BACKUP_SOURCE)|Where-Object{$_.StartsWith('::NPIPS ')}|ForEach-Object{$_.Substring(8)});& ([scriptblock]::Create($c-join[Environment]::NewLine))}catch{Write-Host ('[ERREUR] NVIDIA : '+$_.Exception.GetBaseException().Message);exit 1}"
set "NPI_RC=!errorlevel!"
call :NETTOYER_NPI
endlocal & exit /b %NPI_RC%

:OPTIMISATIONS_GPU
cls
call :INIT_PROFILS
set "GPU_SECTION_ERROR=0"
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo %STYLE_BOLD%%COLOR_WHITE% SECTION 4 : OPTIMISATIONS GPU%COLOR_RESET%
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo.
echo %COLOR_WHITE%  Ameliore la reactivite des jeux et reduit les captures en arriere-plan.%COLOR_RESET%
echo %COLOR_WHITE%  Les reglages s'adaptent a votre profil et a votre carte graphique.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%

if "!PROFIL_USAGE!"=="0" (
    echo %COLOR_WHITE%  Profil actif : %STYLE_BOLD%JEU%COLOR_RESET%%COLOR_WHITE% : Priorite a la latence et a la reactivite du GPU%COLOR_RESET%
) else (
    echo %COLOR_WHITE%  Profil actif : %STYLE_BOLD%QUOTIDIEN%COLOR_RESET%%COLOR_WHITE% : Priorite a la stabilite et a la veille du GPU%COLOR_RESET%
)
echo.

REM  4.1 - GameDVR desactive - Game Mode ON
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation de l'enregistrement automatique de gameplay...%COLOR_RESET%
call :REG_BLOCK RBLK_13 && goto :REG_DONE_RBLK_13
REM WINOPT_REG_START RBLK_13
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR" /v "AppCaptureEnabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR" /v "AudioCaptureEnabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR" /v "CursorCaptureEnabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR" /v "HistoricalCaptureEnabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\GameBar" /v AutoGameModeEnabled /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\GameBar" /v UseNexusForGameBarEnabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\GameBar" /v "AllowAutoGameMode" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\GameBar" /v "ShowStartupPanel" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\System\GameConfigStore" /v GameDVR_DXGIHonorFSEWindowsCompatible /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\System\GameConfigStore" /v GameDVR_EFSEFeatureFlags /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\System\GameConfigStore" /v GameDVR_FSEBehavior /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\System\GameConfigStore" /v GameDVR_FSEBehaviorMode /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\System\GameConfigStore" /v GameDVR_HonorUserFSEBehaviorMode /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v "AllowGameDVR" /t REG_DWORD /d 0 /f >nul 2>&1
REM WINOPT_REG_END RBLK_13
:REG_DONE_RBLK_13
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%GameDVR desactive. Le mode Jeu reste actif pour les performances%COLOR_RESET%

REM  4.2 - Preferences DirectX (profil-aware : Gaming=latence, Normal=confort visuel)
call :PS_CALL DIRECTX
if errorlevel 1 (
    set "GPU_SECTION_ERROR=1"
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Preferences DirectX non confirmees.
) else (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% Preferences DirectX traitees.
)

REM  4.3 - Mode MSI (GPU) et telemetrie NVIDIA
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Reglage des interruptions GPU...%COLOR_RESET%
set "STEP_ERRORS=0"
call :SET_DEVICE_MSI_PROFILE Display !PROFIL_USAGE!
if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1"
call :REG_BLOCK RBLK_23 && goto :REG_DONE_RBLK_23
REM WINOPT_REG_START RBLK_23
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SOFTWARE\NVIDIA Corporation\NvControlPanel2\Client" /v "OptInOrOutPreference" /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "HKLM\SOFTWARE\NVIDIA Corporation\Global\NvSvc\Telemetry" /v "FeatureControl" /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "HKLM\SOFTWARE\NVIDIA Corporation\Global\NvSvc\Telemetry" /v "NvMessageBus" /t REG_DWORD /d 0 /f >nul 2>&1
) else (
    reg delete "HKLM\SOFTWARE\NVIDIA Corporation\NvControlPanel2\Client" /v "OptInOrOutPreference" /f >nul 2>&1
    for %%V in (FeatureControl NvMessageBus) do reg delete "HKLM\SOFTWARE\NVIDIA Corporation\Global\NvSvc\Telemetry" /v "%%V" /f >nul 2>&1
)
REM WINOPT_REG_END RBLK_23
:REG_DONE_RBLK_23
if not "!STEP_ERRORS!"=="0" set "GPU_SECTION_ERROR=1"
call :STEP_RESULT "Interruptions GPU reglees" "" "Reglage MSI GPU applique partiellement"

REM  4.4 - Desactivation AMD telemetry
if "!PROFIL_USAGE!"=="0" (echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation de la telemetrie AMD...%COLOR_RESET%) else (echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration des overrides de telemetrie AMD...%COLOR_RESET%)
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SOFTWARE\AMD\CN" /v "CollectGIData" /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "HKLM\SOFTWARE\ATI ACE\AUEPLauncher" /v "ReportProcessedEvents" /t REG_DWORD /d 0 /f >nul 2>&1
) else (
    reg delete "HKLM\SOFTWARE\AMD\CN" /v "CollectGIData" /f >nul 2>&1
    reg delete "HKLM\SOFTWARE\ATI ACE\AUEPLauncher" /v "ReportProcessedEvents" /f >nul 2>&1
)
if "!PROFIL_USAGE!"=="0" (echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Telemetrie AMD desactivee%COLOR_RESET%) else (echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Overrides AMD retires.%COLOR_RESET%)

REM  4.5 - NVIDIA Low Latency
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Nettoyage des anciens reglages de latence NVIDIA...%COLOR_RESET%
for /f "tokens=*" %%K in ('%WINOPT_QUERY_GPU_CLASS%') do (
    reg query "%%K" /v ProviderName 2>nul | findstr /i "NVIDIA" >nul 2>&1
    if !errorlevel! EQU 0 (
        for %%V in (LOWLATENCY Node3DLowLatency D3PCLatency F1TransitionLatency) do reg delete "%%K" /v "%%V" /f >nul 2>&1
    )
)
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Latence NVIDIA rendue au pilote.%COLOR_RESET%

REM  4.6 - HAGS Enable
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation de la planification GPU acceleree...%COLOR_RESET%
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v HwSchMode /t REG_DWORD /d 2 /f >nul 2>&1
) else (
    reg delete "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v HwSchMode /f >nul 2>&1
)
if "!PROFIL_USAGE!"=="0" (echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Planification GPU acceleree demandee.%COLOR_RESET%) else (echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Planification GPU rendue au comportement natif.%COLOR_RESET%)
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Le gain depend du GPU, du pilote et du jeu.%COLOR_RESET%
echo %COLOR_WHITE%Des saccades sont possibles selon la configuration.%COLOR_RESET%

REM  4.7 - Preemption GPU
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation de la gestion des priorites GPU...%COLOR_RESET%
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Scheduler" /v EnablePreemption /t REG_DWORD /d 1 /f >nul 2>&1
) else (
    reg delete "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Scheduler" /v EnablePreemption /f >nul 2>&1
)
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Reglage des priorites demande au pilote GPU.%COLOR_RESET%

REM  4.8 - NVIDIA Profile Inspector
if not "!HAS_NVIDIA!"=="1" (
    echo %COLOR_CYAN%[IGNORE]%COLOR_RESET% %COLOR_WHITE%NVIDIA Profile Inspector ignore. Aucun GPU NVIDIA detecte.%COLOR_RESET%
) else if "!PROFIL_USAGE!!PROFIL_POWER!"=="00" (
    call :APPLIQUER_PROFIL_NPI apply
    if !errorlevel! NEQ 0 set "GPU_SECTION_ERROR=1"
) else if "!PROFIL_USAGE!"=="1" (
    call :APPLIQUER_PROFIL_NPI restore
    if !errorlevel! NEQ 0 set "GPU_SECTION_ERROR=1"
) else (
    echo %COLOR_CYAN%[IGNORE]%COLOR_RESET% %COLOR_WHITE%Profil de base NVIDIA conserve. Voir la recuperation ciblee dans le README.%COLOR_RESET%
)

call :FINISH_ACTION "Reglages GPU"
exit /b !GPU_SECTION_ERROR!

:OPTIMISATIONS_RESEAU
cls
call :INIT_PROFILS
set "NETWORK_SECTION_ERROR=0"
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo %STYLE_BOLD%%COLOR_WHITE% SECTION 5 : OPTIMISATIONS RESEAU ET INTERNET%COLOR_RESET%
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo.
echo %COLOR_WHITE%  Ameliore la reactivite et la stabilite de la connexion.%COLOR_RESET%
echo %COLOR_WHITE%  Regle aussi l'energie USB selon le profil choisi.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%

if "!SKIP_PAUSE!"=="0" if "!DETECTE_PORTABLE!"=="1" (
    echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%PC portable detecte.%COLOR_RESET%
    echo %COLOR_WHITE%Ces reglages peuvent modifier :%COLOR_RESET%
    echo %COLOR_WHITE%  %COLOR_YELLOW%Wi-Fi%COLOR_RESET% : parametres de connexion peuvent reduire la stabilite.%COLOR_RESET%
    echo %COLOR_WHITE%  %COLOR_YELLOW%Batterie%COLOR_RESET% : le mode Performance max peut augmenter la consommation.%COLOR_RESET%
    echo %COLOR_WHITE%  %COLOR_YELLOW%Debit%COLOR_RESET% : le profil Gaming privilegie le temps de reponse.%COLOR_RESET%
    echo.
)

if "!PROFIL_USAGE!"=="0" (
    echo %COLOR_WHITE%  Profil actif : %STYLE_BOLD%JEU%COLOR_RESET%%COLOR_WHITE% : connexion et carte reseau reglees pour la reactivite.%COLOR_RESET%
) else (
    echo %COLOR_WHITE%  Profil actif : %STYLE_BOLD%QUOTIDIEN%COLOR_RESET%%COLOR_WHITE% : connexion et stabilite preservees.%COLOR_RESET%
)
if "!PROFIL_POWER!"=="0" (
    echo %COLOR_WHITE%  Energie active : %STYLE_BOLD%Performance max%COLOR_RESET%%COLOR_WHITE% : economies de la carte reduites.%COLOR_RESET%
) else (
    echo %COLOR_WHITE%  Energie active : %STYLE_BOLD%ECO%COLOR_RESET%%COLOR_WHITE% : economie et autonomie prioritaires.%COLOR_RESET%
)
if "!IS_GAMING_ECO!"=="1" (
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Gaming et Eco combines : latence preservee.%COLOR_RESET%
    echo %COLOR_WHITE%La stabilite mobile et l'autonomie restent prioritaires.%COLOR_RESET%
    echo %COLOR_WHITE%     RSC/LSO, Nagle et DelACK restent sur les valeurs Windows.%COLOR_RESET%
)
echo.

REM  5.1 - MMCSS reseau
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Reglage de la priorite reseau pour les applications multimedia...%COLOR_RESET%
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v SystemResponsiveness /t REG_DWORD /d 10 /f >nul 2>&1
) else (
    reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v SystemResponsiveness /t REG_DWORD /d 20 /f >nul 2>&1
)
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v NetworkThrottlingIndex /t REG_DWORD /d 10 /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Priorite reseau configuree selon l'usage.%COLOR_RESET%

REM  5.2 - Pile TCP/IP Win11
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Reglage de la connexion pour reduire les delais...%COLOR_RESET%
if "!AIO_TCP_ASYNC!"=="1" (call :PS_AWAIT TCP NETSH_TCP) else call :SET_TCP_PROFILE
if errorlevel 1 (
    set "NETWORK_SECTION_ERROR=1"
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Reglages ou restauration TCP incomplets.%COLOR_RESET%
) else (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Reglages TCP appliques.%COLOR_RESET%
)

REM  5.3 - Parametres TCP registre
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Parametres TCP registre...%COLOR_RESET%
reg delete "HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters" /v FastSendDatagramThreshold /f >nul 2>&1
if "!PROFIL_USAGE!"=="0" (
    netsh int ipv4 set global loopbacklargemtu=disabled >nul 2>&1
    netsh int ipv6 set global loopbacklargemtu=disabled >nul 2>&1
) else (
    netsh int ipv4 set global loopbacklargemtu=enabled >nul 2>&1
    netsh int ipv6 set global loopbacklargemtu=enabled >nul 2>&1
)
call :REG_BLOCK RBLK_24 && goto :REG_DONE_RBLK_24
REM WINOPT_REG_START RBLK_24
reg delete "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v Tcp1323Opts /f >nul 2>&1
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v EnablePMTUDiscovery /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TcpMaxDataRetransmissions /t REG_DWORD /d 5 /f >nul 2>&1
) else (
    for %%V in (EnablePMTUDiscovery TcpMaxDataRetransmissions) do reg delete "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "%%V" /f >nul 2>&1
)
REM WINOPT_REG_END RBLK_24
:REG_DONE_RBLK_24
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Registre TCP configure%COLOR_RESET%
REM  5.4 - MSI Mode cartes reseau
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Reglage des interruptions reseau...%COLOR_RESET%
call :SET_DEVICE_MSI_PROFILE Net !PROFIL_USAGE!
if !errorlevel! NEQ 0 (
    set "NETWORK_SECTION_ERROR=1"
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Reglage MSI reseau applique partiellement.%COLOR_RESET%
) else (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Interruptions reseau reglees.%COLOR_RESET%
)


REM  5.6 - Nagle/DelACK (ECO/Normal->defaut natif, Gaming+MaxPerf->agressif)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration des accuses de reception TCP de Windows...%COLOR_RESET%
call :RESET_NAGLE_PROFILE
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Accuses de reception TCP geres par Windows.%COLOR_RESET%

REM  5.7 - Optimisation cartes reseau
if "!PROFIL_POWER!"=="0" (
    if "!PROFIL_USAGE!"=="0" (
        echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Reglage de la connexion pour Gaming et Performance max...
        echo %COLOR_WHITE%Latence reduite, economie d'energie limitee.%COLOR_RESET%
    ) else (
        echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Reglage de la connexion pour Normal et Performance max...
        echo %COLOR_WHITE%Stabilite et performances privilegiees.%COLOR_RESET%
    )
) else (
    echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Reglage de la carte reseau pour le mode Eco...%COLOR_RESET%
)
set "AIO_NIC_ASYNC=0"
if "!AIO_BG_JOBS!"=="1" if defined WINOPT_PS_PIPE (
    set "WINOPT_NIC_POWER=!PROFIL_POWER!"
    set "WINOPT_NIC_USAGE=!PROFIL_USAGE!"
    call :PS_ASYNC NIC_CHAIN AIO_NIC_CHAIN
    if errorlevel 1 goto :NIC_PROFILE_SYNC
    set "AIO_NIC_ASYNC=1"
    set "NIC_CONVERGENCE=0"
    goto :NIC_PROFILE_ASYNC_STARTED
)
:NIC_PROFILE_SYNC
call :SET_NIC_PROFILE !PROFIL_POWER! !PROFIL_USAGE!
if !errorlevel! NEQ 0 (
    set "NETWORK_SECTION_ERROR=1"
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Certains reglages de la carte reseau non appliques.%COLOR_RESET%
) else if "!PROFIL_POWER!"=="0" (
    if "!PROFIL_USAGE!"=="0" (
        echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Profil reseau Gaming + Performance max demande.%COLOR_RESET%
    ) else (
        echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Profil reseau Normal + Performance max demande.%COLOR_RESET%
    )
) else (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Profil NIC Eco demande%COLOR_RESET%
)
if "!NIC_CONVERGENCE!"=="1" (
    set "NETWORK_SECTION_ERROR=1"
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%La convergence des cartes reseau reste partielle.%COLOR_RESET%
)
:NIC_PROFILE_ASYNC_STARTED
REM  5.8 - Gestion energie USB (impacte adaptateurs Wi-Fi USB, clavier, souris)
set "USB_POWER_DEFERRED=0"
if "!AIO_MODE!"=="1" set "USB_POWER_DEFERRED=1"
if "!USB_POWER_DEFERRED!"=="1" (
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Gestion USB differee a la section Energie pour eviter un double passage.%COLOR_RESET%
) else (
    if "!PROFIL_POWER!"=="1" (
        echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Conservation de l'economie d'energie USB...%COLOR_RESET%
    ) else (
        echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Reduction de la gestion d'energie USB pour limiter la latence...%COLOR_RESET%
    )
    set "STEP_ERRORS=0"
    call :SET_USB_POWER !PROFIL_POWER!
    if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1"
    if "!PROFIL_POWER!"=="1" (
        call :STEP_RESULT "Economie d'energie USB conservee. Autonomie preservee" "" "Economie d'energie USB partiellement conservee"
    ) else (
        call :STEP_RESULT "Gestion d'energie USB reduite. Latence minimale demandee" "" "Gestion d'energie USB partiellement reduite"
    )
)
set "USB_POWER_DEFERRED="
REM  5.9 - QoS Fortnite DSCP 46 (Gaming uniquement)
if "!PROFIL_USAGE!"=="0" (
    echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Priorite reseau pour Fortnite...%COLOR_RESET%
) else (
    echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Suppression de la priorite Fortnite pour le profil Normal...%COLOR_RESET%
)
call :REG_BLOCK RBLK_25 && goto :REG_DONE_RBLK_25
REM WINOPT_REG_START RBLK_25
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\QoS" /v "Do not use NLA" /t REG_SZ /d "1" /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\QoS\Fortnite_UDP" /v "Version" /t REG_SZ /d "1.0" /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\QoS\Fortnite_UDP" /v "Application Name" /t REG_SZ /d "FortniteClient-Win64-Shipping.exe" /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\QoS\Fortnite_UDP" /v "Protocol" /t REG_SZ /d "17" /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\QoS\Fortnite_UDP" /v "Local Port" /t REG_SZ /d "*" /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\QoS\Fortnite_UDP" /v "Remote Port" /t REG_SZ /d "*" /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\QoS\Fortnite_UDP" /v "Local IP" /t REG_SZ /d "*" /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\QoS\Fortnite_UDP" /v "Remote IP" /t REG_SZ /d "*" /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\QoS\Fortnite_UDP" /v "DSCP Value" /t REG_SZ /d "46" /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\QoS\Fortnite_TCP" /v "Version" /t REG_SZ /d "1.0" /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\QoS\Fortnite_TCP" /v "Application Name" /t REG_SZ /d "FortniteClient-Win64-Shipping.exe" /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\QoS\Fortnite_TCP" /v "Protocol" /t REG_SZ /d "6" /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\QoS\Fortnite_TCP" /v "Local Port" /t REG_SZ /d "*" /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\QoS\Fortnite_TCP" /v "Remote Port" /t REG_SZ /d "*" /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\QoS\Fortnite_TCP" /v "Local IP" /t REG_SZ /d "*" /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\QoS\Fortnite_TCP" /v "Remote IP" /t REG_SZ /d "*" /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\QoS\Fortnite_TCP" /v "DSCP Value" /t REG_SZ /d "46" /f >nul 2>&1
) else (
    reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\QoS\Fortnite_UDP" /f >nul 2>&1
    reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\QoS\Fortnite_TCP" /f >nul 2>&1
    reg delete "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\QoS" /v "Do not use NLA" /f >nul 2>&1
)
REM WINOPT_REG_END RBLK_25
:REG_DONE_RBLK_25
if "!PROFIL_USAGE!"=="0" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Priorite Fortnite appliquee pour le profil Gaming.%COLOR_RESET%
) else (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Priorite Fortnite supprimee%COLOR_RESET%
)

REM  5.10 - Nettoyage des protocoles reseau
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Configuration des composants reseau...%COLOR_RESET%
if "!AIO_NIC_ASYNC!"=="1" (
    rem NIC_BINDINGS runs in AIO_NIC_CHAIN after NICPS
) else (
    call :PS_CALL NIC_BINDINGS
)
if "!PROFIL_USAGE!"=="0" (echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%LLDP et Microsoft Network Adapter Multiplexor desactives.%COLOR_RESET%) else (echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Bindings reseau rendus au stock mesure.%COLOR_RESET%)

REM  5.11 - Desactivation NetBIOS over TCP/IP
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation de NetBIOS sur TCP/IP...%COLOR_RESET%
for /f "tokens=*" %%i in ('reg query "HKLM\SYSTEM\CurrentControlSet\Services\NetBT\Parameters\Interfaces" /s ^| findstr /i /r "\\Tcpip_.*$" 2^>nul') do (
  if "!PROFIL_USAGE!"=="0" (
    reg add "%%i" /v NetbiosOptions /t REG_DWORD /d 2 /f >nul 2>&1
  ) else (
    reg add "%%i" /v NetbiosOptions /t REG_DWORD /d 0 /f >nul 2>&1
  )
)
if "!PROFIL_USAGE!"=="0" (echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%NetBIOS desactive%COLOR_RESET%) else (echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%NetBIOS rendu au stock Windows%COLOR_RESET%)

REM  5.12 - RssBaseCpu (interrupts NIC decales du core 0)

if not "!AIO_NIC_ASYNC!"=="1" (
    ipconfig /flushdns >nul 2>&1
    nbtstat -R >nul 2>&1
    nbtstat -RR >nul 2>&1
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Caches de connexion purges.%COLOR_RESET%
) else (
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Purge des caches de connexion planifiee apres le reglage reseau.%COLOR_RESET%
)

call :FINISH_ACTION "Reglages reseau"
exit /b !NETWORK_SECTION_ERROR!

:OPTIMISATIONS_PERIPHERIQUES
cls
call :INIT_PROFILS
set "PERIPH_SECTION_ERROR=0"
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo %STYLE_BOLD%%COLOR_WHITE% SECTION 6 : OPTIMISATIONS CLAVIER ET SOURIS%COLOR_RESET%
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo.
echo %COLOR_WHITE%  Configure la souris, le clavier, l'affichage DPI et les interruptions USB.%COLOR_RESET%
echo %COLOR_WHITE%  Desactive aussi certains raccourcis d'accessibilite selon le profil.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%

if "!SKIP_PAUSE!"=="0" if "!DETECTE_PORTABLE!"=="1" if not "!IS_NORMAL_ECO_LAPTOP!"=="1" (
    echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%PC portable detecte.%COLOR_RESET%
    echo %COLOR_WHITE%Ces reglages peuvent modifier :%COLOR_RESET%
    echo %COLOR_WHITE%  %COLOR_YELLOW%Trackpad%COLOR_RESET% : sans acceleration, le mouvement peut sembler moins naturel.%COLOR_RESET%
    echo %COLOR_WHITE%  %COLOR_YELLOW%Affichage DPI%COLOR_RESET% : le mode Gaming peut modifier l'echelle sur un ecran dense.%COLOR_RESET%
    echo.
)

if "!PROFIL_USAGE!"=="0" (
    echo %COLOR_WHITE%  Profil actif : %STYLE_BOLD%JEU%COLOR_RESET%%COLOR_WHITE% : souris 1:1 sans acceleration.%COLOR_RESET%
) else if "!IS_NORMAL_ECO_LAPTOP!"=="1" (
    echo %COLOR_WHITE%  Profil actif : %STYLE_BOLD%QUOTIDIEN + ECO%COLOR_RESET%%COLOR_WHITE% : comportement pointeur Windows conserve.%COLOR_RESET%
) else (
    echo %COLOR_WHITE%  Profil actif : %STYLE_BOLD%QUOTIDIEN%COLOR_RESET%%COLOR_WHITE% : souris 1:1 sans acceleration.%COLOR_RESET%
)
echo.

REM  6.1 - Souris optimisee
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Preparation de la reactivite souris...%COLOR_RESET%
if "!PROFIL_USAGE!"=="0" echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation de l'acceleration de la souris...%COLOR_RESET%
call :REG_BLOCK RBLK_26 && goto :REG_DONE_RBLK_26
REM WINOPT_REG_START RBLK_26
if "!IS_NORMAL_ECO_LAPTOP!"=="1" (
    reg add "HKCU\Control Panel\Mouse" /v "MouseSpeed" /t REG_SZ /d "1" /f >nul 2>&1
    reg add "HKCU\Control Panel\Mouse" /v "MouseThreshold1" /t REG_SZ /d "6" /f >nul 2>&1
    reg add "HKCU\Control Panel\Mouse" /v "MouseThreshold2" /t REG_SZ /d "10" /f >nul 2>&1
) else (
    reg add "HKCU\Control Panel\Mouse" /v "MouseSpeed" /t REG_SZ /d "0" /f >nul 2>&1
    reg add "HKCU\Control Panel\Mouse" /v "MouseThreshold1" /t REG_SZ /d "0" /f >nul 2>&1
    reg add "HKCU\Control Panel\Mouse" /v "MouseThreshold2" /t REG_SZ /d "0" /f >nul 2>&1
)
reg add "HKCU\Control Panel\Mouse" /v "SnapToDefaultButton" /t REG_SZ /d "0" /f >nul 2>&1
for %%V in (MouseDataQueueSize ThreadPriority) do reg delete "HKLM\SYSTEM\CurrentControlSet\Services\mouhid\Parameters" /v "%%V" /f >nul 2>&1
for %%V in (KeyboardDataQueueSize ThreadPriority) do reg delete "HKLM\SYSTEM\CurrentControlSet\Services\kbdhid\Parameters" /v "%%V" /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters" /v "ThreadPriority" /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Services\mouclass\Parameters" /v "MouseDataQueueSize" /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters" /v "KeyboardDataQueueSize" /t REG_DWORD /d 100 /f >nul 2>&1
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\mouhid\Parameters" /v "TreatAbsolutePointerAsAbsolute" /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\mouhid\Parameters" /v "TreatAbsoluteAsRelative" /t REG_DWORD /d 0 /f >nul 2>&1
) else (
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\mouhid\Parameters" /v "TreatAbsolutePointerAsAbsolute" /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\mouhid\Parameters" /v "TreatAbsoluteAsRelative" /t REG_DWORD /d 0 /f >nul 2>&1
)
REM WINOPT_REG_END RBLK_26
:REG_DONE_RBLK_26
if "!PROFIL_USAGE!"=="0" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Acceleration souris desactivee - Mouvement 1:1 actif%COLOR_RESET%
) else if "!IS_NORMAL_ECO_LAPTOP!"=="1" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Comportement pointeur Windows conserve pour Normal + Eco sur portable.%COLOR_RESET%
) else (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Acceleration souris conservee desactivee pour ce profil Normal.%COLOR_RESET%
)
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Files d'attente souris et clavier demandees aux valeurs Windows.%COLOR_RESET%
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Parametres souris et HID optimises%COLOR_RESET%

REM  6.2 - Clavier optimise
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Optimisation de la reactivite clavier...%COLOR_RESET%
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%File clavier demandee a 100 entrees, valeur de Windows.%COLOR_RESET%

REM  6.3 - Win8 Scaling (Profil GAMING uniquement)
echo %COLOR_CYAN%[IGNORE]%COLOR_RESET% %COLOR_WHITE%Mise a l'echelle Windows conservee.%COLOR_RESET%

REM  6.4 - MSI Mode Universel (Latence Peripheriques)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Reglage des interruptions USB...%COLOR_RESET%
set "STEP_ERRORS=0"
call :SET_DEVICE_MSI_PROFILE USB !PROFIL_USAGE!
if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1"
if not "!STEP_ERRORS!"=="0" set "PERIPH_SECTION_ERROR=1"
call :STEP_RESULT "Interruptions USB reglees" "" "Reglage MSI USB applique partiellement"



REM  6.5 - Raccourcis d'accessibilite selon le profil
if "!PROFIL_USAGE!"=="0" (echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation des raccourcis d'accessibilite...%COLOR_RESET%) else (echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration des raccourcis d'accessibilite...%COLOR_RESET%)
call :REG_BLOCK RBLK_27 && goto :REG_DONE_RBLK_27
REM WINOPT_REG_START RBLK_27
if "!PROFIL_USAGE!"=="0" (
    reg add "HKCU\Control Panel\Accessibility\StickyKeys" /v "Flags" /t REG_SZ /d "0" /f >nul 2>&1
    reg add "HKCU\Control Panel\Accessibility\FilterKeys" /v "Flags" /t REG_SZ /d "0" /f >nul 2>&1
    reg add "HKCU\Control Panel\Accessibility\ToggleKeys" /v "Flags" /t REG_SZ /d "0" /f >nul 2>&1
) else (
    reg add "HKCU\Control Panel\Accessibility\StickyKeys" /v "Flags" /t REG_SZ /d "510" /f >nul 2>&1
    reg delete "HKCU\Control Panel\Accessibility\FilterKeys" /v "Flags" /f >nul 2>&1
    reg add "HKCU\Control Panel\Accessibility\ToggleKeys" /v "Flags" /t REG_SZ /d "62" /f >nul 2>&1
)
REM WINOPT_REG_END RBLK_27
:REG_DONE_RBLK_27
if "!PROFIL_USAGE!"=="0" (echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Raccourcis d'accessibilite desactives%COLOR_RESET%) else (echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Raccourcis d'accessibilite rendus au stock Windows%COLOR_RESET%)

REM  6.6 - HID parse optimise

call :FINISH_ACTION "Reglages peripheriques"
exit /b !PERIPH_SECTION_ERROR!

:TOGGLE_ECONOMIES_ENERGIE
call :CONFIRMER_REGLAGES_AVANCES
if !errorlevel! NEQ 0 goto :MENU_PRINCIPAL
:MENU_ENERGIE
set "SKIP_PAUSE=0"
call :SCREEN_HEADER " GERER LE MODE ENERGIE"
echo %COLOR_WHITE%  Choisissez entre performances et economies d'energie.%COLOR_RESET%
echo.
echo %COLOR_YELLOW%[1]%COLOR_RESET% %COLOR_GREEN%ECO%COLOR_RESET%
echo %COLOR_WHITE%    Economies d'energie actives et autonomie preservee.%COLOR_RESET%
echo.
echo %COLOR_YELLOW%[2]%COLOR_RESET% %COLOR_RED%PERFORMANCE MAX%COLOR_RESET%
echo %COLOR_WHITE%    Plus de performances, mais plus de chauffe et de consommation.%COLOR_RESET%
echo.
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Performance max demandera ensuite l'usage Gaming ou Normal%COLOR_RESET%
echo %COLOR_WHITE%pour adapter aussi la carte reseau.%COLOR_RESET%
call :SUBMENU_CHOICE "principal" "Choisissez une option [1, 2, M] : " 12M
if !errorlevel! EQU 3 goto :MENU_PRINCIPAL
if !errorlevel! EQU 2 goto :DO_DESACTIVER_ECONOMIES
if !errorlevel! EQU 1 goto :DO_RESTAURER_ECONOMIES
goto :MENU_ENERGIE

:DO_RESTAURER_ECONOMIES
set "PROFIL_USAGE_TMP=!PROFIL_USAGE!"
set "PROFIL_USAGE=1"
call :RESTAURER_ECONOMIES_ENERGIE
set "PROFIL_USAGE=!PROFIL_USAGE_TMP!"
set "PROFIL_USAGE_TMP="
call :SUIVI_PROFIL suivi
goto :MENU_ENERGIE

:DO_DESACTIVER_ECONOMIES
set "PROFIL_POWER=0"
call :CHOISIR_PROFILS "CONFIGURATION PROFILS - ENERGIE" "USAGE"
if !errorlevel! NEQ 0 goto :MENU_ENERGIE
call :DESACTIVER_ECONOMIES_ENERGIE
call :SUIVI_PROFIL suivi
goto :MENU_ENERGIE

:DESACTIVER_ECONOMIES_ENERGIE
set "PROFIL_POWER=0"
call :INIT_PROFILS
call :PREPARE_TIMER
call :SCREEN_HEADER " APPLICATION DU MODE PERFORMANCE MAX"
echo %COLOR_WHITE%  Performance max garde le processeur et le GPU disponibles.%COLOR_RESET%
echo %COLOR_WHITE%  Le stockage, l'USB, le PCIe et le reseau restent plus reactifs.%COLOR_RESET%
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Consommation, temperature et bruit peuvent augmenter.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Le mode Eco limite la consommation et l'action reste reversible.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%

REM  7.1 - Activation du plan Ultimate Performance
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation du plan Ultimate Performance...%COLOR_RESET%
set "POWER_PLAN_ALREADY_ACTIVE=0"
if "!AIO_MODE!"=="1" if "!AIO_POWER_PRESELECTED!"=="1" set "POWER_PLAN_ALREADY_ACTIVE=1"
if "!POWER_PLAN_ALREADY_ACTIVE!"=="1" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Plan Ultimate Performance deja actif pour Tout optimiser%COLOR_RESET%
) else (
    call :SELECT_TARGET_POWER_SCHEME 0
    if !errorlevel! NEQ 0 (
        echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Impossible de creer ou d'activer le plan Ultimate Performance.%COLOR_RESET%
        set "POWER_PLAN_ALREADY_ACTIVE="
        exit /b 1
    )
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Plan Ultimate Performance active et verifie.%COLOR_RESET%
)
set "POWER_PLAN_ALREADY_ACTIVE="

REM  7.2 - GPU Power Management (ULPS & PowerMizer)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Reglage de la gestion d'energie du GPU AMD et NVIDIA...%COLOR_RESET%
for /f "tokens=*" %%K in ('%WINOPT_QUERY_GPU_CLASS%') do (
  reg query "%%K" /v ProviderName 2>nul | findstr /i /c:"Advanced Micro Devices" /c:"ATI Technologies" >nul 2>&1
  if !errorlevel! EQU 0 (
    reg add "%%K" /v EnableUlps /t REG_DWORD /d 0 /f >nul 2>&1
    reg add "%%K" /v EnableUlps_NA /t REG_DWORD /d 0 /f >nul 2>&1
  )
  reg query "%%K" /v ProviderName 2>nul | findstr /i "NVIDIA" >nul 2>&1
  if !errorlevel! EQU 0 (
    reg add "%%K" /v DisableDynamicPstate /t REG_DWORD /d 1 /f >nul 2>&1
    reg delete "%%K" /v RmDisableRegistryCaching /f >nul 2>&1
  )
)
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Gestion d'energie du GPU reglee pour les performances.%COLOR_RESET%

REM  7.3 - Parametres avances du plan d'alimentation (user standard)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Configuration avancee du plan d'alimentation...%COLOR_RESET%
set "STEP_ERRORS=0"

call :SET_POWERCFG_ACDC "0012ee47-9041-4b5d-9b77-535fba8b1442 6738e2c4-e8a5-4a42-b16a-e040e769756e 0" "0d7dbae2-4294-402a-ba8e-26777e8488cd 309dce9b-bef4-4119-9921-a851fb12f0f4 1" "19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 0" "238c9fa8-0aad-41ed-83f4-97be242c8f20 94ac6d29-73ce-41a6-809f-6363ba21b47e 0" "238c9fa8-0aad-41ed-83f4-97be242c8f20 9d7815a6-7ee4-497e-8888-515a05f02364 0" "2a737441-1930-4402-8d77-b2bebba308a3 0853a681-27c8-4100-a2fd-82013e970683 0" "54533251-82be-4824-96c1-47b60b740d00 893dee8e-2bef-41e0-89c6-b55d0929964c 100"
if "!PROFIL_USAGE!"=="0" (
    call :SET_POWERCFG_ACDC "54533251-82be-4824-96c1-47b60b740d00 93b8b6dc-0698-4d1c-9ee4-0644e900c85d 2"
) else (
    call :SET_POWERCFG_ACDC "54533251-82be-4824-96c1-47b60b740d00 93b8b6dc-0698-4d1c-9ee4-0644e900c85d 5"
)
call :SET_POWERCFG_ACDC "54533251-82be-4824-96c1-47b60b740d00 bc5038f7-23e0-4960-96da-33abaf5935ec 100" "54533251-82be-4824-96c1-47b60b740d00 94d3a615-a899-4ac5-ae2b-e4d8f634367f 1" "7516b95f-f776-4464-8c53-06167f40cc99 3c0bc021-c8a8-4e07-a973-6b14cbcb2b7e 600" "9596fb26-9850-41fd-ac3e-f7c3c00afd4b 10778347-1370-4ee0-8bbd-33bdacaade49 1" "9596fb26-9850-41fd-ac3e-f7c3c00afd4b 34c7b99f-9a6d-4b3c-8dc7-b6693b78cef4 0"
set "STEP_ERRORS_BEFORE=!STEP_ERRORS!"
call :SET_POWERCFG_ACDC "44f3beca-a7c0-460e-9df2-bb8b99e0cba6 3619c3f2-afb2-4afc-b0e9-e7fef372de36 2" "c763b4ec-0e50-4b6b-9bed-2b92a6ee884e 7ec1751b-60ed-4588-afb5-9819d3d77d90 3" "f693fb01-e858-4f00-b20f-f30e12ac06d6 191f65b5-d45c-4a4f-8aae-1ab8bfd980e6 1" "e276e160-7cb0-43c6-b20b-73f5dce39954 a1662ab2-9d34-4e53-ba8b-2639b9e20857 3"
set "STEP_ERRORS=!STEP_ERRORS_BEFORE!"
set "STEP_ERRORS_BEFORE="

call :STEP_RESULT "Parametres avances du plan d'alimentation appliques" "" "Parametres avances du plan d'alimentation partiellement appliques" "" "Windows a refuse certains reglages de ce materiel ; les autres restent actifs."

REM  7.4 - Optimisations CPU (Intel Hybrid + AMD Core Parking)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Le processeur reste pret a repondre rapidement...%COLOR_RESET%
set "STEP_ERRORS=0"

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Les coeurs du processeur restent disponibles.%COLOR_RESET%
call :SET_POWERCFG_ACDC "54533251-82be-4824-96c1-47b60b740d00 0cc5b647-c1df-4637-891a-dec35c318583 100" "54533251-82be-4824-96c1-47b60b740d00 4d2b0152-7d5c-498b-88e2-34345392a2c5 5000"
call :STEP_RESULT "Coeurs de processeur maintenus disponibles" "" "Reglages de repartition des coeurs partiellement appliques"

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Le processeur evite la mise en veille automatique des coeurs.%COLOR_RESET%
call :SET_POWERCFG_ACDC "54533251-82be-4824-96c1-47b60b740d00 0cc5b647-c1df-4637-891a-dec35c318584 100"
call :STEP_RESULT "Reglage des coeurs demande" "" "Reglage des coeurs partiellement applique"

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Verrouillage du boost CPU, EPP et C-States...%COLOR_RESET%
call :SET_POWERCFG_ACDC "54533251-82be-4824-96c1-47b60b740d00 36687f9e-e3a5-4dbf-b1dc-15eb381c6863 0" "54533251-82be-4824-96c1-47b60b740d00 36687f9e-e3a5-4dbf-b1dc-15eb381c6864 0" "54533251-82be-4824-96c1-47b60b740d00 be337238-0d82-4146-a960-4f3749d470c7 2" "54533251-82be-4824-96c1-47b60b740d00 5d76a2ca-e8c0-402f-a133-2158492d58ad 0"
call :STEP_RESULT "Boost CPU, EPP et C-States verrouilles pour Performance max" "" "Reglages boost CPU / EPP partiellement appliques"

REM  7.5 - Desactivation economies d'energie USB et peripheriques HID/USB
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Reduction de la mise en veille des peripheriques...%COLOR_RESET%
set "STEP_ERRORS=0"
call :SET_USB_POWER 0 1
if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1"
call :STEP_RESULT "Mise en veille des peripheriques HID et USB reduite" "" "Mise en veille des peripheriques HID et USB partiellement reduite"


REM  7.8 - Configuration generale du systeme d'alimentation
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Configuration du systeme d'alimentation...%COLOR_RESET%
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WcmSvc\GroupPolicy" /v fDisablePowerManagement /t REG_DWORD /d 1 /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Power" /v SleepStudyDisabled /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" /v SleepStudyDisabled /t REG_DWORD /d 1 /f >nul 2>&1

REM  7.9 - Desactivation des Timer Coalescing et DPC
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Les interruptions du processeur sont reduites.%COLOR_RESET%
set "WINOPT_GTR_WAS_ON=0"
reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel" /v GlobalTimerResolutionRequests 2>nul | findstr /i "0x1" >nul 2>&1 && set "WINOPT_GTR_WAS_ON=1"
call :REG_BLOCK RBLK_17 && goto :REG_DONE_RBLK_17
REM WINOPT_REG_START RBLK_17
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel" /v MinimumDpcRate /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel" /v DisableTsx /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel" /v GlobalTimerResolutionRequests /t REG_DWORD /d 1 /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel" /v CoalescingTimerInterval /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Executive" /v CoalescingTimerInterval /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" /v CoalescingTimerInterval /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Power" /v CoalescingTimerInterval /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Power\ModernSleep" /v CoalescingTimerInterval /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v CoalescingTimerInterval /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager" /v CoalescingTimerInterval /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control" /v CoalescingTimerInterval /f >nul 2>&1
reg delete "HKLM\SYSTEM\ControlSet001\Control" /v CoalescingTimerInterval /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power" /v EnergyEstimationEnabled /t REG_DWORD /d 0 /f >nul 2>&1
REM WINOPT_REG_END RBLK_17
:REG_DONE_RBLK_17
set "WINOPT_GTR_SET=0"
reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel" /v GlobalTimerResolutionRequests 2>nul | findstr /i "0x1" >nul 2>&1 && set "WINOPT_GTR_SET=1"
set "STR_TIMER_ERROR=0"
set "WINOPT_DTICK_WAS_ON=0"
call :PS_CALL BCD_DTICK
set "WINOPT_DTICK_RC=!errorlevel!"
if "!WINOPT_DTICK_RC!"=="0" set "WINOPT_DTICK_WAS_ON=1"
if "!WINOPT_DTICK_RC!"=="2" echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Etat precedent de Dynamic Tick inconnu.%COLOR_RESET%
set "WINOPT_DTICK_RC="
call :RESET_BCD_TIMER_OVERRIDES
set "WINOPT_DTICK_SET=0"
bcdedit /set disabledynamictick yes >nul 2>&1
if errorlevel 1 (
    set "STR_TIMER_ERROR=1"
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Echec de la configuration de Dynamic Tick dans le BCD.%COLOR_RESET%
) else (
    set "WINOPT_DTICK_SET=1"
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Desactivation de Dynamic Tick inscrite dans le BCD. Redemarrez pour appliquer un changement.%COLOR_RESET%
)

REM  7.10 - Installation SetTimerResolution
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Configuration de SetTimerResolution...%COLOR_RESET%
if "!AIO_BG_JOBS!"=="1" if "!PROFIL_POWER!"=="0" if defined WINOPT_PS_PIPE (
    call :PS_AWAIT STR_FILE
)
set "STR_DIR=%ProgramFiles%\SetTimerResolution"
set "STR_OLD_DIR=%ProgramFiles%\OptimizerAllInOne"
set "STR_EXE=%STR_DIR%\SetTimerResolution.exe"
set "STR_STARTUP_LNK=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\SetTimerResolution.exe - Raccourci.lnk"
if not exist "%STR_DIR%" mkdir "%STR_DIR%" >nul 2>&1
if not exist "%STR_EXE%" if exist "%STR_OLD_DIR%\SetTimerResolution.exe" move /Y "%STR_OLD_DIR%\SetTimerResolution.exe" "%STR_EXE%" >nul 2>&1
if exist "%STR_OLD_DIR%" rmdir "%STR_OLD_DIR%" >nul 2>&1
if exist "%STR_EXE%" for %%A in ("%STR_EXE%") do if %%~zA LSS 10000 del /f /q "%STR_EXE%" >nul 2>&1
if exist "%STR_EXE%" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%SetTimerResolution deja installe dans %STR_DIR%%COLOR_RESET%
) else (
    call :INSTALL_STR_BINARY
    if !errorlevel! EQU 0 (
        echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%SetTimerResolution installe dans %STR_DIR%%COLOR_RESET%
    ) else (
        set "STR_TIMER_ERROR=1"
        echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%SetTimerResolution non installe ; timer automatique indisponible.%COLOR_RESET%
    )
)
if exist "%STR_EXE%" (
    taskkill /F /IM SetTimerResolution.exe >nul 2>&1
    call :REMOVE_STR_AUTOSTART_TASK
    call :CLEAR_STR_CALIBRATION keep
    set "STR_RES=0"
    set "STR_CAL_DELTA=ERROR"
    set "STR_CAL_STDEV="
    set "STR_DEFER_TIMER=0"
    set "STR_BCD_CHANGED=0"
    if "!WINOPT_DTICK_SET!"=="1" if not "!WINOPT_DTICK_WAS_ON!"=="1" set "STR_BCD_CHANGED=1"
    if "!WINOPT_GTR_SET!"=="1" if not "!WINOPT_GTR_WAS_ON!"=="1" set "STR_BCD_CHANGED=1"
    echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Mesure automatique de la resolution timer...%COLOR_RESET%
    call :CALIBRATE_TIMER_RESOLUTION
    if "!STR_BCD_CHANGED!"=="1" set "STR_DEFER_TIMER=1"
    if "!AIO_BG_JOBS!"=="1" set "STR_DEFER_TIMER=1"
    if "!STR_CAL_DELTA!"=="LOCKED" (
        set "STR_DEFER_TIMER=1"
        echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Timer contraint par un autre programme. Mesure limitee aux valeurs disponibles.%COLOR_RESET%
    )
    if "!STR_CAL_DELTA!"=="RETRY" (
        set "STR_DEFER_TIMER=1"
        echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Mesure bruitee. Resolution mesuree provisoire activee apres le test.%COLOR_RESET%
    )
    if "!STR_CAL_DELTA!"=="ERROR" set "STR_DEFER_TIMER=1"
    if "!STR_DEFER_TIMER!"=="1" (
        call :RUN_STR_TIMER_PS install
        if errorlevel 1 (
            set "STR_TIMER_ERROR=1"
            echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Calibrage differe non programme. Relancez Energie.%COLOR_RESET%
        ) else if "!STR_BCD_CHANGED!"=="1" (
            echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Calibrage automatique programme au prochain demarrage ^(apres redemarrage^).%COLOR_RESET%
        ) else (
            echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Calibrage automatique programme au prochain demarrage.%COLOR_RESET%
        )
    ) else (
        echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Resolution timer calibree pour ce PC : !STR_RES! ^(ecart moyen !STR_CAL_DELTA! ms, ecart type !STR_CAL_STDEV! ms^).%COLOR_RESET%
    )
    set "STR_BCD_CHANGED="
    set "WINOPT_TIMER_MODE=apply"
    set "STR_TIMER_ASYNC=0"
    if "!AIO_BG_JOBS!"=="1" (
        call :PS_ASYNC TIMER TIMER_PS
        if !errorlevel! EQU 0 set "STR_TIMER_ASYNC=1"
    )
    if "!STR_TIMER_ASYNC!"=="0" (
        call :PS_CALL TIMER_PS
        call :SHOW_STR_RESULT !errorlevel!
    )
)
set "WINOPT_DTICK_WAS_ON="
set "WINOPT_DTICK_SET="
set "WINOPT_GTR_WAS_ON="
set "WINOPT_GTR_SET="

REM  7.11 - Desactivation du PDC et Power Throttling
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Le processeur ne sera plus limite automatiquement.%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" /v PowerThrottlingOff /t REG_DWORD /d 1 /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Reglage de la limitation automatique demande.%COLOR_RESET%

REM  7.12 - Desactivation ASPM
reg delete "HKLM\SYSTEM\CurrentControlSet\Services\pci\Parameters" /v ASPMOptOut /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Lien PCI Express gere par le plan d'alimentation.%COLOR_RESET%

REM  7.13 - Optimisations stockage et disques
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Reglage de la gestion d'energie du stockage...%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Storage" /v StorageD3InModernStandby /t REG_DWORD /d 0 /f >nul 2>&1
call :SET_POWERCFG_ACDC "0012ee47-9041-4b5d-9b77-535fba8b1442 fc95af4d-40e7-4b6d-835a-56d131dbc80e 0" "0012ee47-9041-4b5d-9b77-535fba8b1442 dbc9e238-6de9-49e3-92cd-8c2b4946b472 0"
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Gestion d'energie du stockage reglee pour les performances.%COLOR_RESET%

REM  7.15 - GPU PreferMaxPerf

REM  7.17 - Energie PCIe
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation gestion d'energie PCIe...%COLOR_RESET%
set "STEP_ERRORS=0"
call :SET_POWERCFG_ACDC "501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 0"
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\501a4d13-42af-4429-9fd1-a8218c268e20\ee12f906-d277-404b-b6da-e5fa1a576df5" /v Attributes /t REG_DWORD /d 0 /f >nul 2>&1
if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1"
call :STEP_RESULT "Gestion d'energie PCIe desactivee" "" "Gestion d'energie PCIe partiellement desactivee"

REM  7.18 - Convergence reseau du profil Energie (parcours manuel uniquement)
set "NIC_PROFILE_ERROR=0"
if not "!AIO_MODE!"=="1" (
    echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Synchronisation du profil reseau avec Performance max...%COLOR_RESET%
    if "!PROFIL_USAGE!"=="0" (
        netsh int tcp set global rsc=disabled >nul 2>&1
    ) else (
        netsh int tcp set global rsc=enabled >nul 2>&1
    )
    call :RESET_NAGLE_PROFILE
    call :APPLIQUER_PACING_TCP
    call :SET_NIC_PROFILE 0 !PROFIL_USAGE!
    if !errorlevel! NEQ 0 (
        set "NIC_PROFILE_ERROR=1"
        echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Synchronisation reseau appliquee partiellement.%COLOR_RESET%
    ) else (
        echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Synchronisation avec Performance max demandee.%COLOR_RESET%
    )
    if "!NIC_CONVERGENCE!"=="1" (
        set "NIC_PROFILE_ERROR=1"
        echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%La convergence des cartes reseau reste partielle.%COLOR_RESET%
    )
)

powercfg /S SCHEME_CURRENT >nul 2>&1

if "!STR_TIMER_ASYNC!"=="1" (
    call :PS_AWAIT TIMER TIMER_PS
    call :SHOW_STR_RESULT !errorlevel!
)
set "STR_TIMER_ASYNC="
set "WINOPT_TIMER_MODE="
set "STR_EXE="
set "STR_OLD_DIR="
set "STR_STARTUP_LNK="
set "ENERGY_SECTION_RC=0"
if "!STR_TIMER_ERROR!"=="1" set "ENERGY_SECTION_RC=1"
set "STR_TIMER_ERROR="
if "!NIC_PROFILE_ERROR!"=="1" set "ENERGY_SECTION_RC=1"
set "NIC_PROFILE_ERROR="
if not "!AIO_MODE!"=="1" (
    call :SET_MEMORY_POWER_PROFILE
    if !errorlevel! NEQ 0 set "ENERGY_SECTION_RC=1"
)
if "!PROFIL_USAGE!!DETECTE_PORTABLE!"=="10" (
    call :SET_BROWSER_POLICIES max
) else (
    call :SET_BROWSER_POLICIES eco
)
if !errorlevel! NEQ 0 set "ENERGY_SECTION_RC=1"
call :FINISH_ACTION "Reglages d'energie Performance max"
exit /b !ENERGY_SECTION_RC!

:RESTAURER_ECONOMIES_ENERGIE
set "PROFIL_POWER=1"
call :INIT_PROFILS
call :SCREEN_HEADER " APPLICATION DU MODE ECO"
echo %COLOR_WHITE%  Applique le plan Equilibre et les economies d'energie Windows.%COLOR_RESET%
echo %COLOR_WHITE%  Les surcharges du mode Performance max sont supprimees.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%

REM  7.0 - Activer Equilibre sans effacer les plans OEM/personnalises.
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Les plans personnalises sont conserves.%COLOR_RESET%
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation du plan Equilibre Windows...%COLOR_RESET%
set "POWER_PLAN_ALREADY_ACTIVE=0"
if "!AIO_MODE!"=="1" if "!AIO_POWER_PRESELECTED!"=="1" set "POWER_PLAN_ALREADY_ACTIVE=1"
if "!POWER_PLAN_ALREADY_ACTIVE!"=="1" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Plan Equilibre deja actif pour Tout optimiser.%COLOR_RESET%
) else (
    call :SELECT_TARGET_POWER_SCHEME 1
    if !errorlevel! NEQ 0 (
        echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Impossible d'activer le plan Equilibre.%COLOR_RESET%
        set "POWER_PLAN_ALREADY_ACTIVE="
        exit /b 1
    )
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Plan Equilibre active et verifie.%COLOR_RESET%
)
set "POWER_PLAN_ALREADY_ACTIVE="
set "POWER_MODE_ERROR=0"
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Retour au mode d'alimentation Equilibre...%COLOR_RESET%
call :PS_CALL ECO_POWER_OVERLAY
set "WINOPT_OVR_RC=!errorlevel!"
if not "!WINOPT_OVR_RC!"=="0" (
    set "POWER_MODE_ERROR=1"
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Mode d'alimentation Equilibre non confirme.%COLOR_RESET%
) else (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Mode d'alimentation Equilibre demande.%COLOR_RESET%
)


REM  7.3 - USB Selective Suspend
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Reactivation de la mise en veille selective USB...%COLOR_RESET%
set "STEP_ERRORS=0"
call :SET_USB_POWER 1
if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1"
call :STEP_RESULT "Restauration de la gestion d'energie USB demandee" "" "Restauration de la gestion d'energie USB partiellement effectuee"

REM  7.4 - Timer Coalescing
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Suppression des surcharges Timer Coalescing...%COLOR_RESET%
call :REG_BLOCK RBLK_18 && goto :REG_DONE_RBLK_18
REM WINOPT_REG_START RBLK_18
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel" /v MinimumDpcRate /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel" /v DisableTsx /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel" /v GlobalTimerResolutionRequests /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel" /v CoalescingTimerInterval /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Executive" /v CoalescingTimerInterval /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" /v CoalescingTimerInterval /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Power" /v CoalescingTimerInterval /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Windows" /v TimerCoalescing /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Power\ModernSleep" /v CoalescingTimerInterval /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v CoalescingTimerInterval /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager" /v CoalescingTimerInterval /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control" /v CoalescingTimerInterval /f >nul 2>&1
reg delete "HKLM\SYSTEM\ControlSet001\Control" /v CoalescingTimerInterval /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power" /v EnergyEstimationEnabled /t REG_DWORD /d 1 /f >nul 2>&1
REM WINOPT_REG_END RBLK_18
:REG_DONE_RBLK_18
call :RESET_BCD_TIMER_OVERRIDES
bcdedit /deletevalue disabledynamictick >nul 2>&1
call :PS_CALL ECO_HPET
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Timer Coalescing, BCD des timers et HPET rendus a Windows.%COLOR_RESET%

REM  7.5 - SetTimerResolution de la connexion
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Suppression de SetTimerResolution de la connexion...%COLOR_RESET%
call :REMOVE_STR_AUTOSTART_TASK
call :CLEAR_STR_CALIBRATION
taskkill /f /im SetTimerResolution.exe >nul 2>&1
if exist "%ProgramFiles%\SetTimerResolution\SetTimerResolution.exe" del /f /q "%ProgramFiles%\SetTimerResolution\SetTimerResolution.exe" >nul 2>&1
if exist "%ProgramFiles%\OptimizerAllInOne\SetTimerResolution.exe" del /f /q "%ProgramFiles%\OptimizerAllInOne\SetTimerResolution.exe" >nul 2>&1
if exist "%ProgramFiles%\SetTimerResolution" rmdir "%ProgramFiles%\SetTimerResolution" >nul 2>&1
if exist "%ProgramFiles%\OptimizerAllInOne" rmdir "%ProgramFiles%\OptimizerAllInOne" >nul 2>&1
set "STR_STARTUP_LNK=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\SetTimerResolution.exe - Raccourci.lnk"
if exist "%STR_STARTUP_LNK%" del /f /q "%STR_STARTUP_LNK%" >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Autolancement SetTimerResolution supprime.%COLOR_RESET%

REM  7.6 - Restaurer Intel Thread Director (visibilite panneau)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Windows peut a nouveau regler la repartition des taches.%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\93b8b6dc-0698-4d1c-9ee4-0644e900c85d" /v Attributes /t REG_DWORD /d 1 /f >nul 2>&1
if not "!PROFIL_USAGE!"=="0" (
    powercfg /setacvalueindex SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 93b8b6dc-0698-4d1c-9ee4-0644e900c85d 5 >nul 2>&1
    powercfg /setdcvalueindex SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 93b8b6dc-0698-4d1c-9ee4-0644e900c85d 5 >nul 2>&1
)
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Reglage de la repartition des taches demande.%COLOR_RESET%

REM  7.7 - Restaurer Core Parking (powercfg + visibilite panneau)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Les coeurs peuvent de nouveau se mettre en veille.%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318584" /v Attributes /t REG_DWORD /d 1 /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Mise en veille des coeurs rendue au plan Equilibre.%COLOR_RESET%

REM  7.8 - Power Throttling
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Windows peut de nouveau limiter le processeur si necessaire.%COLOR_RESET%
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" /v PowerThrottlingOff /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Limitation automatique rendue a Windows.%COLOR_RESET%

REM  7.9 - Seuils d'economie d'energie (20 %% dans le plan Equilibre, pas de restauration necessaire)

REM  7.10 - ULPS (AMD) et PowerMizer (Auto)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration de la gestion d'energie des GPU AMD et NVIDIA...%COLOR_RESET%
for /f "tokens=*" %%K in ('%WINOPT_QUERY_GPU_CLASS%') do (
  reg delete "%%K" /v EnableUlps /f >nul 2>&1
  reg delete "%%K" /v EnableUlps_NA /f >nul 2>&1
  reg delete "%%K" /v DisableDynamicPstate /f >nul 2>&1
  reg delete "%%K" /v RmDisableRegistryCaching /f >nul 2>&1
)

REM  7.11 - Economies d'energie reseau (NIC)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration des economies d'energie de la carte reseau...%COLOR_RESET%
set "NIC_ECO_PROFILE_ERROR=0"
powercfg /setacvalueindex SCHEME_CURRENT 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 0 >nul 2>&1
if errorlevel 1 set "NIC_ECO_PROFILE_ERROR=1"
powercfg /setdcvalueindex SCHEME_CURRENT 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 2 >nul 2>&1
if errorlevel 1 set "NIC_ECO_PROFILE_ERROR=1"
powercfg /setactive SCHEME_CURRENT >nul 2>&1
if errorlevel 1 set "NIC_ECO_PROFILE_ERROR=1"
if not "!AIO_MODE!"=="1" (
    netsh int tcp set global rsc=enabled >nul 2>&1
    call :RESET_NAGLE_PROFILE
    call :APPLIQUER_PACING_TCP
    call :SET_TCP_PROFILE RESTORE
    if !errorlevel! NEQ 0 set "NIC_ECO_PROFILE_ERROR=1"
    call :SET_NIC_PROFILE 1 1
    if !errorlevel! NEQ 0 set "NIC_ECO_PROFILE_ERROR=1"
    if "!NIC_CONVERGENCE!"=="1" set "NIC_ECO_PROFILE_ERROR=1"
)
if "!NIC_ECO_PROFILE_ERROR!"=="1" (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Restauration reseau appliquee partiellement.%COLOR_RESET%
) else (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Reglages d'economie de la carte reseau demandes%COLOR_RESET%
)

REM  7.12 - Visibilite des parametres processeur dans le panneau
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration de la visibilite des parametres processeur...%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318583" /v Attributes /t REG_DWORD /d 1 /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Visibilite des parametres restauree%COLOR_RESET%

REM  7.13 - ASPM (PCI Express)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration de la gestion d'energie PCI Express...%COLOR_RESET%
reg delete "HKLM\SYSTEM\CurrentControlSet\Services\pci\Parameters" /v ASPMOptOut /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Gestion PCI Express rendue a Windows et au pilote.%COLOR_RESET%

REM  7.14 - Mise en veille des disques et stockage
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration des parametres de stockage...%COLOR_RESET%
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Storage" /v StorageD3InModernStandby /f >nul 2>&1
call :FOR_STORAGE_CLASS
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Parametres de stockage restaures%COLOR_RESET%

REM  7.15 - Limites de latence I/O : IoLatencyCap, retire ci-dessus
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Limites de latence I/O restaurees%COLOR_RESET%

REM  7.16 - Gestion d'energie GPU

REM  7.17 - Gestion d'energie PCI
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Suppression des surcharges d'energie PCI...%COLOR_RESET%
for /f "tokens=*" %%K in ('%WINOPT_QUERY_PCIE_CLASS%') do (
  reg delete "%%K" /v D3ColdSupported /f >nul 2>&1
)
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Gestion d'energie PCI rendue aux pilotes.%COLOR_RESET%

REM  7.18 - Systeme d'alimentation
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration du systeme d'alimentation...%COLOR_RESET%
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WcmSvc\GroupPolicy" /v fDisablePowerManagement /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Power" /v SleepStudyDisabled /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" /v SleepStudyDisabled /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Systeme d'alimentation restaure%COLOR_RESET%

REM  7.19 - Peripheriques ACPI/HID/PCI/USB
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration de l'economie des peripheriques...%COLOR_RESET%
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Parametres d'economie des peripheriques restaures%COLOR_RESET%

REM  7.20 - Gestion d'energie PCIe (visibilite panneau)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration de la visibilite PCIe...%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\501a4d13-42af-4429-9fd1-a8218c268e20\ee12f906-d277-404b-b6da-e5fa1a576df5" /v Attributes /t REG_DWORD /d 2 /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Visibilite PCIe restauree%COLOR_RESET%

REM  7.21 - Energie PCIe GPU (ASPM restaure en 7.13, valeurs powercfg via 7.0)

REM  7.22 - Les surcharges de l'optimiseur ont ete annulees sans toucher aux autres plans.

set "STR_STARTUP_LNK="
set "ENERGY_SECTION_RC=0"
if "!NIC_ECO_PROFILE_ERROR!"=="1" set "ENERGY_SECTION_RC=1"
if not "!AIO_MODE!"=="1" (
    call :RESTORE_DEFENDER_PERF_SECTION
    if !errorlevel! NEQ 0 set "ENERGY_SECTION_RC=1"
)
if "!POWER_MODE_ERROR!"=="1" set "ENERGY_SECTION_RC=1"
set "NIC_ECO_PROFILE_ERROR="
set "POWER_MODE_ERROR="
if not "!AIO_MODE!"=="1" (
    call :SET_MEMORY_POWER_PROFILE
    if !errorlevel! NEQ 0 set "ENERGY_SECTION_RC=1"
)
call :SET_BROWSER_POLICIES eco
if !errorlevel! NEQ 0 set "ENERGY_SECTION_RC=1"
call :FINISH_ACTION "Reglages d'energie Eco"
exit /b !ENERGY_SECTION_RC!

:RESET_BCD_TIMER_OVERRIDES
for %%B in (useplatformclock useplatformtick tscsyncpolicy) do bcdedit /deletevalue %%B >nul 2>&1
exit /b 0

:CLEAR_STR_CALIBRATION
setlocal DisableDelayedExpansion
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\RunOnce" /v "WindowsOptimizer_TimerCalibrate" /f >nul 2>&1
if /i "%~1"=="keep" (
    if exist "%LOCALAPPDATA%\WindowsOptimizer\timer_calibrate.ps1" del /f /q "%LOCALAPPDATA%\WindowsOptimizer\timer_calibrate.ps1" >nul 2>&1
    exit /b 0
)
for %%F in (timer_calibrate.ps1 timer_startup.ps1 timer_resolution.txt timer_calibrate.log) do if exist "%LOCALAPPDATA%\WindowsOptimizer\%%F" del /f /q "%LOCALAPPDATA%\WindowsOptimizer\%%F" >nul 2>&1
endlocal & exit /b 0

:REMOVE_STR_AUTOSTART_TASK
set "STR_TASK_NAME=WindowsOptimizer SetTimerResolution"
schtasks /delete /tn "%STR_TASK_NAME%" /f >nul 2>&1
set "STR_TASK_NAME="
exit /b 0

:APPLIQUER_PROFIL_SECURITE
call :INIT_PROFILS
set "SECURITY_TARGET_NAME=DEFAUT WINDOWS"
if "!PROFIL_USAGE!"=="0" set "SECURITY_TARGET_NAME=GAMING"
if "!SECURITY_FORCE_PERF_MAX!"=="1" set "SECURITY_TARGET_NAME=PERFORMANCE MAX"
if not "!SKIP_PAUSE!"=="0" goto :APPLIQUER_PROFIL_SECURITE_RUN
call :SCREEN_HEADER " SECTION 8 : APPLICATION DU MODE DE SECURITE"
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Gaming et Performance max reduisent des protections.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Defaut Windows restaure le snapshot ou applique la base stock mesuree.%COLOR_RESET%
echo %COLOR_WHITE%Il ne remet pas tout le PC dans son etat d'usine.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%VBS fournit l'isolation ; HVCI correspond a l'integrite de la memoire.%COLOR_RESET%
echo %COLOR_WHITE%Mode determine par votre parcours : !SECURITY_TARGET_NAME!%COLOR_RESET%
echo.
call :ASK_IF_INTERACTIVE "%STYLE_BOLD%%COLOR_YELLOW%Appliquer !SECURITY_TARGET_NAME! ? [O=Appliquer / N=Annuler] : %COLOR_RESET%"
if !errorlevel! NEQ 0 exit /b
:APPLIQUER_PROFIL_SECURITE_RUN
if "!SECURITY_FORCE_PERF_MAX!"=="1" (
    call :APPLIQUER_SECURITE_PERF_MAX
    exit /b !errorlevel!
)
if "!PROFIL_USAGE!"=="0" (
    call :APPLIQUER_SECURITE_GAMING
    exit /b !errorlevel!
)
call :RESTAURER_PROTECTIONS_SECURITE
exit /b !errorlevel!

:INIT_PROFILS
if not defined PROFIL_USAGE set "PROFIL_USAGE=0"
if not defined PROFIL_POWER (
    if "%DETECTE_PORTABLE%"=="1" (
        set "PROFIL_POWER=1"
    ) else (
        set "PROFIL_POWER=0"
    )
)
set "IS_GAMING_ECO=0"
if "!PROFIL_USAGE!"=="0" (
    if "!PROFIL_POWER!"=="1" set "IS_GAMING_ECO=1"
)
set "IS_NORMAL_ECO_LAPTOP=0"
if "!DETECTE_PORTABLE!"=="1" if "!PROFIL_USAGE!"=="1" if "!PROFIL_POWER!"=="1" set "IS_NORMAL_ECO_LAPTOP=1"
exit /b 0

:APPLIQUER_SECURITE_GAMING
call :SCREEN_HEADER " APPLICATION DU MODE DE SECURITE GAMING"
call :CAPTURE_SECURITY_BASELINE
if !errorlevel! NEQ 0 (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Base de securite non sauvegardee ; aucune modification appliquee.%COLOR_RESET%
    exit /b 1
)

call :REG_BLOCK RBLK_28 && goto :REG_DONE_RBLK_28
REM WINOPT_REG_START RBLK_28
for %%V in (MoveImages EnableGdsMitigation PerformMmioMitigation RestrictIndirectBranchPrediction EnableKvashadow KvaOpt DisableStibp EnableRetpoline DisableBranchPrediction) do reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v "%%V" /f >nul 2>&1
for %%V in (KernelSEHOPEnabled DisableExceptionChainValidation) do reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel" /v "%%V" /f >nul 2>&1
REM WINOPT_REG_END RBLK_28
:REG_DONE_RBLK_28
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Reglage des protections du processeur...%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v FeatureSettings /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v FeatureSettingsOverride /t REG_DWORD /d 33554435 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v FeatureSettingsOverrideMask /t REG_DWORD /d 3 /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Protections CPU reglees pour la performance.%COLOR_RESET%
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Application de VBS/HVCI et des protections Gaming...%COLOR_RESET%
call :REG_BLOCK RBLK_29 && goto :REG_DONE_RBLK_29
REM WINOPT_REG_START RBLK_29
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard" /v EnableVirtualizationBasedSecurity /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard" /v RequirePlatformSecurityFeatures /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard" /v Locked /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" /v Enabled /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" /v Locked /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" /v WasEnabledBy /t REG_DWORD /d 2 /f >nul 2>&1
for %%V in (EnableVirtualizationBasedSecurity RequirePlatformSecurityFeatures HypervisorEnforcedCodeIntegrity) do reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeviceGuard" /v "%%V" /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeviceGuard" /v LsaCfgFlags /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v LsaCfgFlags /t REG_DWORD /d 0 /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v RunAsPPL /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v RunAsPPLBoot /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v RunAsPPL /t REG_DWORD /d 2 /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\CI\Policy" /v WHQLSettings /f >nul 2>&1
REM WINOPT_REG_END RBLK_29
:REG_DONE_RBLK_29
bcdedit /deletevalue hypervisorlaunchtype >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\CI\Config" /v VulnerableDriverBlocklistEnable /t REG_DWORD /d 0 /f >nul 2>&1
call :SET_CFG_SEHOP_NOTSET
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Mode de securite Gaming demande.%COLOR_RESET%
exit /b 0

:APPLIQUER_SECURITE_PERF_MAX
call :SCREEN_HEADER " APPLICATION DU MODE DE SECURITE PERFORMANCE MAX"
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Protections memoire et processeur reduites.%COLOR_RESET%
call :CAPTURE_SECURITY_BASELINE
if !errorlevel! NEQ 0 (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Base de securite non sauvegardee ; aucune modification appliquee.%COLOR_RESET%
    exit /b 1
)

call :REG_BLOCK RBLK_30 && goto :REG_DONE_RBLK_30
REM WINOPT_REG_START RBLK_30
for %%V in (MoveImages EnableGdsMitigation PerformMmioMitigation RestrictIndirectBranchPrediction EnableKvashadow KvaOpt DisableStibp EnableRetpoline DisableBranchPrediction) do reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v "%%V" /f >nul 2>&1
for %%V in (KernelSEHOPEnabled DisableExceptionChainValidation) do reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel" /v "%%V" /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v FeatureSettings /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v FeatureSettingsOverride /t REG_DWORD /d 33554435 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v FeatureSettingsOverrideMask /t REG_DWORD /d 3 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard" /v EnableVirtualizationBasedSecurity /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard" /v RequirePlatformSecurityFeatures /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard" /v Locked /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" /v Enabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" /v Locked /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" /v WasEnabledBy /t REG_DWORD /d 2 /f >nul 2>&1
for %%V in (EnableVirtualizationBasedSecurity HypervisorEnforcedCodeIntegrity) do reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeviceGuard" /v "%%V" /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeviceGuard" /v RequirePlatformSecurityFeatures /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeviceGuard" /v LsaCfgFlags /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v LsaCfgFlags /t REG_DWORD /d 0 /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v RunAsPPL /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v RunAsPPLBoot /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v RunAsPPL /t REG_DWORD /d 2 /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\CI\Policy" /v WHQLSettings /f >nul 2>&1
REM WINOPT_REG_END RBLK_30
:REG_DONE_RBLK_30
bcdedit /deletevalue hypervisorlaunchtype >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\CI\Config" /v VulnerableDriverBlocklistEnable /t REG_DWORD /d 0 /f >nul 2>&1
call :SET_CFG_SEHOP_NOTSET
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Mode de securite Performance max demande.%COLOR_RESET%
exit /b 0

:RESTAURER_PROTECTIONS_SECURITE
call :SCREEN_HEADER " APPLICATION DU MODE DEFAUT WINDOWS"
set "RUNAS_RESTORE_RC=0"
if not "!AIO_MODE!"=="1" (
    call :RESTORE_RUNAS_VERB
    set "RUNAS_RESTORE_RC=!errorlevel!"
)
if "!RUNAS_RESTORE_RC!"=="1" echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Verbe runas : restauration incomplete, capture conservee.%COLOR_RESET%
set "RUNAS_RESTORE_RC="
call :RESTORE_SECURITY_BASELINE
set "SECURITY_RESTORE_RC=!errorlevel!"
if "!SECURITY_RESTORE_RC!"=="0" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Etat de securite precedent restaure sans ecraser les autres reglages.%COLOR_RESET%
    set "SECURITY_RESTORE_RC="
    exit /b 0
)
if "!SECURITY_RESTORE_RC!"=="1" (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Restauration securite en echec ; capture conservee, etat a verifier.%COLOR_RESET%
    set "SECURITY_RESTORE_RC="
    exit /b 1
)

call :REG_BLOCK RBLK_31 && goto :REG_DONE_RBLK_31
REM WINOPT_REG_START RBLK_31
for %%V in (MoveImages EnableGdsMitigation PerformMmioMitigation RestrictIndirectBranchPrediction EnableKvashadow KvaOpt DisableStibp EnableRetpoline DisableBranchPrediction FeatureSettingsOverride FeatureSettingsOverrideMask) do reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v "%%V" /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v FeatureSettings /t REG_DWORD /d 0 /f >nul 2>&1
for %%V in (KernelSEHOPEnabled DisableExceptionChainValidation MitigationOptions MitigationAuditOptions) do reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel" /v "%%V" /f >nul 2>&1
for %%V in (EnableVirtualizationBasedSecurity RequirePlatformSecurityFeatures Locked) do reg delete "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard" /v "%%V" /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" /v Locked /f >nul 2>&1
for %%V in (EnableVirtualizationBasedSecurity RequirePlatformSecurityFeatures HypervisorEnforcedCodeIntegrity LsaCfgFlags) do reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeviceGuard" /v "%%V" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v RunAsPPL /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v LsaCfgFlags /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v RunAsPPL /t REG_DWORD /d 2 /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v RunAsPPLBoot /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\CI\Policy" /v WHQLSettings /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\CI\Config" /v VulnerableDriverBlocklistEnable /t REG_DWORD /d 1 /f >nul 2>&1
REM WINOPT_REG_END RBLK_31
:REG_DONE_RBLK_31
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Base de securite stock Windows 25H2 appliquee.%COLOR_RESET%
set "SECURITY_RESTORE_RC="
exit /b 0

:SET_CFG_SEHOP_NOTSET
call :PS_CALL MITIGATION_RESET
exit /b %errorlevel%

:TOGGLE_PROTECTIONS_NOYAU
set "SKIP_PAUSE=0"
call :SCREEN_HEADER " GERER LES PROTECTIONS WINDOWS"
echo %COLOR_YELLOW%[1]%COLOR_RESET% %COLOR_GREEN%DEFAUT WINDOWS%COLOR_RESET%
echo %COLOR_WHITE%    Restaure le snapshot ou applique la base stock 25H2 mesuree.%COLOR_RESET%
echo.
echo %COLOR_YELLOW%[2]%COLOR_RESET% %COLOR_CYAN%JEU%COLOR_RESET%  %COLOR_RED%AVANCE - PROTECTION REDUITE%COLOR_RESET%
echo %COLOR_WHITE%    Reduit des mitigations CPU et la protection contre certains pilotes.%COLOR_RESET%
echo %COLOR_WHITE%    Conserve les protections utiles aux anti-cheats modernes.%COLOR_RESET%
echo.
echo %COLOR_YELLOW%[3]%COLOR_RESET% %COLOR_RED%PERFORMANCE MAX%COLOR_RESET%  %COLOR_RED%DECONSEILLE%COLOR_RESET%
echo %COLOR_WHITE%    Reduit davantage la securite et peut bloquer des anti-cheats.%COLOR_RESET%
call :SUBMENU_CHOICE "principal" "Choisissez une option [1-3, M] : " 123M
if !errorlevel! EQU 4 goto :PROTECTIONS_RETURN
if !errorlevel! EQU 3 goto :PROTECTIONS_PERF_MAX
if !errorlevel! EQU 2 goto :PROTECTIONS_GAMING
if !errorlevel! EQU 1 goto :PROTECTIONS_WINDOWS_DEFAULT
goto :TOGGLE_PROTECTIONS_NOYAU

:PROTECTIONS_WINDOWS_DEFAULT
call :SCREEN_HEADER " MODE DEFAUT WINDOWS"
echo %COLOR_WHITE%Ce mode restaure le snapshot ou applique la base stock 25H2 mesuree.%COLOR_RESET%
echo %COLOR_WHITE%Windows, les pilotes et les strategies determinent alors l'etat effectif.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Il revient aux valeurs precedentes quand un snapshot existe.%COLOR_RESET%
echo.
call :ASK_CONFIRM "%STYLE_BOLD%%COLOR_YELLOW%Appliquer le mode Defaut Windows ? [O=Appliquer / N=Annuler] : %COLOR_RESET%"
if !errorlevel! NEQ 0 goto :TOGGLE_PROTECTIONS_NOYAU
call :RESTAURER_PROTECTIONS_SECURITE
call :RESTORE_DEFENDER_PERF_SECTION
call :FINISH_ACTION "Mode Defaut Windows"
goto :TOGGLE_PROTECTIONS_NOYAU

:PROTECTIONS_GAMING
call :SCREEN_HEADER " MODE GAMING"
echo %COLOR_WHITE%Ce mode conserve l'isolation et l'integrite de la memoire.%COLOR_RESET%
echo %COLOR_WHITE%Il reduit certaines protections du processeur pour les performances.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Compatibilite anti-cheat dependante du jeu, du firmware et de Windows.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Un redemarrage est recommande pour finaliser les changements.%COLOR_RESET%
echo.
call :ASK_CONFIRM "%STYLE_BOLD%%COLOR_YELLOW%Appliquer le mode Gaming ? [O=Appliquer / N=Annuler] : %COLOR_RESET%"
if !errorlevel! NEQ 0 goto :TOGGLE_PROTECTIONS_NOYAU
set "SKIP_PAUSE_TMP=!SKIP_PAUSE!"
set "SKIP_PAUSE=1"
set "PROFIL_USAGE_TMP=!PROFIL_USAGE!"
set "PROFIL_USAGE=0"
call :INIT_PROFILS
call :APPLIQUER_PROFIL_SECURITE
set "PROFIL_USAGE=!PROFIL_USAGE_TMP!"
set "PROFIL_USAGE_TMP="
set "SKIP_PAUSE=!SKIP_PAUSE_TMP!"
set "SKIP_PAUSE_TMP="
call :FINISH_ACTION "Mode Gaming"
goto :TOGGLE_PROTECTIONS_NOYAU

:DESACTIVER_DEFENDER_SECTION
if not "!SKIP_PAUSE!"=="0" goto :DESACTIVER_DEFENDER_RUN
cls
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_WHITE%Voulez-vous vraiment desactiver Windows Defender ?%COLOR_RESET%
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%La desactivation retire l'antivirus et l'analyse en temps reel.%COLOR_RESET%
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Plusieurs protections associees seront aussi reduites.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Le gain de ressources varie selon le PC.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Defender pourra etre reactive depuis ce menu.%COLOR_RESET%
echo %COLOR_WHITE%  Utilisez cette option seulement si un autre antivirus protege deja le PC.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Si Windows bloque l'action, desactivez d'abord%COLOR_RESET%
echo %COLOR_WHITE%la protection contre les modifications dans Securite Windows.%COLOR_RESET%
echo.
call :ASK_IF_INTERACTIVE "%STYLE_BOLD%%COLOR_YELLOW%Desactiver Windows Defender ? [O=Desactiver / N=Annuler] : %COLOR_RESET%"
if !errorlevel! NEQ 0 exit /b
:DESACTIVER_DEFENDER_RUN
call :SCREEN_HEADER " DESACTIVATION DE WINDOWS DEFENDER"
echo %COLOR_WHITE%  Desactive Windows Defender, SmartScreen et les taches planifiees associees.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Verification de la protection contre les modifications...%COLOR_RESET%
call :PS_CALL DEFENDER_TAMPER
if !errorlevel! NEQ 0 (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%La protection contre les modifications est encore activee.%COLOR_RESET%
    if "!SKIP_PAUSE!"=="1" (
        echo %COLOR_WHITE%Defender est conserve.%COLOR_RESET%
        echo %COLOR_WHITE%Modifiez l'option dans Securite Windows, puis recommencez.%COLOR_RESET%
        goto :DEFENDER_SECTION_END
    )
    echo %COLOR_WHITE%La desactivation est arretee avant de laisser Defender dans un etat partiel.%COLOR_RESET%
    echo %COLOR_WHITE%Desactivez-la manuellement dans Securite Windows, puis relancez cette action.%COLOR_RESET%
    pause
    exit /b 1
)

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation des preferences Defender...%COLOR_RESET%
call :PS_CALL DEFENDER_OFF
if !errorlevel! NEQ 0 (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Preferences Defender non confirmees ; services laisses actifs.%COLOR_RESET%
    echo %COLOR_WHITE%Defender se met peut-etre a jour : relancez cette option dans quelques minutes.%COLOR_RESET%
    exit /b 1
)

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation des services Windows Defender...%COLOR_RESET%
for %%S in (WinDefend WdNisSvc Sense SecurityHealthService) do sc stop %%S >nul 2>&1
for %%S in (WinDefend WdNisSvc Sense WdBoot WdFilter WdNisDrv SecurityHealthService) do sc config %%S start= disabled >nul 2>&1
for %%S in (Sense WdBoot WdFilter WdNisDrv WdNisSvc WinDefend SecurityHealthService) do reg query "HKLM\SYSTEM\CurrentControlSet\Services\%%S" >nul 2>&1 && reg add "HKLM\SYSTEM\CurrentControlSet\Services\%%S" /v "Start" /t REG_DWORD /d 4 /f >nul 2>&1

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation de la protection en temps reel...%COLOR_RESET%
call :REG_BLOCK RBLK_35 && goto :REG_DONE_RBLK_35
REM WINOPT_REG_START RBLK_35
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v "DisableRealtimeMonitoring" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v "DisableIOAVProtection" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v "DisableScriptScanning" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v "DisableBehaviorMonitoring" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v "DisableOnAccessProtection" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows Defender\Real-Time Protection" /v "DisableAsyncScanOnOpen" /t REG_DWORD /d 1 /f >nul 2>&1
REM WINOPT_REG_END RBLK_35
:REG_DONE_RBLK_35

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation des politiques Windows Defender...%COLOR_RESET%
call :REG_BLOCK RBLK_36 && goto :REG_DONE_RBLK_36
REM WINOPT_REG_START RBLK_36
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" /v "DisableAntiSpyware" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" /v "DisableAntiVirus" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" /v "DisableBlockAtFirstSeen" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" /v "DisableRoutinelyTakingAction" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows Defender" /v "VerifiedAndReputableTrustModeEnabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows Defender" /v "SmartLockerMode" /t REG_DWORD /d 0 /f >nul 2>&1
REM WINOPT_REG_END RBLK_36
:REG_DONE_RBLK_36

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation des taches planifiees de Defender et ExploitGuard...%COLOR_RESET%
call :SET_TASK_ENABLED "Microsoft\Windows\Windows Defender\Windows Defender Cleanup;Microsoft\Windows\Windows Defender\Windows Defender Scheduled Scan;Microsoft\Windows\Windows Defender\Windows Defender Update;Microsoft\Windows\Windows Defender\Windows Defender Cache Maintenance;Microsoft\Windows\Windows Defender\Windows Defender Verification;Microsoft\Windows\ExploitGuard\ExploitGuard MDM policy Refresh" false >nul

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation de SmartScreen...%COLOR_RESET%
call :APPLY_SMARTSCREEN_DISABLE_EXTRA
call :PS_CALL DEFENDER_STATE
if !errorlevel! EQU 3 (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Preferences Defender et SmartScreen desactives.%COLOR_RESET%
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Desactivation de Defender demandee. Protection reduite selon Windows.%COLOR_RESET%
    call :FINISH_ACTION "Reglages Windows Defender"
    exit /b 0
)
echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Defender toujours actif : Windows refuse la desactivation.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Une strategie de groupe, la protection contre les falsifications ou un%COLOR_RESET%
echo %COLOR_WHITE%        autre antivirus peut la bloquer. Verifiez l'etat dans Securite Windows.%COLOR_RESET%
call :FINISH_ACTION "Reglages Windows Defender"
exit /b 1

:PROTECTIONS_PERF_MAX
call :SCREEN_HEADER " MODE PERFORMANCE MAX"
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Protection de la memoire et du processeur reduite.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Le gain varie selon le processeur et les pilotes.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Certains anti-cheats peuvent refuser le jeu.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%La surcharge BCD de l'hyperviseur sera supprimee.%COLOR_RESET%
echo %COLOR_WHITE%Windows reprendra son comportement par defaut.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Defaut Windows permet de restaurer la base de securite.%COLOR_RESET%
echo %COLOR_WHITE%Certaines protections, dont CFG et LSA, restent conservees.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
echo %STYLE_BOLD%%COLOR_YELLOW%Appliquer malgre la protection reduite ?%COLOR_RESET%
call :AZCHOICE ON "%STYLE_BOLD%%COLOR_YELLOW%Votre choix [O=Appliquer / N=Annuler] : %COLOR_RESET%"
if !errorlevel! NEQ 1 goto :TOGGLE_PROTECTIONS_NOYAU

set "SKIP_PAUSE_TMP=!SKIP_PAUSE!"
set "PROFIL_USAGE_TMP=!PROFIL_USAGE!"
set "PROFIL_USAGE=1"
set "SKIP_PAUSE=1"
call :INIT_PROFILS
set "SECURITY_FORCE_PERF_MAX=1"
call :APPLIQUER_PROFIL_SECURITE
set "SECURITY_APPLY_RC=!errorlevel!"
set "SECURITY_FORCE_PERF_MAX="
set "PROFIL_USAGE=!PROFIL_USAGE_TMP!"
set "PROFIL_USAGE_TMP="
set "SKIP_PAUSE=!SKIP_PAUSE_TMP!"
set "SKIP_PAUSE_TMP="
if "!SECURITY_APPLY_RC!"=="0" echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Reglages Performance max demandes : protections reduites.%COLOR_RESET%
set "SECURITY_APPLY_RC="

call :FINISH_ACTION "Mode Performance max"
goto :TOGGLE_PROTECTIONS_NOYAU

:PROTECTIONS_RETURN
goto :MENU_PRINCIPAL

:APPLY_SMARTSCREEN_DISABLE_EXTRA
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%La protection peut etre restauree depuis le profil Defender.%COLOR_RESET%
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation de SmartScreen sur Windows, AppHost et Edge...%COLOR_RESET%
call :REG_BLOCK RBLK_32 && goto :REG_DONE_RBLK_32
REM WINOPT_REG_START RBLK_32
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v "EnableSmartScreen" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v "ShellSmartScreenLevel" /t REG_SZ /d "Off" /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "SmartScreenEnabled" /t REG_SZ /d "Off" /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\AppHost" /v "EnableWebContentEvaluation" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\AppHost" /v "EnableWebContentEvaluation" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "SmartScreenEnabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "SmartScreenPuaEnabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "TyposquattingCheckerEnabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Policies\Microsoft\Edge" /v "SmartScreenEnabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Policies\Microsoft\Edge" /v "SmartScreenPuaEnabled" /t REG_DWORD /d 0 /f >nul 2>&1
REM WINOPT_REG_END RBLK_32
:REG_DONE_RBLK_32
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%SmartScreen desactive sur les principales surfaces Windows.%COLOR_RESET%
exit /b

:RESTORE_SMARTSCREEN_DEFAULT_EXTRA
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration SmartScreen par defaut...%COLOR_RESET%
call :REG_BLOCK RBLK_33 && goto :REG_DONE_RBLK_33
REM WINOPT_REG_START RBLK_33
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v "EnableSmartScreen" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v "ShellSmartScreenLevel" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "SmartScreenEnabled" /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\AppHost" /v "EnableWebContentEvaluation" /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\AppHost" /v "EnableWebContentEvaluation" /t REG_DWORD /d 1 /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "SmartScreenEnabled" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "SmartScreenPuaEnabled" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "TyposquattingCheckerEnabled" /f >nul 2>&1
reg delete "HKCU\Software\Policies\Microsoft\Edge" /v "SmartScreenEnabled" /f >nul 2>&1
reg delete "HKCU\Software\Policies\Microsoft\Edge" /v "SmartScreenPuaEnabled" /f >nul 2>&1
REM WINOPT_REG_END RBLK_33
:REG_DONE_RBLK_33
exit /b

:TOGGLE_DEFENDER
set "SKIP_PAUSE=0"
call :SCREEN_HEADER " GERER WINDOWS DEFENDER"
echo %COLOR_WHITE%  Windows Defender analyse les fichiers et programmes en temps reel.%COLOR_RESET%
echo %COLOR_WHITE%  Windows peut proteger Defender contre les modifications.%COLOR_RESET%
echo %COLOR_WHITE%  Dans ce cas, certaines actions du script seront bloquees.%COLOR_RESET%
echo.
echo %COLOR_YELLOW%[1]%COLOR_RESET% %COLOR_GREEN%REACTIVER DEFENDER%COLOR_RESET% : Antivirus et SmartScreen
echo %COLOR_YELLOW%[2]%COLOR_RESET% %COLOR_RED%DESACTIVER DEFENDER%COLOR_RESET% : Protection fortement reduite
call :SUBMENU_CHOICE "Gestion Windows" "Choisissez une option [1, 2, M] : " 12M
if !errorlevel! EQU 3 goto :MENU_GESTION_WINDOWS
if !errorlevel! EQU 2 (
  call :DESACTIVER_DEFENDER_SECTION
  goto :TOGGLE_DEFENDER
)
if !errorlevel! EQU 1 (
  call :ACTIVER_DEFENDER_SECTION
  goto :TOGGLE_DEFENDER
)
goto :TOGGLE_DEFENDER

:ACTIVER_DEFENDER_SECTION
call :SCREEN_HEADER " ACTIVATION DE WINDOWS DEFENDER"
echo %COLOR_WHITE%  Reactive Defender sans ecraser les regles ASR ni CFA.%COLOR_RESET%
echo.
set "DEFENDER_ACTION_ERROR=0"
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Reactivation des services Windows Defender...%COLOR_RESET%
sc query WinDefend >nul 2>&1
if !errorlevel! EQU 0 sc config WinDefend start= auto >nul 2>&1
for %%S in (WdNisSvc Sense SecurityHealthService WdNisDrv) do (
    sc query %%S >nul 2>&1
    if !errorlevel! EQU 0 sc config %%S start= demand >nul 2>&1
)
for %%S in (WdBoot WdFilter) do (
    sc query %%S >nul 2>&1
    if !errorlevel! EQU 0 sc config %%S start= boot >nul 2>&1
)
for %%S in (WinDefend WdNisSvc Sense SecurityHealthService WdNisDrv) do sc start %%S >nul 2>&1
reg query "HKLM\SYSTEM\CurrentControlSet\Services\uhssvc" >nul 2>&1 && reg add "HKLM\SYSTEM\CurrentControlSet\Services\uhssvc" /v Start /t REG_DWORD /d 3 /f >nul 2>&1
call :SET_EXISTING_SERVICE_START "WinDefend" 2
if !errorlevel! NEQ 0 set "DEFENDER_ACTION_ERROR=1"
for %%S in (WdNisSvc Sense SecurityHealthService WdNisDrv) do (
    call :SET_EXISTING_SERVICE_START "%%S" 3
    if !errorlevel! NEQ 0 set "DEFENDER_ACTION_ERROR=1"
)
for %%S in (WdBoot WdFilter) do (
    call :SET_EXISTING_SERVICE_START "%%S" 0
    if !errorlevel! NEQ 0 set "DEFENDER_ACTION_ERROR=1"
)

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Suppression des politiques de desactivation ajoutees par l'outil...%COLOR_RESET%
call :REG_BLOCK RBLK_34 && goto :REG_DONE_RBLK_34
REM WINOPT_REG_START RBLK_34
for %%V in (DisableRealtimeMonitoring DisableIOAVProtection DisableScriptScanning DisableBehaviorMonitoring DisableOnAccessProtection DisableArchiveScanning DisableEmailScanning DisableRemovableDriveScanning DisableScanningMappedNetworkDrivesForFullScan DisableScanningNetworkFiles) do reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" /v "%%V" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows Defender\Real-Time Protection" /v DisableAsyncScanOnOpen /f >nul 2>&1
for %%V in (DisableAntiSpyware DisableAntiVirus DisableBlockAtFirstSeen DisableRoutinelyTakingAction) do reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" /v "%%V" /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows Defender" /v VerifiedAndReputableTrustModeEnabled /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows Defender" /v SmartLockerMode /t REG_DWORD /d 1 /f >nul 2>&1
REM WINOPT_REG_END RBLK_34
:REG_DONE_RBLK_34
call :RESTORE_SMARTSCREEN_DEFAULT_EXTRA

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Reactivation des protections principales...%COLOR_RESET%
call :RESTORE_DEFENDER_PERF_SECTION
if !errorlevel! NEQ 0 set "DEFENDER_ACTION_ERROR=1"
call :PS_CALL DEFENDER_ON
if !errorlevel! NEQ 0 set "DEFENDER_ACTION_ERROR=1"

for %%T in ("Microsoft\Windows\Windows Defender\Windows Defender Cleanup" "Microsoft\Windows\Windows Defender\Windows Defender Scheduled Scan" "Microsoft\Windows\Windows Defender\Windows Defender Update" "Microsoft\Windows\Windows Defender\Windows Defender Cache Maintenance" "Microsoft\Windows\Windows Defender\Windows Defender Verification" "Microsoft\Windows\ExploitGuard\ExploitGuard MDM policy Refresh") do schtasks /Change /TN "%%~T" /Enable >nul 2>&1
call :PS_CALL DEFENDER_STATE
if !errorlevel! NEQ 0 set "DEFENDER_ACTION_ERROR=1"
if "!DEFENDER_ACTION_ERROR!"=="0" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Defender reactive ; ASR et CFA existants conserves.%COLOR_RESET%
) else (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Defender reste partiel ou gere par une politique externe.%COLOR_RESET%
)
call :FINISH_ACTION "Reglages Windows Defender"
exit /b !DEFENDER_ACTION_ERROR!

:SET_TASK_ENABLED
setlocal
set "WINOPT_TASK_NAME=%~1"
set "WINOPT_TASK_ENABLED=%~2"
call :PS_CALL TASKS SHOW
set "WINOPT_TASK_RC=!errorlevel!"
endlocal & set "WINOPT_PS_PIPE=%WINOPT_PS_PIPE%" & exit /b %WINOPT_TASK_RC%

:DEFENDER_SECTION_END
exit /b 1

:ALLEGER_DEFENDER_SECTION
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Defender reste actif : allegement de ses analyses...%COLOR_RESET%
call :PS_CALL DEFENDER_LIGHT
if !errorlevel! NEQ 0 (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Allegement Defender partiel ou refuse par Windows.%COLOR_RESET%
    exit /b 1
)
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\MsMpEng.exe\PerfOptions" /v CpuPriorityClass /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Analyses Defender allegees et relues.%COLOR_RESET%
exit /b 0

:RESTORE_DEFENDER_PERF_SECTION
call :PS_CALL DEFENDER_UNLIGHT
if !errorlevel! EQU 2 exit /b 0
if !errorlevel! NEQ 0 (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Restauration Defender incomplete ou refusee. Capture conservee.%COLOR_RESET%
    exit /b 1
)
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\MsMpEng.exe\PerfOptions" /v CpuPriorityClass /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Valeurs Defender precedentes restaurees et relues.%COLOR_RESET%
exit /b 0

:TOGGLE_UAC
set "SKIP_PAUSE=0"
call :SCREEN_HEADER " GERER UAC : CONTROLE DE COMPTE UTILISATEUR"
echo %COLOR_WHITE%  L'UAC affiche une invite de confirmation avant toute action admin.%COLOR_RESET%
echo %COLOR_WHITE%  Le desactiver supprime ces confirmations pour toutes les applications.%COLOR_RESET%
echo.
echo %COLOR_YELLOW%[1]%COLOR_RESET% %COLOR_GREEN%Activer UAC : confirmations administrateur%COLOR_RESET%
echo %COLOR_YELLOW%[2]%COLOR_RESET% %COLOR_RED%Desactiver UAC : moins de confirmations%COLOR_RESET%
call :SUBMENU_CHOICE "Gestion Windows" "Choisissez une option [1, 2, M] : " 12M
if !errorlevel! EQU 3 goto :MENU_GESTION_WINDOWS
if !errorlevel! EQU 2 (
  call :DESACTIVER_UAC_SECTION
  goto :TOGGLE_UAC
)
if !errorlevel! EQU 1 (
  call :ACTIVER_UAC_SECTION
  goto :TOGGLE_UAC
)
goto :TOGGLE_UAC

:ACTIVER_UAC_SECTION
call :SCREEN_HEADER " ACTIVATION DE L'UAC"
echo %COLOR_WHITE%  Reactive le Controle de compte utilisateur.%COLOR_RESET%
echo %COLOR_WHITE%  Les confirmations administrateur seront de nouveau affichees.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Les demandes de confirmation administrateur seront de nouveau affichees.%COLOR_RESET%
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation de l'UAC...%COLOR_RESET%
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v EnableLUA /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v ConsentPromptBehaviorAdmin /t REG_DWORD /d 5 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v PromptOnSecureDesktop /t REG_DWORD /d 1 /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Activation de l'UAC demandee.%COLOR_RESET%
call :FINISH_ACTION "Reglage UAC"
exit /b 0

:DESACTIVER_UAC_SECTION
if not "!SKIP_PAUSE!"=="0" goto :DESACTIVER_UAC_RUN
call :SCREEN_HEADER " CONFIRMATION : DESACTIVER L'UAC"
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Les confirmations administrateur seront supprimees.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Les applications pourront obtenir des droits eleves sans invite.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Windows Defender et SmartScreen ne changent pas.%COLOR_RESET%
echo %COLOR_WHITE%  Le reglage est reversible depuis le menu UAC.%COLOR_RESET%
echo.
call :ASK_IF_INTERACTIVE "%STYLE_BOLD%%COLOR_YELLOW%Desactiver l'UAC ? [O=Desactiver / N=Annuler] : %COLOR_RESET%"
if !errorlevel! NEQ 0 exit /b
:DESACTIVER_UAC_RUN
call :SCREEN_HEADER " DESACTIVATION DE L'UAC"
echo %COLOR_WHITE%  Desactive uniquement le Controle de compte utilisateur.%COLOR_RESET%
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Les applications pourront obtenir des droits eleves%COLOR_RESET%
echo %COLOR_WHITE%sans demander de confirmation.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Effectif apres redemarrage et reversible depuis ce menu.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation de l'UAC...%COLOR_RESET%
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v EnableLUA /t REG_DWORD /d 0 /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Desactivation de l'UAC demandee.%COLOR_RESET%
call :FINISH_ACTION "Reglage UAC"
exit /b 0

:TOGGLE_ANIMATIONS
set "SKIP_PAUSE=0"
call :SCREEN_HEADER " GERER LES ANIMATIONS WINDOWS"
echo %COLOR_WHITE%  Les animations utilisent un peu de processeur et de carte graphique.%COLOR_RESET%
echo %COLOR_WHITE%  Les desactiver peut rendre l'interface plus reactive,%COLOR_RESET%
echo %COLOR_WHITE%  mais moins fluide visuellement.%COLOR_RESET%
echo.
echo %COLOR_YELLOW%[1]%COLOR_RESET% %COLOR_GREEN%Activer les animations Windows : interface standard%COLOR_RESET%
echo %COLOR_YELLOW%[2]%COLOR_RESET% %COLOR_RED%Desactiver les animations Windows : interface plus rapide%COLOR_RESET%
call :SUBMENU_CHOICE "Gestion Windows" "Choisissez une option [1, 2, M] : " 12M
if !errorlevel! EQU 3 goto :MENU_GESTION_WINDOWS
if !errorlevel! EQU 2 (
  call :DESACTIVER_ANIMATIONS_SECTION
  goto :TOGGLE_ANIMATIONS
)
if !errorlevel! EQU 1 (
  call :ACTIVER_ANIMATIONS_SECTION
  goto :TOGGLE_ANIMATIONS
)
goto :TOGGLE_ANIMATIONS

:ACTIVER_ANIMATIONS_SECTION
call :SCREEN_HEADER " ACTIVATION DES ANIMATIONS WINDOWS"
echo %COLOR_WHITE%  Reactive les animations, la transparence et les effets visuels Windows.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation des animations et effets visuels...%COLOR_RESET%

call :REG_BLOCK RBLK_37 && goto :REG_DONE_RBLK_37
REM WINOPT_REG_START RBLK_37
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /f >nul 2>&1
reg add "HKCU\Control Panel\Desktop\WindowMetrics" /v MinAnimate /t REG_SZ /d "1" /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarAnimations /t REG_DWORD /d 1 /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Accessibility\AnimationEffects" /v Enabled /f >nul 2>&1
reg add "HKCU\Control Panel\Desktop" /v MenuShowDelay /t REG_SZ /d "400" /f >nul 2>&1
for %%V in (MenuAnimation TooltipAnimation SelectionFade MenuFade) do reg delete "HKCU\Control Panel\Desktop" /v "%%V" /f >nul 2>&1
for %%V in (AnimateWindow ComboboxAnimation ListBoxSmoothScrolling) do reg delete "HKCU\Control Panel\Desktop" /v "%%V" /f >nul 2>&1
reg delete "HKCU\Control Panel\Desktop" /v UserUIEffects /f >nul 2>&1
REM WINOPT_REG_END RBLK_37
:REG_DONE_RBLK_37
call :SET_UI_ANIMATIONS 1
set "UI_ANIMATIONS_RC=!errorlevel!"
call :REG_BLOCK RBLK_38 && goto :REG_DONE_RBLK_38
REM WINOPT_REG_START RBLK_38
reg add "HKCU\Software\Microsoft\Windows\DWM" /v EnableAeroPeek /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v EnableTransparency /t REG_DWORD /d 1 /f >nul 2>&1

reg add "HKCU\Control Panel\Desktop" /v DragFullWindows /t REG_SZ /d "1" /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ListviewAlphaSelect /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Control Panel\Desktop" /v FontSmoothing /t REG_SZ /d "2" /f >nul 2>&1
reg add "HKCU\Control Panel\Desktop" /v FontSmoothingType /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ListviewShadow /t REG_DWORD /d 1 /f >nul 2>&1
REM WINOPT_REG_END RBLK_38
:REG_DONE_RBLK_38

if "!UI_ANIMATIONS_RC!"=="0" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Animations activees.%COLOR_RESET%
) else (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Animations non modifiees ; autres reglages appliques.%COLOR_RESET%
)
set "UI_ANIMATIONS_RC="
call :FINISH_ACTION "Reglages animations"
exit /b 0

:DESACTIVER_ANIMATIONS_SECTION
if not "!SKIP_PAUSE!"=="0" goto :DESACTIVER_ANIMATIONS_RUN
call :SCREEN_HEADER " CONFIRMATION : DESACTIVER LES ANIMATIONS WINDOWS"
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Animations et transparence seront desactivees.%COLOR_RESET%
echo %COLOR_WHITE%L'interface paraitra moins fluide.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Reglage reversible depuis ce menu.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Une reconnexion peut etre necessaire.%COLOR_RESET%
echo.
call :ASK_IF_INTERACTIVE "%STYLE_BOLD%%COLOR_YELLOW%Desactiver les animations ? [O=Desactiver / N=Annuler] : %COLOR_RESET%"
if !errorlevel! NEQ 0 exit /b
:DESACTIVER_ANIMATIONS_RUN
call :SCREEN_HEADER " DESACTIVATION DES ANIMATIONS WINDOWS"
echo %COLOR_WHITE%  Desactive les animations et effets visuels pour reduire la charge graphique.%COLOR_RESET%
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Interface moins animee et transparence desactivee.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Reversible depuis ce menu ; reconnexion parfois necessaire.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation des animations et effets visuels...%COLOR_RESET%

reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /t REG_DWORD /d 3 /f >nul 2>&1
reg add "HKCU\Control Panel\Desktop\WindowMetrics" /v MinAnimate /t REG_SZ /d "0" /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarAnimations /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Control Panel\Desktop" /v MenuShowDelay /t REG_SZ /d "0" /f >nul 2>&1
call :SET_UI_ANIMATIONS 0
set "UI_ANIMATIONS_RC=!errorlevel!"
call :REG_BLOCK RBLK_39 && goto :REG_DONE_RBLK_39
REM WINOPT_REG_START RBLK_39
reg add "HKCU\Software\Microsoft\Windows\DWM" /v EnableAeroPeek /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v EnableTransparency /t REG_DWORD /d 0 /f >nul 2>&1

reg add "HKCU\Control Panel\Desktop" /v DragFullWindows /t REG_SZ /d "1" /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ListviewAlphaSelect /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Control Panel\Desktop" /v FontSmoothing /t REG_SZ /d "2" /f >nul 2>&1
reg add "HKCU\Control Panel\Desktop" /v FontSmoothingType /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ListviewShadow /t REG_DWORD /d 0 /f >nul 2>&1
REM WINOPT_REG_END RBLK_39
:REG_DONE_RBLK_39

if "!UI_ANIMATIONS_RC!"=="0" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Animations desactivees.%COLOR_RESET%
) else (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Animations non modifiees ; autres reglages appliques.%COLOR_RESET%
)
set "UI_ANIMATIONS_RC="
call :FINISH_ACTION "Reglages animations"
exit /b 0

:SCREEN_HEADER
cls
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo %STYLE_BOLD%%COLOR_WHITE%%~1%COLOR_RESET%
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo.
exit /b 0

:MENU_IA_WIDGETS_RECALL
set "SKIP_PAUSE=0"
call :SCREEN_HEADER " GERER COPILOT, WIDGETS ET RECALL WINDOWS 11"
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Ces fonctions concernent Windows 11.%COLOR_RESET%
echo %COLOR_WHITE%Les reglages sont ignores lorsqu'une fonction est absente.%COLOR_RESET%
echo.
echo %STYLE_BOLD%%COLOR_BLUE%--- COPILOT ---%COLOR_RESET%
echo %COLOR_YELLOW%[1]%COLOR_RESET% %COLOR_GREEN%Activer : Copilot%COLOR_RESET%
echo %COLOR_YELLOW%[2]%COLOR_RESET% %COLOR_RED%Desactiver : Copilot%COLOR_RESET%
echo.
echo %STYLE_BOLD%%COLOR_BLUE%--- WIDGETS ---%COLOR_RESET%
echo %COLOR_YELLOW%[3]%COLOR_RESET% %COLOR_GREEN%Activer : Widgets%COLOR_RESET%
echo %COLOR_YELLOW%[4]%COLOR_RESET% %COLOR_RED%Desactiver : Widgets%COLOR_RESET%
echo.
echo %STYLE_BOLD%%COLOR_BLUE%--- RECALL WINDOWS 11 24H2 ---%COLOR_RESET%
echo %COLOR_YELLOW%[5]%COLOR_RESET% %COLOR_GREEN%Activer : Recall%COLOR_RESET%
echo %COLOR_YELLOW%[6]%COLOR_RESET% %COLOR_RED%Desactiver : Recall%COLOR_RESET%
echo.
echo %STYLE_BOLD%%COLOR_BLUE%--- IA D'EDGE ET DE CHROME ---%COLOR_RESET%
echo %COLOR_YELLOW%[7]%COLOR_RESET% %COLOR_GREEN%Activer : IA des navigateurs%COLOR_RESET%
echo %COLOR_YELLOW%[8]%COLOR_RESET% %COLOR_RED%Desactiver : IA des navigateurs%COLOR_RESET%
echo.
echo %COLOR_YELLOW%[D]%COLOR_RESET% %COLOR_RED%Desactiver Copilot, Widgets et Recall%COLOR_RESET%
call :SUBMENU_CHOICE "Gestion Windows" "Choisissez une option [1-8, D, M] : " 12345678DM
if !errorlevel! EQU 10 goto :MENU_GESTION_WINDOWS
if !errorlevel! EQU 9 goto :MENU_IA_OPTION_8_GATE
if !errorlevel! EQU 8 goto :MENU_IA_NAV_OFF
if !errorlevel! EQU 7 goto :MENU_IA_NAV_ON
if !errorlevel! EQU 6 goto :MENU_IA_OPTION_6_GATE
if !errorlevel! EQU 5 goto :MENU_IA_OPTION_5
if !errorlevel! EQU 4 goto :MENU_IA_OPTION_4_GATE
if !errorlevel! EQU 3 goto :MENU_IA_OPTION_3
if !errorlevel! EQU 2 goto :MENU_IA_OPTION_2_GATE
if !errorlevel! EQU 1 goto :MENU_IA_OPTION_1
goto :MENU_IA_WIDGETS_RECALL

:MENU_IA_NAV_ON
call :SCREEN_HEADER " ACTIVATION DE L'IA D'EDGE ET DE CHROME"
call :CORE_ACTIVER_IA_NAVIGATEURS
if !errorlevel! EQU 0 echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%IA des navigateurs rendue a leurs reglages. Redemarrez-les.%COLOR_RESET%
if !errorlevel! NEQ 0 echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Retrait des strategies IA non confirme.%COLOR_RESET%
call :FINISH_ACTION "IA des navigateurs"
goto :MENU_IA_WIDGETS_RECALL

:MENU_IA_NAV_OFF
call :SCREEN_HEADER " DESACTIVATION DE L'IA D'EDGE ET DE CHROME"
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Gemini, mode IA, aide a l'ecriture et themes IA, pour tous les comptes.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Modeles IA locaux non telecharges ; Chrome efface le sien.%COLOR_RESET%
echo.
call :CORE_DESACTIVER_IA_NAVIGATEURS
if !errorlevel! EQU 0 echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%IA d'Edge et de Chrome coupee. Redemarrez les navigateurs.%COLOR_RESET%
if !errorlevel! NEQ 0 echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Strategies IA des navigateurs non confirmees.%COLOR_RESET%
call :FINISH_ACTION "IA des navigateurs"
goto :MENU_IA_WIDGETS_RECALL

:MENU_IA_OPTION_8_GATE
if not "!SKIP_PAUSE!"=="0" goto :MENU_IA_OPTION_8
cls
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_WHITE%Confirmer la desactivation de Copilot, Widgets et Recall ?%COLOR_RESET%
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Les instantanes Recall deja enregistres seront SUPPRIMES du PC.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Copilot inclut l'IA du Bloc-notes, pour tous les comptes.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Un redemarrage peut etre necessaire.%COLOR_RESET%
echo.
call :ASK_IF_INTERACTIVE "%STYLE_BOLD%%COLOR_YELLOW%Desactiver les trois fonctions ? [O=Desactiver / N=Annuler] : %COLOR_RESET%"
if !errorlevel! NEQ 0 goto :MENU_IA_WIDGETS_RECALL
:MENU_IA_OPTION_8
call :DESACTIVER_IA_SECTION
if !errorlevel! NEQ 0 (
    call :PROMPT_MANUAL_REBOOT
    goto :MENU_IA_WIDGETS_RECALL
)
call :FINISH_ACTION "Toutes les fonctions IA/Widgets"
goto :MENU_IA_WIDGETS_RECALL

:DESACTIVER_IA_SECTION
setlocal EnableDelayedExpansion
call :SCREEN_HEADER " DESACTIVATION DE COPILOT / WIDGETS / RECALL"
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Application des restrictions Copilot, Widgets et Recall.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
set "STEP_ERRORS=0"
call :CORE_DESACTIVER_COPILOT
if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1"
call :CORE_DESACTIVER_WIDGETS
if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1"
call :CORE_DESACTIVER_RECALL
if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1"
set "AI_SECTION_RC=!STEP_ERRORS!"
call :STEP_RESULT "Restrictions Copilot, Widgets et Recall appliquees" "" "Restrictions Copilot, Widgets et Recall partiellement appliquees" "" "Une strategie ou un composant indisponible peut avoir refuse une partie des reglages."
endlocal & exit /b %AI_SECTION_RC%

:MENU_IA_OPTION_6_GATE
if not "!SKIP_PAUSE!"=="0" goto :MENU_IA_OPTION_6
cls
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_WHITE%Voulez-vous vraiment desactiver Recall ?%COLOR_RESET%
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
echo %COLOR_WHITE%Recall peut enregistrer des instantanes de votre activite.%COLOR_RESET%
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Les instantanes deja enregistres seront SUPPRIMES du PC.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Recall pourra etre reactive depuis ce menu.%COLOR_RESET%
echo.
call :ASK_IF_INTERACTIVE "%STYLE_BOLD%%COLOR_YELLOW%Votre choix [O=Desactiver / N=Annuler] : %COLOR_RESET%"
if !errorlevel! NEQ 0 goto :MENU_IA_WIDGETS_RECALL
:MENU_IA_OPTION_6
call :SCREEN_HEADER " DESACTIVATION DE RECALL"
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation de Recall...%COLOR_RESET%
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Suppression des instantanes existants en cours.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
call :CORE_DESACTIVER_RECALL
if !errorlevel! EQU 0 (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Restrictions Recall appliquees.%COLOR_RESET%
) else (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Restrictions Recall non confirmees par relecture.%COLOR_RESET%
)
call :FINISH_ACTION "Reglages Recall"
goto :MENU_IA_WIDGETS_RECALL

:MENU_IA_OPTION_5
call :SCREEN_HEADER " ACTIVATION DE RECALL"
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Recall pourra de nouveau enregistrer des instantanes.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Un redemarrage peut etre necessaire.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
call :CORE_ACTIVER_RECALL
set "AI_ACTION_RC=!errorlevel!"
if "!AI_ACTION_RC!"=="2" (
    set "AI_ACTION_RC="
    echo %COLOR_CYAN%[IGNORE]%COLOR_RESET% %COLOR_WHITE%Recall n'est pas disponible sur cette version ou ce materiel.%COLOR_RESET%
    pause
    goto :MENU_IA_WIDGETS_RECALL
)
if not "!AI_ACTION_RC!"=="0" (
    set "AI_ACTION_RC="
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Recall n'a pas pu etre reactive completement.%COLOR_RESET%
    call :PROMPT_MANUAL_REBOOT
    goto :MENU_IA_WIDGETS_RECALL
)
set "AI_ACTION_RC="
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Activation de Recall terminee.%COLOR_RESET%
call :FINISH_ACTION "Reglages Recall"
goto :MENU_IA_WIDGETS_RECALL

:MENU_IA_OPTION_4_GATE
if not "!SKIP_PAUSE!"=="0" goto :MENU_IA_OPTION_4
cls
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_WHITE%Voulez-vous vraiment desactiver les Widgets ?%COLOR_RESET%
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Desactiver les Widgets retire actualites et meteo.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Reactivable depuis ce menu ; redemarrage parfois necessaire.%COLOR_RESET%
echo.
call :ASK_IF_INTERACTIVE "%STYLE_BOLD%%COLOR_YELLOW%Desactiver les Widgets ? [O=Desactiver / N=Annuler] : %COLOR_RESET%"
if !errorlevel! NEQ 0 goto :MENU_IA_WIDGETS_RECALL
:MENU_IA_OPTION_4
call :SCREEN_HEADER " DESACTIVATION DES WIDGETS"
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation des Widgets dans la barre des taches.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
call :CORE_DESACTIVER_WIDGETS
if !errorlevel! EQU 0 (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Restrictions Widgets appliquees.%COLOR_RESET%
) else (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Strategie Widgets non confirmee par relecture.%COLOR_RESET%
)
call :FINISH_ACTION "Reglages Widgets"
goto :MENU_IA_WIDGETS_RECALL

:MENU_IA_OPTION_3
call :SCREEN_HEADER " ACTIVATION DES WIDGETS"
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Les actualites et la meteo reviendront dans la barre des taches.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
call :CORE_ACTIVER_WIDGETS
if !errorlevel! EQU 0 echo %COLOR_GREEN%[FAIT]%COLOR_RESET% Activation Widgets demandee.
if !errorlevel! NEQ 0 echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Activation Widgets non confirmee.
call :FINISH_ACTION "Reglages Widgets"
goto :MENU_IA_WIDGETS_RECALL

:MENU_IA_OPTION_2_GATE
if not "!SKIP_PAUSE!"=="0" goto :MENU_IA_OPTION_2
cls
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo %COLOR_WHITE%Voulez-vous vraiment desactiver Copilot ?%COLOR_RESET%
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Desactiver Copilot retire ses suggestions et integrations Edge.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Desactive aussi l'IA du Bloc-notes, pour tous les comptes.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Reactivable depuis ce menu ; redemarrage parfois necessaire.%COLOR_RESET%
echo.
call :ASK_IF_INTERACTIVE "%STYLE_BOLD%%COLOR_YELLOW%Desactiver Copilot ? [O=Desactiver / N=Annuler] : %COLOR_RESET%"
if !errorlevel! NEQ 0 goto :MENU_IA_WIDGETS_RECALL
:MENU_IA_OPTION_2
call :SCREEN_HEADER " DESACTIVATION DE COPILOT"
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Desactivation de Copilot et de ses integrations Edge.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
call :CORE_DESACTIVER_COPILOT
if !errorlevel! EQU 0 (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Restrictions Copilot appliquees.%COLOR_RESET%
) else (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Strategie Copilot non confirmee par relecture.%COLOR_RESET%
)
call :FINISH_ACTION "Reglages Copilot"
goto :MENU_IA_WIDGETS_RECALL

:MENU_IA_OPTION_1
call :SCREEN_HEADER " ACTIVATION DE COPILOT"
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Reactiver Copilot restaure son bouton et ses suggestions IA.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Reactive aussi l'IA du Bloc-notes, pour tous les comptes.%COLOR_RESET%
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
call :CORE_ACTIVER_COPILOT
if !errorlevel! EQU 0 echo %COLOR_GREEN%[FAIT]%COLOR_RESET% Activation Copilot legacy demandee. L application moderne est distincte.
if !errorlevel! NEQ 0 echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Activation Copilot non confirmee.
call :FINISH_ACTION "Reglages Copilot"
goto :MENU_IA_WIDGETS_RECALL

:CORE_ACTIVER_COPILOT
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation de Copilot, integrations Edge et IA du Bloc-notes...%COLOR_RESET%
call :DELETE_REG_VALUE_IF_PRESENT "HKCU\Software\Policies\Microsoft\Windows\WindowsCopilot" "TurnOffWindowsCopilot"
call :DELETE_REG_VALUE_IF_PRESENT "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" "TurnOffWindowsCopilot"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ShowCopilotButton /t REG_DWORD /d 1 /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Microsoft\Windows\Shell\Copilot" /v IsCopilotAvailable /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Microsoft\Windows\Shell\Copilot" /v CopilotDisabledReason /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Microsoft\Windows\Shell\Copilot\BingChat" /v IsUserEligible /f >nul 2>&1
for %%V in (HubsSidebarEnabled CopilotPageContext) do (
    call :DELETE_REG_VALUE_IF_PRESENT "HKCU\Software\Policies\Microsoft\Edge" "%%V"
)
for %%V in (HubsSidebarEnabled CopilotPageContext EdgeEntraCopilotPageContext Microsoft365CopilotChatIconEnabled) do (
    call :DELETE_REG_VALUE_IF_PRESENT "HKLM\SOFTWARE\Policies\Microsoft\Edge" "%%V"
)
    call :REMOVE_COPILOT_HOSTS_BLOCK
call :DELETE_REG_VALUE_IF_PRESENT "HKLM\SOFTWARE\Policies\WindowsNotepad" "DisableAIFeatures"
if not "!AIO_MODE!"=="1" ipconfig /flushdns >nul 2>&1
exit /b 0

:CORE_DESACTIVER_COPILOT
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Application des restrictions Copilot, Edge et Bloc-notes...%COLOR_RESET%
call :REG_BLOCK RBLK_40 && goto :REG_DONE_RBLK_40
REM WINOPT_REG_START RBLK_40
reg add "HKCU\Software\Policies\Microsoft\Windows\WindowsCopilot" /v TurnOffWindowsCopilot /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" /v TurnOffWindowsCopilot /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ShowCopilotButton /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\SOFTWARE\Microsoft\Windows\Shell\Copilot" /v IsCopilotAvailable /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\SOFTWARE\Microsoft\Windows\Shell\Copilot" /v CopilotDisabledReason /t REG_SZ /d "FeatureIsDisabled" /f >nul 2>&1
reg add "HKCU\SOFTWARE\Microsoft\Windows\Shell\Copilot\BingChat" /v IsUserEligible /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Policies\Microsoft\Edge" /v "HubsSidebarEnabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Policies\Microsoft\Edge" /v "CopilotPageContext" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "HubsSidebarEnabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "CopilotPageContext" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "EdgeEntraCopilotPageContext" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "Microsoft365CopilotChatIconEnabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\WindowsNotepad" /v "DisableAIFeatures" /t REG_DWORD /d 1 /f >nul 2>&1
REM WINOPT_REG_END RBLK_40
:REG_DONE_RBLK_40
reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" /v TurnOffWindowsCopilot 2>nul | findstr /R /C:"0x1[ ]*$" >nul
if !errorlevel! NEQ 0 exit /b 1
set "WINOPT_PS_ARG1=Microsoft.Copilot"
call :PS_CALL APP_PRESENT
if !errorlevel! EQU 2 (
    echo [AVERTISSEMENT] Application Copilot moderne presente. Retrait explicite : Gestion Windows, Applications, Copilot.
    exit /b 1
)
if !errorlevel! NEQ 0 exit /b 1
if not "!AIO_MODE!"=="1" ipconfig /flushdns >nul 2>&1
exit /b 0

:CORE_DESACTIVER_IA_NAVIGATEURS
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Coupure de l'IA d'Edge et de Chrome...%COLOR_RESET%
call :REG_BLOCK RBLK_41 && goto :REG_DONE_RBLK_41
REM WINOPT_REG_START RBLK_41
for %%V in (EdgeHistoryAISearchEnabled ComposeInlineEnabled NewTabPageBingChatEnabled BuiltInAIAPIsEnabled AIGenThemesEnabled ShareBrowsingHistoryWithCopilotSearchAllowed) do reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v %%V /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v GenAILocalFoundationalModelSettings /t REG_DWORD /d 1 /f >nul 2>&1
for %%V in (GeminiSettings AIModeSettings SearchContentSharingSettings SmartTabSharingSettings ThirdPartyAiChatSettings GenAILocalFoundationalModelSettings) do reg add "HKLM\SOFTWARE\Policies\Google\Chrome" /v %%V /t REG_DWORD /d 1 /f >nul 2>&1
for %%V in (HelpMeWriteSettings TabCompareSettings CreateThemesSettings DevToolsGenAiSettings) do reg add "HKLM\SOFTWARE\Policies\Google\Chrome" /v %%V /t REG_DWORD /d 2 /f >nul 2>&1
REM WINOPT_REG_END RBLK_41
:REG_DONE_RBLK_41
reg query "HKLM\SOFTWARE\Policies\Google\Chrome" /v GeminiSettings 2>nul | findstr /R /C:"REG_DWORD[ ]*0x1[ ]*$" >nul
if errorlevel 1 exit /b 1
reg query "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v GenAILocalFoundationalModelSettings 2>nul | findstr /R /C:"REG_DWORD[ ]*0x1[ ]*$" >nul
if errorlevel 1 exit /b 1
exit /b 0

:CORE_ACTIVER_IA_NAVIGATEURS
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Retour de l'IA d'Edge et de Chrome...%COLOR_RESET%
for %%V in (EdgeHistoryAISearchEnabled ComposeInlineEnabled NewTabPageBingChatEnabled BuiltInAIAPIsEnabled AIGenThemesEnabled ShareBrowsingHistoryWithCopilotSearchAllowed GenAILocalFoundationalModelSettings) do (
    call :DELETE_REG_VALUE_IF_PRESENT "HKLM\SOFTWARE\Policies\Microsoft\Edge" "%%V"
)
for %%V in (GeminiSettings AIModeSettings SearchContentSharingSettings SmartTabSharingSettings ThirdPartyAiChatSettings GenAILocalFoundationalModelSettings HelpMeWriteSettings TabCompareSettings CreateThemesSettings DevToolsGenAiSettings) do (
    call :DELETE_REG_VALUE_IF_PRESENT "HKLM\SOFTWARE\Policies\Google\Chrome" "%%V"
)
reg query "HKLM\SOFTWARE\Policies\Google\Chrome" /v GeminiSettings >nul 2>&1
if not errorlevel 1 exit /b 1
exit /b 0

:CORE_ACTIVER_WIDGETS
set "WIDGETS_ENABLE_RC=0"
call :DELETE_REG_VALUE_IF_PRESENT "HKLM\SOFTWARE\Policies\Microsoft\Dsh" "AllowNewsAndInterests"
reg query "HKLM\SOFTWARE\Policies\Microsoft\Dsh" /v AllowNewsAndInterests >nul 2>&1
if !errorlevel! EQU 0 set "WIDGETS_ENABLE_RC=1"
call :DELETE_REG_VALUE_IF_PRESENT "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Feeds" "EnableFeeds"
reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Feeds" /v EnableFeeds >nul 2>&1
if !errorlevel! EQU 0 set "WIDGETS_ENABLE_RC=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarDa /t REG_DWORD /d 1 /f >nul 2>&1
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarDa 2>nul | findstr /R /C:"REG_DWORD[ ]*0x1[ ]*$" >nul
if !errorlevel! NEQ 0 (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Bouton Widgets non confirme ; verifiez-le dans les Parametres.
    set "WIDGETS_ENABLE_RC=1"
)
if "!WIDGETS_ENABLE_RC!"=="1" echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Widgets actives en partie : strategie ou bouton non confirme.
exit /b !WIDGETS_ENABLE_RC!

:CORE_DESACTIVER_WIDGETS
setlocal EnableDelayedExpansion
set "WIDGETS_BUILD="
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Application des restrictions pour les Widgets...%COLOR_RESET%
for /f "tokens=3" %%B in ('reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v CurrentBuildNumber 2^>nul ^| findstr /i "CurrentBuildNumber"') do set "WIDGETS_BUILD=%%B"
echo !WIDGETS_BUILD!| findstr /R /X "[0-9][0-9]*" >nul
if errorlevel 1 (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Version de Windows illisible ; restrictions Widgets non appliquees.%COLOR_RESET%
    endlocal & exit /b 1
)
set "WIDGETS_POLICY=HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Feeds"
set "WIDGETS_VALUE=EnableFeeds"
if !WIDGETS_BUILD! GEQ 22000 (
    set "WIDGETS_POLICY=HKLM\SOFTWARE\Policies\Microsoft\Dsh"
    set "WIDGETS_VALUE=AllowNewsAndInterests"
)
reg add "!WIDGETS_POLICY!" /v !WIDGETS_VALUE! /t REG_DWORD /d 0 /f >nul
reg query "!WIDGETS_POLICY!" /v !WIDGETS_VALUE! 2>nul | findstr /R /C:"REG_DWORD[ ]*0x0[ ]*$" >nul
if errorlevel 1 (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Strategie Widgets non confirmee : !WIDGETS_POLICY! / !WIDGETS_VALUE! doit etre REG_DWORD 0.%COLOR_RESET%
    endlocal & exit /b 1
)
if !WIDGETS_BUILD! GEQ 22000 (
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarDa /t REG_DWORD /d 0 /f >nul 2>&1
    reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarDa 2>nul | findstr /R /C:"REG_DWORD[ ]*0x0[ ]*$" >nul
    if errorlevel 1 echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Strategie Widgets enregistree ; bouton a verifier dans les Parametres.%COLOR_RESET%
)
endlocal & exit /b 0

:CORE_REGLAGES_RECALL_COMMUNS
call :REG_BLOCK RBLK_42 && goto :REG_DONE_RBLK_42
REM WINOPT_REG_START RBLK_42
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v "TurnOffSavingSnapshots" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v "AllowAIGameFeatures" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v "AllowClickToDo" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v "DisableImageInsights" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v "DisableImageCreator" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v "DisableCocreator" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v "DisableGenerativeFill" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v "SetMaximumStorageSpaceForRecallSnapshots" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v "SetMaximumStorageDurationForRecallSnapshots" /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\systemAIModels" /v "Value" /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userActivityFeedGlobal" /v "Value" /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Speech_OneCore\Settings\VoiceActivation\UserPreferenceForAllApps" /v "AgentActivationEnabled" /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\Shell\ClickToDo" /v "DisableClickToDo" /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\input\Settings" /v "InsightsEnabled" /f >nul 2>&1
REM WINOPT_REG_END RBLK_42
:REG_DONE_RBLK_42
exit /b 0

:CORE_ACTIVER_RECALL
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation de Recall et de ses fonctions associees...%COLOR_RESET%
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v "DisableAIDataAnalysis" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Policies\Microsoft\Windows\WindowsAI" /v "DisableAIDataAnalysis" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v "AllowRecallEnablement" /t REG_DWORD /d 1 /f >nul 2>&1
for %%V in (DisableAgentWorkspaces DisableAgentConnectors DisableRemoteAgentConnectors DisableClickToDo) do (
    call :DELETE_REG_VALUE_IF_PRESENT "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" "%%V"
)
for %%V in (DisableImageCreator DisableCocreator DisableGenerativeFill) do (
    call :DELETE_REG_VALUE_IF_PRESENT "HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\Paint" "%%V"
)
call :CORE_REGLAGES_RECALL_COMMUNS
echo %COLOR_WHITE%Windows retelecharge le composant : comptez 15 minutes ou plus. Laissez la fenetre ouverte.%COLOR_RESET%
powershell -NoProfile -Command "$ProgressPreference='SilentlyContinue'; $f=Get-WindowsOptionalFeature -Online -FeatureName 'Recall' -ErrorAction SilentlyContinue; if($null -eq $f){exit 2}; try { Enable-WindowsOptionalFeature -Online -FeatureName 'Recall' -NoRestart -ErrorAction Stop *>$null; exit 0 } catch { exit 1 }" >nul 2>&1
set "AI_FEATURE_RC=!errorlevel!"
if "!AI_FEATURE_RC!"=="2" (
    set "AI_FEATURE_RC="
    exit /b 2
)
if not "!AI_FEATURE_RC!"=="0" (
    set "AI_FEATURE_RC="
    exit /b 1
)
set "AI_FEATURE_RC="
exit /b 0

:CORE_DESACTIVER_RECALL
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Application des restrictions pour Recall...%COLOR_RESET%
call :REG_BLOCK RBLK_43 && goto :REG_DONE_RBLK_43
REM WINOPT_REG_START RBLK_43
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v "DisableAIDataAnalysis" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v "AllowRecallEnablement" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v "DisableAgentWorkspaces" /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v "DisableAgentConnectors" /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v "DisableRemoteAgentConnectors" /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v "DisableClickToDo" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\Paint" /v "DisableImageCreator" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\Paint" /v "DisableCocreator" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\Paint" /v "DisableGenerativeFill" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Policies\Microsoft\Windows\WindowsAI" /v "DisableAIDataAnalysis" /t REG_DWORD /d 1 /f >nul 2>&1
REM WINOPT_REG_END RBLK_43
:REG_DONE_RBLK_43
call :CORE_REGLAGES_RECALL_COMMUNS
if "!AIO_RECALL_ASYNC!"=="1" (call :PS_AWAIT RECALL RECALL_OFF) else call :PS_CALL RECALL_OFF
if !errorlevel! NEQ 0 echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Strategies actives ; composant Recall conserve.%COLOR_RESET%
reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v "DisableAIDataAnalysis" 2>nul | findstr /R /C:"0x1[ ]*$" >nul
if !errorlevel! NEQ 0 exit /b 1
exit /b 0

:DESINSTALLER_ONEDRIVE
call :SCREEN_HEADER " DESINSTALLATION COMPLETE DE ONEDRIVE"
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%OneDrive et son dossier utilisateur seront supprimes.%COLOR_RESET%
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Les fichiers locaux non synchronises peuvent etre perdus.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Sauvegardez vos fichiers importants avant de continuer.%COLOR_RESET%
echo.
call :AZCHOICE ON "%STYLE_BOLD%%COLOR_YELLOW%Desinstaller completement OneDrive ? [O=Desinstaller / N=Annuler] : %COLOR_RESET%"
if !errorlevel! NEQ 1 goto :MENU_GESTION_WINDOWS

call :SCREEN_HEADER " EXECUTION DESINSTALLATION COMPLETE DE ONEDRIVE"
echo %COLOR_WHITE%Progression : arret, deconnexion, desinstallation, nettoyage registre,%COLOR_RESET%
echo %COLOR_WHITE%taches planifiees, dossiers restants et raccourcis.%COLOR_RESET%
echo.

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Etape 1 sur 7 : arret des processus OneDrive et sync Office...%COLOR_RESET%
set "WINOPT_PS_ARG1=OneDrive;OneDriveSetup;FileCoAuth;FileSyncHelper;OneDriveStandaloneUpdater;explorer"
call :PS_CALL STOP_PROCESS
start "" explorer.exe >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Processus OneDrive arretes.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Etape 2 sur 7 : deconnexion des comptes OneDrive...%COLOR_RESET%
reg delete "HKCU\SOFTWARE\Microsoft\OneDrive\Accounts" /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Comptes OneDrive deconnectes.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Etape 3 sur 7 : execution du desinstalleur OneDrive...%COLOR_RESET%
set "ONEDRIVE_UNINSTALLER="
if exist "%SYSTEMROOT%\SysWOW64\OneDriveSetup.exe" (
    set "ONEDRIVE_UNINSTALLER=%SYSTEMROOT%\SysWOW64\OneDriveSetup.exe"
) else if exist "%SYSTEMROOT%\System32\OneDriveSetup.exe" (
    set "ONEDRIVE_UNINSTALLER=%SYSTEMROOT%\System32\OneDriveSetup.exe"
)
if defined ONEDRIVE_UNINSTALLER (
    "!ONEDRIVE_UNINSTALLER!" /uninstall >nul 2>&1
    if !errorlevel! EQU 0 (
        echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Desinstalleur OneDrive execute.%COLOR_RESET%
    ) else (
        echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Le desinstalleur OneDrive a retourne une erreur ; le nettoyage continue.%COLOR_RESET%
    )
) else (
    echo %COLOR_CYAN%[IGNORE]%COLOR_RESET% %COLOR_WHITE%Desinstalleur OneDrive absent ; le nettoyage continue.%COLOR_RESET%
)
set "ONEDRIVE_UNINSTALLER="

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Etape 4 sur 7 : nettoyage des reglages OneDrive...%COLOR_RESET%
call :REG_BLOCK RBLK_44 && goto :REG_DONE_RBLK_44
REM WINOPT_REG_START RBLK_44
reg delete "HKEY_CLASSES_ROOT\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}" /f >nul 2>&1
reg delete "HKEY_CLASSES_ROOT\Wow6432Node\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}" /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Microsoft\OneDrive" /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Microsoft\SkyDrive" /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Classes\OneDrive" /f >nul 2>&1
reg delete "HKCU\Environment" /v OneDrive /f >nul 2>&1
reg delete "HKCU\Environment" /v OneDriveConsumer /f >nul 2>&1
reg delete "HKCU\Environment" /v OneDriveCommercial /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v OneDriveSetup /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v OneDrive /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\OneDrive" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Wow6432Node\Microsoft\OneDrive" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" /v "OneDrive" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Run" /v "OneDrive" /f >nul 2>&1
REM WINOPT_REG_END RBLK_44
:REG_DONE_RBLK_44
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Cles OneDrive nettoyees.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Etape 5 sur 7 : suppression des taches planifiees OneDrive...%COLOR_RESET%
call :PS_CALL ONEDRIVE_TASKS
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Taches planifiees OneDrive supprimees.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Etape 6 sur 7 : nettoyage des dossiers OneDrive restants...%COLOR_RESET%
if exist "%AppData%\Microsoft\OneDrive" rd "%AppData%\Microsoft\OneDrive" /q /s >nul 2>&1
if exist "%SystemDrive%\OneDriveTemp" rd "%SystemDrive%\OneDriveTemp" /q /s >nul 2>&1
for /d %%C in ("%Temp%\OneDrive*") do rd "%%C" /q /s >nul 2>&1
set "ONEDRIVE_KFM_PROTECTED=0"
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders" 2>nul | findstr /i "OneDrive" >nul 2>&1 && set "ONEDRIVE_KFM_PROTECTED=1"
if "%ONEDRIVE_KFM_PROTECTED%"=="1" (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Un dossier utilisateur ^(Bureau, Documents, Images...^) est DANS le dossier OneDrive.%COLOR_RESET%
    echo %COLOR_WHITE%   Ce dossier n'est donc PAS supprime : vos fichiers y sont encore.%COLOR_RESET%
    echo %COLOR_WHITE%   Desactivez d'abord 'Sauvegarde des dossiers Bureau, Documents et Images'%COLOR_RESET%
    echo %COLOR_WHITE%   Parametres ^> Comptes ^> Sauvegarde et synchronisation, puis relancez.%COLOR_RESET%
) else if exist "%USERPROFILE%\OneDrive" (
    call :TAKEOWN_RECURSIF "%USERPROFILE%\OneDrive"
    rd "%USERPROFILE%\OneDrive" /s /q >nul 2>&1
)
set "ONEDRIVE_KFM_PROTECTED="
if exist "%LOCALAPPDATA%\Microsoft\OneDrive" (
    call :TAKEOWN_RECURSIF "%LOCALAPPDATA%\Microsoft\OneDrive"
    rd "%LOCALAPPDATA%\Microsoft\OneDrive" /s /q >nul 2>&1
)
if exist "%PROGRAMDATA%\Microsoft OneDrive" (
    call :TAKEOWN_RECURSIF "%PROGRAMDATA%\Microsoft OneDrive"
    rd "%PROGRAMDATA%\Microsoft OneDrive" /s /q >nul 2>&1
)
if exist "%SystemDrive%\OneDriveTemp" (
    call :TAKEOWN_RECURSIF "%SystemDrive%\OneDriveTemp"
    rd "%SystemDrive%\OneDriveTemp" /s /q >nul 2>&1
)
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Dossiers OneDrive restants nettoyes.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Etape 7 sur 7 : suppression des raccourcis OneDrive...%COLOR_RESET%
del "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Microsoft OneDrive.lnk" /f /q >nul 2>&1
del "%APPDATA%\Microsoft\Windows\Start Menu\Programs\OneDrive.lnk" /f /q >nul 2>&1
del "%UserProfile%\Links\OneDrive.lnk" /f /q >nul 2>&1
del "%UserProfile%\Desktop\OneDrive.lnk" /f /q >nul 2>&1
del "%ALLUSERSPROFILE%\Microsoft\Windows\Start Menu\Programs\OneDrive.lnk" /f /q >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Raccourcis OneDrive supprimes.%COLOR_RESET%

set "ONEDRIVE_REMOVE_OK=1"
if exist "%LOCALAPPDATA%\Microsoft\OneDrive\OneDrive.exe" set "ONEDRIVE_REMOVE_OK=0"
if exist "%ProgramFiles%\Microsoft OneDrive\OneDrive.exe" set "ONEDRIVE_REMOVE_OK=0"
if defined ProgramFiles(x86) if exist "%ProgramFiles(x86)%\Microsoft OneDrive\OneDrive.exe" set "ONEDRIVE_REMOVE_OK=0"
if exist "%USERPROFILE%\OneDrive" set "ONEDRIVE_REMOVE_OK=0"
if "!ONEDRIVE_REMOVE_OK!"=="1" (
    echo %COLOR_GREEN%[OK]%COLOR_RESET% %COLOR_WHITE%Verification : OneDrive et son dossier utilisateur ne sont plus presents.%COLOR_RESET%
    call :FINISH_ACTION "OneDrive"
) else (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Verification : OneDrive est encore partiellement present.%COLOR_RESET%
    if not "!SKIP_PAUSE!"=="1" echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Un redemarrage peut liberer les fichiers encore verrouilles.%COLOR_RESET%
    call :PROMPT_MANUAL_REBOOT
)
set "ONEDRIVE_REMOVE_OK="
goto :MENU_GESTION_WINDOWS

:DESINSTALLER_EDGE
call :SCREEN_HEADER " DESINSTALLATION COMPLETE DE MICROSOFT EDGE"

echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Recherche, Widgets, Meteo et certaines applis web%COLOR_RESET%
echo %COLOR_WHITE%peuvent avoir besoin de Microsoft Edge.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Windows Update peut reinstaller Edge.%COLOR_RESET%
echo.
call :AZCHOICE ON "%STYLE_BOLD%%COLOR_YELLOW%Desinstaller completement Microsoft Edge ? [O=Desinstaller / N=Annuler] : %COLOR_RESET%"
if !errorlevel! NEQ 1 goto :MENU_GESTION_WINDOWS
echo.
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo %STYLE_BOLD%%COLOR_WHITE% SUPPRESSION DES DONNEES UTILISATEUR%COLOR_RESET%
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo.

echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%La suppression efface toutes les donnees locales du profil.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%En les conservant, elles resteront disponibles apres reinstallation.%COLOR_RESET%
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Historique, cookies, favoris et mots de passe seront perdus.%COLOR_RESET%
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Les extensions et leurs reglages seront aussi supprimes.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Exportez les favoris et mots de passe avant de continuer.%COLOR_RESET%
echo.
echo %COLOR_WHITE%Confirmer la suppression des donnees utilisateur Edge ?%COLOR_RESET%
echo %COLOR_WHITE%- Historique de navigation%COLOR_RESET%
echo %COLOR_WHITE%- Cookies et donnees de sites%COLOR_RESET%
echo %COLOR_WHITE%- Favoris/Signets%COLOR_RESET%
echo %COLOR_WHITE%- Mots de passe sauvegardes%COLOR_RESET%
echo %COLOR_WHITE%- Extensions et themes%COLOR_RESET%
echo %COLOR_WHITE%- Parametres et preferences%COLOR_RESET%
echo.
call :AZCHOICE ON "%STYLE_BOLD%%COLOR_YELLOW%[O] OUI : Supprimer les donnees Edge   [N] NON : Conserver les donnees : %COLOR_RESET%"
if !errorlevel! NEQ 1 (
    set "SUPPR_DATA=0"
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Donnees Edge conservees pour une reinstallation.%COLOR_RESET%
) else (
    set "SUPPR_DATA=1"
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Donnees Edge supprimees sans restauration automatique.%COLOR_RESET%
)

call :SCREEN_HEADER " EXECUTION DESINSTALLATION COMPLETE DE MICROSOFT EDGE"
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Arret, desinstallation et nettoyage de Microsoft Edge...%COLOR_RESET%
echo.

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Etape 1 sur 12 : arret des processus Edge...%COLOR_RESET%
taskkill /f /im msedge.exe >nul 2>&1
taskkill /f /im MicrosoftEdgeUpdate.exe >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Processus Edge arretes.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Etape 2 sur 12 : suppression de l'icone Edge...%COLOR_RESET%
del "%APPDATA%\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar\Microsoft Edge.lnk" /f /q >nul 2>&1
if not exist "%APPDATA%\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar" goto :EDGE_SKIP_TASKBAR_LINKS
call :REMOVE_EDGE_TASKBAR_LINKS
:EDGE_SKIP_TASKBAR_LINKS
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Raccourci Edge de la barre des taches supprime.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Etape 3 sur 12 : execution du desinstalleur Edge...%COLOR_RESET%
set "EDGE_UNINSTALLER_FOUND=0"
if exist "%ProgramFiles%\Microsoft\Edge\Application" call :RUN_EDGE_UNINSTALLER "%ProgramFiles%\Microsoft\Edge\Application"
if defined ProgramFiles(x86) if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application" call :RUN_EDGE_UNINSTALLER "%ProgramFiles(x86)%\Microsoft\Edge\Application"
if "!EDGE_UNINSTALLER_FOUND!"=="1" (
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Desinstalleur Edge officiel lance ; suppression en cours.%COLOR_RESET%
) else (
    echo %COLOR_CYAN%[IGNORE]%COLOR_RESET% %COLOR_WHITE%Pas de desinstalleur Edge officiel ; nettoyage force.%COLOR_RESET%
)
set "EDGE_UNINSTALLER_FOUND="

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Etape 4 sur 12 : nettoyage des dossiers programme Edge...%COLOR_RESET%
rd "%ProgramFiles%\Microsoft\Edge" /s /q >nul 2>&1
if defined ProgramFiles(x86) rd "%ProgramFiles(x86)%\Microsoft\Edge" /s /q >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Dossiers programme Edge supprimes.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Etape 5 sur 12 : nettoyage des reglages Edge...%COLOR_RESET%
reg delete "HKLM\SOFTWARE\Microsoft\Edge" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Wow6432Node\Microsoft\Edge" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Microsoft Edge" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Microsoft Edge" /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Cles de registre Edge nettoyees.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Etape 6 sur 12 : traitement des donnees utilisateur...%COLOR_RESET%
if "%SUPPR_DATA%"=="1" (
    if exist "%LOCALAPPDATA%\Microsoft\Edge" rd "%LOCALAPPDATA%\Microsoft\Edge" /s /q >nul 2>&1
    if exist "%APPDATA%\Microsoft\Edge" rd "%APPDATA%\Microsoft\Edge" /s /q >nul 2>&1
    reg delete "HKEY_CURRENT_USER\Software\Microsoft\Edge" /f >nul 2>&1
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Donnees utilisateur Edge supprimees.%COLOR_RESET%
) else (
    reg delete "HKEY_CURRENT_USER\Software\Microsoft\Edge\BrowserSwitcher" /f >nul 2>&1
    reg delete "HKEY_CURRENT_USER\Software\Microsoft\Edge\PreferenceMACs" /f >nul 2>&1
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Donnees utilisateur Edge conservees.%COLOR_RESET%
)

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Etape 7 sur 12 : nettoyage des donnees systeme partagees...%COLOR_RESET%
rd "%PROGRAMDATA%\Microsoft\Edge" /s /q >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Donnees systeme communes nettoyees%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Etape 8 sur 12 : suppression des raccourcis Edge...%COLOR_RESET%
del "%USERPROFILE%\Desktop\Microsoft Edge.lnk" /f /q >nul 2>&1
del "%ALLUSERSPROFILE%\Desktop\Microsoft Edge.lnk" /f /q >nul 2>&1
del "%PUBLIC%\Desktop\Microsoft Edge.lnk" /f /q >nul 2>&1
del "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Microsoft Edge.lnk" /f /q >nul 2>&1
del "%ALLUSERSPROFILE%\Microsoft\Windows\Start Menu\Programs\Microsoft Edge.lnk" /f /q >nul 2>&1
del "%ProgramData%\Microsoft\Windows\Start Menu\Programs\Microsoft Edge.lnk" /f /q >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Raccourcis Edge supprimes.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Etape 9 sur 12 : suppression des associations Edge...%COLOR_RESET%
reg delete "HKLM\SOFTWARE\Classes\MSEdgeHTM" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Classes\MSEdgePDF" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Classes\Applications\msedge.exe" /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Associations de fichiers Edge supprimees.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Etape 10 sur 12 : nettoyage de l'index de recherche...%COLOR_RESET%
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe" /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ApplicationAssociationToasts" /v "MSEdgeHTM_http" /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ApplicationAssociationToasts" /v "MSEdgeHTM_https" /f >nul 2>&1
rd "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Microsoft Edge" /s /q >nul 2>&1
rd "%ProgramData%\Microsoft\Windows\Start Menu\Programs\Microsoft Edge" /s /q >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Index de recherche et menu demarrer nettoyes.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Etape 11 sur 12 : nettoyage des caches Edge...%COLOR_RESET%
set "WINOPT_PS_ARG1=explorer"
call :PS_CALL STOP_PROCESS
del "%LOCALAPPDATA%\IconCache.db" /f /q >nul 2>&1
del "%LOCALAPPDATA%\Microsoft\Windows\Explorer\iconcache*.db" /f /q >nul 2>&1
if defined ProgramFiles(x86) reg delete "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\MuiCache" /v "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe.FriendlyAppName" /f >nul 2>&1
reg delete "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\MuiCache" /v "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe.FriendlyAppName" /f >nul 2>&1
start "" explorer.exe >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Caches d'icones nettoyes, Explorer relance.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Etape 12 sur 12 : blocage des reinstallations automatiques...%COLOR_RESET%
reg add "HKLM\SOFTWARE\Policies\Microsoft\EdgeUpdate" /v "InstallDefault" /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\EdgeUpdate" /v "Install{56EB18F8-B008-4CBD-B6D2-8C97FE7E9062}" /t REG_DWORD /d 0 /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\EdgeUpdate" /v "DoNotUpdateToEdgeWithChromium" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\MicrosoftEdge\Main" /v "PreventFirstRunPage" /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Strategie anti-reinstallation Edge appliquee si prise en charge.%COLOR_RESET%
call :PS_CALL EDGE_PACKAGE
if !errorlevel! EQU 0 (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Paquet systeme Edge retire.%COLOR_RESET%
) else (
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Windows garde le paquet systeme Edge ; il pourra ramener Edge.%COLOR_RESET%
)

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Verification finale de la desinstallation...%COLOR_RESET%
set "EDGE_REMOVE_OK=1"
if exist "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe" set "EDGE_REMOVE_OK=0"
if defined ProgramFiles(x86) if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" set "EDGE_REMOVE_OK=0"

echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
if "!EDGE_REMOVE_OK!"=="1" (
    echo  %COLOR_GREEN%[OK]%COLOR_RESET% %COLOR_WHITE%Verification : Microsoft Edge n'est plus installe.%COLOR_RESET%
) else (
    echo  %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Verification : desinstallation Edge incomplete.%COLOR_RESET%
)
if "%SUPPR_DATA%"=="0" (
    echo  %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Favoris, mots de passe et historique Edge ont ete preserves.%COLOR_RESET%
)
echo  %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%L'icone Edge a ete retiree de la barre des taches.%COLOR_RESET%
set "SUPPR_DATA="
if "!EDGE_REMOVE_OK!"=="1" (
    call :FINISH_ACTION "Microsoft Edge"
) else (
    if not "!SKIP_PAUSE!"=="1" echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Un redemarrage peut liberer les fichiers encore verrouilles.%COLOR_RESET%
    call :PROMPT_MANUAL_REBOOT
)
set "EDGE_REMOVE_OK="
goto :MENU_GESTION_WINDOWS

:OUTIL_ACTIVATION
call :SCREEN_HEADER " OUTIL D'ACTIVATION WINDOWS ET OFFICE MAS"

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Outil d'activation lance ; suivez les instructions.%COLOR_RESET%
call :RUN_REMOTE_PS "https://get.activated.win"
if !errorlevel! EQU 0 (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Outil d'activation termine.%COLOR_RESET%
) else (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Impossible de telecharger ou d'executer l'outil d'activation.%COLOR_RESET%
)
pause
goto :MENU_PRINCIPAL

:OUTIL_CHRIS_TITUS
call :SCREEN_HEADER " OUTIL CHRIS TITUS TECH WINUTIL"

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Lancement de l'outil Chris Titus Tech...%COLOR_RESET%
echo %COLOR_WHITE%Suivez les instructions affichees dans sa fenetre.%COLOR_RESET%
call :RUN_REMOTE_PS "https://github.com/ChrisTitusTech/winutil/releases/latest/download/winutil.ps1"
if !errorlevel! EQU 0 (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Outil Chris Titus Tech termine.%COLOR_RESET%
) else (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Impossible de telecharger ou d'executer WinUtil.%COLOR_RESET%
)
pause
goto :MENU_PRINCIPAL

:CREER_POINT_RESTAURATION
call :SCREEN_HEADER " CREATION D'UN POINT DE RESTAURATION"

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation de la restauration systeme si necessaire...%COLOR_RESET%
call :PS_CALL RESTORE_ENABLE
if !errorlevel! EQU 0 (
    echo %COLOR_GREEN%[OK]%COLOR_RESET% %COLOR_WHITE%Verification : restauration systeme disponible sur %SystemDrive%.%COLOR_RESET%
) else (
    echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Restauration systeme non confirmee ; point tente quand meme.%COLOR_RESET%
)
echo.
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Creation d'un point de restauration en cours...%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%La creation peut prendre jusqu'a 60 secondes.%COLOR_RESET%
echo.

set "RP_TIMESTAMP="
call :PS_CALL RESTORE_POINT
if !errorlevel! EQU 0 set /p RP_TIMESTAMP=<"%WINOPT_PS_DIR%\out.txt"
if defined RP_TIMESTAMP (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Point de restauration cree avec succes.%COLOR_RESET%
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Nom : Optimizations_%RP_TIMESTAMP%%COLOR_RESET%
) else (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Echec de la creation du point de restauration.%COLOR_RESET%
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Verifiez la restauration systeme, l'espace disque%COLOR_RESET%
    echo %COLOR_WHITE%et les strategies de groupe.%COLOR_RESET%
)
set "RP_TIMESTAMP="
pause
goto :MENU_PRINCIPAL

:NETTOYAGE_AVANCE_WINDOWS
call :SCREEN_HEADER " NETTOYAGE AVANCE WINDOWS"

set "SPACE_BEFORE_MB="
set "WINOPT_PS_ARG1="
call :PS_CALL FREE_SPACE
if !errorlevel! EQU 0 set /p SPACE_BEFORE_MB=<"%WINOPT_PS_DIR%\out.txt"
if defined SPACE_BEFORE_MB (
    set "SPACE_MEASURE_OK=1"
) else (
    set "SPACE_MEASURE_OK=0"
    set "SPACE_BEFORE_MB=0"
)

echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Fichiers temporaires, caches et corbeille seront supprimes.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Documents, Images, Videos et donnees de recuperation sont conserves.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Windows.old fera l'objet d'une confirmation separee.%COLOR_RESET%
echo.
call :AZCHOICE ON "%COLOR_YELLOW%Lancer ce nettoyage maintenant ? [O=Lancer / N=Annuler] : %COLOR_RESET%"
if !errorlevel! NEQ 1 goto :MENU_PRINCIPAL

call :SCREEN_HEADER " NETTOYAGE AVANCE WINDOWS"

set /a "CLEAN_TOTAL=26"
set /a "CLEAN_STEP=0"
set /a "CLEAN_WARNINGS=0"

call :PS_ASYNC SERVICES CLEAN_STOP

call :CLEAN_PROGRESS "Fichiers temporaires utilisateur"
call :CLEAN_TEMP "%TEMP%"

call :CLEAN_PROGRESS "Fichiers temporaires Windows"
if /i not "%TEMP%"=="%SystemRoot%\Temp" call :CLEAN_TEMP "%SystemRoot%\Temp"
if exist "%SystemRoot%\Servicing\LC\*.tmp" del /s /q /f "%SystemRoot%\Servicing\LC\*.tmp" >nul 2>&1

call :CLEAN_PROGRESS "Logs systeme"
del /s /q /f "%SystemRoot%\Logs\*.log" >nul 2>&1
del /s /q /f "%SystemRoot%\System32\LogFiles\*.log" >nul 2>&1
del /s /q /f "%SystemRoot%\Panther\*.log" >nul 2>&1

call :CLEAN_PROGRESS "Fichiers de crash et dumps"
del /s /q /f "%SystemRoot%\Minidump\*.*" >nul 2>&1
del /q /f "%SystemRoot%\*.dmp" >nul 2>&1
del /s /q /f "%SystemRoot%\LiveKernelReports\*.dmp" >nul 2>&1
del /s /q /f "%SystemRoot%\System32\Sysdata\*.dmp" >nul 2>&1
del /s /q /f "%LOCALAPPDATA%\CrashDumps\*.*" >nul 2>&1

call :CLEAN_PROGRESS "Rapports d'erreurs et Telemetrie"
for %%D in (ReportArchive ReportQueue Temp) do if exist "%ProgramData%\Microsoft\Windows\WER\%%D" rd /s /q "%ProgramData%\Microsoft\Windows\WER\%%D" >nul 2>&1
for %%D in (ReportArchive ReportQueue Temp) do if exist "%LOCALAPPDATA%\Microsoft\Windows\WER\%%D" rd /s /q "%LOCALAPPDATA%\Microsoft\Windows\WER\%%D" >nul 2>&1

call :CLEAN_PROGRESS "Cache Windows Update et Delivery Optimization"
call :PS_AWAIT SERVICES CLEAN_STOP
if defined WINOPT_PS_PIPE call :PS_CALL CLEAN_STOP
rd /s /q "%SystemRoot%\SoftwareDistribution\Download" >nul 2>&1
md "%SystemRoot%\SoftwareDistribution\Download" >nul 2>&1
if exist "%ProgramData%\Microsoft\Windows\DeliveryOptimization\Cache" (
    rd /s /q "%ProgramData%\Microsoft\Windows\DeliveryOptimization\Cache" >nul 2>&1
    md "%ProgramData%\Microsoft\Windows\DeliveryOptimization\Cache" >nul 2>&1
)

call :CLEAN_PROGRESS "Cache de polices"
del /s /q /f "%SystemRoot%\ServiceProfiles\LocalService\AppData\Local\FontCache\*.*" >nul 2>&1
del /q /f "%SystemRoot%\System32\FNTCACHE.DAT" >nul 2>&1

call :CLEAN_PROGRESS "Optimisation indexation recherche"
if exist "%ProgramData%\Microsoft\Search\Data\Applications\Windows\*.log" del /s /q /f "%ProgramData%\Microsoft\Search\Data\Applications\Windows\*.log" >nul 2>&1
call :PS_ASYNC SERVICES CLEAN_START

call :CLEAN_PROGRESS "Anciennes installations Windows"
if exist "%SystemDrive%\Windows.old" (
    echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Supprimer Windows.old efface l'ancienne installation.%COLOR_RESET%
    call :ASK_IF_INTERACTIVE "[O] OUI : Supprimer Windows.old   [N] NON : Conserver Windows.old : "
    if !errorlevel! EQU 0 (
        call :TAKEOWN_RECURSIF "%SystemDrive%\Windows.old"
        rd /s /q "%SystemDrive%\Windows.old" >nul 2>&1
    ) else (
        echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Windows.old est conserve et peut servir a la recuperation.%COLOR_RESET%
    )
)

call :PS_ASYNC CLEANMGR CLEAN_MANAGER

call :CLEAN_PROGRESS "Corbeille"
call :PS_CALL CLEAN_BIN

call :CLEAN_PROGRESS "Journaux composants Windows"
del /s /q /f "%SystemRoot%\Logs\CBS\*.log" >nul 2>&1
del /s /q /f "%SystemRoot%\Logs\CBS\*.cab" >nul 2>&1
del /s /q /f "%SystemRoot%\Logs\DISM\*.log" >nul 2>&1
del /s /q /f "%SystemRoot%\Logs\DISM\*.cab" >nul 2>&1

call :CLEAN_PROGRESS "Cache Windows Store et applications"
call :PS_CALL CLEAN_APPS

call :CLEAN_PROGRESS "Cache DNS"
ipconfig /flushdns >nul 2>&1

call :CLEAN_PROGRESS "Journaux Event Viewer archives"
del /q /f "%SystemRoot%\System32\winevt\Logs\Archive-*.evtx" >nul 2>&1

call :CLEAN_PROGRESS "TRIM du disque systeme"
defrag %SystemDrive% /L /H >nul 2>&1

call :CLEAN_PROGRESS "Profil systeme et caches Internet"
del /s /q /f "%SystemRoot%\System32\config\systemprofile\AppData\Local\*.tmp" >nul 2>&1
del /s /q /f "%SystemRoot%\System32\config\systemprofile\AppData\Local\Microsoft\Windows\INetCache\*.*" >nul 2>&1
del /s /q /f "%SystemRoot%\System32\config\systemprofile\AppData\LocalLow\*.tmp" >nul 2>&1

call :CLEAN_PROGRESS "Widgets, Copilot, Recall"
if exist "%LOCALAPPDATA%\Packages\MicrosoftWindows.Client.CBS_cw5n1h2txyewy\AC\INetCache" rd /s /q "%LOCALAPPDATA%\Packages\MicrosoftWindows.Client.CBS_cw5n1h2txyewy\AC\INetCache" >nul 2>&1
if exist "%LOCALAPPDATA%\Packages\MicrosoftWindows.Client.CBS_cw5n1h2txyewy\LocalCache" rd /s /q "%LOCALAPPDATA%\Packages\MicrosoftWindows.Client.CBS_cw5n1h2txyewy\LocalCache" >nul 2>&1
if exist "%LOCALAPPDATA%\Packages\MicrosoftWindows.Client.WebExperience_cw5n1h2txyewy\AC\INetCache" rd /s /q "%LOCALAPPDATA%\Packages\MicrosoftWindows.Client.WebExperience_cw5n1h2txyewy\AC\INetCache" >nul 2>&1
if exist "%LOCALAPPDATA%\Packages\MicrosoftWindows.Client.WebExperience_cw5n1h2txyewy\LocalCache" rd /s /q "%LOCALAPPDATA%\Packages\MicrosoftWindows.Client.WebExperience_cw5n1h2txyewy\LocalCache" >nul 2>&1
if exist "%LOCALAPPDATA%\Packages\Microsoft.Windows.Copilot_*\AC\INetCache" for /d %%d in ("%LOCALAPPDATA%\Packages\Microsoft.Windows.Copilot_*") do (
    if exist "%%d\AC\INetCache" rd /s /q "%%d\AC\INetCache" >nul 2>&1
    if exist "%%d\LocalCache" rd /s /q "%%d\LocalCache" >nul 2>&1
)
if exist "%LOCALAPPDATA%\Packages\Microsoft.Windows.AI.Explorer_*\AC\Temp" for /d %%d in ("%LOCALAPPDATA%\Packages\Microsoft.Windows.AI.Explorer_*") do (
    if exist "%%d\AC\Temp" rd /s /q "%%d\AC\Temp" >nul 2>&1
)

call :CLEAN_PROGRESS "Logs notifications"
if exist "%LOCALAPPDATA%\Microsoft\Windows\Notifications" (
    del /s /q /f "%LOCALAPPDATA%\Microsoft\Windows\Notifications\*.log" >nul 2>&1
)

call :CLEAN_PROGRESS "Logs OneDrive"
if exist "%LOCALAPPDATA%\Microsoft\OneDrive\logs" rd /s /q "%LOCALAPPDATA%\Microsoft\OneDrive\logs" >nul 2>&1
if exist "%LOCALAPPDATA%\Microsoft\OneDrive\setup\logs" rd /s /q "%LOCALAPPDATA%\Microsoft\OneDrive\setup\logs" >nul 2>&1
if exist "%LOCALAPPDATA%\Microsoft\OneDrive\setup\*.log" del /s /q /f "%LOCALAPPDATA%\Microsoft\OneDrive\setup\*.log" >nul 2>&1
if exist "%LOCALAPPDATA%\Microsoft\OneDrive\setup\*.tmp" del /q /f "%LOCALAPPDATA%\Microsoft\OneDrive\setup\*.tmp" >nul 2>&1
if exist "%LOCALAPPDATA%\Microsoft\OneDrive\*.tmp" del /s /q /f "%LOCALAPPDATA%\Microsoft\OneDrive\*.tmp" >nul 2>&1

call :CLEAN_PROGRESS "Logs support Defender"
if exist "%ProgramData%\Microsoft\Windows Defender\Support\*.log" del /s /q /f "%ProgramData%\Microsoft\Windows Defender\Support\*.log" >nul 2>&1
if exist "%ProgramData%\Microsoft\Windows Defender\Support\*.cab" del /s /q /f "%ProgramData%\Microsoft\Windows Defender\Support\*.cab" >nul 2>&1
if exist "%ProgramData%\Microsoft\Windows Defender\Support\*.tmp" del /s /q /f "%ProgramData%\Microsoft\Windows Defender\Support\*.tmp" >nul 2>&1
if exist "%ProgramData%\Microsoft\Windows Defender\Scans\*.tmp" del /s /q /f "%ProgramData%\Microsoft\Windows Defender\Scans\*.tmp" >nul 2>&1

call :CLEAN_PROGRESS "Cache Bureau a distance RDP"
if exist "%LOCALAPPDATA%\Microsoft\TerminalServerClient\Cache" rd /s /q "%LOCALAPPDATA%\Microsoft\TerminalServerClient\Cache" >nul 2>&1
if exist "%LOCALAPPDATA%\Microsoft\Remote Desktop Connection Manager\*.tmp" del /s /q /f "%LOCALAPPDATA%\Microsoft\Remote Desktop Connection Manager\*.tmp" >nul 2>&1

call :CLEAN_PROGRESS "Temporaires Office"
if exist "%LOCALAPPDATA%\Microsoft\Office\*.tmp" del /s /q /f "%LOCALAPPDATA%\Microsoft\Office\*.tmp" >nul 2>&1
if exist "%TEMP%\Microsoft\Office\*.tmp" del /s /q /f "%TEMP%\Microsoft\Office\*.tmp" >nul 2>&1

call :CLEAN_PROGRESS "Cache npm"
call :PS_CALL CLEAN_NPM

call :CLEAN_PROGRESS "Nettoyage Windows"
call :PS_AWAIT CLEANMGR CLEAN_MANAGER
set "CLEANMGR_RC=!errorlevel!"
if "!CLEANMGR_RC!"=="3" (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Pas d'identifiant cleanmgr libre ; etape ignoree, sans ecraser.%COLOR_RESET%
) else if not "!CLEANMGR_RC!"=="0" (
    set /a "CLEAN_WARNINGS+=1"
    echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%L'outil Windows n'a pas termine normalement.%COLOR_RESET%
    echo %COLOR_WHITE%Le reste du nettoyage continue.%COLOR_RESET%
)
set "CLEANMGR_RC="

call :CLEAN_PROGRESS "Cache d'icones"
set "CLEAN_EXPLORER_WAS_RUNNING=0"
tasklist /fi "imagename eq explorer.exe" 2>nul | find /i "explorer.exe" >nul
if !errorlevel! EQU 0 set "CLEAN_EXPLORER_WAS_RUNNING=1"
set "WINOPT_PS_ARG1=explorer"
if "!CLEAN_EXPLORER_WAS_RUNNING!"=="1" call :PS_CALL STOP_PROCESS
del /q /f "%LOCALAPPDATA%\Microsoft\Windows\Explorer\iconcache_*" >nul 2>&1
del /q /f "%LOCALAPPDATA%\Microsoft\Windows\Explorer\thumbcache_*" >nul 2>&1
if "!CLEAN_EXPLORER_WAS_RUNNING!"=="1" start explorer.exe >nul 2>&1
set "CLEAN_EXPLORER_WAS_RUNNING="

call :CLEAN_PROGRESS "Composants systeme - plusieurs minutes"
dism /online /Cleanup-Image /StartComponentCleanup /Quiet >nul 2>&1
set "CLEAN_DISM_RC=!errorlevel!"
echo.
if not "!CLEAN_DISM_RC!"=="0" if not "!CLEAN_DISM_RC!"=="3010" (
    set /a "CLEAN_WARNINGS+=1"
    echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Nettoyage composants : code !CLEAN_DISM_RC!.%COLOR_RESET%
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Les autres etapes continuent.%COLOR_RESET%
)
set "CLEAN_DISM_RC="

call :PS_AWAIT SERVICES CLEAN_START

if "%SPACE_MEASURE_OK%"=="1" (
    set "WINOPT_PS_ARG1=!SPACE_BEFORE_MB!"
    call :PS_CALL FREE_SPACE
    if !errorlevel! EQU 0 if exist "%WINOPT_PS_DIR%\out.txt" (
        for /f "usebackq tokens=1-3" %%a in ("%WINOPT_PS_DIR%\out.txt") do (
            set "SPACE_BEFORE_GB=%%a"
            set "SPACE_AFTER_GB=%%b"
            set "SPACE_FREED_GB=%%c"
        )
    )
    set "WINOPT_PS_ARG1="
)
if not defined SPACE_FREED_GB (
    set "SPACE_BEFORE_GB=N/D"
    set "SPACE_AFTER_GB=N/D"
    set "SPACE_FREED_GB=N/D"
)

set "CLEAN_STEP="
set "CLEAN_TOTAL="

echo.
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo %COLOR_GREEN%[TERMINE]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%Nettoyage avance termine%COLOR_RESET%
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo.
echo   %COLOR_WHITE%Espace avant :%COLOR_RESET% %COLOR_YELLOW%%SPACE_BEFORE_GB% Go%COLOR_RESET%
echo   %COLOR_WHITE%Espace apres :%COLOR_RESET% %COLOR_GREEN%%SPACE_AFTER_GB% Go%COLOR_RESET%
echo   %COLOR_WHITE%Espace gagne :%COLOR_RESET% %COLOR_CYAN%%SPACE_FREED_GB% Go%COLOR_RESET%
if not "%CLEAN_WARNINGS%"=="0" echo   %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Etapes avec avertissement : %CLEAN_WARNINGS%. Voir les messages precedents.%COLOR_RESET%
echo.
if not "!SKIP_PAUSE!"=="1" echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Un redemarrage est recommande pour finaliser.%COLOR_RESET%
call :PROMPT_MANUAL_REBOOT
set "SPACE_BEFORE_MB="
set "SPACE_BEFORE_GB="
set "SPACE_AFTER_GB="
set "SPACE_FREED_GB="
set "SPACE_MEASURE_OK="
set "CLEAN_WARNINGS="
goto :MENU_PRINCIPAL

:CLEAN_TEMP
set "WINOPT_PS_ARG1=%~1"
call :PS_CALL CLEAN_TEMP
exit /b

:START_AIO_RUNTIMES
set "AIO_RUNTIME_JOB="
set "AIO_RUNTIME_LOG="
set "AIO_RUNTIME_PID="
if defined WINOPT_PS_PIPE (
    call :PS_CALL CHECK_RUNTIMES
    if !errorlevel! EQU 0 (
        set "AIO_RUNTIME_FALLBACK_RC=0"
        echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Visual C++ et DirectX deja presents.%COLOR_RESET%
        exit /b 0
    )
)
set "AIO_RUNTIME_JOB=%TEMP%\WinOpt_Runtimes_%RANDOM%_%RANDOM%"
set "AIO_RUNTIME_SCRIPT=!WINOPT_SELF_BACKUP_SOURCE!"
mkdir "%AIO_RUNTIME_JOB%" >nul 2>&1
if not exist "%AIO_RUNTIME_JOB%\" goto :AIO_RUNTIME_FOREGROUND
for /f "delims=" %%P in ('powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{$q=[char]34;$a='/d /e:on /v:off /s /c '+$q+$q+$env:AIO_RUNTIME_SCRIPT+$q+' --runtime-worker > '+$q+$env:AIO_RUNTIME_JOB+'\runtime.log'+$q+' 2>&1'+$q;$p=Start-Process -FilePath $env:ComSpec -ArgumentList $a -WindowStyle Hidden -PassThru;[Console]::WriteLine($p.Id)}catch{exit 1}" 2^>nul') do set "AIO_RUNTIME_PID=%%P"
if not defined AIO_RUNTIME_PID goto :AIO_RUNTIME_FOREGROUND
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Visual C++ et DirectX en arriere-plan pendant les optimisations.%COLOR_RESET%
exit /b 0

:AIO_RUNTIME_FOREGROUND
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Arriere-plan indisponible : installation des runtimes au premier plan.%COLOR_RESET%
call :INSTALLER_VISUAL_REDIST
set "AIO_RUNTIME_FALLBACK_RC=!errorlevel!"
exit /b 0

:WAIT_AIO_RUNTIMES
if not defined AIO_RUNTIME_PID goto :AIO_RUNTIME_FALLBACK_DONE
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Fin des runtimes et du TRIM avant les reglages reseau...%COLOR_RESET%
call :PS_CALL WAIT_PID
if errorlevel 1 (
    ping -n 3 127.0.0.1 >nul
    goto :WAIT_AIO_RUNTIMES
)
if not "!AIO_TRIM_IN_PSHOST!"=="1" (
    set "AIO_TRIM_RESULT=1"
    if exist "%AIO_RUNTIME_JOB%\trim.txt" set /p AIO_TRIM_RESULT=<"%AIO_RUNTIME_JOB%\trim.txt"
    call :SHOW_TRIM_RESULT !AIO_TRIM_RESULT!
    set "AIO_TRIM_RESULT="
)
set "AIO_RUNTIME_RESULT=1"
if exist "%AIO_RUNTIME_JOB%\result.txt" set /p AIO_RUNTIME_RESULT=<"%AIO_RUNTIME_JOB%\result.txt"
if not "!AIO_RUNTIME_RESULT!"=="0" goto :AIO_RUNTIME_BACKGROUND_FAILED
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Visual C++ et DirectX verifies en arriere-plan.%COLOR_RESET%
rd /s /q "%AIO_RUNTIME_JOB%" >nul 2>&1
set "AIO_RUNTIME_JOB="
set "AIO_RUNTIME_SCRIPT="
set "AIO_RUNTIME_PID="
set "AIO_RUNTIME_RESULT="
exit /b 0

:AIO_RUNTIME_BACKGROUND_FAILED
set "AIO_RUNTIME_LOG=!AIO_RUNTIME_JOB!\runtime.log"
echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Installation des runtimes non validee. Journal : !AIO_RUNTIME_JOB!\runtime.log%COLOR_RESET%
set "AIO_RUNTIME_JOB="
set "AIO_RUNTIME_SCRIPT="
set "AIO_RUNTIME_PID="
set "AIO_RUNTIME_RESULT="
exit /b 1

:AIO_RUNTIME_FALLBACK_DONE
if defined AIO_RUNTIME_JOB if exist "%AIO_RUNTIME_JOB%\" rd /s /q "%AIO_RUNTIME_JOB%" >nul 2>&1
set "AIO_RUNTIME_JOB="
set "AIO_RUNTIME_SCRIPT="
if "!AIO_RUNTIME_FALLBACK_RC!"=="0" (
    set "AIO_RUNTIME_FALLBACK_RC="
    exit /b 0
)
set "AIO_RUNTIME_FALLBACK_RC="
exit /b 1

:AIO_RUNTIME_WORKER
for %%V in (COLOR_GREEN COLOR_YELLOW COLOR_RED COLOR_CYAN COLOR_WHITE COLOR_BLUE COLOR_MAGENTA COLOR_RESET STYLE_BOLD) do set "%%V="
set "SKIP_PAUSE=1"
call :INSTALLER_VISUAL_REDIST
set "AIO_RUNTIME_RESULT=!errorlevel!"
if not "!AIO_TRIM_IN_PSHOST!"=="1" (
    call :TRIM_SSD_VOLUMES worker
    >"%AIO_RUNTIME_JOB%\trim.txt" echo !errorlevel!
)
>"%AIO_RUNTIME_JOB%\result.txt" echo !AIO_RUNTIME_RESULT!
exit /b !AIO_RUNTIME_RESULT!

:INSTALLER_VISUAL_REDIST
set "VC_SECTION_RESULT=0"
call :SCREEN_HEADER " INSTALLATION DES RUNTIMES VISUAL C++ ET DIRECTX"

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Detection du runtime Visual C++ v14 actuel...%COLOR_RESET%

call :DETECT_VC14_RUNTIME

set /a "VCINSTALLED_COUNT=%VC2015X86%+%VC2015X64%" 2>nul

echo.
echo %COLOR_WHITE%Versions detectees V14 :%COLOR_RESET% %COLOR_GREEN%%VCINSTALLED_COUNT%/2%COLOR_RESET%

if "%VCINSTALLED_COUNT%"=="2" (
    echo.
    echo %COLOR_GREEN%[OK]%COLOR_RESET% %COLOR_WHITE%Verification : toutes les versions V14 sont deja installees.%COLOR_RESET%
    set "VC2015X86="
    set "VC2015X64="
    set "VCINSTALLED_COUNT="
    goto :INSTALLER_DIRECTX_SECTION
)

echo.
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Installation des versions manquantes...%COLOR_RESET%
set /a "VC_TO_INSTALL=2-VCINSTALLED_COUNT"
echo %COLOR_WHITE%Packages a installer:%COLOR_RESET% %COLOR_YELLOW%%VC_TO_INSTALL%%COLOR_RESET%
echo.

set /a "VC_TOTAL=2"
set /a "VC_STEP=0"

set "VCREDIST_DIR=%TEMP%\VCRedistInstall_%RANDOM%_%RANDOM%"
if not exist "%VCREDIST_DIR%" mkdir "%VCREDIST_DIR%" >nul 2>&1

call :DOWNLOAD_VC14_REDISTS
if !errorlevel! NEQ 0 (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Telechargement Visual C++ incomplet.%COLOR_RESET%
)

set /a "VC_STEP+=1"
call :PROGRESS_BAR %VC_STEP% %VC_TOTAL% "Visual C++ v14 actuel x86"
if "%VC2015X86%"=="0" if exist "%VCREDIST_DIR%\vc2015x86.exe" (
    call :INSTALL_VC14_FILE x86 "vc2015x86.exe"
    if !errorlevel! NEQ 0 set "VC_SECTION_RESULT=1"
)

set /a "VC_STEP+=1"
call :PROGRESS_BAR %VC_STEP% %VC_TOTAL% "Visual C++ v14 actuel x64"
if "%VC2015X64%"=="0" if exist "%VCREDIST_DIR%\vc2015x64.exe" (
    call :INSTALL_VC14_FILE x64 "vc2015x64.exe"
    if !errorlevel! NEQ 0 set "VC_SECTION_RESULT=1"
)
echo.
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Verification des installations...%COLOR_RESET%

call :DETECT_VC14_RUNTIME
set /a "VCINSTALL=VC2015X86+VC2015X64" 2>nul

echo.
if "%VCINSTALL%:%VC_SECTION_RESULT%"=="2:0" (
    echo %COLOR_GREEN%[OK]%COLOR_RESET% %COLOR_WHITE%Verification reelle : %COLOR_GREEN%%VCINSTALL%/2%COLOR_RESET% %COLOR_WHITE%versions presentes.%COLOR_RESET%
) else (
    set "VC_SECTION_RESULT=1"
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Verification : %VCINSTALL%/2 presentes ; installation non validee.%COLOR_RESET%
)

if exist "%VCREDIST_DIR%" rd /s /q "%VCREDIST_DIR%" >nul 2>&1
set "VC_STEP="
set "VC_TOTAL="
set "VCREDIST_DIR="
set "VC_TO_INSTALL="
set "VC2015X86="
set "VC2015X64="
set "VCINSTALL="
set "VCINSTALLED_COUNT="
set "VC_EXIT="
goto :INSTALLER_DIRECTX_SECTION

:INSTALLER_DIRECTX_SECTION
echo.
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo %STYLE_BOLD%%COLOR_WHITE% INSTALLATION DE DIRECTX RUNTIME JUNE 2010%COLOR_RESET%
echo %COLOR_CYAN%-------------------------------------------------------------------------------%COLOR_RESET%
echo.
call :INSTALLER_DIRECTX
set "DX_SECTION_RESULT=!errorlevel!"
set "RUNTIME_SECTION_RESULT=!DX_SECTION_RESULT!"
if "!VC_SECTION_RESULT!"=="1" set "RUNTIME_SECTION_RESULT=1"

if "!SKIP_PAUSE!"=="0" (
    echo.
    pause
)
set "VC_SECTION_RESULT="
set "DX_SECTION_RESULT="
if "!RUNTIME_SECTION_RESULT!"=="0" (
    set "RUNTIME_SECTION_RESULT="
    exit /b 0
)
set "RUNTIME_SECTION_RESULT="
exit /b 1

:INSTALLER_DIRECTX
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Verification de l'installation de DirectX...%COLOR_RESET%

call :DETECT_DIRECTX_JUNE2010

if "%DX_INSTALLED%"=="1" (
    echo %COLOR_GREEN%[OK]%COLOR_RESET% %COLOR_WHITE%Verification : DirectX June 2010 est deja installe.%COLOR_RESET%
    set "DX_INSTALLED="
    set "DX_TEMP="
    exit /b 0
)

set "DX_TEMP=%TEMP%\DirectXInstall_%RANDOM%_%RANDOM%"
mkdir "%DX_TEMP%" >nul 2>&1

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Telechargement DirectX June 2010 optimise (~95 Mo)...%COLOR_RESET%
set "DX_OFFLINE=%DX_TEMP%\directx_redist.exe"
call :DOWNLOAD_MICROSOFT_SIGNED_EXE "https://download.microsoft.com/download/8/4/A/84A35BF1-DAFE-4AE8-82AF-AD2AE20B6B14/directx_Jun2010_redist.exe" "%DX_OFFLINE%" 80000000
if !errorlevel! NEQ 0 (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Echec du telechargement de DirectX.%COLOR_RESET%
    rd /s /q "%DX_TEMP%" >nul 2>&1
    set "DX_INSTALLED="
    set "DX_TEMP="
    set "DX_OFFLINE="
    set "DX_REBOOT="
    exit /b 1
)

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Extraction du package DirectX complet...%COLOR_RESET%
"%DX_OFFLINE%" /Q /T:"%DX_TEMP%" >nul 2>&1
set "DX_RESULT=!errorlevel!"

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Installation silencieuse en cours...%COLOR_RESET%
if "!DX_RESULT!"=="0" (
    if exist "%DX_TEMP%\DXSETUP.exe" (
        start /wait "" "%DX_TEMP%\DXSETUP.exe" /silent >nul 2>&1
        call :DX_SETUP_RESULT !errorlevel!
        set "DX_RESULT=!errorlevel!"
    ) else (
        set "DX_RESULT=1"
        echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%DXSETUP.exe est introuvable apres extraction.%COLOR_RESET%
    )
) else (
    set "DX_RESULT=1"
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Une erreur est survenue lors de l'extraction DirectX.%COLOR_RESET%
)

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Nettoyage des fichiers temporaires...%COLOR_RESET%
rd /s /q "%DX_TEMP%" >nul 2>&1

set "DX_INSTALLED="
set "DX_TEMP="
set "DX_OFFLINE="
set "DX_REBOOT="
if "!DX_RESULT!"=="0" (
    set "DX_RESULT="
    exit /b 0
)
set "DX_RESULT="
exit /b 1

:DX_SETUP_RESULT
set "DX_SETUP_RC=%~1"
set "DX_REBOOT="
if "!DX_SETUP_RC!"=="3010" (set "DX_REBOOT=1" & set "DX_SETUP_RC=0")
if "!DX_SETUP_RC!"=="1641" (set "DX_REBOOT=1" & set "DX_SETUP_RC=0")
if not "!DX_SETUP_RC!"=="0" (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%DXSETUP a retourne le code !DX_SETUP_RC!.%COLOR_RESET%
    set "DX_SETUP_RC="
    exit /b 1
)
set "DX_SETUP_RC="
call :DETECT_DIRECTX_JUNE2010
if not "!DX_INSTALLED!"=="1" (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%DXSETUP a termine, mais les runtimes restent incomplets.%COLOR_RESET%
    set "DX_REBOOT="
    exit /b 1
)
echo %COLOR_GREEN%[OK]%COLOR_RESET% %COLOR_WHITE%Verification : DirectX June 2010 est installe.%COLOR_RESET%
if defined DX_REBOOT echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Un redemarrage est requis par l'installateur DirectX.%COLOR_RESET%
set "DX_REBOOT="
exit /b 0

:SUPPRIMER_BLOATWARES
call :SCREEN_HEADER " APPLICATIONS OPTIONNELLES"
echo Compte dont les applications seront modifiees :
whoami
echo Si l'UAC utilise un autre compte, c'est son profil qui sera modifie.
echo Chaque application est un choix. Fermez-la et sauvegardez ses donnees.
echo Store, WebView2, Xbox, Photos et Calculatrice sont conserves.
echo.
echo %COLOR_YELLOW%[1]%COLOR_RESET% %COLOR_RED%Microsoft Copilot - application moderne, distincte de l'ancien bouton%COLOR_RESET%
echo %COLOR_YELLOW%[2]%COLOR_RESET% %COLOR_RED%Clipchamp - montage video%COLOR_RESET%
echo %COLOR_YELLOW%[3]%COLOR_RESET% %COLOR_RED%Microsoft Teams - visioconference%COLOR_RESET%
echo %COLOR_YELLOW%[4]%COLOR_RESET% %COLOR_RED%Nouveau Outlook - messagerie%COLOR_RESET%
echo %COLOR_YELLOW%[5]%COLOR_RESET% %COLOR_RED%Solitaire%COLOR_RESET%
echo %COLOR_YELLOW%[6]%COLOR_RESET% %COLOR_RED%Microsoft News%COLOR_RESET%
echo %COLOR_YELLOW%[A]%COLOR_RESET% %COLOR_RED%Ancien lot pour TOUS les utilisateurs - mode avance, sans restauration%COLOR_RESET%
call :SUBMENU_CHOICE "Gestion Windows" "Applications [1-6, A, M] : " 123456AM
set "APP_CHOICE=!errorlevel!"
if "!APP_CHOICE!"=="8" goto :MENU_GESTION_WINDOWS
if "!APP_CHOICE!"=="7" goto :SUPPRIMER_BLOATWARES_AVANCE
set "WINOPT_OPTIONAL_APP="
if "!APP_CHOICE!"=="1" set "WINOPT_OPTIONAL_APP=Microsoft.Copilot"
if "!APP_CHOICE!"=="2" set "WINOPT_OPTIONAL_APP=Clipchamp.Clipchamp"
if "!APP_CHOICE!"=="3" set "WINOPT_OPTIONAL_APP=MSTeams"
if "!APP_CHOICE!"=="4" set "WINOPT_OPTIONAL_APP=Microsoft.OutlookForWindows"
if "!APP_CHOICE!"=="5" set "WINOPT_OPTIONAL_APP=Microsoft.MicrosoftSolitaireCollection"
if "!APP_CHOICE!"=="6" set "WINOPT_OPTIONAL_APP=Microsoft.BingNews"
if not defined WINOPT_OPTIONAL_APP goto :MENU_GESTION_WINDOWS
powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{$a=@(Get-AppxPackage -Name $env:WINOPT_OPTIONAL_APP -EA Stop);if(-not$a.Count){Write-Host '[IGNORE] Application absente pour cet utilisateur';exit 2};$a|Select-Object Name,Version|Format-Table -AutoSize;exit 0}catch{Write-Host $_.Exception.Message;exit 1}"
if !errorlevel! NEQ 0 (
    pause
    goto :SUPPRIMER_BLOATWARES
)
echo Desinstallation pour le compte affiche ci-dessus ; autres comptes conserves.
echo Les donnees locales peuvent etre perdues. Reinstallation par Microsoft Store.
echo Pour Copilot, le Web, Edge et Microsoft 365 sont des fonctions distinctes.
call :ASK_CONFIRM "Desinstaller cette application ? [O=Desinstaller / N=Annuler] : "
if !errorlevel! NEQ 0 goto :SUPPRIMER_BLOATWARES
powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{$n=$env:WINOPT_OPTIONAL_APP;$a=@(Get-AppxPackage -Name $n -EA Stop);foreach($p in $a){Remove-AppxPackage -Package $p.PackageFullName -EA Stop};if(@(Get-AppxPackage -Name $n -EA Stop).Count){throw 'Application encore presente'};Write-Host ('[OK] Application absente pour cet utilisateur : '+$n);exit 0}catch{Write-Host ('[ERREUR] '+$_.Exception.Message);exit 1}"
pause
goto :SUPPRIMER_BLOATWARES

:SUPPRIMER_BLOATWARES_AVANCE
call :SCREEN_HEADER " SUPPRESSION DES APPLICATIONS PREINSTALLEES"
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%La liste sera desinstallee pour tous les utilisateurs.%COLOR_RESET%
echo.
echo %COLOR_RED%[SUPPRIMES]%COLOR_RESET% %COLOR_WHITE%News, Solitaire, Skype, People, Family et Candy Crush,%COLOR_RESET%
echo %COLOR_WHITE%Aide, Assistance rapide, Conseils, Maps et Office Hub,%COLOR_RESET%
echo %COLOR_WHITE%Mixed Reality, Feedback et Forfaits mobiles.%COLOR_RESET%
echo %COLOR_GREEN%[CONSERVES]%COLOR_RESET% %COLOR_WHITE%Courrier, Meteo, Musique, Video,%COLOR_RESET%
echo %COLOR_WHITE%Calculatrice, Store, Photos et Notes.%COLOR_RESET%
echo.
call :AZCHOICE ON "%COLOR_YELLOW%Desinstaller cette liste d'applications ? [O=Desinstaller / N=Annuler] : %COLOR_RESET%"
if !errorlevel! NEQ 1 goto :SUPPRIMER_BLOATWARES

call :SCREEN_HEADER " EXECUTION - SUPPRESSION DES APPLICATIONS PREINSTALLEES"
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Recherche et suppression des applications preinstallees...%COLOR_RESET%
set "APPX_RESULT_FILE=%TEMP%\WindowsOptimizer_appx_%RANDOM%_%RANDOM%.tmp"
set "APPX_REMOVED=0"
set "APPX_MISSING=0"
set "APPX_FAILED=0"
set "APPX_RESULT_OK=0"
powershell -NoProfile -Command "$apps=@('Microsoft.BingNews','Microsoft.MicrosoftOfficeHub','Microsoft.MicrosoftSolitaireCollection','Microsoft.SkypeApp','Microsoft.WindowsFeedbackHub','Microsoft.GetHelp','Microsoft.Getstarted','Microsoft.OneConnect','Microsoft.WindowsMaps','Microsoft.MixedReality.Portal','Microsoft.People','MicrosoftCorporationII.MicrosoftFamily','king.com.CandyCrushSaga','king.com.CandyCrushSodaSaga','MicrosoftCorporationII.QuickAssist');$removed=0;$missing=0;$failed=0;$prov=@(Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue);foreach($app in $apps){$packages=@(Get-AppxPackage -Name $app -AllUsers -ErrorAction SilentlyContinue);$provisioned=@($prov|Where-Object{$_.DisplayName-eq$app-or$_.PackageName-like($app+'_*')});if($packages.Count-eq0-and$provisioned.Count-eq0){$missing++;Write-Host \"   [IGNORE] Non installe : $app\" -ForegroundColor DarkGray;continue};Write-Host \"   [INFO] Suppression de : $app ...\" -ForegroundColor Cyan;$appFailed=$false;foreach($package in $provisioned){try{Remove-AppxProvisionedPackage -Online -PackageName $package.PackageName -ErrorAction Stop|Out-Null}catch{$appFailed=$true}};foreach($package in @(Get-AppxPackage -Name $app -AllUsers -ErrorAction SilentlyContinue)){try{Remove-AppxPackage -Package $package.PackageFullName -AllUsers -ErrorAction Stop}catch{$appFailed=$true}};$appFailed=(@(Get-AppxPackage -Name $app -AllUsers -ErrorAction SilentlyContinue).Count-gt 0)-or(@(Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue|Where-Object{$_.DisplayName-eq$app}).Count-gt 0);if($appFailed){$failed++;Write-Host \"   [AVERTISSEMENT] Suppression incomplete : $app\" -ForegroundColor Yellow}else{$removed++}};[IO.File]::WriteAllText($env:APPX_RESULT_FILE,($removed.ToString()+'|'+$missing.ToString()+'|'+$failed.ToString()),[Text.Encoding]::ASCII);if($failed-gt0){exit 1};exit 0"
set "APPX_RC=!errorlevel!"
if exist "!APPX_RESULT_FILE!" for /f "usebackq tokens=1-3 delims=^|" %%A in ("!APPX_RESULT_FILE!") do (
    set "APPX_REMOVED=%%A"
    set "APPX_MISSING=%%B"
    set "APPX_FAILED=%%C"
    set "APPX_RESULT_OK=1"
)
if exist "!APPX_RESULT_FILE!" del /f /q "!APPX_RESULT_FILE!" >nul 2>&1
echo.
if "!APPX_RESULT_OK!"=="0" (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Le bilan de suppression n'a pas pu etre etabli.%COLOR_RESET%
) else if "!APPX_RC!"=="0" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Supprimees : !APPX_REMOVED! ; deja absentes : !APPX_MISSING!.%COLOR_RESET%
) else (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Applications non supprimees completement : !APPX_FAILED!.%COLOR_RESET%
    echo %COLOR_WHITE%Supprimees : !APPX_REMOVED! ; deja absentes : !APPX_MISSING!.%COLOR_RESET%
)
set "APPX_RESULT_FILE="
set "APPX_REMOVED="
set "APPX_MISSING="
set "APPX_FAILED="
set "APPX_RESULT_OK="
set "APPX_RC="
pause
goto :MENU_GESTION_WINDOWS

:END_SCRIPT
call :PS_STOP
setlocal DisableDelayedExpansion
cls
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo %STYLE_BOLD%%COLOR_WHITE% AU REVOIR ! %COLOR_RESET%
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
echo.
echo %COLOR_GREEN%[TERMINE]%COLOR_RESET% %COLOR_WHITE%Merci d'avoir utilise le script d'optimisation.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Si un reglage le demande, redemarrez pour le prendre en compte.%COLOR_RESET%
echo.
echo %COLOR_CYAN%===============================================================================%COLOR_RESET%
exit /b 0

:BACKUP_HOSTS_BEFORE_CHANGE
set "WINOPT_HOSTS_SOURCE=%~1"
if not defined WINOPT_HOSTS_SOURCE set "WINOPT_HOSTS_SOURCE=%SystemRoot%\System32\drivers\etc\hosts"
powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{$s=$env:WINOPT_HOSTS_SOURCE;if(-not(Test-Path -LiteralPath $s)){exit 0};$d=Join-Path $env:WINOPT_BACKUP_DIR 'Hosts';New-Item -ItemType Directory -Path $d -Force|Out-Null;$dst=Join-Path $d ('hosts_'+[guid]::NewGuid().ToString('N')+'.bak');Copy-Item -LiteralPath $s -Destination $dst -Force;if(-not(Test-Path -LiteralPath $dst)-or((Get-Item -LiteralPath $dst).Length-ne(Get-Item -LiteralPath $s).Length)){exit 1};exit 0}catch{exit 1}" >nul 2>&1
set "WINOPT_HOSTS_BACKUP_RC=!errorlevel!"
set "WINOPT_HOSTS_SOURCE="
exit /b !WINOPT_HOSTS_BACKUP_RC!

:CAPTURE_RUNAS_VERB
call :PS_CALL CAPTURE_RUNAS
exit /b !errorlevel!

:RESTORE_RUNAS_VERB
call :PS_CALL RESTORE_RUNAS
exit /b !errorlevel!

:CAPTURE_SECURITY_BASELINE
set "WINOPT_SECURITY_SOURCE=!WINOPT_SELF_BACKUP_SOURCE!"
if exist "%WINOPT_SECURITY_BACKUP%" if exist "%WINOPT_SECURITY_BCD_BACKUP%" exit /b 0
if exist "%WINOPT_SECURITY_BACKUP%" exit /b 1
if exist "%WINOPT_SECURITY_BCD_BACKUP%" exit /b 1
call :PS_CALL SECURITY_CAPTURE
exit /b !errorlevel!

:RESTORE_SECURITY_BASELINE
if not exist "%WINOPT_SECURITY_BACKUP%" if not exist "%WINOPT_SECURITY_BCD_BACKUP%" exit /b 2
if not exist "%WINOPT_SECURITY_BACKUP%" exit /b 1
if not exist "%WINOPT_SECURITY_BCD_BACKUP%" exit /b 1
powershell -NoProfile -Command "try{$v=[IO.File]::ReadAllText($env:WINOPT_SECURITY_BCD_BACKUP).Trim();if($v-notmatch'^(?i:__ABSENT__|Auto|Off)$'){exit 1};$null=& bcdedit.exe /enum '{current}' 2>$null;if($LASTEXITCODE-ne0){exit 1};exit 0}catch{exit 1}" >nul 2>&1
if !errorlevel! NEQ 0 exit /b 1
call :RESTORE_SECURITY_REGISTRY
if !errorlevel! NEQ 0 exit /b 1
powershell -NoProfile -Command "try{$v=[IO.File]::ReadAllText($env:WINOPT_SECURITY_BCD_BACKUP).Trim();if($v-eq'__ABSENT__'){$null=& bcdedit.exe /deletevalue '{current}' hypervisorlaunchtype 2>$null}else{$null=& bcdedit.exe /set '{current}' hypervisorlaunchtype $v 2>$null;if($LASTEXITCODE-ne0){exit 1}};$bt=(& bcdedit.exe /enum '{current}' 2>$null)-join[Environment]::NewLine;if($LASTEXITCODE-ne0){exit 1};$found=$bt-match'(?mi)^\s*hypervisorlaunchtype\s+(\S+)';if($v-eq'__ABSENT__'){if($found){exit 1}}else{if(-not$found-or$Matches[1]-ine$v){exit 1}};exit 0}catch{exit 1}" >nul 2>&1
if !errorlevel! NEQ 0 exit /b 1
exit /b 0

:RESTORE_SECURITY_REGISTRY
setlocal DisableDelayedExpansion
set "WINOPT_SECURITY_SOURCE=%~f0"
powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{$c=@(foreach($line in [IO.File]::ReadAllLines($env:WINOPT_SECURITY_SOURCE)){if($line.StartsWith('::SECREGPS ')){$line.Substring(11)}});if($c.Count-lt 30){throw 'Helper incomplet'};& ([scriptblock]::Create($c-join[Environment]::NewLine))}catch{Write-Host ('[ERREUR] '+$_.Exception.Message);exit 1}"
endlocal & exit /b %errorlevel%

:SET_MEMORY_POWER_PROFILE
set "MEMORY_POWER_ERROR=0"
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Synchronisation de la memoire avec le profil d'energie...%COLOR_RESET%
set "STEP_ERRORS=0"
set "RAM_GB=0"
for /f "delims=0123456789" %%X in ("x!HW_RAM!") do if "%%X"=="x" if defined HW_RAM set "RAM_GB=!HW_RAM!"
set "PAGING_EXECUTIVE=0"
if "!PROFIL_POWER!"=="0" if !RAM_GB! GTR 8 set "PAGING_EXECUTIVE=1"
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v "DisablePagingExecutive" /t REG_DWORD /d !PAGING_EXECUTIVE! /f >nul 2>&1
if !errorlevel! NEQ 0 set "MEMORY_POWER_ERROR=1"
set "PAGING_EXECUTIVE="
if "!AIO_BG_JOBS!"=="1" if defined WINOPT_PS_PIPE (
    call :PS_AWAIT MEM MEM_PROFILE
    goto :MEM_POWER_DONE
)
call :PS_CALL MEM_PROFILE
:MEM_POWER_DONE
if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1,MEMORY_POWER_ERROR=1"
call :STEP_RESULT "Memoire, FTH et compression configures" "ERREUR" "La convergence du profil memoire est incomplete"
exit /b !MEMORY_POWER_ERROR!

:STEP_RESULT
if not "%~2"=="" goto :STEP_RESULT_TAG
set "STEP_TAG=AVERTISSEMENT"
goto :STEP_RESULT_TEST

:STEP_RESULT_TAG
set "STEP_TAG=%~2"
:STEP_RESULT_TEST
if "!STEP_ERRORS!"=="0" goto :STEP_RESULT_OK
if "%~3"=="" goto :STEP_RESULT_WARN
echo %COLOR_YELLOW%[!STEP_TAG!]%COLOR_RESET% %COLOR_WHITE%%~3.%COLOR_RESET%
if not "%~5"=="" echo %COLOR_WHITE%%~5%COLOR_RESET%
goto :STEP_RESULT_END

:STEP_RESULT_WARN
echo %COLOR_YELLOW%[!STEP_TAG!]%COLOR_RESET% %COLOR_WHITE%%~1%COLOR_RESET%
goto :STEP_RESULT_END

:STEP_RESULT_OK
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%%~1.%COLOR_RESET%
if not "%~4"=="" echo %COLOR_WHITE%%~4%COLOR_RESET%
:STEP_RESULT_END
set "STEP_ERRORS=0"
set "STEP_TAG="
exit /b 0

:SET_BROWSER_POLICIES
setlocal EnableDelayedExpansion
set "WINOPT_BROWSER_MODE=%~1"
call :PS_CALL BROWSER_POLICIES
set "WINOPT_BR_RC=!errorlevel!"
endlocal & set "WINOPT_PS_PIPE=%WINOPT_PS_PIPE%" & exit /b %WINOPT_BR_RC%

:SET_UI_ANIMATIONS
set "WINOPT_PS_ARG1=%~1"
call :PS_CALL UI_ANIMATIONS
exit /b !errorlevel!

:REMOVE_COPILOT_HOSTS_BLOCK
set "COPILOT_HOSTS_PRESENT=0"
findstr /c:"# Copilot Block Start" "%SystemRoot%\System32\drivers\etc\hosts" >nul 2>&1
if !errorlevel! EQU 0 set "COPILOT_HOSTS_PRESENT=1"
if "!COPILOT_HOSTS_PRESENT!"=="0" exit /b 0
call :BACKUP_HOSTS_BEFORE_CHANGE "%SystemRoot%\System32\drivers\etc\hosts"
if !errorlevel! NEQ 0 (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Backup hosts impossible ; le fichier hosts reste inchange.%COLOR_RESET%
    exit /b 1
)
powershell -NoProfile -Command "$ErrorActionPreference='Stop';$h=Join-Path $env:SystemRoot 'System32\drivers\etc\hosts';$item=$null;$attrs=$null;$enc=[Text.Encoding]::GetEncoding(28591);try{if(Test-Path -LiteralPath $h){$item=Get-Item -LiteralPath $h -Force -ErrorAction Stop;$attrs=$item.Attributes;$item.IsReadOnly=$false;$c=[IO.File]::ReadAllText($h,$enc);$s='# Copilot Block Start';$e='# Copilot Block End';$n=$c -replace ('(?s)\r?\n?'+[regex]::Escape($s)+'.*?'+[regex]::Escape($e)),'';if($n-ne$c){[IO.File]::WriteAllText($h,$n,$enc)}};exit 0}catch{exit 1}finally{if($item-ne$null-and $attrs-ne$null){try{$item.Attributes=$attrs}catch{}}}" >nul 2>&1
set "COPILOT_HOSTS_RC=!errorlevel!"
set "COPILOT_HOSTS_PRESENT="
exit /b !COPILOT_HOSTS_RC!

:DELETE_REG_VALUE_IF_PRESENT
reg delete "%~1" /v "%~2" /f >nul 2>&1
exit /b 0

:TAKEOWN_RECURSIF
takeown /f "%~1" /r /d o >nul 2>&1
if errorlevel 1 takeown /f "%~1" /r /d y >nul 2>&1
icacls "%~1" /grant *S-1-5-32-544:F /t >nul 2>&1
exit /b 0

:RESET_NAGLE_PROFILE
call :PS_CALL NAGLE_RESET
exit /b

:FOR_STORAGE_CLASS
for %%C in ({4d36e96a-e325-11ce-bfc1-08002be10318} {4d36e97b-e325-11ce-bfc1-08002be10318}) do (
    for /f "tokens=*" %%K in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\%%C" /f "" /k 2^>nul ^| findstr /r "\\[0-9][0-9][0-9][0-9]$"') do (
        for %%N in (EnableHIPM EnableDIPM EnableHDDParking IoLatencyCap) do (
            reg delete "%%K" /v %%N /f >nul 2>&1
        )
    )
)
exit /b 0

:DETECT_VC14_RUNTIME
set "VC2015X86=0"
set "VC2015X64=0"
if defined ProgramFiles(x86) (
    call :VC14_REG_OK x86 /reg:32
    if !errorlevel! EQU 0 if exist "%SystemRoot%\SysWOW64\vcruntime140.dll" set "VC2015X86=1"
    call :VC14_REG_OK x64 /reg:64
    if !errorlevel! EQU 0 if exist "%SystemRoot%\System32\vcruntime140.dll" set "VC2015X64=1"
) else (
    call :VC14_REG_OK x86
    if !errorlevel! EQU 0 if exist "%SystemRoot%\System32\vcruntime140.dll" set "VC2015X86=1"
    set "VC2015X64=1"
)
exit /b 0

:VC14_REG_OK
set "VC_REG_MINOR=0"
reg query "HKLM\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\%~1" /v Installed %~2 2>nul | findstr /R /I "Installed.*REG_DWORD.*0x1" >nul
if !errorlevel! NEQ 0 exit /b 1
for /f "tokens=3" %%M in ('reg query "HKLM\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\%~1" /v Minor %~2 2^>nul ^| findstr /i "Minor"') do set /a "VC_REG_MINOR=%%M" 2>nul
set "VC_REG_RC=0"
if !VC_REG_MINOR! LSS 40 set "VC_REG_RC=1"
set "VC_REG_MINOR="
exit /b !VC_REG_RC!

:DOWNLOAD_VC14_REDISTS
set "VC_DOWNLOAD_FAILED=0"
set "VC_X86_FILE=%VCREDIST_DIR%\vc2015x86.exe"
set "VC_X64_FILE=%VCREDIST_DIR%\vc2015x64.exe"

if "%VC2015X86%"=="0" if "%VC2015X64%"=="0" (
    where curl.exe >nul 2>&1
    if !errorlevel! EQU 0 (
        echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Telechargement parallele Visual C++ x86 + x64...%COLOR_RESET%
        curl.exe --fail --location --retry 3 --retry-delay 1 --connect-timeout 10 --max-time 180 --parallel --parallel-immediate --parallel-max 2 --silent --show-error ^
          --output "%VC_X86_FILE%" "https://aka.ms/vc14/vc_redist.x86.exe" ^
          --output "%VC_X64_FILE%" "https://aka.ms/vc14/vc_redist.x64.exe"
    )
)

set "VC_VALIDATE_MASK=0"
if "%VC2015X86%"=="0" set /a "VC_VALIDATE_MASK|=1"
if "%VC2015X64%"=="0" set /a "VC_VALIDATE_MASK|=2"
if exist "%VC_X86_FILE%" (
    call :VALIDATE_VC14_DOWNLOADS
) else if exist "%VC_X64_FILE%" (
    call :VALIDATE_VC14_DOWNLOADS
)
set /a "VC_X86_INVALID=VC_VALIDATE_MASK & 1", "VC_X64_INVALID=VC_VALIDATE_MASK & 2"
if "%VC2015X86%"=="0" if "!VC_X86_INVALID!" NEQ "0" (
    call :DOWNLOAD_MICROSOFT_SIGNED_EXE "https://aka.ms/vc14/vc_redist.x86.exe" "%VC_X86_FILE%" 5000000
    if !errorlevel! NEQ 0 set "VC_DOWNLOAD_FAILED=1"
)
if "%VC2015X64%"=="0" if "!VC_X64_INVALID!" NEQ "0" (
    call :DOWNLOAD_MICROSOFT_SIGNED_EXE "https://aka.ms/vc14/vc_redist.x64.exe" "%VC_X64_FILE%" 5000000
    if !errorlevel! NEQ 0 set "VC_DOWNLOAD_FAILED=1"
)
set "VC_VALIDATE_MASK="
set "VC_X86_INVALID="
set "VC_X64_INVALID="

set "VC_X86_FILE="
set "VC_X64_FILE="
if "!VC_DOWNLOAD_FAILED!"=="0" (
    set "VC_DOWNLOAD_FAILED="
    exit /b 0
)
set "VC_DOWNLOAD_FAILED="
exit /b 1

:VALIDATE_VC14_DOWNLOADS
set "VC_VALIDATE_MASK=3"
set "VC_VALIDATE_RESULT="
for /f "delims=" %%M in ('powershell -NoProfile -Command "$ErrorActionPreference='Stop';$mask=0;foreach($a in @('X86','X64')){if([Environment]::GetEnvironmentVariable('VC2015'+$a)-ne'0'){continue};$bit=if($a-eq'X86'){1}else{2};try{$p=[Environment]::GetEnvironmentVariable('VC_'+$a+'_FILE');$f=Get-Item -LiteralPath $p;if($f.Length-lt5000000){throw 'size'};$s=Get-AuthenticodeSignature -LiteralPath $p;if($s.Status-ne'Valid'-or$s.SignerCertificate.Subject-notmatch'Microsoft'){throw 'signature'}}catch{$mask=$mask-bor$bit}};[Console]::WriteLine($mask)" 2^>nul') do set "VC_VALIDATE_RESULT=%%M"
for %%M in (0 1 2 3) do if "!VC_VALIDATE_RESULT!"=="%%M" set "VC_VALIDATE_MASK=%%M"
set "VC_VALIDATE_RESULT="
exit /b 0

:INSTALL_VC14_FILE
set "VC_ARCH=%~1"
set "VC_FILE=%~2"
set "VC_LOG=%TEMP%\WinOpt_VC14_%VC_ARCH%_%RANDOM%_%RANDOM%.log"
start /wait "" "%VCREDIST_DIR%\%VC_FILE%" /install /quiet /norestart /log "%VC_LOG%" >nul 2>&1
set "VC_EXIT=!errorlevel!"
if "!VC_EXIT!"=="0" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Visual C++ v14 !VC_ARCH! installe.%COLOR_RESET%
) else if "!VC_EXIT!"=="3010" (
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Visual C++ v14 !VC_ARCH! installe - redemarrage requis.%COLOR_RESET%
) else if "!VC_EXIT!"=="1641" (
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Visual C++ v14 !VC_ARCH! installe - redemarrage initie/requis.%COLOR_RESET%
) else if "!VC_EXIT!"=="1638" (
    echo %COLOR_CYAN%[IGNORE]%COLOR_RESET% %COLOR_WHITE%Visual C++ v14 !VC_ARCH! : une version compatible est deja presente.%COLOR_RESET%
) else (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Visual C++ v14 !VC_ARCH! : code installateur !VC_EXIT!.%COLOR_RESET%
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Journal : !VC_LOG!%COLOR_RESET%
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Si un ancien MSI manque : reparer avec le paquet de cette version.%COLOR_RESET%
    set "VC_ARCH="
    set "VC_FILE="
    set "VC_LOG="
    exit /b 1
)
set "VC_ARCH="
set "VC_FILE="
set "VC_LOG="
exit /b 0

:DOWNLOAD_MICROSOFT_SIGNED_EXE
set "DL_URL=%~1"
set "DL_FILE=%~2"
set "DL_MIN_BYTES=%~3"
if exist "%DL_FILE%" del /f /q "%DL_FILE%" >nul 2>&1

where curl.exe >nul 2>&1
if !errorlevel! EQU 0 (
    curl.exe --fail --location --retry 3 --retry-delay 1 --connect-timeout 10 --max-time 300 --silent --show-error --output "%DL_FILE%" "%DL_URL%"
    if !errorlevel! EQU 0 (
        call :VALIDATE_MICROSOFT_SIGNED_EXE "%DL_FILE%" "%DL_MIN_BYTES%"
        if !errorlevel! EQU 0 goto :DOWNLOAD_MICROSOFT_SIGNED_EXE_OK
    )
    if exist "%DL_FILE%" del /f /q "%DL_FILE%" >nul 2>&1
)

powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{Import-Module BitsTransfer -ErrorAction Stop;Start-BitsTransfer -Source $env:DL_URL -Destination $env:DL_FILE -Priority Foreground -RetryInterval 60 -RetryTimeout 60 -ErrorAction Stop;exit 0}catch{exit 1}" >nul 2>&1
if !errorlevel! EQU 0 (
    call :VALIDATE_MICROSOFT_SIGNED_EXE "%DL_FILE%" "%DL_MIN_BYTES%"
    if !errorlevel! EQU 0 goto :DOWNLOAD_MICROSOFT_SIGNED_EXE_OK
)
if exist "%DL_FILE%" del /f /q "%DL_FILE%" >nul 2>&1

powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12;Invoke-WebRequest -Uri $env:DL_URL -OutFile $env:DL_FILE -UseBasicParsing -TimeoutSec 300 -ErrorAction Stop;exit 0}catch{exit 1}" >nul 2>&1
if !errorlevel! EQU 0 (
    call :VALIDATE_MICROSOFT_SIGNED_EXE "%DL_FILE%" "%DL_MIN_BYTES%"
    if !errorlevel! EQU 0 goto :DOWNLOAD_MICROSOFT_SIGNED_EXE_OK
)
if exist "%DL_FILE%" del /f /q "%DL_FILE%" >nul 2>&1
set "DL_URL="
set "DL_FILE="
set "DL_MIN_BYTES="
exit /b 1

:DOWNLOAD_MICROSOFT_SIGNED_EXE_OK
set "DL_URL="
set "DL_FILE="
set "DL_MIN_BYTES="
exit /b 0

:VALIDATE_MICROSOFT_SIGNED_EXE
if not exist "%~1" exit /b 1
for %%A in ("%~1") do if %%~zA LSS %~2 exit /b 1
set "VALIDATE_MS_FILE=%~1"
powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{$s=Get-AuthenticodeSignature -LiteralPath $env:VALIDATE_MS_FILE;if($s.Status-ne'Valid'-or$s.SignerCertificate.Subject-notmatch'Microsoft'){exit 1};exit 0}catch{exit 1}" >nul 2>&1
if !errorlevel! EQU 0 (
    set "VALIDATE_MS_FILE="
    exit /b 0
)
set "VALIDATE_MS_FILE="
exit /b 1

:DETECT_DIRECTX_JUNE2010
set "DX_INSTALLED=1"
set "DX_DIRS=System32"
if defined ProgramFiles(x86) set "DX_DIRS=System32 SysWOW64"
for %%D in (!DX_DIRS!) do (
    for /l %%N in (24,1,43) do if not exist "%SystemRoot%\%%D\d3dx9_%%N.dll" set "DX_INSTALLED=0"
    for /l %%N in (33,1,43) do (
        if not exist "%SystemRoot%\%%D\d3dx10_%%N.dll" set "DX_INSTALLED=0"
        if not exist "%SystemRoot%\%%D\D3DCompiler_%%N.dll" set "DX_INSTALLED=0"
    )
    for %%N in (42 43) do (
        if not exist "%SystemRoot%\%%D\d3dx11_%%N.dll" set "DX_INSTALLED=0"
        if not exist "%SystemRoot%\%%D\d3dcsx_%%N.dll" set "DX_INSTALLED=0"
    )
    for /l %%N in (0,1,7) do (
        if not exist "%SystemRoot%\%%D\XAudio2_%%N.dll" set "DX_INSTALLED=0"
        if not exist "%SystemRoot%\%%D\X3DAudio1_%%N.dll" set "DX_INSTALLED=0"
        if not exist "%SystemRoot%\%%D\xactengine3_%%N.dll" set "DX_INSTALLED=0"
    )
    for /l %%N in (0,1,5) do if not exist "%SystemRoot%\%%D\XAPOFX1_%%N.dll" set "DX_INSTALLED=0"
    for /l %%N in (0,1,10) do if not exist "%SystemRoot%\%%D\xactengine2_%%N.dll" set "DX_INSTALLED=0"
    for /l %%N in (1,1,3) do if not exist "%SystemRoot%\%%D\xinput1_%%N.dll" set "DX_INSTALLED=0"
)
set "DX_DIRS="
exit /b 0

:INSTALL_STR_BINARY
set "STR_TMP=%STR_DIR%\SetTimerResolution.exe.download"
set "STR_DOWNLOAD_URL=%WINOPT_RELEASE_BASE_URL%/Tools/Timer%%20%%26%%20Interrupt/SetTimerResolution.exe"
if exist "%STR_TMP%" del /f /q "%STR_TMP%" >nul 2>&1
if exist "%WINOPT_SOURCE_DIR%Tools\Timer & Interrupt\SetTimerResolution.exe" (
    call :PS_CALL STR_COPY_VERIFY
    if !errorlevel! EQU 0 goto :INSTALL_STR_COMMIT
    if exist "%STR_TMP%" del /f /q "%STR_TMP%" >nul 2>&1
)
where curl.exe >nul 2>&1
if !errorlevel! NEQ 0 goto :INSTALL_STR_BITS
curl.exe --fail --location --retry 3 --retry-delay 2 --connect-timeout 15 --max-time 45 --silent --show-error --output "%STR_TMP%" "%STR_DOWNLOAD_URL%"
call :VALIDATE_STR_BINARY
if !errorlevel! EQU 0 goto :INSTALL_STR_COMMIT
if exist "%STR_TMP%" del /f /q "%STR_TMP%" >nul 2>&1
:INSTALL_STR_BITS
powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{Import-Module BitsTransfer -ErrorAction Stop;Start-BitsTransfer -Source $env:STR_DOWNLOAD_URL -Destination $env:STR_TMP -Priority Foreground -RetryInterval 60 -RetryTimeout 60 -ErrorAction Stop;exit 0}catch{Write-Host ('BITS: '+$_.Exception.Message);exit 1}"
call :VALIDATE_STR_BINARY
if !errorlevel! EQU 0 goto :INSTALL_STR_COMMIT
if exist "%STR_TMP%" del /f /q "%STR_TMP%" >nul 2>&1
powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12;Invoke-WebRequest -Uri $env:STR_DOWNLOAD_URL -OutFile $env:STR_TMP -UseBasicParsing -TimeoutSec 45 -ErrorAction Stop;exit 0}catch{Write-Host ('PowerShell: '+$_.Exception.Message);exit 1}"
call :VALIDATE_STR_BINARY
if !errorlevel! EQU 0 goto :INSTALL_STR_COMMIT
:INSTALL_STR_FAILURE
if exist "%STR_TMP%" del /f /q "%STR_TMP%" >nul 2>&1
if exist "%STR_DIR%" rmdir "%STR_DIR%" >nul 2>&1
echo %COLOR_RED%[ERREUR]%COLOR_RESET% SetTimerResolution : echec avec curl, BITS et PowerShell.
set "STR_TMP="
set "STR_DOWNLOAD_URL="
exit /b 1

:INSTALL_STR_COMMIT
move /Y "%STR_TMP%" "%STR_EXE%" >nul 2>&1
if not exist "%STR_EXE%" goto :INSTALL_STR_FAILURE
set "STR_TMP="
set "STR_DOWNLOAD_URL="
exit /b 0

:VALIDATE_STR_BINARY
if not exist "%STR_TMP%" exit /b 1
for %%A in ("%STR_TMP%") do if %%~zA LSS 10000 exit /b 1
call :PS_CALL STR_VALIDATE
exit /b !errorlevel!

:PREPARE_TIMER
if defined STR_PREPARED exit /b 0
if not defined WINOPT_PS_PIPE exit /b 0
call :PS_CALL TIMER_PREP
if !errorlevel! EQU 0 set "STR_PREPARED=1"
exit /b 0

:CALIBRATE_TIMER_RESOLUTION
if not defined STR_PREPARED goto :CALIBRATE_TIMER_DIRECT
set "STR_PREPARED="
if not defined WINOPT_PS_PIPE goto :CALIBRATE_TIMER_DIRECT
call :PS_CALL TIMER_CAL
if !errorlevel! NEQ 0 goto :CALIBRATE_TIMER_DIRECT
set "STR_CAL_DELTA="
for /f "usebackq tokens=1-3 delims=;" %%A in ("%WINOPT_PS_DIR%\out.txt") do (
    set "STR_RES=%%A"
    set "STR_CAL_DELTA=%%B"
    set "STR_CAL_STDEV=%%C"
)
if defined STR_CAL_DELTA exit /b 0
:CALIBRATE_TIMER_DIRECT
setlocal DisableDelayedExpansion
set "CAL_RES=0"
set "CAL_DELTA=ERROR"
set "CAL_STDEV="
set "WINOPT_TIMER_SOURCE=%~f0"
set "WINOPT_TIMER_MODE=direct"
for /f "usebackq tokens=1-3 delims=;" %%A in (`powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{$c=@([IO.File]::ReadAllLines($env:WINOPT_TIMER_SOURCE)|Where-Object{$_.StartsWith('::TIMERPS ')}|ForEach-Object{$_.Substring(10)});if($c.Count-lt 20){exit 7};& ([scriptblock]::Create($c-join[Environment]::NewLine))}catch{exit 7}" 2^>nul`) do (
    set "CAL_RES=%%A"
    set "CAL_DELTA=%%B"
    set "CAL_STDEV=%%C"
)
endlocal & set "STR_RES=%CAL_RES%" & set "STR_CAL_DELTA=%CAL_DELTA%" & set "STR_CAL_STDEV=%CAL_STDEV%"
exit /b 0

:SHOW_STR_RESULT
set "STR_START_RC=%~1"
set /a "STR_LNK_ERR=STR_START_RC & 1", "STR_RUN_ERR=STR_START_RC & 2", "STR_ALIVE_ERR=STR_START_RC & 4"
if "!STR_LNK_ERR!!STR_TIMER_ERROR!"=="00" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Raccourci SetTimerResolution configure au demarrage.%COLOR_RESET%
) else if not "!STR_LNK_ERR!"=="0" (
    set "STR_TIMER_ERROR=1"
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Raccourci de demarrage non cree.%COLOR_RESET%
)
if "!STR_RUN_ERR!"=="0" (
    if "!STR_CAL_DELTA!"=="ERROR" (
        echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Mesure indisponible. Derniere mesure valide reutilisee.%COLOR_RESET%
    ) else (
        echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Resolution mesuree demandee : !STR_RES!.%COLOR_RESET%
    )
    if not "!STR_ALIVE_ERR!"=="0" (
        set "STR_TIMER_ERROR=1"
        echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%SetTimerResolution ne tourne pas apres le lancement.%COLOR_RESET%
    )
) else (
    set "STR_TIMER_ERROR=1"
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%SetTimerResolution n'a pas pu etre lance.%COLOR_RESET%
)
set "STR_START_RC="
set "STR_LNK_ERR="
set "STR_RUN_ERR="
set "STR_ALIVE_ERR="
set "STR_DEFER_TIMER="
set "STR_RES="
set "STR_CAL_DELTA="
set "STR_CAL_STDEV="
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Cette resolution peut augmenter les reveils du processeur.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Le mode Eco permet de la desactiver.%COLOR_RESET%
exit /b 0

:RUN_STR_TIMER_PS
setlocal EnableDelayedExpansion
set "WINOPT_TIMER_MODE=%~1"
call :PS_CALL TIMER_PS
set "WINOPT_TIMER_RC=!errorlevel!"
endlocal & set "WINOPT_PS_PIPE=%WINOPT_PS_PIPE%" & exit /b %WINOPT_TIMER_RC%

:RUN_EDGE_UNINSTALLER
pushd "%~1" >nul 2>&1
if !errorlevel! NEQ 0 (
    popd >nul 2>&1
    exit /b 1
)
for /d %%i in (*) do (
    if exist "%%i\Installer\setup.exe" (
        set "EDGE_UNINSTALLER_FOUND=1"
        "%%i\Installer\setup.exe" --uninstall --system-level --force-uninstall >nul 2>&1
    )
)
popd >nul 2>&1
exit /b 0

:REMOVE_EDGE_TASKBAR_LINKS
call :PS_CALL EDGE_LINKS
exit /b

:SET_EXISTING_SERVICE_START
reg query "HKLM\SYSTEM\CurrentControlSet\Services\%~1" >nul 2>&1
if !errorlevel! NEQ 0 (
    set /a "SERVICE_CONFIG_SKIPPED+=1"
    exit /b 0
)
reg add "HKLM\SYSTEM\CurrentControlSet\Services\%~1" /v Start /t REG_DWORD /d %~2 /f >nul 2>&1
reg query "HKLM\SYSTEM\CurrentControlSet\Services\%~1" /v Start 2>nul | findstr /R /C:"REG_DWORD[ ]*0x%~2[ ]*$" >nul
if !errorlevel! EQU 0 exit /b 0
set /a "SERVICE_CONFIG_FAILED+=1"
echo %COLOR_RED%[ERREUR]%COLOR_RESET% Demarrage du service %~1 non confirme : Start attendu %~2.
exit /b 1

:SET_DEVICE_MSI_PROFILE
set "WINOPT_PS_ARG1=%~1"
set "WINOPT_PS_ARG2=%~2"
call :PS_CALL MSI_PROFILE
exit /b !errorlevel!

:SET_TCP_PROFILE
setlocal
set "WINOPT_TCP_MODE=%~1"
call :PS_CALL NETSH_TCP "%~1"
set "WINOPT_TCP_RESULT=!errorlevel!"
endlocal & set "WINOPT_PS_PIPE=%WINOPT_PS_PIPE%" & exit /b %WINOPT_TCP_RESULT%

:SET_NIC_PROFILE
setlocal
set "WINOPT_NIC_POWER=%~1"
set "WINOPT_NIC_USAGE=%~2"
call :PS_CALL NIC_PROFILE
set "NIC_RESULT=!errorlevel!"
set "NIC_CONVERGENCE=0"
if "!NIC_RESULT!"=="3" set "NIC_CONVERGENCE=1"
if "!NIC_RESULT!"=="2" (set "NIC_CONVERGENCE=1" & set "NIC_RESULT=0")
endlocal & set "WINOPT_PS_PIPE=%WINOPT_PS_PIPE%" & set "NIC_CONVERGENCE=%NIC_CONVERGENCE%" & exit /b %NIC_RESULT%

:SET_USB_POWER
set "USB_POWER_ERROR=0"
set "USB_ERRORS_BEFORE=!STEP_ERRORS!"
if "%~1"=="1" (
    set "WINOPT_PS_ARG1=1"
    call :PS_CALL USB_POWER
    call :SET_POWERCFG_ACDC "2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 1" "2a737441-1930-4402-8d77-b2bebba308a3 d4e98f31-5ffe-4ce1-be31-1b38b384c009 2"
    reg delete "HKLM\SYSTEM\CurrentControlSet\Services\USB" /v DisableSelectiveSuspend /f >nul 2>&1
    if not "!STEP_ERRORS!"=="!USB_ERRORS_BEFORE!" set "USB_POWER_ERROR=1"
    if "%~2"=="1" goto :SET_USB_POWER_END
    powercfg /setactive SCHEME_CURRENT >nul 2>&1
    goto :SET_USB_POWER_END
)
set "WINOPT_PS_ARG1=0"
call :PS_CALL USB_POWER
call :SET_POWERCFG_ACDC "2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0" "2a737441-1930-4402-8d77-b2bebba308a3 d4e98f31-5ffe-4ce1-be31-1b38b384c009 0"
reg add "HKLM\SYSTEM\CurrentControlSet\Services\USB" /v DisableSelectiveSuspend /t REG_DWORD /d 1 /f >nul 2>&1
if not "!STEP_ERRORS!"=="!USB_ERRORS_BEFORE!" set "USB_POWER_ERROR=1"
if "%~2"=="1" goto :SET_USB_POWER_END
powercfg /setactive SCHEME_CURRENT >nul 2>&1
:SET_USB_POWER_END
set "USB_ERRORS_BEFORE="
exit /b !USB_POWER_ERROR!

:SET_POWERCFG_ACDC
if defined WINOPT_PS_PIPE (
    set "WINOPT_PS_ARG1=%*"
    set "WINOPT_PS_ARG1=!WINOPT_PS_ARG1:" "=;!"
    set "WINOPT_PS_ARG1=!WINOPT_PS_ARG1:"=!"
    call :PS_CALL POWERCFG_ACDC
    if !errorlevel! EQU 0 exit /b 0
)
set "POWERCFG_ACDC_FAILED=0"
for %%P in (%*) do (
    set "POWERCFG_ACDC_REFUSED=0"
    powercfg /setacvalueindex SCHEME_CURRENT %%~P >nul 2>&1
    if errorlevel 1 set "POWERCFG_ACDC_REFUSED=1"
    powercfg /setdcvalueindex SCHEME_CURRENT %%~P >nul 2>&1
    if errorlevel 1 set "POWERCFG_ACDC_REFUSED=1"
    if "!POWERCFG_ACDC_REFUSED!"=="1" set /a "STEP_ERRORS+=1", "POWERCFG_ACDC_FAILED=1"
)
exit /b !POWERCFG_ACDC_FAILED!

:RUN_REMOTE_PS
set "REMOTE_PS_PROVIDER="
if /i "%~1"=="https://get.activated.win" set "REMOTE_PS_PROVIDER=Microsoft Activation Scripts (MAS)"
if /i "%~1"=="https://github.com/ChrisTitusTech/winutil/releases/latest/download/winutil.ps1" set "REMOTE_PS_PROVIDER=Chris Titus Tech WinUtil"
if not defined REMOTE_PS_PROVIDER (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Source distante non autorisee ou non identifiee.%COLOR_RESET%
    exit /b 1
)
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Source distante autorisee : !REMOTE_PS_PROVIDER!.%COLOR_RESET%
set "REMOTE_PS_DIR=%ProgramData%\WindowsOptimizer\Remote\%RANDOM%%RANDOM%"
if not exist "%REMOTE_PS_DIR%" mkdir "%REMOTE_PS_DIR%" >nul 2>&1
if not exist "%REMOTE_PS_DIR%" (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Repertoire temporaire de telechargement indisponible.%COLOR_RESET%
    exit /b 1
)
set "REMOTE_PS_FILE=%REMOTE_PS_DIR%\outil.ps1"
powershell -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; try { Invoke-WebRequest -Uri '%~1' -OutFile $env:REMOTE_PS_FILE -UseBasicParsing -TimeoutSec 60 -ErrorAction Stop; if((Get-Item -LiteralPath $env:REMOTE_PS_FILE).Length -lt 500){exit 2}; $sig=Get-AuthenticodeSignature -LiteralPath $env:REMOTE_PS_FILE; if($sig.SignerCertificate -and $sig.Status.ToString() -ne 'Valid'){exit 4}; $fs=[IO.File]::OpenRead($env:REMOTE_PS_FILE); $b=New-Object byte[] 256; $n=$fs.Read($b,0,256); $fs.Close(); $head=([Text.Encoding]::ASCII.GetString($b,0,$n)).TrimStart(); if($head.StartsWith('<html') -or $head.StartsWith('<?xml') -or ($head.Length -gt 1 -and $head[0] -eq [char]60 -and $head[1] -eq [char]33)){exit 3}; exit 0 } catch { exit 1 }" >nul 2>&1
if !errorlevel! NEQ 0 (
    rd /s /q "%REMOTE_PS_DIR%" >nul 2>&1
    set "REMOTE_PS_FILE="
    set "REMOTE_PS_DIR="
    exit /b 1
)
pushd "%REMOTE_PS_DIR%"
powershell -NoProfile -ExecutionPolicy Bypass -File "%REMOTE_PS_FILE%"
set "REMOTE_PS_RC=!errorlevel!"
popd >nul 2>&1
rd /s /q "%REMOTE_PS_DIR%" >nul 2>&1
set "REMOTE_PS_FILE="
set "REMOTE_PS_DIR="
if "!REMOTE_PS_RC!"=="0" (
    set "REMOTE_PS_RC="
    set "REMOTE_PS_PROVIDER="
    exit /b 0
)
set "REMOTE_PS_RC="
set "REMOTE_PS_PROVIDER="
exit /b 1

:APPLIQUER_VALORANT
if not exist "%LOCALAPPDATA%\VALORANT\Saved\Config\" exit /b 0
setlocal
set "WINOPT_VAL_SOURCE=!WINOPT_SELF_BACKUP_SOURCE!"
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% Valorant : profil sur tous les comptes, resolution conservee.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try{$lines=[IO.File]::ReadAllLines($env:WINOPT_VAL_SOURCE); $code=@($lines | Where-Object { $_.StartsWith('::VALPS ') } | ForEach-Object { $_.Substring(8) }); if($code.Count -lt 50){throw 'Helper Valorant incomplet'}; & ([scriptblock]::Create($code -join [Environment]::NewLine))}catch{Write-Host ('[ERREUR] '+$_.Exception.Message); exit 1}"
set "WINOPT_VAL_RC=!errorlevel!"
if not "!WINOPT_VAL_RC!"=="0" echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Valorant : profil incomplet. Fermez le jeu puis reessayez.
endlocal & exit /b %WINOPT_VAL_RC%

:PS_START
set "WINOPT_PS_PIPE="
set "WINOPT_PS_DIR="
set "WINOPT_PS_ID="
set "WINOPT_STARTUP_BACKUP_RC="
set "WINOPT_STARTUP_HW_FILE="
if not defined WINOPT_SELF_BACKUP_SOURCE exit /b 1
set "WINOPT_PS_ID=%RANDOM%_%RANDOM%_%RANDOM%"
set "WINOPT_PS_DIR=%ProgramData%\WindowsOptimizer\tmp\winopt_ps_%WINOPT_PS_ID%"
mkdir "%WINOPT_PS_DIR%" >nul 2>&1
if not exist "%WINOPT_PS_DIR%\" (
    set "WINOPT_PS_DIR=%TEMP%\winopt_ps_%WINOPT_PS_ID%"
    mkdir "%WINOPT_PS_DIR%" >nul 2>&1
)
if not exist "%WINOPT_PS_DIR%\" (
    set "WINOPT_PS_DIR=%SystemRoot%\Temp\winopt_ps_%WINOPT_PS_ID%"
    mkdir "%WINOPT_PS_DIR%" >nul 2>&1
)
start "" /b "%WINOPT_PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "$c=@(foreach($line in [IO.File]::ReadAllLines($env:WINOPT_SELF_BACKUP_SOURCE)){if($line.StartsWith('::PSHOST ')){$line.Substring(9)}});if($c[-1] -ne '#PSHOST_END'){exit 1};& ([scriptblock]::Create($c-join[Environment]::NewLine))" <nul >nul 2>&1
set "WINOPT_PS_WAIT=0"
:PS_START_WAIT
if exist "%WINOPT_PS_DIR%\ready" goto :PS_START_READY
set /a "WINOPT_PS_WAIT+=1"
if !WINOPT_PS_WAIT! LSS 6000 goto :PS_START_WAIT
if !WINOPT_PS_WAIT! LSS 6008 (
    ping -n 2 127.0.0.1 >nul
    goto :PS_START_WAIT
)
set "WINOPT_PS_WAIT="
exit /b 1

:PS_START_READY
set "WINOPT_PS_WAIT="
set "WINOPT_PS_PIPE=\\.\pipe\winopt_ps_%WINOPT_PS_ID%"
if exist "%WINOPT_PS_DIR%\startup.txt" (
    for /f "usebackq tokens=1* delims==" %%a in ("%WINOPT_PS_DIR%\startup.txt") do (
        if /i "%%a"=="BACKUP_RC" set "WINOPT_STARTUP_BACKUP_RC=%%b"
    )
)
if exist "%WINOPT_PS_DIR%\hw.txt" set "WINOPT_STARTUP_HW_FILE=%WINOPT_PS_DIR%\hw.txt"
exit /b 0

:REG_BLOCK
if not defined WINOPT_PS_PIPE exit /b 1
set "WINOPT_PS_ARG1=%~1"
call :PS_CALL REG_BLOCK
exit /b !errorlevel!

:PS_CALL
call :PS_REQUEST EXEC "%~1" "" "%~2"
exit /b !errorlevel!

:PS_ASYNC
call :PS_REQUEST ASYNC "%~2" "%~1"
exit /b !errorlevel!

:PS_AWAIT
call :PS_REQUEST AWAIT "%~2" "%~1"
exit /b !errorlevel!

:PS_REQUEST
if not defined WINOPT_PS_DIR exit /b 1
if not exist "%WINOPT_PS_DIR%\" mkdir "%WINOPT_PS_DIR%" >nul 2>&1
set "WINOPT_PS_RC="
ver >nul
(
    echo OP=%~1
    echo ACTION=%~2
    echo JOB=%~3
    echo PROFIL_USAGE=!PROFIL_USAGE!
    echo PROFIL_POWER=!PROFIL_POWER!
    echo IS_NORMAL_ECO_LAPTOP=!IS_NORMAL_ECO_LAPTOP!
    echo AIO_MODE=!AIO_MODE!
    echo DESACTIVER_UAC=!DESACTIVER_UAC!
    echo DESACTIVER_ANIMATIONS=!DESACTIVER_ANIMATIONS!
    echo HW_RAM=!HW_RAM!
    echo RAM_GB=!RAM_GB!
    echo HOSTS=!HOSTS!
    echo WINOPT_TASK_NAME=!WINOPT_TASK_NAME!
    echo WINOPT_TASK_ENABLED=!WINOPT_TASK_ENABLED!
    echo WINOPT_SVC_2=!WINOPT_SVC_2!
    echo WINOPT_SVC_3=!WINOPT_SVC_3!
    echo WINOPT_SVC_4=!WINOPT_SVC_4!
    echo WINOPT_SVC_RES=!WINOPT_SVC_RES!
    echo WINOPT_NIC_POWER=!WINOPT_NIC_POWER!
    echo WINOPT_NIC_USAGE=!WINOPT_NIC_USAGE!
    echo STR_DIR=!STR_DIR!
    echo STR_EXE=!STR_EXE!
    echo STR_TMP=!STR_TMP!
    echo STR_RES=!STR_RES!
    echo STR_STARTUP_LNK=!STR_STARTUP_LNK!
    echo STR_DEFER_TIMER=!STR_DEFER_TIMER!
    echo WINOPT_TIMER_MODE=!WINOPT_TIMER_MODE!
    echo WINOPT_BROWSER_MODE=!WINOPT_BROWSER_MODE!
    echo AIO_RUNTIME_PID=!AIO_RUNTIME_PID!
    echo ARG1=!WINOPT_PS_ARG1!
    echo ARG2=!WINOPT_PS_ARG2!
    echo ARG3=!WINOPT_PS_ARG3!
) >"%WINOPT_PS_DIR%\req.txt" || exit /b 1
if not defined WINOPT_PS_PIPE goto :PS_ONCE
<%WINOPT_PS_PIPE% set /p WINOPT_PS_RC= 2>nul
if not defined WINOPT_PS_RC goto :PS_DISCONNECTED
:PS_REPLY
if /i "%~4"=="SHOW" if exist "%WINOPT_PS_DIR%\out.txt" type "%WINOPT_PS_DIR%\out.txt"
exit /b !WINOPT_PS_RC!

:PS_DISCONNECTED
set "WINOPT_PS_PIPE="
:PS_ONCE
if "%~1"=="ASYNC" exit /b 1
if "%~2"=="" exit /b 1
set "WINOPT_PS_ONCE=1"
"%WINOPT_PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "$c=@(foreach($line in [IO.File]::ReadAllLines($env:WINOPT_SELF_BACKUP_SOURCE)){if($line.StartsWith('::PSHOST ')){$line.Substring(9)}});if($c[-1] -ne '#PSHOST_END'){exit 1};& ([scriptblock]::Create($c-join[Environment]::NewLine))" <nul >nul 2>&1
set "WINOPT_PS_RC=!errorlevel!"
set "WINOPT_PS_ONCE="
goto :PS_REPLY

:PS_STOP
if defined WINOPT_PS_PIPE call :PS_REQUEST QUIT "" ""
set "WINOPT_PS_PIPE="
set "WINOPT_PS_RC="
if defined WINOPT_PS_DIR rd /s /q "%WINOPT_PS_DIR%" >nul 2>&1
rd "%ProgramData%\WindowsOptimizer\tmp" >nul 2>&1
set "WINOPT_PS_DIR="
set "WINOPT_PS_ID="
exit /b 0

::HISTPS $ErrorActionPreference='Stop'
::HISTPS $rows=@(
::HISTPS 'R|PLAN\*|Doublon|Present|absent'
::HISTPS 'R|FILE\SystemRoot|SetTimerResolution.exe|Present|absent'
::HISTPS 'R|FW\Block MS Telemetry Out|Regle|Active|Inactive'
::HISTPS 'R|ENUM\*|EnhancedPowerManagementEnabled+SelectiveSuspendEnabled+SelectiveSuspendOn+WaitWakeEnabled+IdleInWorkingState|*|inf'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Enum\SCSI\*\*\Device Parameters\Disk|CacheIsPowerProtected|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Enum\NVMe\*\*\Device Parameters\Disk|CacheIsPowerProtected|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel|MitigationOptions|x002222202222222222222222222222220022222222222222,x202222202220222222202222222222220022222222222222,x002222202220222222202222222222220022222222222222|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel|MitigationAuditOptions|x022222020202202222222222222222220022220222222222|absent'
::HISTPS 'P|HKCU\Control Panel\Desktop|UserPreferencesMask|x9012038010000000|x9E1E078012000000'
::HISTPS 'P|HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System|ConsentPromptBehaviorAdmin|0|5'
::HISTPS 'P|HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System|PromptOnSecureDesktop|0|1'
::HISTPS 'P|NIC\*|ms_server+ms_msclient|Coupe|Actif'
::HISTPS 'P|NIC\*|ms_lltdio+ms_rspndr|Coupe|Actif'
::HISTPS 'R|NET\tcp|MemoryPressureProtection|Disabled|Enabled'
::HISTPS 'R|NET\tcp|MaxSynRetransmissions|2|4'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\iphlpsvc\Teredo|Type|4|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\iphlpsvc\config|Enable6to4|3|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\iphlpsvc\config|IsatapState|3|absent'
::HISTPS 'R|MP\Defender|ScanAvgCPULoadFactor+EnableLowCpuPriority+ScanScheduleDay|5/True/8|50/False/0'
::HISTPS 'P|HKCU\Software\Policies\Microsoft\Edge|BackgroundModeEnabled|0,1|absent'
::HISTPS 'P|HKCU\Software\Policies\Microsoft\Edge|StartupBoostEnabled|0,1|absent'
::HISTPS 'P|HKCU\Software\Policies\Microsoft\Edge|NewTabPagePrerenderEnabled|0,1|absent'
::HISTPS 'P|HKCU\Software\Policies\Microsoft\Edge|EfficiencyModeEnabled|0|absent'
::HISTPS 'P|HKCU\Software\Policies\Microsoft\Edge|SleepingTabsEnabled|0,1|absent'
::HISTPS 'P|HKCU\Software\Policies\Google\Chrome|BackgroundModeEnabled|0,1|absent'
::HISTPS 'R|HKCU\Software\Policies\Microsoft\Edge|HardwareAccelerationModeEnabled|1|absent'
::HISTPS 'R|HKCU\Software\Policies\Google\Chrome|HardwareAccelerationModeEnabled|1|absent'
::HISTPS 'R|HKCU\Software\Policies\Microsoft\Edge|QuicAllowed|1|absent'
::HISTPS 'R|HKCU\Software\Policies\Google\Chrome|QuicAllowed|1|absent'
::HISTPS 'R|HKCU\Software\Policies\Microsoft\Edge|DnsOverHttpsMode|automatic|absent'
::HISTPS 'R|HKCU\Software\Policies\Google\Chrome|DnsOverHttpsMode|automatic|absent'
::HISTPS 'R|HKCU\Software\Policies\Microsoft\Edge|NetworkPredictionOptions|0,2|absent'
::HISTPS 'R|HKCU\Software\Policies\Google\Chrome|NetworkPredictionOptions|0|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Edge|EdgeShoppingAssistantEnabled|0|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Edge|ShowMicrosoftRewards|0|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Edge|NewTabPageContentEnabled|0|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Edge|ShowRecommendationsEnabled|0|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Edge|SpotlightExperiencesAndRecommendationsEnabled|0|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Edge|ShowAcrobatSubscriptionButton|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\EdgeUpdate|DoNotUpdateToEdgeWithChromium|1|absent'
::HISTPS 'R|HKLM\SOFTWARE\Policies\Microsoft\MicrosoftEdge\Main|PreventFirstRunPage|1|absent'
::HISTPS 'R|HKLM\SOFTWARE\Policies\Microsoft\Edge|SleepingTabsEnabled|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\Policies\Microsoft\Edge|EfficiencyModeEnabled|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\Policies\Microsoft\Edge|BatterySaverModeAvailability|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\Policies\Google\Chrome|HighEfficiencyModeEnabled|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\Policies\Google\Chrome|BatterySaverModeAvailability|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore|SystemRestorePointCreationFrequency|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\CDPSvc|Start|3|2'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\cbdhsvc|Start|3|2'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\InventorySvc|Start|3|2'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\PcaSvc|Start|3|2'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\StateRepository|Start|3|2'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\StorSvc|Start|3|2'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\TextInputManagementService|Start|3|2'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\UsoSvc|Start|3|2'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\AssignedAccessManagerSvc|Start|4|3'
::HISTPS 'R|TASK\Microsoft\Windows\Application Experience|StartupAppTask|Desactivee|Activee'
::HISTPS 'R|TASK\Microsoft\Windows\CloudExperienceHost|CreateObjectTask|Desactivee|Activee'
::HISTPS 'R|TASK\Microsoft\Windows\PushToInstall|Registration|Desactivee|Activee'
::HISTPS 'R|TASK\Microsoft\Windows\Shell|FamilySafetyMonitor|Desactivee|Activee'
::HISTPS 'R|TASK\Microsoft\Windows\Shell|FamilySafetyRefreshTask|Desactivee|Activee'
::HISTPS 'R|TASK\Microsoft\Windows\WDI|ResolutionHost|Desactivee|Activee'
::HISTPS 'R|TASK\Microsoft\Windows\Work Folders|Work Folders Logon Synchronization|Desactivee|Activee'
::HISTPS 'R|TASK\Microsoft\Windows\Work Folders|Work Folders Maintenance Work|Desactivee|Activee'
::HISTPS 'R|HKCU\Software\Google\Chrome\Prerender|Enabled|1|absent'
::HISTPS 'R|HKCU\Software\Microsoft\Windows\CurrentVersion\GameConfigStore|GameDVR_DXGIHonorFSEWindowsCompatible|0|absent'
::HISTPS 'R|HKCU\Software\Microsoft\Windows\CurrentVersion\GameConfigStore|GameDVR_EFSEFeatureFlags|0|absent'
::HISTPS 'R|HKCU\Software\Microsoft\Windows\CurrentVersion\GameConfigStore|GameDVR_Enabled|0|absent'
::HISTPS 'R|HKCU\Software\Microsoft\Windows\CurrentVersion\GameConfigStore|GameDVR_FSEBehaviorMode|0|absent'
::HISTPS 'R|HKCU\Software\Microsoft\Windows\CurrentVersion\GameConfigStore|GameDVR_FSEBehavior|2|absent'
::HISTPS 'R|HKCU\Software\Microsoft\Windows\CurrentVersion\GameConfigStore|GameDVR_HonorUserFSEBehaviorMode|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\DirectStorage|EnableDecompressionInGPU|1|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\DirectStorage|EnableDirectStorage|1|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\DirectX|DirectStorageForceIOPriority|1|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\cs2.exe\PerfOptions|CpuPriorityClass|3|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\dwm.exe\PerfOptions|CpuPriorityClass|3|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\FortniteClient-Win64-Shipping.exe\PerfOptions|CpuPriorityClass|3|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\r5apex.exe\PerfOptions|CpuPriorityClass|3|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\VALORANT-Win64-Shipping.exe\PerfOptions|CpuPriorityClass|3|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile|NoLazyMode|1|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Config|DODownloadMode|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Serialize|StartupDelayInMSec|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\Windows\Dwm|ForceDisableFrameBuffering|1|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\Windows\Dwm|ForceDisableModeChangeAnimation|1|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\Windows\Dwm|MaxQueuedFrames|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\Windows\Dwm|UseCopyOnPresent|1|absent'
::HISTPS 'R|HKLM\SOFTWARE\NVIDIA Corporation\Global\FTS|EnableRID44231|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\NVIDIA Corporation\Global\FTS|EnableRID64640|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\NVIDIA Corporation\Global\FTS|EnableRID66610|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\NVIDIA Corporation\NvTelemetry|NvTelemetry|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e96c-e325-11ce-bfc1-08002be10318}\*|FxNonDestructiveSoftMixer|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e96c-e325-11ce-bfc1-08002be10318}\*|FxRender|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\FileSystem|MaximumOutstandingRequests|256|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\FileSystem|NativeNVMePerformance|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Power|ComputePreemption|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Power|DisableCudaContextPreemption|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Power|EnableAsyncMidBufferPreemption|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Power|EnableCEPreemption|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Power|EnableMidBufferPreemptionForHighTdrTimeout|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Power|EnableMidBufferPreemption|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Power|EnableMidGfxPreemptionVGPU|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Power|EnableMidGfxPreemption|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers|DWM_BUFFER_COUNT|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\ModernSleep|CoalescingTimerInterval|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\PnP\Pci|DmaRemappingCompatible|0|absent'
::HISTPS 'R|CLE\HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings|501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a558fe8|Attributs=2,Attributs=0,Vide|absent'
::HISTPS 'R|CLE\HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\de830923-a562-41af-a086-e3a2c6bad2da|ee12f906-d277-404b-b6da-e5fa1a576df5|Attributs=0,Vide|absent'
::HISTPS 'R|CLE\HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\SUB_ENERGYSAVER|ee12f906-d277-404b-b6da-e5fa1a576df5|Attributs=0,Vide|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl|CriticalPriorityBoost|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl|IRQ0Priority|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl|IRQ8Priority|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl|ThreadBoostType|2|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl|ThreadSchedulingModel|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel|DisableAutoBoost|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters|CacheHashTableBucketSize|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters|CacheHashTableSize|384|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters|MaxCacheEntryTtlLimit|86400|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters|MaxCacheTtl|3600|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters|MaxNegativeCacheTtl|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters|MaxSOACacheEntryTtlLimit|301,300|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters|NegativeCacheTime|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters|NegativeSOACacheTime|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters|NetFailureCacheTime|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters|ServerPriorityTimeLimit|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters|Size|3|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm\Global\Startup|SendTelemetryData|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm|DisableWriteCombining|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\stornvme\Parameters\Device|DeviceQueueDepth|32|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\stornvme\Parameters\Device|ForcedLowPowerMode|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\stornvme\Parameters\Device|FUA|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\stornvme\Parameters\Device|IdlePowerMode|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\stornvme\Parameters\Device|IoSubmissionQueueDepth|32|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\stornvme\Parameters\Device|QueueDepth|32|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\*|DelayedAckFrequency|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\*|DelayedAckTicks|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters|DefaultTTL|64,128|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters|DisableTaskOffload|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters|MaxUserPort|65534|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters|TcpTimedWaitDelay|30,32|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\ServiceProvider|DnsPriority|6|2000'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\ServiceProvider|HostsPriority|5|500'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\ServiceProvider|LocalPriority|4|499'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\ServiceProvider|NetbtPriority|7|2001'
::HISTPS 'R|NET\ipv6|NeighborCacheLimit|4096|256'
::HISTPS 'R|NET\tcp|Timestamps|Disabled|Allowed'
::HISTPS 'R|POW\54533251-82be-4824-96c1-47b60b740d00\bae08b81-2d5e-4688-ad6a-13243356654b|AC|2,5|defaut'
::HISTPS 'R|POW\54533251-82be-4824-96c1-47b60b740d00\bae08b81-2d5e-4688-ad6a-13243356654b|DC|2,5|defaut'
::HISTPS 'R|POW\de830923-a562-41af-a086-e3a2c6bad2da\e69653ca-cf7f-4f05-aa73-cb833fa90ad4|DC|20,100|defaut'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\MsMpEng.exe\PerfOptions|CpuPriorityClass|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*|LOWLATENCY|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*|Node3DLowLatency|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*|D3PCLatency|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*|F1TransitionLatency|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*|RmDisableRegistryCaching|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Power|CoalescingTimerInterval|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Power|SleepStudyDisabled|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*|PerfLevelSrc|8738,2222|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*|PowerMizerEnable|0,1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*|PowerMizerLevel|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*|PowerMizerLevelAC|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control|CoalescingTimerInterval|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Power\ModernSleep|CoalescingTimerInterval|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager|CoalescingTimerInterval|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Executive|CoalescingTimerInterval|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel|CoalescingTimerInterval|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|CoalescingTimerInterval|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power|CoalescingTimerInterval|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel|DisableExceptionChainValidation|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel|DisableTsx|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel|KernelSEHOPEnabled|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel|MinimumDpcRate|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters|FastSendDatagramThreshold|1500,65536|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\mouclass\Parameters|MouseDataQueueSize|20,32,64|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\pci\Parameters|ASPMOptOut|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters|Tcp1323Opts|1,3|absent'
::HISTPS 'R|HKCU\Control Panel\Accessibility\FilterKeys|HotkeyActive|0|absent'
::HISTPS 'R|HKCU\Control Panel\Accessibility\StickyKeys|HotkeyActive|0|absent'
::HISTPS 'R|HKCU\Control Panel\Accessibility\ToggleKeys|HotkeyActive|0|absent'
::HISTPS 'R|HKCU\Control Panel\Desktop|CursorShadow|0|absent'
::HISTPS 'R|HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|DesktopLivePreviewHoverTime|0|absent'
::HISTPS 'R|HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|ExtendedUIHoverTime|0|absent'
::HISTPS 'R|HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Privacy|ActivityHistoryEnabled|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Diagnostics\DiagTrack|UploadPermission|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\Policies\Microsoft\Windows\BITS|EnableBypassProxyForLocal|1|absent'
::HISTPS 'R|HKLM\SOFTWARE\Policies\Microsoft\Windows\CloudContent|DisableConsumerFeatures|1|absent'
::HISTPS 'R|HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection|AllowSluggishnessTelemetry|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection|DisableDeviceDiagnosticData|1|absent'
::HISTPS 'R|HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer|DisableSearchSuggestions|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\*|TcpAckFrequency|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\*|TcpDelAckTicks|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters\Interfaces\*|TcpAckFrequency|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters\Interfaces\*|TcpDelAckTicks|0|absent'
::HISTPS 'R|HKCU\Control Panel\Desktop|AutoEndTasks|1|absent'
::HISTPS 'R|HKCU\Control Panel\Desktop|ExtendedUIHoverTime|0|absent'
::HISTPS 'R|HKCU\Control Panel\Desktop|HungAppTimeout|1000,2000|absent'
::HISTPS 'R|HKCU\Control Panel\Desktop|LowLevelHooksTimeout|1000|absent'
::HISTPS 'P|HKCU\Control Panel\Desktop|SmoothScroll|1,0|absent'
::HISTPS 'R|HKCU\Control Panel\Desktop|WaitToKillAppTimeout|2000|absent'
::HISTPS 'R|HKCU\Control Panel\Desktop|WaitToKillServiceTimeout|2000|absent'
::HISTPS 'D|HKCU\Control Panel\Keyboard|InitialKeyboardIndicators|2|0'
::HISTPS 'R|HKCU\Software\Microsoft\Edge\Main|EnablePreload|1|absent'
::HISTPS 'P|HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications|Microsoft.YourPhone_8wekyb3d8bbwe|0|absent'
::HISTPS 'P|HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|ListviewWatermark|1|absent'
::HISTPS 'P|HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|ShowInfoTip|0|1'
::HISTPS 'P|HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|ShowRecommendations|0|absent'
::HISTPS 'P|HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|Start_ShowFrequent|0|absent'
::HISTPS 'P|HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|Start_ShowRecent|0|absent'
::HISTPS 'P|HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|Start_Suggestions|0|absent'
::HISTPS 'P|HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|Start_TrackDocs|0|absent'
::HISTPS 'P|HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|Start_TrackProgs|0,1|absent'
::HISTPS 'P|HKCU\SOFTWARE\Microsoft\Windows\DWM|Animations|1,0|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile|Priority|2,6|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Audio|ImmersiveAudio|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching|SearchOrderConfig|0|1'
::HISTPS 'R|HKLM\SOFTWARE\Microsoft\Windows\Windows Error Reporting|Disabled|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}\*|*ModernStandbyWoLMagicPacket|0|ndi'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}\*|*PMWiFiRekeyOffload|0|ndi'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}\*|EnableDownShift|0|ndi'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}\*|EnableLLI|1|ndi'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}\*|EnablePME|0|ndi'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}\*|WaitAutoNegComplete|0|ndi'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}\*|WakeOnLink|0|ndi'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}\*|WolShutdownLinkSpeed|2|ndi'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control|WaitToKillServiceTimeout|2000|5000'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters|DohFlags|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Dnscache\Parameters|EnableAutoDoh|2|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\mouclass\Parameters|ThreadPriority|31,15|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters|TcpAckFrequency|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters|TcpDelAckTicks|0|absent'
::HISTPS 'D|HKU\.DEFAULT\Control Panel\Keyboard|InitialKeyboardIndicators|2|2147483648'
::HISTPS 'S|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|EnableGdsMitigation|0|absent'
::HISTPS 'S|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|EnableKvashadow|0|absent'
::HISTPS 'S|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|EnableRetpoline|0|absent'
::HISTPS 'S|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|KvaOpt|0|absent'
::HISTPS 'S|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|MoveImages|0|absent'
::HISTPS 'S|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|PerformMmioMitigation|0|absent'
::HISTPS 'S|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|RestrictIndirectBranchPrediction|0|absent'
::HISTPS 'S|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|DisableBranchPrediction|0|absent'
::HISTPS 'S|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|DisableStibp|1|absent'
::HISTPS 'S|HKLM\SYSTEM\CurrentControlSet\Control\CI\Policy|WHQLSettings|1|absent'
::HISTPS 'S|HKLM\SYSTEM\CurrentControlSet\Control\Lsa|RunAsPPL|0|2'
::HISTPS 'S|HKLM\SYSTEM\CurrentControlSet\Control\Lsa|RunAsPPLBoot|0|absent'
::HISTPS 'S|HKLM\SOFTWARE\Policies\Microsoft\Windows\DeviceGuard|EnableVirtualizationBasedSecurity|0|absent'
::HISTPS 'S|HKLM\SOFTWARE\Policies\Microsoft\Windows\DeviceGuard|HypervisorEnforcedCodeIntegrity|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e96a-e325-11ce-bfc1-08002be10318}\*|EnableDIPM|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e96a-e325-11ce-bfc1-08002be10318}\*|EnableHDDParking|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e96a-e325-11ce-bfc1-08002be10318}\*|EnableHIPM|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e96a-e325-11ce-bfc1-08002be10318}\*|IoLatencyCap|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e97b-e325-11ce-bfc1-08002be10318}\*|EnableDIPM|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e97b-e325-11ce-bfc1-08002be10318}\*|EnableHDDParking|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e97b-e325-11ce-bfc1-08002be10318}\*|EnableHIPM|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e97b-e325-11ce-bfc1-08002be10318}\*|IoLatencyCap|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e97d-e325-11ce-bfc1-08002be10318}\*|D3ColdSupported|0|absent'
::HISTPS 'R|HKCU\Control Panel\Desktop|AnimateWindow|0,1|absent'
::HISTPS 'R|HKCU\Control Panel\Desktop|ComboboxAnimation|0,1|absent'
::HISTPS 'R|HKCU\Control Panel\Desktop|ListboxSmoothScrolling|0,1|absent'
::HISTPS 'R|HKCU\Control Panel\Desktop|MenuAnimation|0,1|absent'
::HISTPS 'R|HKCU\Control Panel\Desktop|MenuFade|0,1|absent'
::HISTPS 'R|HKCU\Control Panel\Desktop|SelectionFade|0,1|absent'
::HISTPS 'R|HKCU\Control Panel\Desktop|TooltipAnimation|0,1|absent'
::HISTPS 'R|HKCU\Control Panel\Desktop|UserUIEffects|0,1|absent'
::HISTPS 'P|HKCU\Software\Microsoft\Windows\CurrentVersion\Accessibility\AnimationEffects|Enabled|0|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI|AllowAIGameFeatures|0|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI|AllowClickToDo|0|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI|DisableCocreator|1|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI|DisableGenerativeFill|1|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI|DisableImageCreator|1|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI|DisableImageInsights|1|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI|SetMaximumStorageDurationForRecallSnapshots|30|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI|SetMaximumStorageSpaceForRecallSnapshots|10|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI|TurnOffSavingSnapshots|1|absent'
::HISTPS 'P|HKCU\Software\Microsoft\input\Settings|InsightsEnabled|0|absent'
::HISTPS 'P|HKCU\Software\Microsoft\Speech_OneCore\Settings\VoiceActivation\UserPreferenceForAllApps|AgentActivationEnabled|0|absent'
::HISTPS 'P|HKCU\Software\Microsoft\Windows\Shell\ClickToDo|DisableClickToDo|1|absent'
::HISTPS 'D|BCD\current|hypervisorlaunchtype|Off|absent'
::HISTPS 'D|HKCU\Control Panel\Desktop|LogPixels|96|absent'
::HISTPS 'D|HKCU\Control Panel\Desktop|Win8DpiScaling|1|0'
::HISTPS 'D|HKCU\Software\Microsoft\DirectX\UserGpuPreferences|DirectXUserGlobalSettings|AutoHDREnable=0;VRROptimizeEnable=0;SwapEffectUpgradeEnable=1;|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control|SvcHostSplitThresholdInKB|*|3670016'
::HISTPS 'R|BCD\current|bootuxdisabled|*|absent'
::HISTPS 'R|HKCU\Control Panel\Mouse|MouseDelay|0|absent'
::HISTPS 'R|HKCU\Control Panel\Mouse|RawMouseThrottleEnabled|0|absent'
::HISTPS 'R|HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments|SaveZoneInformation|2,1|absent'
::HISTPS 'P|HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer|NoRecentDocsHistory|1|absent'
::HISTPS 'P|HKCU\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy|2048|7|0'
::HISTPS 'P|HKCU\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy|32|1|absent'
::HISTPS 'R|HKCU\Software\Policies\Google\Chrome|StartupBoostEnabled|1|absent'
::HISTPS 'P|HKCU\Software\Policies\Microsoft\Edge|EdgeCollectionsEnabled|0|absent'
::HISTPS 'P|HKCU\SOFTWARE\Policies\Microsoft\Windows\CloudContent|DisableTailoredExperiences|1|absent'
::HISTPS 'P|HKCU\SOFTWARE\Policies\Microsoft\Windows\Explorer|HideCategoryView|1|absent'
::HISTPS 'R|HKLM\Software\Microsoft\PolicyManager\default\WiFi\AllowAutoConnectToWiFiSenseHotspots|Value|0|1'
::HISTPS 'R|HKLM\Software\Microsoft\PolicyManager\default\WiFi\AllowWiFiHotSpotReporting|Value|0|absent'
::HISTPS 'P|HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System|DisableStartupAnimation|1|absent'
::HISTPS 'D|HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\ReserveManager|ShippedWithReserves|0|1'
::HISTPS 'R|HKLM\SOFTWARE\NVIDIA Corporation\Global\NvSvc\Telemetry|DisplayWatchdog|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\NVIDIA Corporation\Global\NvSvc\Telemetry|NvTeleSvc|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\Policies\Google\Chrome|IntensiveWakeUpThrottlingEnabled|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\Policies\Microsoft\Edge|IntensiveWakeUpThrottlingEnabled|0|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Windows\Audio|DisableAudioEnhancement|1|absent'
::HISTPS 'R|HKLM\SOFTWARE\Policies\Microsoft\Windows\BITS|MaxBandwidthOff-Schedule|0|absent'
::HISTPS 'R|HKLM\SOFTWARE\Policies\Microsoft\Windows\BITS|MaxBandwidthOn-Schedule|0|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer|DisableAnimations|1|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer|HideRecommendedSection|1|absent'
::HISTPS 'R|HKLM\SOFTWARE\Policies\Microsoft\Windows\Psched|NonBestEffortLimit|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*|MaxFrameLatency|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0000|DisableASPM|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0000|PreferMaxPerf|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0000|RMForcedMaxPerf|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e96c-e325-11ce-bfc1-08002be10318}\*|DisableAudioEndpointDucking|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}\*|PnPCapabilities|0,24|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\FileSystem|DisableStorageQoS|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers|MaxFrameLatency|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Power|PlatformAoAcOverride|0|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters|EnableBoottrace|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|DisablePagefileEncryption|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|EnableCfg|0|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power|HiberbootEnabled|0|1'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\amdsbs\Settings\CAM|EnableHDDParking|0|1'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\hidparse\Parameters|EnableBufferedInput|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\hidparse\Parameters|EnableInputDelayOptimization|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\mouclass\Parameters|MouseTransmitTimeout|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\*|TCPNoDelay|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters|SackOpts|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters|TCPNoDelay|1|absent'
::HISTPS 'R|NET\ipv4|DhcpMediaSense|Disabled|Enabled'
::HISTPS 'D|NET\ipv4|IcmpRedirects|Disabled|Enabled'
::HISTPS 'D|NET\ipv4|SourceRoutingBehavior|Drop|DontForward'
::HISTPS 'D|NV\Base Profile|278196567|0|absent'
::HISTPS 'D|NV\Base Profile|278196727|0|absent'
::HISTPS 'D|NV\Base Profile|279476652|4|absent'
::HISTPS 'D|NV\Base Profile|279476686|0|absent'
::HISTPS 'D|NV\Base Profile|279476687|4|absent'
::HISTPS 'D|NV\Base Profile|279951208|3|absent'
::HISTPS 'D|NV\Base Profile|280859683|3|absent'
::HISTPS 'D|NV\Base Profile|281531554|0|absent'
::HISTPS 'D|NV\Base Profile|283385331|16777215|absent'
::HISTPS 'D|NV\Base Profile|283385333|0|absent'
::HISTPS 'D|NV\Base Profile|283385334|1|absent'
::HISTPS 'D|NV\Base Profile|283385335|16777215|absent'
::HISTPS 'D|NV\Base Profile|283385345|1|absent'
::HISTPS 'D|NV\Base Profile|283385346|1|absent'
::HISTPS 'D|NV\Base Profile|283385347|1|absent'
::HISTPS 'D|NV\Base Profile|283962569|2|absent'
::HISTPS 'D|NV\Base Profile|294973784|0|absent'
::HISTPS 'D|NV\Base Profile|6505105|2|absent'
::HISTPS 'D|NV\Base Profile|983226|1|absent'
::HISTPS 'D|NV\Base Profile|983227|1|absent'
::HISTPS 'D|NV\Base Profile|983295|AAAAQAAAAAA=|absent'
::HISTPS )
::HISTPS $annulables=$rows+@('R|HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a558fe8|Attributes|2,0|absent','R|HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\de830923-a562-41af-a086-e3a2c6bad2da\ee12f906-d277-404b-b6da-e5fa1a576df5|Attributes|0|absent','R|HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\SUB_ENERGYSAVER\ee12f906-d277-404b-b6da-e5fa1a576df5|Attributes|0|absent','P|HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore|RPSessionInterval|1|0','D|HKCU\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy|04|1|absent','D|HKCU\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy|08|1|absent')
::HISTPS $mode=if($amorce){$amorce}elseif($env:WINOPT_HISTORY_MODE){$env:WINOPT_HISTORY_MODE}else{'audit'}
::HISTPS $backup='SOFTWARE\WindowsOptimizer\Recuperation\'+[Security.Principal.WindowsIdentity]::GetCurrent().User.Value
::HISTPS $labels=@{R='Technique';S='Protection';P='Preference';D='Origine incertaine'}
::HISTPS $profil='SOFTWARE\WindowsOptimizer\Profil\'+[Security.Principal.WindowsIdentity]::GetCurrent().User.Value
::HISTPS $bilan=@{Code=0;Ok=0}
::HISTPS $schemes='SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes'
::HISTPS $builtin='381b4222-f694-41f0-9685-ff5bb260df2e','8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c','a1841308-3541-4fab-bc81-f71556f20b4a','e9a42b02-d5df-448d-aa00-03f14749eb61','ded574b5-45a0-4f42-8737-46345c09c238','99999999-9999-9999-9999-999999999999'
::HISTPS $guid='[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}'
::HISTPS $cache=@{}
::HISTPS $traces='EnhancedPowerManagementEnabled','SelectiveSuspendEnabled','SelectiveSuspendOn','WaitWakeEnabled'
::HISTPS function Get-Hive($path){switch -regex($path){'^HKCU\\'{[Microsoft.Win32.Registry]::CurrentUser}'^HKU\\'{[Microsoft.Win32.Registry]::Users}default{[Microsoft.Win32.Registry]::LocalMachine}}}
::HISTPS function Ask($text){
::HISTPS     if([Console]::IsInputRedirected){return Read-Host $text}
::HISTPS     Write-Host ($text+' : ') -NoNewline
::HISTPS     while($true){
::HISTPS         $k=[Console]::ReadKey($true)
::HISTPS         if($k.KeyChar -in 'o','n' -or $k.Key -eq 'Enter'){$c=([string]$k.KeyChar).Trim().ToUpperInvariant();Write-Host $c;return $c}
::HISTPS     }
::HISTPS }
::HISTPS function Get-Sub($path){$path.Substring($path.IndexOf('\')+1)}
::HISTPS function Get-Scheme{if(((powercfg /getactivescheme) -join ' ') -match $guid){$Matches[0].ToLowerInvariant()}}
::HISTPS function Read-Nv{
::HISTPS     if($null -ne $cache.Nvc){return $cache.Nvc}
::HISTPS     $exe=Join-Path $env:NPI_DIR 'nvidiaProfileInspector.exe'
::HISTPS     if([version](Get-Item -LiteralPath $exe).VersionInfo.FileVersion -ne [version]'2.4.0.29'){throw 'Version Inspector incompatible'}
::HISTPS     $svc=[Reflection.Assembly]::LoadFrom($exe).GetType('nspector.Common.DrsServiceLocator',$true).GetField('SettingService').GetValue($null)
::HISTPS     $b=$svc.GetType().BaseType;$f=[Reflection.BindingFlags]'Instance,NonPublic'
::HISTPS     $session=$b.GetMethod('DrsSession',$f,$null,[type[]]@([Action[IntPtr]],[bool],[bool]),$null)
::HISTPS     $c=@{}
::HISTPS     $act=[Action[IntPtr]]{
::HISTPS         param([IntPtr]$h)
::HISTPS         $profile=$b.GetMethod('GetProfileHandle',$f).Invoke($svc,@($h,'Base Profile'))
::HISTPS         if($profile -eq [IntPtr]::Zero){throw 'Profil NVIDIA absent'}
::HISTPS         foreach($setting in $b.GetMethod('GetProfileSettings',$f).Invoke($svc,@($h,$profile))){
::HISTPS             if($setting.isCurrentPredefined -ne 0 -or $setting.settingLocation -ne 'NVDRS_CURRENT_PROFILE_LOCATION'){continue}
::HISTPS             $id=[string][uint32]$setting.settingId
::HISTPS             $c[$id]=if($id -eq '983295'){[Convert]::ToBase64String($setting.currentValue.binaryValue)}else{[string][uint32]$setting.currentValue.dwordValue}
::HISTPS         }
::HISTPS     }
::HISTPS     $null=$session.Invoke($svc,@($act,$true,$false))
::HISTPS     $cache.Nvc=$c;$c
::HISTPS }
::HISTPS function Get-Kind($path,$name){
::HISTPS     if($path -notmatch '^HK'){return ''}
::HISTPS     $k=(Get-Hive $path).OpenSubKey((Get-Sub $path),$false)
::HISTPS     if(!$k){return ''}
::HISTPS     try{if($k.GetValueNames() -contains $name){[string]$k.GetValueKind($name)}else{''}}finally{$k.Dispose()}
::HISTPS }
::HISTPS function Read-Traces($path){
::HISTPS     $d=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey('SYSTEM\CurrentControlSet\Enum\'+$path.Substring(5)+'\Device Parameters',$false)
::HISTPS     if(!$d){return 'absent'}
::HISTPS     $w=$d.OpenSubKey('WDF',$false)
::HISTPS     try{
::HISTPS         $s=foreach($n in $traces+'IdleInWorkingState'){
::HISTPS             $k=if($n -eq 'IdleInWorkingState'){$w}else{$d}
::HISTPS             if(!$k -or $k.GetValueNames() -notcontains $n){'-';continue}
::HISTPS             switch($k.GetValueKind($n)){
::HISTPS                 'DWord'{'d'+$k.GetValue($n)}
::HISTPS                 'Binary'{'b'+[BitConverter]::ToString($k.GetValue($n)).Replace('-','')}
::HISTPS                 default{'autre'}
::HISTPS             }
::HISTPS         }
::HISTPS         return $s -join '/'
::HISTPS     }finally{if($w){$w.Dispose()};$d.Dispose()}
::HISTPS }
::HISTPS function Write-Traces($path,$state){
::HISTPS     $d=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey('SYSTEM\CurrentControlSet\Enum\'+$path.Substring(5)+'\Device Parameters',$true)
::HISTPS     if(!$d){throw 'Peripherique disparu'}
::HISTPS     $w=$d.OpenSubKey('WDF',$true)
::HISTPS     try{
::HISTPS         $s=$state.Split('/');$i=0
::HISTPS         foreach($n in $traces+'IdleInWorkingState'){
::HISTPS             $k=if($i -eq 4){$w}else{$d};$v=$s[$i++]
::HISTPS             if(!$k){continue}
::HISTPS             if($v -eq '-'){$k.DeleteValue($n,$false)}
::HISTPS             elseif($v[0] -eq 'd'){$k.SetValue($n,[int]$v.Substring(1),[Microsoft.Win32.RegistryValueKind]::DWord)}
::HISTPS             else{$k.SetValue($n,[byte[]]@(Read-Hex $v.Substring(1)),[Microsoft.Win32.RegistryValueKind]::Binary)}
::HISTPS         }
::HISTPS     }finally{if($w){$w.Dispose()};$d.Dispose()}
::HISTPS }
::HISTPS function Read-Hex($text){for($i=0;$i -lt $text.Length;$i+=2){[Convert]::ToByte($text.Substring($i,2),16)}}
::HISTPS function Get-InfTraces($path){
::HISTPS     $e=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey('SYSTEM\CurrentControlSet\Enum\'+$path.Substring(5),$false)
::HISTPS     try{$drv=[string]$e.GetValue('Driver')}finally{$e.Dispose()}
::HISTPS     if(!$drv){return @{}}
::HISTPS     $c=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey('SYSTEM\CurrentControlSet\Control\Class\'+$drv,$false)
::HISTPS     if(!$c){return @{}}
::HISTPS     try{$inf=[string]$c.GetValue('InfPath');$sec=[string]$c.GetValue('InfSection')+[string]$c.GetValue('InfSectionExt')}finally{$c.Dispose()}
::HISTPS     $id="INF|$inf|$sec"
::HISTPS     if($null -ne $cache[$id]){return $cache[$id]}
::HISTPS     $r=@{};$dir=Join-Path $env:SystemRoot 'INF'
::HISTPS     $file=Join-Path $dir $inf
::HISTPS     if($inf -and [IO.File]::Exists($file)){
::HISTPS         $text=[IO.File]::ReadAllText($file);$names=$traces -join '|'
::HISTPS         if($text -match "$names|(?m)^\s*Include\s*="){
::HISTPS             foreach($f in @([regex]::Matches($text,'(?im)^\s*Include\s*=\s*([^;\r\n]+)') | ForEach-Object {$_.Groups[1].Value.Split(',')} | ForEach-Object {$_.Trim(' ','"',"`t")} | Sort-Object -Unique)){
::HISTPS                 $more=Join-Path $dir $f
::HISTPS                 if($f -ne $inf -and [IO.File]::Exists($more)){$text+="`r`n"+[IO.File]::ReadAllText($more)}
::HISTPS             }
::HISTPS             $todo=New-Object Collections.Generic.Queue[string];$seen=@{}
::HISTPS             $todo.Enqueue($sec+'.HW');$todo.Enqueue($sec+'.Configuration')
::HISTPS             while($todo.Count -and $text -match $names){
::HISTPS                 $s=$todo.Dequeue()
::HISTPS                 if($seen[$s]){continue}
::HISTPS                 $seen[$s]=$true
::HISTPS                 foreach($b in [regex]::Matches($text,'(?ims)^\s*\['+[regex]::Escape($s)+'\][^\r\n]*(.*?)(?=^\s*\[|\z)')){
::HISTPS                     foreach($m in [regex]::Matches($b.Value,'(?im)^\s*HKR\s*,\s*(?:"")?\s*,\s*"?('+$names+')"?\s*,\s*([^,\r\n]+?)\s*,\s*"?(\w+)')){
::HISTPS                         $n=$m.Groups[1].Value;$v=$m.Groups[3].Value
::HISTPS                         if($r.ContainsKey($n)){continue}
::HISTPS                         $v=if($v -match '^0x'){[Convert]::ToInt32($v,16)}else{[int]$v}
::HISTPS                         $r[$n]=if($m.Groups[2].Value -match '^(0x)?0*1$'){'b'+$v.ToString('X2')}else{"d$v"}
::HISTPS                     }
::HISTPS                     foreach($d in 'AddReg','Needs'){foreach($m in [regex]::Matches($b.Value,'(?im)^\s*'+$d+'\s*=\s*([^;\r\n]+)')){foreach($x in $m.Groups[1].Value.Split(',')){$todo.Enqueue($x.Trim())}}}
::HISTPS                 }
::HISTPS             }
::HISTPS         }
::HISTPS     }
::HISTPS     $cache[$id]=$r;$r
::HISTPS }
::HISTPS function Get-Goal($path){
::HISTPS     $now=(Read-Traces $path).Split('/')
::HISTPS     if($now.Count -ne 5){return 'absent'}
::HISTPS     $four=$now[0..3] -join '/'
::HISTPS     if($four -notin 'd0/d0/d0/d0','d0/b00/d0/d0','-/-/-/-'){return $now -join '/'}
::HISTPS     $inf=Get-InfTraces $path
::HISTPS     $goal=@(foreach($n in $traces){if($inf.ContainsKey($n)){$inf[$n]}else{'-'}})
::HISTPS     $goal+=if($four -ne '-/-/-/-' -and $now[4] -eq 'd0'){'-'}else{$now[4]}
::HISTPS     $goal -join '/'
::HISTPS }
::HISTPS function Get-Task($path,$name){
::HISTPS     if(!$cache.Taches){$cache.Taches=New-Object -ComObject Schedule.Service;$cache.Taches.Connect()}
::HISTPS     try{$cache.Taches.GetFolder($path.Substring(4)).GetTask($name)}catch{}
::HISTPS }
::HISTPS function Read-Links($path){
::HISTPS     if(!$cache.Liens){$cache.Liens=@(Get-CimInstance -Namespace root/StandardCimv2 -ClassName MSFT_NetAdapterBindingSettingData)}
::HISTPS     $card=@(Get-Cards | Where-Object InterfaceGuid -eq $path.Substring(4))[0].Name
::HISTPS     $r=@{};foreach($b in $cache.Liens){if($b.Name -eq $card){$r[$b.ComponentID]=[bool]$b.Enabled}};$r
::HISTPS }
::HISTPS function Get-Cards{
::HISTPS     if(!$cache.Cartes){$cache.Cartes=@(Get-CimInstance -Namespace root/StandardCimv2 -ClassName MSFT_NetAdapter | Where-Object {$_.HardwareInterface -and !$_.Virtual})}
::HISTPS     $cache.Cartes
::HISTPS }
::HISTPS function Read-Defender{
::HISTPS     if(!$cache.Mp){$cache.Mp=@(Get-CimInstance -Namespace root/Microsoft/Windows/Defender -ClassName MSFT_MpPreference -ErrorAction SilentlyContinue)}
::HISTPS     $cache.Mp[0]
::HISTPS }
::HISTPS function Get-PlanLabel($id){
::HISTPS     $k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey("$schemes\$id",$false)
::HISTPS     if($k){try{[string]$k.GetValue('FriendlyName')}finally{$k.Dispose()}}
::HISTPS }
::HISTPS function Get-State($path,$name){
::HISTPS     switch -regex($path){
::HISTPS         '^POW\\'{
::HISTPS             $k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($schemes+'\'+$path.Substring(4),$false)
::HISTPS             if(!$k){return 'absent'}
::HISTPS             try{$v=$k.GetValue($name+'SettingIndex');if($null -eq $v){return 'absent'};return [string]$v}finally{$k.Dispose()}
::HISTPS         }
::HISTPS         '^ENUM\\'{return Read-Traces $path}
::HISTPS         '^PLAN\\'{if($null -eq (Get-PlanLabel $path.Substring(5))){return 'absent'};return 'Present'}
::HISTPS         '^FILE\\'{if([IO.File]::Exists((Join-Path $env:SystemRoot $name))){return 'Present'};return 'absent'}
::HISTPS         '^CLE\\'{
::HISTPS             $k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey((Get-Sub $path.Substring(4))+'\'+$name,$false)
::HISTPS             if(!$k){return 'absent'}
::HISTPS             try{
::HISTPS                 $v=@($k.GetValueNames())
::HISTPS                 if($k.SubKeyCount -or $v.Count -gt 1 -or ($v.Count -and $v[0] -ne 'Attributes')){return 'autre'}
::HISTPS                 if($v.Count){return 'Attributs='+$k.GetValue('Attributes')}
::HISTPS                 return 'Vide'
::HISTPS             }finally{$k.Dispose()}
::HISTPS         }
::HISTPS         '^FW\\'{
::HISTPS             $k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey('SYSTEM\CurrentControlSet\Services\SharedAccess\Parameters\FirewallPolicy\FirewallRules',$false)
::HISTPS             if(!$k){return 'absent'}
::HISTPS             try{$rules=@(foreach($n in $k.GetValueNames()){$v=[string]$k.GetValue($n);if($v.Contains('|Name='+$path.Substring(3)+'|') -and $v.Contains('|Action=Block|') -and $v.Contains('|Dir=Out|')){$v}})}finally{$k.Dispose()}
::HISTPS             if(!$rules.Count -or (Get-State 'HKLM\SYSTEM\CurrentControlSet\Services\mpssvc' 'Start') -eq '4'){return 'absent'}
::HISTPS             if($rules -like '*|Active=TRUE|*'){return 'Active'}
::HISTPS             return 'Inactive'
::HISTPS         }
::HISTPS         '^TASK\\'{$j=Get-Task $path $name;if(!$j){return 'absent'};if($j.Enabled){return 'Activee'};return 'Desactivee'}
::HISTPS         '^NIC\\'{
::HISTPS             $links=Read-Links $path;$ids=$name.Split('+')
::HISTPS             if(!$links.Count -or ($ids | Where-Object {!$links.ContainsKey($_)})){return 'absent'}
::HISTPS             if(!($ids | Where-Object {!$links[$_]})){return 'Actif'}
::HISTPS             if(!$links['ms_tcpip'] -or $links['ms_lltdio'] -or $links['ms_rspndr'] -or ($ids | Where-Object {$links[$_]})){return 'Mixte'}
::HISTPS             return 'Coupe'
::HISTPS         }
::HISTPS         '^MP\\'{
::HISTPS             $p=Read-Defender
::HISTPS             if(!$p){return 'absent'}
::HISTPS             return (@(foreach($n in $name.Split('+')){[string]$p.$n}) -join '/')
::HISTPS         }
::HISTPS         '^NET\\(tcp|ipv4|ipv6)$'{
::HISTPS             if(!$cache[$path]){$cache[$path]=switch($path){'NET\tcp'{Get-NetTCPSetting -SettingName Internet}'NET\ipv4'{Get-NetIPv4Protocol}'NET\ipv6'{Get-NetIPv6Protocol}}}
::HISTPS             if($null -eq $cache[$path].$name){throw 'Lecture reseau impossible'}
::HISTPS             return [string]$cache[$path].$name
::HISTPS         }
::HISTPS         '^BCD\\'{
::HISTPS             if(!$cache[$path]){$text=bcdedit /enum '{current}';if($LASTEXITCODE){throw 'Lecture BCD impossible'};$cache[$path]=$text}
::HISTPS             $bcd=$cache[$path]
::HISTPS             if(($bcd -join "`n") -match ('(?im)^'+$name+'\s+(\S+)')){return $Matches[1]}
::HISTPS             return 'absent'
::HISTPS         }
::HISTPS         '^NV\\'{$c=Read-Nv;if($c.ContainsKey($name)){return $c[$name]};return 'absent'}
::HISTPS     }
::HISTPS     $k=(Get-Hive $path).OpenSubKey((Get-Sub $path),$false)
::HISTPS     if(!$k){return 'absent'}
::HISTPS     try{
::HISTPS         if($k.GetValueNames() -notcontains $name){return 'absent'}
::HISTPS         switch($k.GetValueKind($name)){
::HISTPS             'DWord'{return [string][BitConverter]::ToUInt32([BitConverter]::GetBytes([int]$k.GetValue($name)),0)}
::HISTPS             'String'{return [string]$k.GetValue($name)}
::HISTPS             'Binary'{return 'x'+[BitConverter]::ToString($k.GetValue($name)).Replace('-','')}
::HISTPS             default{return 'autre'}
::HISTPS         }
::HISTPS     }finally{$k.Dispose()}
::HISTPS }
::HISTPS function Set-State($path,$name,$state,$kind){
::HISTPS     switch -regex($path){
::HISTPS         '^POW\\'{
::HISTPS             $scheme,$sub,$setting=$path.Substring(4).Split('\')
::HISTPS             $null=& powercfg.exe ('/set'+$name.ToLowerInvariant()+'valueindex') $scheme $sub $setting $state
::HISTPS             if($LASTEXITCODE){throw 'Ecriture powercfg refusee'}
::HISTPS             if($scheme -eq (Get-Scheme)){
::HISTPS                 $null=& powercfg.exe /setactive $scheme
::HISTPS                 if($LASTEXITCODE){throw 'Reactivation du plan impossible'}
::HISTPS             }
::HISTPS         }
::HISTPS         '^ENUM\\'{Write-Traces $path $state}
::HISTPS         '^PLAN\\'{
::HISTPS             $id=$path.Substring(5);$file=Join-Path $env:WINOPT_BACKUP_DIR "plan-$id.pow"
::HISTPS             if($state -eq 'absent'){
::HISTPS                 $null=& powercfg.exe /export $file $id
::HISTPS                 if($LASTEXITCODE -or ![IO.File]::Exists($file)){throw 'Sauvegarde du plan impossible'}
::HISTPS                 $null=& powercfg.exe /delete $id
::HISTPS             }else{$null=& powercfg.exe /import $file $id}
::HISTPS         }
::HISTPS         '^FILE\\'{
::HISTPS             $in=Join-Path $env:SystemRoot $name;$out=Join-Path $env:WINOPT_BACKUP_DIR "Windows-$name"
::HISTPS             if($state -eq 'absent'){Move-Item -LiteralPath $in -Destination $out -Force}else{Copy-Item -LiteralPath $out -Destination $in}
::HISTPS         }
::HISTPS         '^CLE\\'{
::HISTPS             $k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey((Get-Sub $path.Substring(4)),$true)
::HISTPS             if(!$k){throw 'Cle disparue'}
::HISTPS             try{
::HISTPS                 if($state -eq 'absent'){$k.DeleteSubKey($name)}
::HISTPS                 else{
::HISTPS                     $s=$k.CreateSubKey($name)
::HISTPS                     try{if($state -ne 'Vide'){$s.SetValue('Attributes',[int]$state.Substring(10),[Microsoft.Win32.RegistryValueKind]::DWord)}}finally{$s.Dispose()}
::HISTPS                 }
::HISTPS             }finally{$k.Dispose()}
::HISTPS         }
::HISTPS         '^FW\\'{
::HISTPS             $null=& netsh.exe advfirewall firewall set rule ('name='+$path.Substring(3)) dir=out new $(if($state -eq 'Active'){'enable=yes'}else{'enable=no'})
::HISTPS             if($LASTEXITCODE){throw 'Regle de pare-feu refusee'}
::HISTPS         }
::HISTPS         '^TASK\\'{(Get-Task $path $name).Enabled=$state -eq 'Activee'}
::HISTPS         '^NIC\\'{
::HISTPS             $card=@(Get-Cards | Where-Object InterfaceGuid -eq $path.Substring(4))[0].Name
::HISTPS             $card=[Management.Automation.WildcardPattern]::Escape($card)
::HISTPS             if($state -eq 'Actif'){Enable-NetAdapterBinding -Name $card -ComponentID $name.Split('+')}else{Disable-NetAdapterBinding -Name $card -ComponentID $name.Split('+')}
::HISTPS             $cache.Remove('Liens')
::HISTPS         }
::HISTPS         '^MP\\'{
::HISTPS             $a,$b,$c=$state.Split('/')
::HISTPS             Set-MpPreference -ScanAvgCPULoadFactor ([byte]$a) -EnableLowCpuPriority ($b -eq 'True') -ScanScheduleDay ([int]$c)
::HISTPS             $cache.Remove('Mp')
::HISTPS         }
::HISTPS         '^BCD\\'{
::HISTPS             if($state -eq 'absent'){$null=& bcdedit.exe /deletevalue '{current}' $name}else{$null=& bcdedit.exe /set '{current}' $name on}
::HISTPS             if($LASTEXITCODE){throw 'Ecriture BCD refusee'}
::HISTPS         }
::HISTPS         '^NET\\ipv4$'{
::HISTPS             $null=& netsh.exe int ip set global ($name.ToLowerInvariant()+'='+$state.ToLowerInvariant())
::HISTPS             if($LASTEXITCODE){throw 'Ecriture IP refusee'}
::HISTPS         }
::HISTPS         '^NET\\tcp$'{
::HISTPS             $s=$state.ToLowerInvariant()
::HISTPS             if($name -eq 'MemoryPressureProtection'){$null=& netsh.exe int tcp set security "mpp=$s" "profiles=$s"}else{$null=& netsh.exe int tcp set global ($name.ToLowerInvariant()+'='+$s)}
::HISTPS             if($LASTEXITCODE){throw 'Ecriture TCP refusee'}
::HISTPS         }
::HISTPS         '^NET\\ipv6$'{Set-NetIPv6Protocol -NeighborCacheLimitEntries ([uint32]$state)}
::HISTPS         '^HK'{
::HISTPS             $k=(Get-Hive $path).OpenSubKey((Get-Sub $path),$true)
::HISTPS             if(!$k){throw 'Cle disparue'}
::HISTPS             try{
::HISTPS                 if($state -eq 'absent'){$k.DeleteValue($name,$false)}
::HISTPS                 elseif($kind -eq 'Binary'){$k.SetValue($name,[byte[]]@(Read-Hex $state.Substring(1)),[Microsoft.Win32.RegistryValueKind]::Binary)}
::HISTPS                 elseif($kind -eq 'String'){$k.SetValue($name,$state,[Microsoft.Win32.RegistryValueKind]::String)}
::HISTPS                 else{$k.SetValue($name,[BitConverter]::ToInt32([BitConverter]::GetBytes([uint32]$state),0),[Microsoft.Win32.RegistryValueKind]::DWord)}
::HISTPS             }finally{$k.Dispose()}
::HISTPS         }
::HISTPS     }
::HISTPS     $cache.Remove($path)
::HISTPS     if((Get-State $path $name) -cne $state -or ($state -ne 'absent' -and (Get-Kind $path $name) -ne $kind)){throw 'Relecture differente'}
::HISTPS }
::HISTPS function Get-Paths($path){
::HISTPS     $id='CHEMINS|'+$path
::HISTPS     if(!$cache.ContainsKey($id)){$cache[$id]=@(Find-Paths $path)}
::HISTPS     $cache[$id]
::HISTPS }
::HISTPS function Get-Children($key){
::HISTPS     $k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($key,$false)
::HISTPS     if($k){try{$k.GetSubKeyNames()}finally{$k.Dispose()}}
::HISTPS }
::HISTPS function Find-Paths($path){
::HISTPS     if($path -eq 'PLAN\*'){
::HISTPS         $label=Get-PlanLabel 'e9a42b02-d5df-448d-aa00-03f14749eb61';$active=Get-Scheme
::HISTPS         if($label -and $active){Get-Children $schemes | Where-Object {$_ -match "^$guid$" -and $_ -ne $active -and $builtin -notcontains $_ -and (Get-PlanLabel $_) -ceq $label} | ForEach-Object {'PLAN\'+$_}}
::HISTPS         Get-ChildItem -LiteralPath $env:WINOPT_BACKUP_DIR -Filter 'plan-*.pow' -ErrorAction SilentlyContinue | Where-Object {$_.BaseName -match "^plan-($guid)$"} | ForEach-Object {$p='PLAN\'+$_.BaseName.Substring(5);if((Get-State $p '') -eq 'absent'){$p}}
::HISTPS         return
::HISTPS     }
::HISTPS     if($path -eq 'NIC\*'){Get-Cards | ForEach-Object {'NIC\'+$_.InterfaceGuid};return}
::HISTPS     if($path -match '^(ENUM\\\*$|HKLM\\.+\\Enum\\(\w+)\\\*\\\*\\(.+)$)'){
::HISTPS         $root='SYSTEM\CurrentControlSet\Enum\';$tail=$Matches[3]
::HISTPS         $buses=if($Matches[2]){$Matches[2]}else{'HID','USB','USBSTOR','PCI','ACPI'}
::HISTPS         foreach($bus in $buses){foreach($dev in (Get-Children ($root+$bus))){foreach($inst in (Get-Children "$root$bus\$dev")){if($tail){"HKLM\$root$bus\$dev\$inst\$tail"}else{"ENUM\$bus\$dev\$inst"}}}}
::HISTPS         return
::HISTPS     }
::HISTPS     if($path -match '^POW\\'){
::HISTPS         $k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($schemes,$false)
::HISTPS         if(!$k){return}
::HISTPS         try{$gone=@(Get-Paths 'PLAN\*');$k.GetSubKeyNames() | Where-Object {$_ -match "^$guid$" -and $gone -notcontains ('PLAN\'+$_)} | ForEach-Object {'POW\'+$_.ToLowerInvariant()+'\'+$path.Substring(4)}}finally{$k.Dispose()}
::HISTPS         return
::HISTPS     }
::HISTPS     if($path -notmatch '^HK' -or $path -notmatch '\\\*$'){return $path}
::HISTPS     $parent=$path.Substring(0,$path.LastIndexOf('\'))
::HISTPS     $k=(Get-Hive $parent).OpenSubKey((Get-Sub $parent),$false)
::HISTPS     if(!$k){return}
::HISTPS     try{$k.GetSubKeyNames() | Where-Object {if($parent -match '\\Class\\'){$_ -match '^\d{4}$'}else{$_ -match "^\{$guid\}$"}} | ForEach-Object {"$parent\$_"}}finally{$k.Dispose()}
::HISTPS }
::HISTPS function Get-Target($path,$name,$target){
::HISTPS     if($target -eq 'ndi'){
::HISTPS         $k=(Get-Hive $path).OpenSubKey((Get-Sub $path)+'\Ndi\Params\'+$name,$false)
::HISTPS         if(!$k){return}
::HISTPS         try{$v=$k.GetValue('default');if($null -ne $v){return [string]$v}}finally{$k.Dispose()}
::HISTPS         return
::HISTPS     }
::HISTPS     if($target -eq 'inf'){return Get-Goal $path}
::HISTPS     if($target -ne 'defaut'){return $target}
::HISTPS     $scheme,$sub,$setting=$path.Substring(4).Split('\')
::HISTPS     $k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey("SYSTEM\CurrentControlSet\Control\Power\PowerSettings\$sub\$setting\DefaultPowerSchemeValues\$scheme",$false)
::HISTPS     if($k){try{$v=$k.GetValue($name+'SettingIndex');if($null -ne $v){return [string]$v}}finally{$k.Dispose()}}
::HISTPS }
::HISTPS function Get-Identity($path){
::HISTPS     if($path -notmatch '\\Class\\'){return ''}
::HISTPS     $k=(Get-Hive $path).OpenSubKey((Get-Sub $path),$false)
::HISTPS     if(!$k){return ''}
::HISTPS     try{$v=$k.GetValue('NetCfgInstanceId');if(!$v){$v=$k.GetValue('MatchingDeviceId')};return [string]$v}finally{$k.Dispose()}
::HISTPS }
::HISTPS function Expected-Kind($path,$name,$target){
::HISTPS     if($path -notmatch '^HK'){return ''}
::HISTPS     if($target -eq 'ndi' -or $name -in 'DnsOverHttpsMode','AutoEndTasks','HungAppTimeout','WaitToKillAppTimeout','WaitToKillServiceTimeout','InitialKeyboardIndicators','MouseDelay','DirectXUserGlobalSettings','HotkeyActive','CursorShadow','MenuAnimation','MenuFade','SelectionFade','TooltipAnimation'){return 'String'}
::HISTPS     if($name -in 'MitigationOptions','MitigationAuditOptions','UserPreferencesMask'){return 'Binary'}
::HISTPS     return 'DWord'
::HISTPS }
::HISTPS function Get-Plans{
::HISTPS     $active=Get-Scheme
::HISTPS     $plans=powercfg /list
::HISTPS     if(!$active -or $LASTEXITCODE){throw 'Lecture des plans impossible'}
::HISTPS     foreach($l in $plans){
::HISTPS         if($l -notmatch "($guid)\s+\((.+)\)"){continue}
::HISTPS         $g=$Matches[1].ToLowerInvariant();$name=$Matches[3]
::HISTPS         if($g -ne $active -and $builtin -notcontains $g -and $name -match '^(high performance|haute performance|performances .lev.es)$'){
::HISTPS             Write-Host "[A VERIFIER] Plan inactif $g ($name) : doublon possible, conserve."
::HISTPS         }
::HISTPS     }
::HISTPS }
::HISTPS function Test-Used($name){
::HISTPS     $exe=Join-Path $env:SystemRoot $name
::HISTPS     $motif='(?i)('+[regex]::Escape($env:SystemRoot)+'|%windir%|%systemroot%)\\'+[regex]::Escape($name)
::HISTPS     if(Get-Process ([IO.Path]::GetFileNameWithoutExtension($name)) -ErrorAction SilentlyContinue | Where-Object Path -eq $exe){return $true}
::HISTPS     $tail='Microsoft\Windows\Start Menu\Programs\Startup\*.lnk'
::HISTPS     $files=@(Get-ChildItem -Path (Join-Path $env:ProgramData $tail),(Join-Path (Split-Path $env:PUBLIC) ('*\AppData\Roaming\'+$tail)) -Force -ErrorAction SilentlyContinue)
::HISTPS     $files+=@(Get-ChildItem -LiteralPath (Join-Path $env:SystemRoot 'System32\Tasks') -Recurse -File -Force -ErrorAction SilentlyContinue)
::HISTPS     foreach($h in 'HKCU:','HKLM:'){
::HISTPS         $k=Get-Item -LiteralPath "$h\Software\Microsoft\Windows\CurrentVersion\Run" -ErrorAction SilentlyContinue
::HISTPS         if($k -and (@($k.GetValueNames() | ForEach-Object {[string]$k.GetValue($_)}) -join '|') -match $motif){return $true}
::HISTPS     }
::HISTPS     foreach($l in $files){
::HISTPS         if([Text.Encoding]::GetEncoding(28591).GetString([IO.File]::ReadAllBytes($l.FullName)).Replace([string][char]0,'') -match $motif){return $true}
::HISTPS     }
::HISTPS     return $false
::HISTPS }
::HISTPS function Same($path,$a,$b){
::HISTPS     if($path -like 'ENUM\*'){$a=$a -replace '/[^/]*$';$b=$b -replace '/[^/]*$'}
::HISTPS     $a -ceq $b
::HISTPS }
::HISTPS function Test-Own($path,$name){
::HISTPS     if($path -like 'FILE\*'){return Test-Used $name}
::HISTPS     if($name -eq 'UserPreferencesMask'){return $env:DESACTIVER_ANIMATIONS -eq '1' -or (Get-State 'HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects' 'VisualFXSetting') -eq '2' -or (Get-State 'HKCU\Control Panel\Desktop\WindowMetrics' 'MinAnimate') -eq '0'}
::HISTPS     if($name -in 'ConsentPromptBehaviorAdmin','PromptOnSecureDesktop'){return $env:DESACTIVER_UAC -eq '1' -or (Get-State 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' 'EnableLUA') -eq '0'}
::HISTPS     if($name -like 'ScanAvg*'){return (Get-State 'HKLM\SOFTWARE\WindowsOptimizer\DefenderPerf' 'Captured') -eq '1'}
::HISTPS     if($name -in 'ShowRecommendationsEnabled','SpotlightExperiencesAndRecommendationsEnabled','ShowAcrobatSubscriptionButton'){return [bool](Get-ChildItem -Path (Join-Path $env:WINOPT_BACKUP_DIR 'recommended-*.json') -ErrorAction SilentlyContinue | Select-String -SimpleMatch $name -Quiet)}
::HISTPS     if($name -in 'DoNotUpdateToEdgeWithChromium','PreventFirstRunPage'){return -not [IO.File]::Exists((Join-Path ${env:ProgramFiles(x86)} 'Microsoft\Edge\Application\msedge.exe'))}
::HISTPS     if($name -eq 'HiberbootEnabled'){return (Get-State 'HKLM\SYSTEM\CurrentControlSet\Control\Power' 'HibernateEnabled') -eq '0'}
::HISTPS     return $false
::HISTPS }
::HISTPS function Get-Done{
::HISTPS     $done=@{}
::HISTPS     $root=Split-Path $backup
::HISTPS     foreach($sid in (Get-Children $root)){
::HISTPS         $k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey("$root\$sid",$false)
::HISTPS         $moi="$root\$sid" -eq $backup
::HISTPS         try{foreach($n in $k.GetValueNames()){try{foreach($r in ([string]$k.GetValue($n) | ConvertFrom-Json)){foreach($i in $r){
::HISTPS             if($i.Classe -eq 'P' -and ($moi -or $i.Chemin -notlike 'HKCU\*') -and ($i.Etat -in 'applique','restaure' -or $i.Essai)){$done[$i.Chemin+'|'+$i.Nom]=$true}
::HISTPS         }}}catch{}}}finally{$k.Dispose()}
::HISTPS     }
::HISTPS     $done
::HISTPS }
::HISTPS function Find-Old{
::HISTPS     $done=Get-Done
::HISTPS     foreach($row in $rows){
::HISTPS         $class,$path,$name,$old,$target=$row.Split('|')
::HISTPS         if($path -like 'NV\*' -and (!$env:WINOPT_HISTORY_NV -or $cache.NvFailed)){continue}
::HISTPS         try{$paths=@(Get-Paths $path)}catch{Write-Warning "$path : $_";continue}
::HISTPS         foreach($p in $paths){
::HISTPS             try{
::HISTPS                 $now=Get-State $p $name
::HISTPS                 if($now -eq 'absent' -or ($old -ne '*' -and $old.Split(',') -cnotcontains $now)){continue}
::HISTPS                 $goal=Get-Target $p $name $target
::HISTPS                 if($now -ceq $goal -or (Test-Own $p $name)){continue}
::HISTPS                 $kind=Get-Kind $p $name
::HISTPS                 $id=Get-Identity $p
::HISTPS                 $group=$class;$choix=$path -match '^HK'
::HISTPS                 if(!$goal -or $kind -ne (Expected-Kind $p $name $target) -or ($p -match '\\Class\\' -and !$id)){$group='D';$choix=$false}
::HISTPS                 elseif($name -eq 'CacheIsPowerProtected' -and (Get-State $p 'UserWriteCacheSetting') -ne 'absent'){$group='D'}
::HISTPS                 [pscustomobject]@{Classe=$group;Chemin=$p;Nom=$name;Type=$kind;Actuel=$now;Cible=$goal;Ligne=$row;Carte=$id;Etat='prevu';Essai=$false;Choix=$choix;Deja=$done.ContainsKey($p+'|'+$name)}
::HISTPS             }catch{
::HISTPS                 if($path -like 'NV\*'){$cache.NvFailed=$true}
::HISTPS                 Write-Warning "$p : $name : $_"
::HISTPS             }
::HISTPS         }
::HISTPS     }
::HISTPS }
::HISTPS function Get-Label($r,$from,$to){
::HISTPS     $what=$r.Chemin+' : '+$r.Nom
::HISTPS     if($r.Chemin -like 'ENUM\*'){return 'Energie de l appareil '+$r.Chemin.Substring(5)+' : '+$(if($to -eq $r.Actuel){'ancien reglage'}else{'reglage du pilote'})}
::HISTPS     $what+' = '+$from+' -> '+$to
::HISTPS }
::HISTPS $infos=@{
::HISTPS     'LogPixels'=@('Echelle d affichage forcee a 100% - ancien reglage Windows 8','[O] Revenir a la gestion automatique Windows 11 (conseille sauf echelle perso)')
::HISTPS     'Win8DpiScaling'=@('Ancien mode d echelle Windows 8 - peut casser le multi-ecran','[O] Revenir au mode natif Windows 11 (conseille sauf echelle perso)')
::HISTPS     'HiberbootEnabled'=@('Demarrage rapide Windows (Fast Startup) desactive','[Entree] Conserver a 0 : arret complet plus propre pour pilotes et jeux')
::HISTPS     'InitialKeyboardIndicators'=@('Verr Num (pave numerique) actif au demarrage','[Entree] Conserver : preference personnelle')
::HISTPS     'DirectXUserGlobalSettings'=@('Reglage global DirectX (VRR / AutoHDR / SwapEffect)','[Entree] Conserver si regle dans Windows, sinon [O]')
::HISTPS     'SvcHostSplitThresholdInKB'=@('Seuil de regroupement des services Windows (svchost)','[O] Remettre au defaut Windows')
::HISTPS     'ShippedWithReserves'=@('Stockage reserve Windows Update desactive','[Entree] Conserver si voulu, ou [O] pour revenir au defaut Windows')
::HISTPS     'PnPCapabilities'=@('Economie d energie de la carte reseau (peut venir du pilote)','[Entree] Conserver : [5] Reseau gere deja la carte')
::HISTPS     'PlatformAoAcOverride'=@('Desactivation de la veille moderne (Modern Standby)','[Entree] Conserver si voulu sur portable, sinon [O]')
::HISTPS     'EnableBoottrace'=@('Trace de demarrage Windows desactivee','[Entree] Conserver ou [O] pour revenir au defaut')
::HISTPS     'PerfLevelSrc'=@('Reglage d alimentation GPU - peut venir de MSI Afterburner','[Entree] Conserver si vous utilisez Afterburner, sinon [O]')
::HISTPS     'PowerMizerEnable'=@('Reglage PowerMizer GPU - peut venir de MSI Afterburner','[Entree] Conserver si vous utilisez Afterburner, sinon [O]')
::HISTPS     'PowerMizerLevel'=@('Niveau PowerMizer GPU - peut venir de MSI Afterburner','[Entree] Conserver si vous utilisez Afterburner, sinon [O]')
::HISTPS     'PowerMizerLevelAC'=@('Niveau PowerMizer secteur - peut venir de MSI Afterburner','[Entree] Conserver si vous utilisez Afterburner, sinon [O]')
::HISTPS     'CacheIsPowerProtected'=@('Cache disque marque protege contre coupure - risque perte de donnees','[O] Retirer si le PC n a pas d onduleur')
::HISTPS     'hypervisorlaunchtype'=@('Hyperviseur Windows (VBS/WSL/VM) coupe au demarrage','Conserve : gere dans [8] Protections Windows')
::HISTPS     'IcmpRedirects'=@('Redirections reseau ICMP coupees (durcissement reseau)','Conserve : reglage reseau courant')
::HISTPS     'SourceRoutingBehavior'=@('Routage source IP coupe (durcissement reseau)','Conserve : reglage reseau courant')
::HISTPS }
::HISTPS function Show-Item($r,$explain){
::HISTPS     $effet=if($r.Classe -eq 'D' -and !$r.Choix){'conserver'}elseif($r.Cible -eq 'absent'){'supprimer'}else{'remettre a '+$r.Cible}
::HISTPS     if($explain -and $infos.ContainsKey($r.Nom)){
::HISTPS         $info=$infos[$r.Nom]
::HISTPS         Write-Host ('  ['+$labels[$r.Classe]+'] '+$info[0]) -ForegroundColor Cyan
::HISTPS         Write-Host ('    Conseil : '+$info[1]) -ForegroundColor Yellow
::HISTPS         Write-Host ('    Detail  : '+(Get-Label $r $r.Actuel $effet))
::HISTPS         return
::HISTPS     }
::HISTPS     Write-Host ('  ['+$labels[$r.Classe]+'] '+(Get-Label $r $r.Actuel $effet))
::HISTPS }
::HISTPS function Save-Batch{
::HISTPS     $json=ConvertTo-Json -Depth 4 -Compress -InputObject @($items)
::HISTPS     $key.SetValue($lot,$json)
::HISTPS     $key.Flush()
::HISTPS     if($key.GetValue($lot) -cne $json){throw 'Sauvegarde illisible, operation interrompue.'}
::HISTPS }
::HISTPS function Invoke-Batch($restore){
::HISTPS     $lock=[Threading.Mutex]::new($false,'Global\WindowsOptimizer-History')
::HISTPS     $held=$false;$key=$null
::HISTPS     try{
::HISTPS         try{$held=$lock.WaitOne(0)}catch [Threading.AbandonedMutexException]{$held=$true}
::HISTPS         if(!$held){throw 'Autre nettoyage en cours.'}
::HISTPS         $lm=[Microsoft.Win32.Registry]::LocalMachine
::HISTPS         if($restore){
::HISTPS             $key=$lm.OpenSubKey($backup,$true)
::HISTPS             if(!$key){Write-Host 'Aucune sauvegarde de nettoyage pour ce compte Windows.';return}
::HISTPS             $lot=$key.GetValueNames() | Where-Object {$_ -match "^\d{8}-\d{6}-\d{7}-$guid$"} | Sort-Object | Select-Object -Last 1
::HISTPS             if(!$lot){Write-Host 'Aucune sauvegarde en attente pour ce compte Windows.';return}
::HISTPS             $items=@($key.GetValue($lot) | ConvertFrom-Json | ForEach-Object {$_})
::HISTPS             if(!$items.Count){throw 'Sauvegarde vide'}
::HISTPS             foreach($r in $items){
::HISTPS                 if($r.Etat -notin 'prevu','enCours','applique','restaure'){throw 'Sauvegarde incompatible'}
::HISTPS                 if($r.Etat -in 'prevu','restaure'){continue}
::HISTPS                 Write-Host (Get-Label $r $r.Cible $r.Actuel)
::HISTPS             }
::HISTPS             if((Ask 'Annuler le dernier nettoyage ? [O/N]') -ne 'O'){return}
::HISTPS             $from='Cible';$to='Actuel'
::HISTPS         }else{
::HISTPS             $null=[IO.Directory]::CreateDirectory($env:WINOPT_BACKUP_DIR)
::HISTPS             $key=$lm.CreateSubKey($backup)
::HISTPS             $lot=(Get-Date -Format 'yyyyMMdd-HHmmss-fffffff')+'-'+[guid]::NewGuid()
::HISTPS             Save-Batch
::HISTPS             Write-Host "Sauvegarde : HKLM\$backup : $lot"
::HISTPS             $from='Actuel';$to='Cible'
::HISTPS         }
::HISTPS         $ok=0;$ko=0;$max=$items.Count
::HISTPS         for($at=0;$at -lt $max;$at+=25){
::HISTPS             $part=@($(for($i=$at;$i -lt $max -and $i -lt $at+25;$i++){$items[$(if($restore){$max-1-$i}else{$i})]}) | Where-Object {!$restore -or $_.Etat -notin 'prevu','restaure'})
::HISTPS             if(!$part.Count){continue}
::HISTPS             if(!$restore){foreach($r in $part){$r.Etat='enCours'};Save-Batch}
::HISTPS             foreach($r in $part){
::HISTPS                 $sure=$false
::HISTPS                 try{
::HISTPS                     $class,$path,$name,$old,$target=$r.Ligne.Split('|')
::HISTPS                     $validRow=if($restore){$r.Ligne.Length -gt 2 -and ($annulables -ccontains $r.Ligne -or ($annulables | ForEach-Object {$_.Substring(2)}) -ccontains $r.Ligne.Substring(2))}else{$rows -ccontains $r.Ligne}
::HISTPS                     if(!$validRow -or $path -like 'NV\*' -or $name -cne $r.Nom -or
::HISTPS                         ($old -ne '*' -and $old.Split(',') -cnotcontains $r.Actuel) -or @(Get-Paths $path) -cnotcontains $r.Chemin -or
::HISTPS                         (Expected-Kind $path $name $target) -ne $r.Type -or !$r.Cible){throw 'Reglage incompatible ou peripherique absent'}
::HISTPS                     if((Get-Identity $r.Chemin) -ne $r.Carte){throw 'Carte modifiee'}
::HISTPS                     if(!(Same $r.Chemin (Get-Target $r.Chemin $name $target) $r.Cible)){throw 'Cible modifiee'}
::HISTPS                     $cache.Remove($r.Chemin)
::HISTPS                     $now=Get-State $r.Chemin $name
::HISTPS                     $kind=Get-Kind $r.Chemin $name
::HISTPS                     if(($now -eq 'absent' -and $kind) -or ($now -ne 'absent' -and $kind -ne $r.Type)){throw 'Type modifie'}
::HISTPS                     if(!$restore -or $now -cne $r.Actuel){
::HISTPS                         if(!(Same $r.Chemin $now $r.$from)){throw 'Valeur modifiee entre-temps, conservee'}
::HISTPS                         if($restore -and $r.Etat -eq 'enCours' -and (Ask "Ecriture non confirmee pour $name. Retablir ? [O/N]") -ne 'O'){throw 'Action non confirmee'}
::HISTPS                         $sure=$true
::HISTPS                         Set-State $r.Chemin $name $r.$to $r.Type
::HISTPS                     }
::HISTPS                     $r.Etat=if($restore){'restaure'}else{'applique'}
::HISTPS                     $ok++
::HISTPS                 }catch{
::HISTPS                     if(!$restore){
::HISTPS                         $r.Essai=$sure
::HISTPS                         if($sure){$cache.Remove($r.Chemin);$sure=try{(Get-State $r.Chemin $r.Nom) -cne $r.Actuel}catch{$true}}
::HISTPS                         if(!$sure){$r.Etat='prevu'}
::HISTPS                     }
::HISTPS                     $ko++;Write-Host ('[AVERTISSEMENT] '+$r.Chemin+' : '+$r.Nom+' : '+$_.Exception.Message)
::HISTPS                 }
::HISTPS             }
::HISTPS             Save-Batch
::HISTPS         }
::HISTPS         if(!($items | Where-Object Etat -in 'applique','enCours')){
::HISTPS             if($restore -or ($items | Where-Object {$_.Classe -eq 'P' -and $_.Essai})){$key.SetValue($lot+'.termine',$key.GetValue($lot))}
::HISTPS             $key.DeleteValue($lot)
::HISTPS         }elseif($restore){
::HISTPS             Write-Host 'Sauvegarde conservee pour reessai.'
::HISTPS             if(!$ok -and (Ask 'Rien de plus ne peut etre retabli. Passer a la sauvegarde precedente la prochaine fois ? [O/N]') -eq 'O'){
::HISTPS                 $key.SetValue($lot+'.termine',$key.GetValue($lot))
::HISTPS                 $key.DeleteValue($lot)
::HISTPS             }
::HISTPS         }
::HISTPS         $bilan.Ok=$ok
::HISTPS         Write-Host ("Valeurs conformes apres relecture : $ok. Echecs ou conflits : $ko.")
::HISTPS         if($ok){Write-Host 'Redemarrez le PC pour tout prendre en compte.'}
::HISTPS     }finally{
::HISTPS         if($key){$key.Dispose()}
::HISTPS         if($held){$lock.ReleaseMutex()}
::HISTPS         $lock.Dispose()
::HISTPS     }
::HISTPS }
::HISTPS function Write-Checks{
::HISTPS     $active=Get-Scheme
::HISTPS     if(!$active){Write-Warning 'Plan actif inconnu';return}
::HISTPS     $perf=$active -eq '99999999-9999-9999-9999-999999999999'
::HISTPS     $lnk=Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Startup\SetTimerResolution.exe - Raccourci.lnk'
::HISTPS     $hasLnk=Test-Path -LiteralPath $lnk
::HISTPS     Write-Host ('Plan actif : '+$(if($perf){'Performances maximales de WindowsOptimizer'}else{'autre plan'}))
::HISTPS     $notes=@()
::HISTPS     $shortcut=$null
::HISTPS     if($hasLnk){
::HISTPS         try{
::HISTPS             $shortcut=(New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
::HISTPS             if(![IO.File]::Exists($shortcut.TargetPath)){$notes+='Cible du raccourci du timer introuvable.'}
::HISTPS         }catch{$notes+='Raccourci du timer illisible.'}
::HISTPS     }
::HISTPS     if($perf -and !$hasLnk){$notes+='Performance Max sans raccourci du timer : relancez la section [7] Energie.'}
::HISTPS     if(!$perf -and $hasLnk){$notes+='Raccourci du timer hors Performance Max : relancez la section [7] Energie.'}
::HISTPS     if($perf -and $shortcut -and $shortcut.Arguments -like '*timer_startup.ps1*'){$notes+='Nouvelle mesure du timer prevue a la prochaine connexion.'}
::HISTPS     elseif($perf -and $hasLnk -and !(Get-Process SetTimerResolution -ErrorAction SilentlyContinue)){$notes+='SetTimerResolution ne tourne pas : verifiez le raccourci de demarrage.'}
::HISTPS     $net=Get-Item -LiteralPath 'HKLM:\SOFTWARE\WindowsOptimizer\NetworkState' -ErrorAction SilentlyContinue
::HISTPS     if($net -and $net.ValueCount -and !$perf){$notes+='Sauvegarde reseau en attente hors Performance Max : relancez Eco pour restaurer TCP et RSS.'}
::HISTPS     if(Test-Path -LiteralPath 'HKLM:\SOFTWARE\WindowsOptimizer\DefenderPerf'){$notes+='Anciens allegements Defender sauvegardes : [9] puis [3] pour les annuler.'}
::HISTPS     $legacy=@()
::HISTPS     if(Get-ScheduledTask -TaskName 'WindowsOptimizer SetTimerResolution' -ErrorAction SilentlyContinue){$legacy+='tache planifiee du timer'}
::HISTPS     if((Get-State 'HKCU\Software\Microsoft\Windows\CurrentVersion\RunOnce' 'WindowsOptimizer_TimerCalibrate') -ne 'absent'){$legacy+='calibrage RunOnce'}
::HISTPS     if(Test-Path -LiteralPath (Join-Path $env:ProgramFiles 'OptimizerAllInOne')){$legacy+='dossier OptimizerAllInOne'}
::HISTPS     $bcd=(bcdedit /enum '{current}' 2>$null) -join "`n"
::HISTPS     if(!$LASTEXITCODE -and (($bcd -match '(?im)^disabledynamictick\s+(yes|oui|on|true)\s*$') -ne $perf)){$notes+='BCD disabledynamictick et profil energie a verifier.'}
::HISTPS     if(((Get-State 'HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel' 'GlobalTimerResolutionRequests') -eq '1') -ne $perf){$notes+='GlobalTimerResolutionRequests et profil energie a verifier.'}
::HISTPS     $trFile=Join-Path $env:LOCALAPPDATA 'WindowsOptimizer\timer_resolution.txt'
::HISTPS     if([IO.File]::Exists($trFile) -and (([IO.File]::ReadAllText($trFile)).Trim() -match '^5500(\b|;)')){$notes+='Resolution timer a 5500 : verifiez le minimum materiel ou relancez Energie au repos.'}
::HISTPS     $lm=[Microsoft.Win32.Registry]::LocalMachine
::HISTPS     $okOvr=$lm.OpenSubKey('SOFTWARE\WindowsOptimizer\PowerOverlay',$false)
::HISTPS     if($okOvr){try{if($okOvr.GetValue('Captured') -eq 1){$notes+='Mode d alimentation precedent sauvegarde : [V] puis [4] pour le retablir.'}}finally{$okOvr.Dispose()}}
::HISTPS     $okCi=$lm.OpenSubKey('SOFTWARE\WindowsOptimizer\DeviceInstaller',$false)
::HISTPS     if($okCi){try{if($okCi.GetValue('Captured') -eq 1){$notes+='Reglage DisableCoInstallers precedent sauvegarde : [V] puis [4] pour le retablir.'}}finally{$okCi.Dispose()}}
::HISTPS     $okSvc=$lm.OpenSubKey('SOFTWARE\WindowsOptimizer\Services',$false)
::HISTPS     if($okSvc){try{if($okSvc.ValueCount -gt 0){$notes+=('Etat initial de '+$okSvc.ValueCount+' service(s) sauvegarde : [V] puis [4] pour le retablir.')}}finally{$okSvc.Dispose()}}
::HISTPS     foreach($v in 'useplatformclock','useplatformtick','tscsyncpolicy'){if($bcd -match ('(?im)^'+$v+'\s')){$legacy+=('BCD '+$v)}}
::HISTPS     if($legacy.Count){$notes+=('Anciens elements du timer : '+($legacy -join ', ')+'. La section [7] Energie les retire.')}
::HISTPS     if($env:WINOPT_HISTORY_NV -and $null -eq $cache.Nvc){$notes+='Profil NVIDIA non lu : verifiez le pilote et Profile Inspector.'}
::HISTPS     try{$o=Get-CimInstance Win32_Process -Filter "Name='explorer.exe'" | Select-Object -First 1 | Invoke-CimMethod -MethodName GetOwner;if($o.User -and $o.User -ne $env:USERNAME){$notes+=('Reglages utilisateur lus pour '+$env:USERNAME+', session ouverte par '+$o.User+' : lancez le script depuis cette session.')}}catch{}
::HISTPS     foreach($n in $notes){Write-Host ('[A VERIFIER] '+$n)}
::HISTPS }
::HISTPS function Write-Ntfs{
::HISTPS     $gaming=@();$stock=@();$now=@()
::HISTPS     foreach($row in 'NtfsDisableLastAccessUpdate|2147483649|absent,2147483650,2147483651','NtfsDisable8dot3NameCreation|1|absent,2','NtfsDisableCompression|1|absent,0','NtfsMemoryUsage|2|absent,0,1','NtfsMftZoneReservation|2|absent,0,1'){
::HISTPS         $name,$fast,$base=$row.Split('|')
::HISTPS         $v=Get-State 'HKLM\SYSTEM\CurrentControlSet\Control\FileSystem' $name
::HISTPS         $now+="$name=$v";$gaming+=$fast.Split(',') -contains $v;$stock+=$base.Split(',') -contains $v
::HISTPS     }
::HISTPS     if($gaming -notcontains $false){Write-Host '[OK] NTFS : reglages Gaming en place.'}
::HISTPS     elseif($stock -notcontains $false){Write-Host '[INFO] NTFS : valeurs de Windows, comme le profil Normal. Gaming les accelere dans [3] Disques.'}
::HISTPS     else{Write-Host ('[A VERIFIER] NTFS : ni Gaming ni Windows ('+($now -join ', ')+'). Relancez [3] Disques.')}
::HISTPS }
::HISTPS function Get-Follow{
::HISTPS     $seen=@{};$zone=$false
::HISTPS     $add={param($p,$n) $id=($p+'|'+$n).ToLowerInvariant();if(!$seen.ContainsKey($id)){$seen[$id]=$true;$p+'|'+$n}}
::HISTPS     foreach($line in $lignes){
::HISTPS         if($line -ceq ':OPTIMISATIONS_SYSTEME'){$zone=$true}
::HISTPS         if($line -ceq ':APPLIQUER_PROFIL_SECURITE'){break}
::HISTPS         if(!$zone){continue}
::HISTPS         if($line -match '^\s*set "WINOPT_SVC_[234]=([^"]+)"'){
::HISTPS             foreach($n in $Matches[1].Split(';')){if($n -match '^[\w.-]+$'){& $add ('HKLM\SYSTEM\CurrentControlSet\Services\'+$n) 'Start'}}
::HISTPS             continue
::HISTPS         }
::HISTPS         if($line -notmatch 'reg add "(HK(?:LM|CU)\\[^"!]+)" /v (?:"([^"!]+)"|([^\s"!]+)) /t REG_(?:DWORD|SZ) '){continue}
::HISTPS         $path=$Matches[1];$name=[string]$Matches[2]+[string]$Matches[3]
::HISTPS         if($line -match '^\s*for %%(\w) in \(([^)]+)\) do '){
::HISTPS             $var='%%'+$Matches[1]
::HISTPS             foreach($n in ($Matches[2] -split '\s+')){if($n){& $add ($path -creplace $var,$n) ($name -creplace $var,$n)}}
::HISTPS         }elseif(($path+$name) -notmatch '%'){& $add $path $name}
::HISTPS     }
::HISTPS     foreach($p in (Get-Paths ('HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*'))){
::HISTPS         foreach($n in 'EnableUlps','EnableUlps_NA','DisableDynamicPstate'){& $add $p $n}
::HISTPS     }
::HISTPS     foreach($p in (Get-Paths ('HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}\*'))){
::HISTPS         $k=(Get-Hive $p).OpenSubKey((Get-Sub $p),$false)
::HISTPS         if($k){try{$names=@($k.GetValueNames() | Where-Object {$_ -like '[*]*' -and $k.GetValueKind($_) -eq 'String'})}finally{$k.Dispose()};foreach($n in $names){& $add $p $n}}
::HISTPS     }
::HISTPS     'NET\tcp|CongestionProvider'
::HISTPS     'PLAN|Plan d alimentation'
::HISTPS }
::HISTPS function Read-Follow($entry){
::HISTPS     $p,$n=$entry.Split('|')
::HISTPS     if($p -eq 'PLAN'){return [string](Get-Scheme)}
::HISTPS     return [string](Get-State $p $n)
::HISTPS }
::HISTPS function Get-ZoneHash{
::HISTPS     $a=[Array]::IndexOf($lignes,':OPTIMISATIONS_SYSTEME');$b=[Array]::IndexOf($lignes,':APPLIQUER_PROFIL_SECURITE')
::HISTPS     if($a -lt 0 -or $b -le $a){throw 'Script incomplet'}
::HISTPS     $sha=[Security.Cryptography.SHA256]::Create()
::HISTPS     try{return [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::ASCII.GetBytes(($lignes[$a..$b] -join "`n")))).Replace('-','')}finally{$sha.Dispose()}
::HISTPS }
::HISTPS function Save-Profile($nouveau){
::HISTPS     $lm=[Microsoft.Win32.Registry]::LocalMachine
::HISTPS     if(!$nouveau){
::HISTPS         $k=$lm.OpenSubKey($profil,$false)
::HISTPS         if(!$k){return}
::HISTPS         $k.Dispose()
::HISTPS     }
::HISTPS     $values=@(foreach($e in Get-Follow){try{$e+'|'+(Read-Follow $e)}catch{}})
::HISTPS     $k=$lm.CreateSubKey($profil)
::HISTPS     try{
::HISTPS         if($nouveau){$k.SetValue('Usage',$env:PROFIL_USAGE);$k.SetValue('Date',(Get-Date -Format 'dd/MM/yyyy HH:mm'));$k.SetValue('Script',(Get-ZoneHash))}
::HISTPS         $k.SetValue('Energie',$(if((Get-Scheme) -eq '99999999-9999-9999-9999-999999999999'){'0'}else{'1'}))
::HISTPS         $k.SetValue('Valeurs',[string[]]$values,[Microsoft.Win32.RegistryValueKind]::MultiString)
::HISTPS     }finally{$k.Dispose()}
::HISTPS }
::HISTPS function Test-Profile{
::HISTPS     $k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($profil,$false)
::HISTPS     if(!$k){
::HISTPS         Write-Host '[INFO] Profil pas encore enregistre : lancez [O] Tout optimiser une fois.' -ForegroundColor Cyan
::HISTPS         Write-Host '       Ensuite, cet ecran dira si une valeur a change.'
::HISTPS         return
::HISTPS     }
::HISTPS     try{$usage=[string]$k.GetValue('Usage');$power=[string]$k.GetValue('Energie');$date=$k.GetValue('Date');$zone=$k.GetValue('Script');$saved=@($k.GetValue('Valeurs'))}finally{$k.Dispose()}
::HISTPS     if($usage -notin '0','1' -or $power -notin '0','1' -or !$saved.Count){throw 'Profil enregistre illisible'}
::HISTPS     $bilan.Code+=4*[int]$usage+8*[int]$power
::HISTPS     Write-Host ('Votre profil : '+$(if($usage -eq '0'){'Gaming'}else{'Normal'})+' + '+$(if($power -eq '0'){'Performance Max'}else{'Eco'})+', applique le '+$date)
::HISTPS     $now=@{};foreach($e in Get-Follow){$now[$e]=$true}
::HISTPS     $total=0;$diff=@()
::HISTPS     foreach($v in $saved){
::HISTPS         $p,$n,$avant=$v.Split('|',3)
::HISTPS         if(!$now.ContainsKey($p+'|'+$n)){
::HISTPS             if($p -notmatch '\\Class\\'){continue}
::HISTPS         }
::HISTPS         $total++
::HISTPS         try{$apres=Read-Follow ($p+'|'+$n)}catch{continue}
::HISTPS         if($apres -cne $avant){$diff+=[pscustomobject]@{Nom=$n;Avant=$avant;Apres=$apres;Chemin=$p}}
::HISTPS     }
::HISTPS     if($diff.Count){
::HISTPS         $bilan.Code+=2
::HISTPS         Write-Host ('[A CORRIGER] '+$diff.Count+' reglage(s) sur '+$total+' ont change depuis :') -ForegroundColor Yellow
::HISTPS         foreach($d in ($diff | Select-Object -First 8)){Write-Host ('   '+$d.Nom+' : '+$d.Avant+' -> '+$d.Apres+'  ('+$(if($d.Chemin -match '\\Services\\'){'service '}else{''})+($d.Chemin -split '\\')[-1]+')')}
::HISTPS         if($diff.Count -gt 8){Write-Host ('   ... et '+($diff.Count-8)+' autre(s).')}
::HISTPS         Write-Host '   Cause possible : mise a jour de Windows ou d un pilote, autre logiciel, ou vous.'
::HISTPS     }else{Write-Host ('[OK] '+$total+' reglages verifies, tous en place.') -ForegroundColor Green}
::HISTPS     if($zone -cne (Get-ZoneHash)){Write-Host '[INFO] Le script a evolue depuis : relancez [O] pour appliquer sa derniere version.' -ForegroundColor Cyan}
::HISTPS }
::HISTPS if($mode -match '^amorce(\d+)$'){
::HISTPS     $from=[int]$Matches[1]
::HISTPS     if($from -lt $rows.Count){$rows=@($rows[$from..($from+39)]);$null=@(Find-Old 3>$null)}
::HISTPS     else{$lignes=[IO.File]::ReadAllLines($env:WINOPT_SELF_BACKUP_SOURCE);$null=Get-ZoneHash;$null=@(foreach($e in Get-Follow){try{Read-Follow $e}catch{}});$bilan.Code=1}
::HISTPS     exit $bilan.Code
::HISTPS }
::HISTPS if($mode -in 'bilan','save','suivi'){$lignes=[IO.File]::ReadAllLines($env:WINOPT_SELF_BACKUP_SOURCE)}
::HISTPS if($mode -eq 'suivi'){Save-Profile $false;exit $bilan.Code}
::HISTPS if($mode -eq 'save'){Save-Profile $true;$bilan.Code=100;exit $bilan.Code}
::HISTPS function Restore-SavedOverrides{
::HISTPS     $lm=[Microsoft.Win32.Registry]::LocalMachine
::HISTPS     $ck=$lm.OpenSubKey('SOFTWARE\WindowsOptimizer\PowerOverlay',$false)
::HISTPS     if($ck){
::HISTPS         try{
::HISTPS             if($ck.GetValue('Captured') -eq 1){
::HISTPS                 $acP=[int]$ck.GetValue('AcPresent',0);$acV=[string]$ck.GetValue('AcValue','')
::HISTPS                 $dcP=[int]$ck.GetValue('DcPresent',0);$dcV=[string]$ck.GetValue('DcValue','')
::HISTPS                 $pk=$lm.OpenSubKey('SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes',$true)
::HISTPS                 if($pk){
::HISTPS                     try{
::HISTPS                         $curAc=if($pk.GetValueNames() -contains 'ActiveOverlayAcPowerScheme'){[string]$pk.GetValue('ActiveOverlayAcPowerScheme')}else{$null}
::HISTPS                         $curDc=if($pk.GetValueNames() -contains 'ActiveOverlayDcPowerScheme'){[string]$pk.GetValue('ActiveOverlayDcPowerScheme')}else{$null}
::HISTPS                         $expAc=if($acP -eq 1){$acV}else{$null}
::HISTPS                         $expDc=if($dcP -eq 1){$dcV}else{$null}
::HISTPS                         if($curAc -ne $expAc -or $curDc -ne $expDc){
::HISTPS                             if((Ask 'Retablir le mode d alimentation (overlay) precedent ? [O/N]') -eq 'O'){
::HISTPS                                 if($acP -eq 1){$pk.SetValue('ActiveOverlayAcPowerScheme',$acV,[Microsoft.Win32.RegistryValueKind]::String)}else{$pk.DeleteValue('ActiveOverlayAcPowerScheme',$false)}
::HISTPS                                 if($dcP -eq 1){$pk.SetValue('ActiveOverlayDcPowerScheme',$dcV,[Microsoft.Win32.RegistryValueKind]::String)}else{$pk.DeleteValue('ActiveOverlayDcPowerScheme',$false)}
::HISTPS                                 if(-not ('WinOptOverlayApi' -as [type])){Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; public static class WinOptOverlayApi { [DllImport("powrprof.dll")] public static extern uint PowerSetUserConfiguredACPowerMode(ref Guid g); [DllImport("powrprof.dll")] public static extern uint PowerSetUserConfiguredDCPowerMode(ref Guid g); }' -ErrorAction SilentlyContinue}
::HISTPS                                 $gAc=[Guid]::Empty;$gDc=[Guid]::Empty
::HISTPS                                 if($acP -eq 1 -and [Guid]::TryParse($acV,[ref]$gAc)){$null=[WinOptOverlayApi]::PowerSetUserConfiguredACPowerMode([ref]$gAc)}elseif($acP -eq 0){$null=[WinOptOverlayApi]::PowerSetUserConfiguredACPowerMode([ref]$gAc)}
::HISTPS                                 if($dcP -eq 1 -and [Guid]::TryParse($dcV,[ref]$gDc)){$null=[WinOptOverlayApi]::PowerSetUserConfiguredDCPowerMode([ref]$gDc)}elseif($dcP -eq 0){$null=[WinOptOverlayApi]::PowerSetUserConfiguredDCPowerMode([ref]$gDc)}
::HISTPS                                 $null=& powercfg.exe /setactive SCHEME_CURRENT 2>$null
::HISTPS                                 $chkAc=if($pk.GetValueNames() -contains 'ActiveOverlayAcPowerScheme'){[string]$pk.GetValue('ActiveOverlayAcPowerScheme')}else{$null}
::HISTPS                                 $chkDc=if($pk.GetValueNames() -contains 'ActiveOverlayDcPowerScheme'){[string]$pk.GetValue('ActiveOverlayDcPowerScheme')}else{$null}
::HISTPS                                 if($chkAc -eq $expAc -and $chkDc -eq $expDc){
::HISTPS                                     $lm.DeleteSubKeyTree('SOFTWARE\WindowsOptimizer\PowerOverlay',$false)
::HISTPS                                     Write-Host '[OK] Mode d alimentation precedent retabli.' -ForegroundColor Green
::HISTPS                                 }else{Write-Host '[AVERTISSEMENT] Mode d alimentation partiellement retabli ; sauvegarde conservee.' -ForegroundColor Yellow}
::HISTPS                             }
::HISTPS                         }
::HISTPS                     }finally{$pk.Dispose()}
::HISTPS                 }
::HISTPS             }
::HISTPS         }finally{$ck.Dispose()}
::HISTPS     }
::HISTPS     $ik=$lm.OpenSubKey('SOFTWARE\WindowsOptimizer\DeviceInstaller',$false)
::HISTPS     if($ik){
::HISTPS         try{
::HISTPS             if($ik.GetValue('Captured') -eq 1){
::HISTPS                 $pr=[int]$ik.GetValue('Present',0);$kd=[string]$ik.GetValue('Kind','DWord');$vl=$ik.GetValue('Value',$null)
::HISTPS                 $dk=$lm.OpenSubKey('SOFTWARE\Microsoft\Windows\CurrentVersion\Device Installer',$true)
::HISTPS                 if($dk){
::HISTPS                     try{
::HISTPS                         $curP=$dk.GetValueNames() -contains 'DisableCoInstallers'
::HISTPS                         $curV=if($curP){$dk.GetValue('DisableCoInstallers')}else{$null}
::HISTPS                         if(($pr -eq 0 -and $curP) -or ($pr -eq 1 -and (-not $curP -or [string]$curV -cne [string]$vl))){
::HISTPS                             if((Ask 'Retablir DisableCoInstallers a son etat precedent ? [O/N]') -eq 'O'){
::HISTPS                                 if($pr -eq 1){$rk=[Microsoft.Win32.RegistryValueKind]::Parse([Microsoft.Win32.RegistryValueKind],$kd);$dk.SetValue('DisableCoInstallers',$vl,$rk)}else{$dk.DeleteValue('DisableCoInstallers',$false)}
::HISTPS                                 $chkP=$dk.GetValueNames() -contains 'DisableCoInstallers'
::HISTPS                                 $chkV=if($chkP){$dk.GetValue('DisableCoInstallers')}else{$null}
::HISTPS                                 if(($pr -eq 0 -and -not $chkP) -or ($pr -eq 1 -and $chkP -and [string]$chkV -ceq [string]$vl)){
::HISTPS                                     $lm.DeleteSubKeyTree('SOFTWARE\WindowsOptimizer\DeviceInstaller',$false)
::HISTPS                                     Write-Host '[OK] DisableCoInstallers retabli.' -ForegroundColor Green
::HISTPS                                 }else{Write-Host '[AVERTISSEMENT] DisableCoInstallers non confirme ; sauvegarde conservee.' -ForegroundColor Yellow}
::HISTPS                             }
::HISTPS                         }
::HISTPS                     }finally{$dk.Dispose()}
::HISTPS                 }
::HISTPS             }
::HISTPS         }finally{$ik.Dispose()}
::HISTPS     }
::HISTPS     $sk=$lm.OpenSubKey('SOFTWARE\WindowsOptimizer\Services',$false)
::HISTPS     if($sk){
::HISTPS         $names=@();$pending=@();$same=@();$bad=@();$missing=@()
::HISTPS         try{
::HISTPS             $names=@($sk.GetValueNames() | Sort-Object)
::HISTPS             foreach($sn in $names){
::HISTPS                 if($sk.GetValueKind($sn) -ne [Microsoft.Win32.RegistryValueKind]::DWord){$bad+=$sn;continue}
::HISTPS                 $exp=$sk.GetValue($sn,$null)
::HISTPS                 if(-not($exp -is [int])){$bad+=$sn;continue}
::HISTPS                 $tk=$lm.OpenSubKey('SYSTEM\CurrentControlSet\Services\'+$sn,$false)
::HISTPS                 if(-not $tk){$missing+=$sn;continue}
::HISTPS                 try{$cur=$tk.GetValue('Start',$null)}finally{$tk.Dispose()}
::HISTPS                 if(-not($cur -is [int]) -or $cur -ne $exp){$pending+=[pscustomobject]@{Nom=$sn;Exp=[int]$exp}}else{$same+=$sn}
::HISTPS             }
::HISTPS         }finally{$sk.Dispose()}
::HISTPS         if($names.Count -eq 0){
::HISTPS             $lm.DeleteSubKeyTree('SOFTWARE\WindowsOptimizer\Services',$false)
::HISTPS         }elseif($pending.Count -eq 0){
::HISTPS             if($bad.Count -eq 0){
::HISTPS                 $skw=$lm.OpenSubKey('SOFTWARE\WindowsOptimizer\Services',$true)
::HISTPS                 if($skw){
::HISTPS                     try{
::HISTPS                         foreach($sn in $same){$skw.DeleteValue($sn,$false)}
::HISTPS                         foreach($sn in $missing){Write-Host ('[INFO] Service '+$sn+' absent : entree de sauvegarde retiree.') -ForegroundColor Cyan;$skw.DeleteValue($sn,$false)}
::HISTPS                         $remain=$skw.ValueCount
::HISTPS                     }finally{$skw.Dispose()}
::HISTPS                     if($remain -eq 0){
::HISTPS                         $lm.DeleteSubKeyTree('SOFTWARE\WindowsOptimizer\Services',$false)
::HISTPS                         Write-Host '[OK] Services deja a leur etat initial ; sauvegarde nettoyee.' -ForegroundColor Green
::HISTPS                     }
::HISTPS                 }
::HISTPS             }else{
::HISTPS                 Write-Host ('[AVERTISSEMENT] '+$bad.Count+' entree(s) invalide(s) conservee(s) dans la sauvegarde des services.') -ForegroundColor Yellow
::HISTPS             }
::HISTPS         }elseif((Ask ('Retablir '+$pending.Count+' service(s) Windows a leur etat initial ? [O/N]')) -eq 'O'){
::HISTPS             $svcOk=0;$svcKo=$bad.Count
::HISTPS             $skw=$lm.OpenSubKey('SOFTWARE\WindowsOptimizer\Services',$true)
::HISTPS             if($skw){
::HISTPS                 try{
::HISTPS                     foreach($item in $pending){
::HISTPS                         try{
::HISTPS                             $tkw=$lm.OpenSubKey('SYSTEM\CurrentControlSet\Services\'+$item.Nom,$true)
::HISTPS                             if(-not $tkw){throw 'open'}
::HISTPS                             try{$tkw.SetValue('Start',$item.Exp,[Microsoft.Win32.RegistryValueKind]::DWord)}finally{$tkw.Dispose()}
::HISTPS                             $tkr=$lm.OpenSubKey('SYSTEM\CurrentControlSet\Services\'+$item.Nom,$false)
::HISTPS                             $chk=if($tkr){try{$tkr.GetValue('Start',$null)}finally{$tkr.Dispose()}}else{$null}
::HISTPS                             if(-not($chk -is [int] -and $chk -eq $item.Exp)){throw 'verify'}
::HISTPS                             $skw.DeleteValue($item.Nom,$false)
::HISTPS                             $svcOk++
::HISTPS                         }catch{$svcKo++;Write-Host ('[AVERTISSEMENT] Service '+$item.Nom+' non confirme (Start attendu '+$item.Exp+').') -ForegroundColor Yellow}
::HISTPS                     }
::HISTPS                     foreach($sn in $same){$skw.DeleteValue($sn,$false)}
::HISTPS                     foreach($sn in $missing){Write-Host ('[INFO] Service '+$sn+' absent : entree de sauvegarde retiree.') -ForegroundColor Cyan;$skw.DeleteValue($sn,$false)}
::HISTPS                     $remain=$skw.ValueCount
::HISTPS                 }finally{$skw.Dispose()}
::HISTPS                 if($svcKo -eq 0 -and $remain -eq 0){
::HISTPS                     $lm.DeleteSubKeyTree('SOFTWARE\WindowsOptimizer\Services',$false)
::HISTPS                     Write-Host ('[OK] '+$svcOk+' service(s) retabli(s) a leur etat initial.') -ForegroundColor Green
::HISTPS                 }else{
::HISTPS                     Write-Host ('[AVERTISSEMENT] '+$svcOk+' service(s) retabli(s), '+$svcKo+' echec(s) ; sauvegarde conservee pour les services restants.') -ForegroundColor Yellow
::HISTPS                 }
::HISTPS                 if($svcOk -gt 0){Write-Host 'Redemarrez le PC pour appliquer les services retablis.'}
::HISTPS             }
::HISTPS         }
::HISTPS     }
::HISTPS }
::HISTPS if($mode -eq 'restore'){Invoke-Batch $true;Restore-SavedOverrides;exit $bilan.Code}
::HISTPS $list=@(Find-Old)
::HISTPS $n=@{R=0;S=0;P=0;D=0}
::HISTPS foreach($r in $list){$n[$r.Classe]++}
::HISTPS if($mode -eq 'pre'){
::HISTPS     $items=@($list | Where-Object {$_.Classe -in 'R','S' -or ($_.Classe -eq 'P' -and !$_.Deja)})
::HISTPS     $n.P=@($list | Where-Object {$_.Classe -eq 'P' -and $_.Deja}).Count
::HISTPS     if($items.Count){try{Invoke-Batch $false}catch{Write-Warning $_}}
::HISTPS     $bilan.Code=100+[Math]::Min(999,$bilan.Ok)+1000*[Math]::Min(999,$n.P)+$(if($bilan.Ok -ne $items.Count){1000000}else{0})
::HISTPS }
::HISTPS if($mode -eq 'bilan'){
::HISTPS     $pNew=@($list | Where-Object {$_.Classe -eq 'P' -and !$_.Deja}).Count
::HISTPS     $pDeja=$n.P-$pNew
::HISTPS     if($n.R+$n.S+$pNew){$bilan.Code=1}
::HISTPS     if($n.R){Write-Host ('[A CORRIGER] '+$n.R+' reste(s) technique(s) d une ancienne version.') -ForegroundColor Yellow}else{Write-Host '[OK] Aucun reste technique d une ancienne version.' -ForegroundColor Green}
::HISTPS     if($n.S){Write-Host ('[A CORRIGER] '+$n.S+' protection(s) de Windows affaiblie(s) par une ancienne version.') -ForegroundColor Yellow}else{Write-Host '[OK] Aucune protection affaiblie par une ancienne version.' -ForegroundColor Green}
::HISTPS     if($pNew){Write-Host ('[A CORRIGER] '+$pNew+' ancienne(s) preference(s) a remettre comme Windows.') -ForegroundColor Yellow}
::HISTPS     if($pDeja){Write-Host ('[INFO] '+$pDeja+' ancienne(s) preference(s) revenue(s) : [2] les remet comme Windows.') -ForegroundColor Cyan}
::HISTPS     if($n.D){Write-Host ('[INFO] '+$n.D+' valeur(s) d origine incertaine, conservee(s) : [3] pour choisir.') -ForegroundColor Cyan}
::HISTPS     Write-Host ''
::HISTPS     Test-Profile
::HISTPS     $bilan.Code+=100
::HISTPS }
::HISTPS if($mode -eq 'audit'){
::HISTPS     $sure=@($list | Where-Object Classe -ne 'D');$autres=@($list | Where-Object Classe -eq 'D')
::HISTPS     if($sure.Count){foreach($r in $sure){Show-Item $r $false}}else{Write-Host '[OK] Aucun reste d une ancienne version a corriger.'}
::HISTPS     if($autres.Count){
::HISTPS         Write-Host ''
::HISTPS         Write-Host 'Valeurs conservees : origine incertaine, peut-etre votre choix. Le choix [3] permet de decider un par un.'
::HISTPS         foreach($r in $autres){Show-Item $r $true}
::HISTPS         Write-Host ''
::HISTPS     }
::HISTPS     try{Get-Plans}catch{Write-Warning $_}
::HISTPS     Write-Checks
::HISTPS     Write-Ntfs
::HISTPS }
::HISTPS if($mode -in 'clean','all','one'){
::HISTPS     $pool=@($list | Where-Object {!(($_.Classe -eq 'D' -and ($mode -ne 'one' -or !$_.Choix)) -or ($mode -eq 'clean' -and $_.Classe -notin 'R','S' -and !($_.Classe -eq 'P' -and !$_.Deja)))})
::HISTPS     if($mode -eq 'one' -and $pool.Count){
::HISTPS         Write-Host ('Mode pas a pas ('+$pool.Count+' element(s)) : [O] = appliquer | [N] ou [Entree] = ne rien changer.') -ForegroundColor Cyan
::HISTPS         Write-Host ''
::HISTPS     }
::HISTPS     $idx=0
::HISTPS     $items=@(foreach($r in $pool){
::HISTPS         if($mode -ne 'one'){$r;continue}
::HISTPS         $idx++
::HISTPS         Write-Host ('--- '+$idx+' / '+$pool.Count+' ---')
::HISTPS         Show-Item $r $true
::HISTPS         if((Ask 'Appliquer ce changement ? [O=Oui / N ou Entree=Conserver]') -eq 'O'){$r}
::HISTPS         Write-Host ''
::HISTPS     })
::HISTPS     if($mode -ne 'one'){
::HISTPS         foreach($r in ($items | Select-Object -First 15)){Show-Item $r $false}
::HISTPS         if($items.Count -gt 15){Write-Host ('  ... et '+($items.Count-15)+' autre(s). Liste complete : [5].')}
::HISTPS     }
::HISTPS     if(!$items.Count){Write-Host 'Aucun changement selectionne.'}
::HISTPS     elseif((Ask ("Appliquer ces "+$items.Count+" changements apres sauvegarde ? [O/N]")) -eq 'O'){Invoke-Batch $false}
::HISTPS     else{Write-Host 'Rien n a ete modifie.'}
::HISTPS }
::HISTPS exit $bilan.Code

::SAFEPS $ErrorActionPreference='Stop'
::SAFEPS $rows=@(
::SAFEPS 'privacy|HKLM|SOFTWARE\Policies\Microsoft\Windows\DataCollection|AllowTelemetry|minimum'
::SAFEPS 'privacy|HKLM|SOFTWARE\Policies\Microsoft\Windows\DataCollection|DoNotShowFeedbackNotifications|1'
::SAFEPS 'privacy|HKLM|SOFTWARE\Policies\Microsoft\Windows\DataCollection|AllowDeviceNameInTelemetry|0'
::SAFEPS 'privacy|HKLM|SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo|DisabledByGroupPolicy|1'
::SAFEPS 'privacy|HKCU|Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo|Enabled|0'
::SAFEPS 'privacy|HKCU|Software\Policies\Microsoft\Windows\CloudContent|DisableTailoredExperiencesWithDiagnosticData|1'
::SAFEPS 'privacy|HKCU|Software\Microsoft\Windows\CurrentVersion\Privacy|TailoredExperiencesWithDiagnosticDataEnabled|0'
::SAFEPS 'privacy|HKCU|Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|ShowSyncProviderNotifications|0'
::SAFEPS 'privacy|HKCU|Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement|ScoobeSystemSettingEnabled|0'
::SAFEPS 'privacy|HKCU|Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|SilentInstalledAppsEnabled|0'
::SAFEPS 'privacy|HKCU|Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|SystemPaneSuggestionsEnabled|0'
::SAFEPS 'privacy|HKCU|Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|SubscribedContent-338388Enabled|0'
::SAFEPS 'privacy|HKCU|Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|SubscribedContent-338389Enabled|0'
::SAFEPS 'privacy|HKLM|SOFTWARE\Policies\Microsoft\Windows\Windows Search|EnableDynamicContentInWSB|0'
::SAFEPS 'privacy|HKCU|Software\Microsoft\Windows\CurrentVersion\SearchSettings|IsDynamicSearchBoxEnabled|0'
::SAFEPS 'privacy|HKLM|SOFTWARE\Policies\Microsoft\Edge|DiagnosticData|0'
::SAFEPS 'privacy|HKLM|SOFTWARE\Policies\Microsoft\Edge|PersonalizationReportingEnabled|0'
::SAFEPS 'privacy|HKCU|Software\Policies\Google\Chrome|MetricsReportingEnabled|0'
::SAFEPS 'privacy|HKLM|SOFTWARE\Policies\Microsoft\Windows\Explorer|HideRecommendedPersonalizedSites|1'
::SAFEPS 'privacy|HKLM|SOFTWARE\Policies\Microsoft\Edge|ShowRecommendationsEnabled|0'
::SAFEPS 'legacyEdge|HKLM|SOFTWARE\Policies\Microsoft\Edge|EdgeShoppingAssistantEnabled|0'
::SAFEPS 'legacyEdge|HKLM|SOFTWARE\Policies\Microsoft\Edge|ShowMicrosoftRewards|0'
::SAFEPS 'privacy|HKLM|SOFTWARE\Policies\Microsoft\Edge|SpotlightExperiencesAndRecommendationsEnabled|0'
::SAFEPS 'privacy|HKLM|SOFTWARE\Policies\Microsoft\Edge|DefaultBrowserSettingsCampaignEnabled|0'
::SAFEPS 'legacyEdge|HKLM|SOFTWARE\Policies\Microsoft\Edge|NewTabPageContentEnabled|0'
::SAFEPS 'privacy|HKLM|SOFTWARE\Policies\Microsoft\Edge|ShowAcrobatSubscriptionButton|0'
::SAFEPS 'background|HKCU|Software\Policies\Microsoft\Edge\Recommended|StartupBoostEnabled|0'
::SAFEPS 'background|HKCU|Software\Policies\Microsoft\Edge\Recommended|BackgroundModeEnabled|0'
::SAFEPS 'background|HKCU|Software\Policies\Microsoft\Edge\Recommended|NetworkPredictionOptions|2'
::SAFEPS 'background|HKCU|Software\Policies\Microsoft\Edge\Recommended|NewTabPagePrerenderEnabled|0'
::SAFEPS 'background|HKCU|Software\Policies\Google\Chrome\Recommended|BackgroundModeEnabled|0'
::SAFEPS 'legacyBackground|HKCU|Software\Policies\Microsoft\Edge|StartupBoostEnabled|0'
::SAFEPS 'legacyBackground|HKCU|Software\Policies\Microsoft\Edge|BackgroundModeEnabled|0'
::SAFEPS 'legacyBackground|HKCU|Software\Policies\Microsoft\Edge|NetworkPredictionOptions|2'
::SAFEPS 'legacyBackground|HKCU|Software\Policies\Microsoft\Edge|NewTabPagePrerenderEnabled|0'
::SAFEPS 'legacyBackground|HKCU|Software\Policies\Google\Chrome|BackgroundModeEnabled|0'
::SAFEPS 'widgets|HKLM|SOFTWARE\Policies\Microsoft\Dsh|AllowNewsAndInterests|0'
::SAFEPS 'feeds|HKLM|SOFTWARE\Policies\Microsoft\Windows\Windows Feeds|EnableFeeds|0'
::SAFEPS )
::SAFEPS $defs=@{}
::SAFEPS foreach($line in $rows){$x=$line.Split('|');$id=$x[1]+'\'+$x[2]+'\'+$x[3];$defs[$id]=@{Group=$x[0];Hive=$x[1];Path=$x[2];Name=$x[3];Target=$x[4]}}
::SAFEPS $action=$env:WINOPT_SAFE_ACTION
::SAFEPS if($action-notin @('apply','restore','edge')){throw 'Action invalide'}
::SAFEPS $sid=[Security.Principal.WindowsIdentity]::GetCurrent().User.Value
::SAFEPS $machine=(Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Cryptography' -Name MachineGuid).MachineGuid
::SAFEPS $dir=$env:WINOPT_BACKUP_DIR
::SAFEPS if(-not$dir){throw 'Dossier de sauvegarde absent'}
::SAFEPS [void][IO.Directory]::CreateDirectory($dir)
::SAFEPS $file=Join-Path $dir ('recommended-'+$sid+'.json')
::SAFEPS $lock=$null
::SAFEPS $tmp=$null
::SAFEPS try {
::SAFEPS     $lock=[IO.File]::Open($file+'.lock',[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
::SAFEPS     $records=@()
::SAFEPS     if(Test-Path -LiteralPath $file){
::SAFEPS         if((Get-Item -LiteralPath $file).Length-gt 1MB){throw 'Sauvegarde trop grande'}
::SAFEPS         $b=Get-Content -LiteralPath $file -Raw|ConvertFrom-Json
::SAFEPS         if($b.Schema-ne 1-or$b.Sid-ne$sid-or$b.Machine-ne$machine){throw 'Sauvegarde incompatible avec ce PC ou utilisateur'}
::SAFEPS         if($b.Count-isnot[int]-and$b.Count-isnot[long]){throw 'Nombre de valeurs de sauvegarde invalide'}
::SAFEPS         if($b.Count-le 0-or$b.Count-ne@($b.Values).Count){throw 'Sauvegarde vide ou incomplete'}
::SAFEPS         $seen=@{}
::SAFEPS         foreach($r in @($b.Values)){
::SAFEPS             if(-not$defs.ContainsKey([string]$r.Id)-or$seen.ContainsKey([string]$r.Id)-or$r.Present-isnot[bool]){throw 'Entree de sauvegarde invalide'}
::SAFEPS             if($r.Present-and(($r.Value-isnot[int]-and$r.Value-isnot[long])-or[long]$r.Value-lt[int]::MinValue-or[long]$r.Value-gt[int]::MaxValue)){throw 'DWORD sauvegarde invalide'}
::SAFEPS             $seen[$r.Id]=$true
::SAFEPS             $records+=$r
::SAFEPS         }
::SAFEPS     } elseif($action-ne'apply'){throw 'Aucune sauvegarde du parcours recommande pour cet utilisateur'}
::SAFEPS     $bases=@{HKLM=[Microsoft.Win32.RegistryKey]::OpenBaseKey('LocalMachine','Registry64');HKCU=[Microsoft.Win32.RegistryKey]::OpenBaseKey('CurrentUser','Registry64')}
::SAFEPS     function Read-Value($d){
::SAFEPS         $k=$bases[$d.Hive].OpenSubKey($d.Path,$false)
::SAFEPS         try {
::SAFEPS             if($null-eq$k-or$k.GetValueNames()-notcontains$d.Name){return @{Present=$false;Value=$null}}
::SAFEPS             if($k.GetValueKind($d.Name)-ne[Microsoft.Win32.RegistryValueKind]::DWord){throw ('Type non DWORD, valeur preservee : '+$d.Name)}
::SAFEPS             return @{Present=$true;Value=[int]$k.GetValue($d.Name)}
::SAFEPS         } finally {if($k){$k.Dispose()}}
::SAFEPS     }
::SAFEPS     if($action-eq'apply'){
::SAFEPS         $groups=@(([string]$env:WINOPT_SAFE_GROUPS).Trim().Split(' ',[StringSplitOptions]::RemoveEmptyEntries))
::SAFEPS         $build=[int](Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').CurrentBuildNumber
::SAFEPS         if($build-lt 22000){$groups=@($groups|ForEach-Object{if($_-eq'widgets'){'feeds'}else{$_}})}
::SAFEPS         $targets=@($defs.Keys|Where-Object{$defs[$_].Group-in$groups}|Sort-Object)
::SAFEPS         if(-not$targets.Count){Write-Host '[IGNORE] Aucun reglage selectionne';exit 0}
::SAFEPS         foreach($id in $targets){
::SAFEPS             $d=$defs[$id];$v=Read-Value $d
::SAFEPS             if(@($records|Where-Object{$_.Id-eq$id}).Count-eq 0){$records+=[pscustomobject]@{Id=$id;Present=$v.Present;Value=$v.Value}}
::SAFEPS         }
::SAFEPS         $b=[ordered]@{Schema=1;Sid=$sid;Machine=$machine;Count=$records.Count;Values=@($records)}
::SAFEPS         $tmp=$file+'.'+[guid]::NewGuid().ToString('N')+'.tmp'
::SAFEPS         [IO.File]::WriteAllText($tmp,($b|ConvertTo-Json -Depth 5),[Text.UTF8Encoding]::new($false))
::SAFEPS         if(Test-Path -LiteralPath $file){[IO.File]::Replace($tmp,$file,[NullString]::Value)}else{[IO.File]::Move($tmp,$file)}
::SAFEPS         $tmp=$null
::SAFEPS         $edition=(Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').EditionID
::SAFEPS         $minimum=1
::SAFEPS         if($edition-match'Enterprise|Education'){$minimum=0}
::SAFEPS         $work=@($targets|ForEach-Object{$d=$defs[$_];$v=$d.Target;if($v-eq'minimum'){$v=$minimum;$old=Read-Value $d;if($old.Present-and$old.Value-eq 0){$v=0}};[pscustomobject]@{Id=$_;Present=$true;Value=[int]$v}})
::SAFEPS         Write-Host ('[INFO] Diagnostics : niveau minimal demande pour '+$edition+' ; pas une garantie de zero collecte.')
::SAFEPS     } elseif($action-eq'edge'){
::SAFEPS         $work=@($records|Where-Object{$defs[$_.Id].Group-eq'legacyEdge'})
::SAFEPS         if(!$work.Count){Write-Host '[IGNORE] Aucun ancien choix Edge sauvegarde';exit 0}
::SAFEPS     } else {$work=@($records)}
::SAFEPS     $errors=0
::SAFEPS     foreach($r in $work){
::SAFEPS         $d=$defs[$r.Id];$k=$null
::SAFEPS         try {
::SAFEPS             $before=Read-Value $d
::SAFEPS             if($d.Group-eq'legacyEdge'-and(!$before.Present-or$before.Value-ne 0)){Write-Host ('[IGNORE] Choix actuel conserve : '+$d.Name);continue}
::SAFEPS             $same=$before.Present-eq$r.Present-and(-not$r.Present-or$before.Value-eq[int]$r.Value)
::SAFEPS             if(-not$same){
::SAFEPS                 if($r.Present){$k=$bases[$d.Hive].CreateSubKey($d.Path);$k.SetValue($d.Name,[int]$r.Value,[Microsoft.Win32.RegistryValueKind]::DWord)}
::SAFEPS                 else {$k=$bases[$d.Hive].OpenSubKey($d.Path,$true);if($k){$k.DeleteValue($d.Name,$false)}}
::SAFEPS             }
::SAFEPS             if($k){$k.Dispose();$k=$null}
::SAFEPS             $v=Read-Value $d
::SAFEPS             if($v.Present-ne$r.Present-or($r.Present-and$v.Value-ne[int]$r.Value)){throw 'Relecture differente'}
::SAFEPS             Write-Host ('[OK] '+$r.Id)
::SAFEPS         } catch {$errors++;Write-Host ('[ERREUR] '+$r.Id+' : '+$_.Exception.Message)}
::SAFEPS         finally {if($k){$k.Dispose()}}
::SAFEPS     }
::SAFEPS     Write-Host ('[INFO] Sauvegarde conservee : '+$file)
::SAFEPS     if($errors){exit 1}
::SAFEPS     exit 0
::SAFEPS } finally {
::SAFEPS     if($bases){foreach($k in $bases.Values){$k.Dispose()}}
::SAFEPS     if($tmp-and(Test-Path -LiteralPath $tmp)){Remove-Item -LiteralPath $tmp -Force -EA SilentlyContinue}
::SAFEPS     if($lock){$lock.Dispose()}
::SAFEPS }

::TRIMPS $folder = Join-Path $env:ProgramData 'WindowsOptimizer'
::TRIMPS $stamp = Join-Path $folder 'last_retrim.txt'
::TRIMPS $oldStamp = Join-Path $env:ProgramData 'OptimizerAllInOne\last_retrim.txt'
::TRIMPS New-Item -ItemType Directory -Path $folder -Force | Out-Null
::TRIMPS if ((Test-Path $oldStamp) -and -not (Test-Path $stamp)) { Move-Item -Path $oldStamp -Destination $stamp -Force -ErrorAction SilentlyContinue }
::TRIMPS if ((Test-Path $stamp) -and ((Get-Date) - (Get-Item $stamp).LastWriteTime).TotalDays -lt 30) { exit 2 }
::TRIMPS 
::TRIMPS $ssds = @(Get-PhysicalDisk -ErrorAction SilentlyContinue | Where-Object { $_.MediaType -ne 'HDD' -and $_.OperationalStatus -eq 'OK' -and $_.BusType -notin 'Virtual','FileBackedVirtual' } | ForEach-Object { [string]$_.DeviceId })
::TRIMPS $letters = @(Get-Volume -ErrorAction SilentlyContinue | Where-Object { $_.DriveLetter -and $_.FileSystem -in 'NTFS','ReFS' } | ForEach-Object DriveLetter)
::TRIMPS $trimmed = 0
::TRIMPS foreach ($letter in $letters) {
::TRIMPS     $partition = Get-Partition -DriveLetter $letter -ErrorAction SilentlyContinue
::TRIMPS     if (-not $partition -or $ssds -notcontains [string]$partition.DiskNumber) { continue }
::TRIMPS     try { Optimize-Volume -DriveLetter $letter -ReTrim -ErrorAction Stop | Out-Null; $trimmed++ } catch {}
::TRIMPS }
::TRIMPS if ($trimmed -eq 0) { exit 3 }
::TRIMPS Set-Content -Path $stamp -Value (Get-Date -Format s) -Force
::TRIMPS exit 0

::NPIPS $exe=Join-Path $env:NPI_DIR 'nvidiaProfileInspector.exe'
::NPIPS $nip=Join-Path $env:NPI_DIR 'Kaylers_profile.nip'
::NPIPS if ([version](Get-Item -LiteralPath $exe).VersionInfo.FileVersion -ne [version]'2.4.0.29'){throw 'Version ciblee de NVIDIA Profile Inspector : 2.4.0.29'}
::NPIPS [xml]$xml=Get-Content -LiteralPath $nip -Raw
::NPIPS $profiles=@($xml.SelectNodes('/ArrayOfProfile/Profile'))
::NPIPS if($profiles.Count-ne 1-or$profiles[0].ProfileName-ne'Base Profile'){throw 'Profil de base introuvable'}
::NPIPS $targets=@{}
::NPIPS foreach($row in $profiles[0].SelectNodes('Settings/ProfileSetting')){
::NPIPS     $id=[uint32]$row.SettingID
::NPIPS     if($row.ValueType-ne'Dword'-or$targets.ContainsKey($id)){throw 'Type ou ID NVIDIA inattendu'}
::NPIPS     $targets[$id]=[uint32]$row.SettingValue
::NPIPS }
::NPIPS $ultra=[uint32[]]@(390467,8102046,277041152)
::NPIPS if($targets[$ultra[0]]-ne 2-or$targets[$ultra[1]]-ne 1-or$targets[$ultra[2]]-ne 1){throw 'Profil Ultra incomplet. Utilisez le fichier .nip de la meme version.'}
::NPIPS function Test-LatencyConflict($custom,$receipt){
::NPIPS     foreach($id in $ultra){
::NPIPS         if(-not $custom.ContainsKey($id)-or$custom[$id]-eq$targets[$id]){continue}
::NPIPS         if($id-eq 390467-and$custom[$id]-eq 1-and$receipt.GetValue([string]$id)-eq '1'){continue}
::NPIPS         return $true
::NPIPS     }
::NPIPS     return $false
::NPIPS }
::NPIPS $assembly=[Reflection.Assembly]::LoadFrom($exe)
::NPIPS $locator=$assembly.GetType('nspector.Common.DrsServiceLocator',$true)
::NPIPS $svc=$locator.GetField('SettingService').GetValue($null)
::NPIPS $base=$svc.GetType().BaseType
::NPIPS $flags=[Reflection.BindingFlags]'Instance,NonPublic'
::NPIPS $session=$base.GetMethod('DrsSession',$flags,$null,[type[]]@([Action[IntPtr]],[bool],[bool]),$null)
::NPIPS $handle=$base.GetMethod('GetProfileHandle',$flags)
::NPIPS $read=$base.GetMethod('GetProfileSettings',$flags)
::NPIPS $store=$base.GetMethod('StoreDwordValue',$flags)
::NPIPS $save=$base.GetMethod('SaveSettings',$flags)
::NPIPS $receipt=[Microsoft.Win32.Registry]::LocalMachine.CreateSubKey('SOFTWARE\WindowsOptimizer\NvidiaBase')
::NPIPS $pending=@{}
::NPIPS $apply=[Action[IntPtr]]{
::NPIPS     param([IntPtr]$h)
::NPIPS     $profile=$handle.Invoke($svc,@($h,'Base Profile'))
::NPIPS     if($profile-eq[IntPtr]::Zero){throw 'Profil de base absent du pilote'}
::NPIPS     $custom=@{}
::NPIPS     foreach($setting in $read.Invoke($svc,@($h,$profile))){
::NPIPS         if($setting.isCurrentPredefined-eq 0-and$setting.settingLocation-eq'NVDRS_CURRENT_PROFILE_LOCATION'){$custom[[uint32]$setting.settingId]=$setting.currentValue.dwordValue}
::NPIPS     }
::NPIPS     if($env:NPI_MODE-eq'restore'){
::NPIPS         foreach($id in $targets.Keys){
::NPIPS             $saved=$receipt.GetValue([string]$id)
::NPIPS             if($null-eq$saved){continue}
::NPIPS             if($custom.ContainsKey($id)-and[string]$custom[$id]-eq$saved){$pending[$id]=$saved}
::NPIPS             else{$receipt.DeleteValue([string]$id,$false)}
::NPIPS         }
::NPIPS         return
::NPIPS     }
::NPIPS     $keepLatency=Test-LatencyConflict $custom $receipt
::NPIPS     if($keepLatency){Write-Host '[INFO] Mode faible latence personnalise conserve. Ultra non force.'}
::NPIPS     $applied=0
::NPIPS     $unsupported=0
::NPIPS     foreach($id in ($targets.Keys|Sort-Object)){
::NPIPS         if($id -in $ultra){
::NPIPS             if($keepLatency -or ($custom.ContainsKey($id) -and $custom[$id] -eq $targets[$id])){continue}
::NPIPS         }elseif($custom.ContainsKey($id)){continue}
::NPIPS         try{
::NPIPS             $null=$store.Invoke($svc,@($h,$profile,$id,$targets[$id]))
::NPIPS             $pending[$id]=[string]$targets[$id]
::NPIPS             $applied++
::NPIPS         } catch {
::NPIPS             if($id -in $ultra -or $_.Exception.GetBaseException().Status-ne'NVAPI_SETTING_NOT_FOUND'){throw}
::NPIPS             $unsupported++
::NPIPS         }
::NPIPS     }
::NPIPS     if($applied){$null=$save.Invoke($svc,@($h))}
::NPIPS     Write-Host ('[FAIT] NVIDIA : {0} reglages enregistres, {1} personnalisations conservees, {2} reglages indisponibles.' -f $applied,($targets.Count-$applied-$unsupported),$unsupported)
::NPIPS }
::NPIPS try{
::NPIPS     $null=$session.Invoke($svc,@($apply,$true,$false))
::NPIPS     $actual=@{}
::NPIPS     $verify=[Action[IntPtr]]{
::NPIPS         param([IntPtr]$h)
::NPIPS         $profile=$handle.Invoke($svc,@($h,'Base Profile'))
::NPIPS         if($profile-eq[IntPtr]::Zero){throw 'Profil de base introuvable a la relecture'}
::NPIPS         foreach($setting in $read.Invoke($svc,@($h,$profile))){
::NPIPS             if($setting.isCurrentPredefined-eq 0-and$setting.settingLocation-eq'NVDRS_CURRENT_PROFILE_LOCATION'){$actual[[uint32]$setting.settingId]=$setting.currentValue.dwordValue}
::NPIPS         }
::NPIPS     }
::NPIPS     $null=$session.Invoke($svc,@($verify,$true,$false))
::NPIPS     $failed=0
::NPIPS     foreach($id in $pending.Keys){
::NPIPS         if(-not $actual.ContainsKey($id) -or [string]$actual[$id] -ne $pending[$id]){$failed++;continue}
::NPIPS         if($env:NPI_MODE-eq'restore'){
::NPIPS             $removed=$false
::NPIPS             $null=$svc.ResetValue('Base Profile',$id,[ref]$removed)
::NPIPS         }else{$receipt.SetValue([string]$id,$pending[$id],'String')}
::NPIPS     }
::NPIPS     if($env:NPI_MODE-eq'restore'-and$pending.Count){
::NPIPS         $actual.Clear()
::NPIPS         $null=$session.Invoke($svc,@($verify,$true,$false))
::NPIPS         foreach($id in $pending.Keys){
::NPIPS             if($actual.ContainsKey($id)){$failed++}else{$receipt.DeleteValue([string]$id,$false)}
::NPIPS         }
::NPIPS     }
::NPIPS     if($failed){throw "Relecture NVIDIA non conforme pour $failed reglage(s)."}
::NPIPS     if($env:NPI_MODE-eq'apply'){
::NPIPS         $different=@($ultra|Where-Object{-not $actual.ContainsKey($_) -or $actual[$_] -ne $targets[$_]})
::NPIPS         if(-not $different.Count){Write-Host '[OK] Faible latence Ultra verifiee dans le profil global NVIDIA.'}
::NPIPS         elseif(-not (Test-LatencyConflict $actual $receipt)){throw 'Ultra non confirme par le pilote.'}
::NPIPS     }
::NPIPS }finally{$receipt.Dispose()}

::DXPS $path='HKCU:\Software\Microsoft\DirectX\UserGpuPreferences'
::DXPS $name='DirectXUserGlobalSettings'
::DXPS $backup='HKCU:\Software\WindowsOptimizer\DirectX'
::DXPS $target='AutoHDREnable=0;VRROptimizeEnable=1;SwapEffectUpgradeEnable=1;'
::DXPS $owned='(?i)^\s*(AutoHDREnable|VRROptimizeEnable|SwapEffectUpgradeEnable)\s*='
::DXPS function Other($text){return (@($text -split ';' | Where-Object {$_ -and $_ -notmatch $owned}) -join ';')}
::DXPS $gaming=$env:PROFIL_USAGE -eq '0'
::DXPS $saved=(Get-ItemProperty $backup -ErrorAction SilentlyContinue).$name
::DXPS if(!$gaming -and $null -eq $saved){return}
::DXPS $key=Get-Item $path -ErrorAction SilentlyContinue
::DXPS $current=if($key){$key.GetValue($name)}else{$null}
::DXPS if($null -ne $current -and $key.GetValueKind($name) -ne 'String'){throw 'Type DirectX inattendu'}
::DXPS if($null -eq $saved){
::DXPS   $saved=ConvertTo-Json -Compress -InputObject @{original=$current}
::DXPS   if(!(Test-Path $backup)){New-Item $backup -Force | Out-Null}
::DXPS   New-ItemProperty $backup $name -Value $saved -PropertyType String -Force | Out-Null
::DXPS }
::DXPS $record=$saved | ConvertFrom-Json
::DXPS if($record.PSObject.Properties.Name -notcontains 'original'){throw 'Sauvegarde DirectX invalide'}
::DXPS $other=Other $current
::DXPS $original=if($record.original -is [string]){$record.original}else{$null}
::DXPS $next=$original
::DXPS if($gaming -or $other -cne (Other $next)){
::DXPS   $managed=if($gaming){$target}else{(@($next -split ';' | Where-Object {$_ -match $owned}) -join ';')}
::DXPS   $next=(@($other,$managed) -ne '') -join ';'
::DXPS   if($next -and !$next.EndsWith(';')){$next+=';'}
::DXPS   if(!$next -and $null -eq $original){$next=$null}
::DXPS }
::DXPS if($null -eq $next){
::DXPS   if($null -ne $current){Remove-ItemProperty $path $name}
::DXPS }else{
::DXPS   if(!$key){New-Item $path -Force | Out-Null}
::DXPS   New-ItemProperty $path $name -Value $next -PropertyType String -Force | Out-Null
::DXPS }
::DXPS if(![object]::Equals($next,((Get-ItemProperty $path -ErrorAction SilentlyContinue).$name))){throw 'Echec DirectX'}
::DXPS if(!$gaming){Remove-ItemProperty $backup $name}

::SECREGPS $ErrorActionPreference='Stop'
::SECTARGETPS $targets=@(@{Path='SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management';Names=@('MoveImages','EnableGdsMitigation','PerformMmioMitigation','RestrictIndirectBranchPrediction','EnableKvashadow','KvaOpt','DisableStibp','EnableRetpoline','DisableBranchPrediction','FeatureSettings','FeatureSettingsOverride','FeatureSettingsOverrideMask')},@{Path='SYSTEM\CurrentControlSet\Control\Session Manager\Kernel';Names=@('KernelSEHOPEnabled','DisableExceptionChainValidation','MitigationOptions','MitigationAuditOptions')},@{Path='SYSTEM\CurrentControlSet\Control\DeviceGuard';Names=@('EnableVirtualizationBasedSecurity','RequirePlatformSecurityFeatures','Locked')},@{Path='SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity';Names=@('Enabled','Locked','WasEnabledBy')},@{Path='SOFTWARE\Policies\Microsoft\Windows\DeviceGuard';Names=@('EnableVirtualizationBasedSecurity','RequirePlatformSecurityFeatures','HypervisorEnforcedCodeIntegrity','LsaCfgFlags')},@{Path='SOFTWARE\Policies\Microsoft\Windows\System';Names=@('RunAsPPL')},@{Path='SYSTEM\CurrentControlSet\Control\Lsa';Names=@('LsaCfgFlags','RunAsPPLBoot','RunAsPPL')},@{Path='SYSTEM\CurrentControlSet\Control\CI\Policy';Names=@('WHQLSettings')},@{Path='SYSTEM\CurrentControlSet\Control\CI\Config';Names=@('VulnerableDriverBlocklistEnable')})
::SECREGPS $definition=@([IO.File]::ReadAllLines($env:WINOPT_SECURITY_SOURCE)|Where-Object{$_.StartsWith('::SECTARGETPS ')});if($definition.Count-ne 1){throw 'Liste de securite invalide'};. ([scriptblock]::Create($definition[0].Substring(13)))
::SECREGPS $allowed=@{};foreach($t in $targets){foreach($n in $t.Names){$allowed[$t.Path+'|'+$n]=$true}}
::SECREGPS $seen=@{};$sections=@{};$entries=@();$path=$null
::SECREGPS $lines=[IO.File]::ReadAllLines($env:WINOPT_SECURITY_BACKUP)
::SECREGPS if($lines.Count-lt 3-or$lines[0]-cne'Windows Registry Editor Version 5.00'){throw 'Format de capture registre invalide'}
::SECREGPS foreach($line in $lines|Select-Object -Skip 1){
::SECREGPS     if(-not$line.Trim()){continue}
::SECREGPS     if($line-match'^\[HKEY_LOCAL_MACHINE\\([^\]]+)\]$'){$path=$Matches[1];if($path-notin$targets.Path-or$sections.ContainsKey($path)){throw 'Cle de capture non autorisee ou dupliquee'};$sections[$path]=$true;continue}
::SECREGPS     if(-not$path-or$line-notmatch'^"([A-Za-z0-9_]+)"=(.*)$'){throw 'Entree de capture registre invalide'}
::SECREGPS     $name=$Matches[1];$data=$Matches[2];$id=$path+'|'+$name
::SECREGPS     if(-not$allowed.ContainsKey($id)-or$seen.ContainsKey($id)){throw 'Valeur de capture non autorisee ou dupliquee'}
::SECREGPS     $seen[$id]=$true;$kind=$null;$expected=$null
::SECREGPS     if($data-eq'-'){$kind='Absent'}
::SECREGPS     elseif($data-match'^dword:([0-9a-fA-F]{8})$'){$kind='DWord';$expected=$Matches[1]}
::SECREGPS     elseif($data-match'^hex\(b\):((?:[0-9a-fA-F]{2},){7}[0-9a-fA-F]{2})$'){$kind='QWord';$expected=$Matches[1]}
::SECREGPS     elseif($data-match'^hex:((?:[0-9a-fA-F]{2}(?:,|$))*)$'){$kind='Binary';$expected=$Matches[1]}
::SECREGPS     elseif($data-match'^"((?:[^"\\]|\\["\\])*)"$'){$kind='String';$expected=[regex]::Replace($Matches[1],'\\([\\"])','$1')}
::SECREGPS     else {throw ('Type de capture non pris en charge : '+$name)}
::SECREGPS     $entries+=[pscustomobject]@{Path=$path;Name=$name;Kind=$kind;Expected=$expected}
::SECREGPS }
::SECREGPS if($entries.Count-ne$allowed.Count){throw 'Capture registre incomplete'}
::SECREGPS $base=[Microsoft.Win32.RegistryKey]::OpenBaseKey('LocalMachine','Default')
::SECREGPS try{
::SECREGPS     foreach($e in $entries){
::SECREGPS         $key=$null
::SECREGPS         try{
::SECREGPS             if($e.Kind-eq'Absent'){$key=$base.OpenSubKey($e.Path,$true);if($key){$key.DeleteValue($e.Name,$false)}}
::SECREGPS             else {
::SECREGPS                 $value=$e.Expected
::SECREGPS                 switch($e.Kind){
::SECREGPS                     'DWord' {$value=[BitConverter]::ToInt32([BitConverter]::GetBytes([Convert]::ToUInt32($e.Expected,16)),0)}
::SECREGPS                     'QWord' {$value=[BitConverter]::ToInt64([byte[]]@($e.Expected.Split(',')|ForEach-Object{[Convert]::ToByte($_,16)}),0)}
::SECREGPS                     'Binary' {$value=[byte[]]@($e.Expected.Split(',',[StringSplitOptions]::RemoveEmptyEntries)|ForEach-Object{[Convert]::ToByte($_,16)})}
::SECREGPS                 }
::SECREGPS                 $key=$base.CreateSubKey($e.Path);$key.SetValue($e.Name,$value,[Microsoft.Win32.RegistryValueKind]$e.Kind)
::SECREGPS             }
::SECREGPS         }finally{if($key){$key.Dispose()}}
::SECREGPS     }
::SECREGPS     foreach($e in $entries){
::SECREGPS         $key=$base.OpenSubKey($e.Path,$false)
::SECREGPS         try{
::SECREGPS             $present=$key-and$key.GetValueNames()-contains$e.Name
::SECREGPS             if($e.Kind-eq'Absent'){if($present){throw ('Valeur encore presente : '+$e.Name)};continue}
::SECREGPS             if(-not$present-or$key.GetValueKind($e.Name).ToString()-ne$e.Kind){throw ('Presence/type non restaure : '+$e.Name)}
::SECREGPS             $value=$key.GetValue($e.Name,$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
::SECREGPS             switch($e.Kind){
::SECREGPS                 'DWord' {$actual=([BitConverter]::ToUInt32([BitConverter]::GetBytes([int]$value),0)).ToString('x8')}
::SECREGPS                 'QWord' {$actual=([BitConverter]::GetBytes([long]$value)|ForEach-Object{$_.ToString('x2')})-join','}
::SECREGPS                 'Binary' {$actual=([byte[]]$value|ForEach-Object{$_.ToString('x2')})-join','}
::SECREGPS                 'String' {$actual=[string]$value}
::SECREGPS             }
::SECREGPS             if($e.Kind-eq'String'){if($actual-cne$e.Expected){throw ('Donnee non restauree : '+$e.Name)}}
::SECREGPS             elseif($actual-ine$e.Expected){throw ('Donnee non restauree : '+$e.Name)}
::SECREGPS         }finally{if($key){$key.Dispose()}}
::SECREGPS     }
::SECREGPS }finally{$base.Dispose()}
::SECREGPS Write-Host ('[OK] Valeurs de securite restaurees et relues : '+$entries.Count)
::SECREGPS exit 0

::BROWSERPS $mode=$env:WINOPT_BROWSER_MODE
::BROWSERPS $machine=[Microsoft.Win32.RegistryKey]::OpenBaseKey('LocalMachine','Registry64')
::BROWSERPS $user=[Microsoft.Win32.RegistryKey]::OpenBaseKey('CurrentUser','Registry64')
::BROWSERPS function Read-Policy($hive,$path,$name){
::BROWSERPS     $key=$hive.OpenSubKey($path)
::BROWSERPS     if(!$key){return}
::BROWSERPS     try {
::BROWSERPS         if($key.GetValueNames()-contains$name){
::BROWSERPS             return @{Kind=$key.GetValueKind($name);Data=$key.GetValue($name,$null,'DoNotExpandEnvironmentNames')}
::BROWSERPS         }
::BROWSERPS     } finally {$key.Dispose()}
::BROWSERPS }
::BROWSERPS function Test-Policy($path,$name){
::BROWSERPS     foreach($hive in @($machine,$user)){
::BROWSERPS         if((Read-Policy $hive $path $name)-or(Read-Policy $hive ($path+'\Recommended') $name)){return $true}
::BROWSERPS     }
::BROWSERPS     return $false
::BROWSERPS }
::BROWSERPS function Set-Policy($hive,$path,$name){
::BROWSERPS     $key=$hive.CreateSubKey($path)
::BROWSERPS     try {$key.SetValue($name,0,'DWord')} finally {$key.Dispose()}
::BROWSERPS }
::BROWSERPS $edge='SOFTWARE\Policies\Microsoft\Edge'
::BROWSERPS $chrome='SOFTWARE\Policies\Google\Chrome'
::BROWSERPS $receipt='SOFTWARE\WindowsOptimizer\BrowserEnergy'
::BROWSERPS $lock=[Threading.Mutex]::new($false,'Global\WindowsOptimizer.BrowserPolicies')
::BROWSERPS $locked=$false
::BROWSERPS try {
::BROWSERPS     try {$locked=$lock.WaitOne(10000)} catch [Threading.AbandonedMutexException] {$locked=$true}
::BROWSERPS     if(!$locked){throw 'Autre modification des strategies en cours'}
::BROWSERPS     if($mode-eq'setup'){
::BROWSERPS         foreach($path in $edge,$chrome){
::BROWSERPS             if(!(Test-Policy $path 'NetworkPredictionOptions') -and !(Test-Policy $path 'BackgroundModeEnabled')){Set-Policy $user ($path+'\Recommended') 'NetworkPredictionOptions'}
::BROWSERPS         }
::BROWSERPS         return
::BROWSERPS     }
::BROWSERPS     if($mode-notin @('max','eco')){throw 'Profil energie inconnu'}
::BROWSERPS     $groups=@(
::BROWSERPS         @{Browser='Edge';Path=$edge;Names=@('SleepingTabsEnabled')},
::BROWSERPS         @{Browser='Edge';Path=$edge;Names=@('BatterySaverModeAvailability');Related=@('EfficiencyModeEnabled','EfficiencyMode','EfficiencyModeOnPowerEnabled');Legacy=@('EfficiencyModeEnabled')},
::BROWSERPS         @{Browser='Chrome';Path=$chrome;Names=@('HighEfficiencyModeEnabled')},
::BROWSERPS         @{Browser='Chrome';Path=$chrome;Names=@('BatterySaverModeAvailability')}
::BROWSERPS     )
::BROWSERPS     foreach($group in $groups){
::BROWSERPS         $path=$group.Path
::BROWSERPS         $rec=$path+'\Recommended'
::BROWSERPS         $stamp=$receipt+'\'+$group.Browser
::BROWSERPS         if($mode-eq'max'){
::BROWSERPS             $blocked=$false
::BROWSERPS             foreach($name in ($group.Names+$group.Related)){
::BROWSERPS                 if($name-and(Test-Policy $path $name)){$blocked=$true;break}
::BROWSERPS             }
::BROWSERPS             if($blocked){continue}
::BROWSERPS             foreach($name in $group.Names){
::BROWSERPS                 Set-Policy $machine $stamp $name
::BROWSERPS                 try{Set-Policy $machine $rec $name}catch{
::BROWSERPS                     $k=$machine.OpenSubKey($stamp,$true)
::BROWSERPS                     if($k){try{$k.DeleteValue($name,$false)}finally{$k.Dispose()}}
::BROWSERPS                     throw
::BROWSERPS                 }
::BROWSERPS             }
::BROWSERPS             continue
::BROWSERPS         }
::BROWSERPS         foreach($name in ($group.Names+$group.Legacy)){
::BROWSERPS             if(!$name){continue}
::BROWSERPS             $owned=Read-Policy $machine $stamp $name
::BROWSERPS             if(!$owned-or$owned.Kind-ne'DWord'-or$owned.Data-ne 0){continue}
::BROWSERPS             foreach($target in $rec,$path){
::BROWSERPS                 $value=Read-Policy $machine $target $name
::BROWSERPS                 if($value-and$value.Kind-eq'DWord'-and$value.Data-eq 0){
::BROWSERPS                     $key=$machine.OpenSubKey($target,$true)
::BROWSERPS                     if($key){try {$key.DeleteValue($name,$false)} finally {$key.Dispose()}}
::BROWSERPS                 }
::BROWSERPS             }
::BROWSERPS             $key=$machine.OpenSubKey($stamp,$true)
::BROWSERPS             if($key){try {$key.DeleteValue($name,$false)} finally {$key.Dispose()}}
::BROWSERPS         }
::BROWSERPS     }
::BROWSERPS } finally {
::BROWSERPS     if($locked){$lock.ReleaseMutex()}
::BROWSERPS     $lock.Dispose()
::BROWSERPS     $machine.Dispose()
::BROWSERPS     $user.Dispose()
::BROWSERPS }

::TIMERPS $ErrorActionPreference='Stop'
::TIMERPS function Set-TimerShortcut([string]$target,[string]$arguments) {
::TIMERPS   [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($env:STR_STARTUP_LNK))
::TIMERPS   $w=New-Object -ComObject WScript.Shell
::TIMERPS   $s=$w.CreateShortcut($env:STR_STARTUP_LNK)
::TIMERPS   $s.TargetPath=$target
::TIMERPS   $s.Arguments=$arguments
::TIMERPS   $s.WorkingDirectory=$env:STR_DIR
::TIMERPS   $s.Description='SetTimerResolution - WindowsOptimizer'
::TIMERPS   $s.Save()
::TIMERPS   $v=$w.CreateShortcut($env:STR_STARTUP_LNK)
::TIMERPS   if(-not [IO.File]::Exists($env:STR_STARTUP_LNK) -or $v.TargetPath -ne $target -or $v.Arguments -ne $arguments){throw 'Raccourci non verifie.'}
::TIMERPS }
::TIMERPS function Stop-Timer {
::TIMERPS   Get-Process -Name SetTimerResolution -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
::TIMERPS   Start-Sleep -Milliseconds 150
::TIMERPS }
::TIMERPS function Start-Timer([string]$resolution) {
::TIMERPS   if($resolution -notmatch '^[0-9]{4,5}$' -or [int]$resolution -lt 5000 -or [int]$resolution -gt 10000){throw 'Resolution invalide.'}
::TIMERPS   $process=Start-Process -FilePath $env:STR_EXE -ArgumentList '--resolution',$resolution,'--no-console' -WorkingDirectory $env:STR_DIR -WindowStyle Hidden -PassThru
::TIMERPS   Start-Sleep -Milliseconds 700
::TIMERPS   if($process.HasExited){return 4}
::TIMERPS   return 0
::TIMERPS }
::TIMERPS function Get-TimerBlockers {
::TIMERPS   $f=Join-Path ([IO.Path]::GetTempPath()) ('winopt-timer-energy-'+[guid]::NewGuid().ToString('N')+'.xml')
::TIMERPS   $list=@()
::TIMERPS   try{
::TIMERPS     $null=& powercfg.exe /energy /duration 1 /xml /output $f 2>&1
::TIMERPS     if($LASTEXITCODE -eq 0 -and [IO.File]::Exists($f)){
::TIMERPS       $xml=New-Object xml;$xml.Load($f)
::TIMERPS       foreach($e in $xml.SelectNodes("//*[local-name()='LogEntry'][@guid='436954b1-cc2d-4740-9f97-23d1f2c1210e']")){
::TIMERPS         $m=@{};foreach($d in $e.Details.Detail){$m[$d.guid]=[string]$d.Value}
::TIMERPS         $p=($m['d08924ce-6dac-46b4-80c2-4ece748e059c'] -split '\\')[-1]
::TIMERPS         if($p){$list+=($p+' ('+$m['df18c017-1af7-45aa-8393-f922d1c6046b']+')')}
::TIMERPS       }
::TIMERPS     }
::TIMERPS   }catch{}finally{if([IO.File]::Exists($f)){Remove-Item -LiteralPath $f -Force -ErrorAction SilentlyContinue}}
::TIMERPS   return ($list -join ', ')
::TIMERPS }
::TIMERPS $dir=Join-Path $env:LOCALAPPDATA 'WindowsOptimizer'
::TIMERPS $state=Join-Path $dir 'timer_resolution.txt'
::TIMERPS function Test-Measurement([string]$result) {
::TIMERPS   return ($result -cmatch '^([0-9]{4,5});-?[0-9]+[.][0-9]{3};[0-9]+[.][0-9]{3}$' -and [int]$Matches[1] -ge 5000 -and [int]$Matches[1] -le 10000)
::TIMERPS }
::TIMERPS function Read-Measurement {
::TIMERPS   try {
::TIMERPS     $saved=[IO.File]::ReadAllText($state).Trim()
::TIMERPS     if(Test-Measurement $saved){return $saved.Split(';')[0]}
::TIMERPS   } catch {}
::TIMERPS }
::TIMERPS function Save-Measurement([string]$result) {
::TIMERPS   [void][IO.Directory]::CreateDirectory($dir)
::TIMERPS   $tmp=$state+'.'+[guid]::NewGuid().ToString('N')
::TIMERPS   try {
::TIMERPS     [IO.File]::WriteAllText($tmp,$result,[Text.Encoding]::ASCII)
::TIMERPS     if([IO.File]::Exists($state)){[IO.File]::Replace($tmp,$state,[System.Management.Automation.Language.NullString]::Value)}else{[IO.File]::Move($tmp,$state)}
::TIMERPS   } finally {if([IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}}
::TIMERPS }
::TIMERPS $mode=$env:WINOPT_TIMER_MODE
::TIMERPS if($mode -eq 'apply'){
::TIMERPS   $rc=0
::TIMERPS   $resolution=$env:STR_RES
::TIMERPS   if($env:STR_DEFER_TIMER -eq '1'){
::TIMERPS     if(!$resolution -or $resolution -eq '0'){$resolution=Read-Measurement}
::TIMERPS     if(!$resolution){exit 2}
::TIMERPS   }else{
::TIMERPS     try{Set-TimerShortcut $env:STR_EXE ('--resolution '+$env:STR_RES+' --no-console')}catch{$rc=1}
::TIMERPS   }
::TIMERPS   try{$rc=$rc -bor (Start-Timer $resolution)}catch{$rc=$rc -bor 2}
::TIMERPS   exit $rc
::TIMERPS }
::TIMERPS if($mode -eq 'install'){
::TIMERPS   [void][IO.Directory]::CreateDirectory($dir)
::TIMERPS   $p=Join-Path $dir 'timer_startup.ps1'
::TIMERPS   $hdr=@('$env:WINOPT_TIMER_MODE='+[char]39+'startup'+[char]39)
::TIMERPS   foreach($name in 'STR_EXE','STR_DIR','STR_STARTUP_LNK'){
::TIMERPS     $data=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes([Environment]::GetEnvironmentVariable($name)))
::TIMERPS     $hdr+=('$env:{0}=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String(''{1}''))' -f $name,$data)
::TIMERPS   }
::TIMERPS   [IO.File]::WriteAllLines($p,($hdr+$c),[Text.Encoding]::ASCII)
::TIMERPS   $q=[char]34
::TIMERPS   Set-TimerShortcut (Join-Path $PSHOME 'powershell.exe') ('-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File '+$q+$p+$q)
::TIMERPS   exit 0
::TIMERPS }
::TIMERPS function Get-TimerCalibration {
::TIMERPS $cs=@'
::TIMERPS using System;
::TIMERPS using System.Collections.Generic;
::TIMERPS using System.Diagnostics;
::TIMERPS using System.Globalization;
::TIMERPS using System.Runtime.InteropServices;
::TIMERPS using System.Threading;
::TIMERPS public class WinOptTimerCal {
::TIMERPS   [DllImport("ntdll.dll")] static extern int NtQueryTimerResolution(out uint minR, out uint maxR, out uint curR);
::TIMERPS   [DllImport("ntdll.dll")] static extern int NtSetTimerResolution(uint desR, bool setR, out uint curR);
::TIMERPS   [DllImport("kernel32.dll")] static extern bool SetProcessInformation(IntPtr process, int kind, uint[] state, int size);
::TIMERPS   class Row {
::TIMERPS     public int Res, Late, Count;
::TIMERPS     public double Sum, Squares, Cost;
::TIMERPS   }
::TIMERPS   static uint Query(out uint maxR) {
::TIMERPS     uint minR, curR;
::TIMERPS     if (NtQueryTimerResolution(out minR, out maxR, out curR) != 0) throw new InvalidOperationException("NtQueryTimerResolution");
::TIMERPS     return curR;
::TIMERPS   }
::TIMERPS   static bool Measure(Row row, int samples) {
::TIMERPS     uint cur, maxR;
::TIMERPS     if (NtSetTimerResolution((uint)row.Res, true, out cur) != 0) throw new InvalidOperationException("NtSetTimerResolution");
::TIMERPS     try {
::TIMERPS       Thread.Sleep(2);
::TIMERPS       if (Math.Abs((int)Query(out maxR) - row.Res) > 5) return false;
::TIMERPS       double limit = 1.0 + 0.000075 * row.Res;
::TIMERPS       for (int i = 0; i < samples; i++) {
::TIMERPS         long t0 = Stopwatch.GetTimestamp();
::TIMERPS         Thread.Sleep(1);
::TIMERPS         double ms = (Stopwatch.GetTimestamp() - t0) * 1000.0 / Stopwatch.Frequency;
::TIMERPS         row.Count++;
::TIMERPS         row.Sum += ms - 1.0;
::TIMERPS         row.Cost += Math.Min(1.0, Math.Max(0.0, ms - 1.0));
::TIMERPS         row.Squares += (ms - 1.0) * (ms - 1.0);
::TIMERPS         if (ms > limit) row.Late++;
::TIMERPS       }
::TIMERPS       return Math.Abs((int)Query(out maxR) - row.Res) <= 5;
::TIMERPS     } finally {
::TIMERPS       uint released;
::TIMERPS       NtSetTimerResolution((uint)row.Res, false, out released);
::TIMERPS     }
::TIMERPS   }
::TIMERPS   static bool Sweep(Row[] rows, int rounds, int samples, Random rng) {
::TIMERPS     Row[] order = (Row[])rows.Clone();
::TIMERPS     for (int n = 0; n < rounds; n++) {
::TIMERPS       for (int i = order.Length - 1; i > 0; i--) {
::TIMERPS         int j = rng.Next(i + 1);
::TIMERPS         Row tmp = order[i]; order[i] = order[j]; order[j] = tmp;
::TIMERPS       }
::TIMERPS       foreach (Row row in order) if (!Measure(row, samples)) return false;
::TIMERPS     }
::TIMERPS     return true;
::TIMERPS   }
::TIMERPS   static double Plateau(Row[] rows, out double limit) {
::TIMERPS     double late = 0, count = 0;
::TIMERPS     foreach (Row r in rows) if (r.Res >= 5350) { late += r.Late; count += r.Count; }
::TIMERPS     double rate = late / count;
::TIMERPS     limit = rate + Math.Max(0.05, 2 * Math.Sqrt(rate * (1 - rate) / count));
::TIMERPS     return rate;
::TIMERPS   }
::TIMERPS   static string Result(Row row) {
::TIMERPS     double mean = row.Sum / row.Count;
::TIMERPS     return string.Format(CultureInfo.InvariantCulture, "{0};{1:F3};{2:F3}", row.Res, mean, Math.Sqrt(Math.Max(0, row.Squares / row.Count - mean * mean)));
::TIMERPS   }
::TIMERPS   static string Constrained() {
::TIMERPS     uint maxR;
::TIMERPS     int actual = (int)Query(out maxR);
::TIMERPS     if (actual < maxR || actual < 5000 || actual > 10000) return "0;ERROR;0";
::TIMERPS     Row row = new Row { Res = actual };
::TIMERPS     return Measure(row, 32) ? actual + ";LOCKED;0" : "0;ERROR;0";
::TIMERPS   }
::TIMERPS   static int Reach(Row[] rows, double limit) {
::TIMERPS     double[] late = new double[rows.Length], count = new double[rows.Length];
::TIMERPS     int[] width = new int[rows.Length];
::TIMERPS     int top = 0;
::TIMERPS     foreach (Row r in rows) {
::TIMERPS       late[top] = r.Late; count[top] = r.Count; width[top] = 1;
::TIMERPS       while (top > 0 && late[top - 1] * count[top] < late[top] * count[top - 1]) { late[top - 1] += late[top]; count[top - 1] += count[top]; width[top - 1] += width[top]; top--; }
::TIMERPS       top++;
::TIMERPS     }
::TIMERPS     for (int k = 0, first = 0; k < top; first += width[k++]) if (late[k] / count[k] <= limit) return first;
::TIMERPS     return rows.Length - 1;
::TIMERPS   }
::TIMERPS   public static string Run() {
::TIMERPS     ThreadPriority prev = Thread.CurrentThread.Priority;
::TIMERPS     Random rng = new Random(1337);
::TIMERPS     // Windows 11 ignores timer requests from hidden processes: opt out (PROCESS_POWER_THROTTLING_IGNORE_TIMER_RESOLUTION).
::TIMERPS     try { SetProcessInformation(Process.GetCurrentProcess().Handle, 4, new uint[] { 1, 4, 0 }, 12); } catch {}
::TIMERPS     try {
::TIMERPS       Thread.CurrentThread.Priority = ThreadPriority.Highest;
::TIMERPS       uint maxR;
::TIMERPS       uint curR = Query(out maxR);
::TIMERPS       int low = Math.Max(5000, (((int)maxR + 9) / 10) * 10);
::TIMERPS       if (low >= 5500) {
::TIMERPS         Row single = new Row { Res = low };
::TIMERPS         return Measure(single, 50) ? Result(single) : Constrained();
::TIMERPS       }
::TIMERPS       if (curR <= low) return Constrained();
::TIMERPS       int high = Math.Min(5500, (int)curR / 10 * 10);
::TIMERPS       Row[] grid = new Row[1 + (high - low) / 10];
::TIMERPS       for (int i = 0; i < grid.Length; i++) grid[i] = new Row { Res = low + i * 10 };
::TIMERPS       if (!Sweep(grid, 1, 10, rng)) return Constrained();
::TIMERPS       double limit = 0;
::TIMERPS       if (high >= 5350) Plateau(grid, out limit);
::TIMERPS       int edge = high < 5350 ? 0 : Reach(grid, limit);
::TIMERPS       List<Row> focus = new List<Row>();
::TIMERPS       for (int i = 0; i < grid.Length; i++) {
::TIMERPS         int r = grid[i].Res;
::TIMERPS         if (Math.Abs(i - edge) <= 3 || i == edge + 8 || r >= 5350 && r % 50 == 0) focus.Add(grid[i]);
::TIMERPS       }
::TIMERPS       Row[] last = focus.ToArray();
::TIMERPS       if (!Sweep(last, 3, 20, rng)) return Constrained();
::TIMERPS       bool masked = curR <= 5500;
::TIMERPS       double rate = high < 5350 ? 1 : Plateau(grid, out limit);
::TIMERPS       int target = high < 5350 ? high : grid[Reach(grid, limit)].Res + 80;
::TIMERPS       if (rate <= 0.40 && target < 5500 && target <= high) {
::TIMERPS         Row best = grid[(target - low) / 10];
::TIMERPS         Row check = new Row { Res = target };
::TIMERPS         if (!Measure(check, 64)) return Constrained();
::TIMERPS         if (check.Late <= check.Count * limit + 2 * Math.Sqrt(check.Count * rate * (1 - rate))) {
::TIMERPS           best.Sum += check.Sum; best.Squares += check.Squares; best.Count += check.Count;
::TIMERPS           return masked ? target + ";LOCKED;0" : Result(best);
::TIMERPS         }
::TIMERPS       }
::TIMERPS       Row pick = last[0];
::TIMERPS       foreach (Row r in last) if (r.Cost / r.Count < pick.Cost / pick.Count) pick = r;
::TIMERPS       return pick.Res + (masked ? ";LOCKED;0" : ";RETRY;0");
::TIMERPS     } finally {
::TIMERPS       Thread.CurrentThread.Priority = prev;
::TIMERPS     }
::TIMERPS   }
::TIMERPS }
::TIMERPS '@
::TIMERPS   try {
::TIMERPS     if(-not ('WinOptTimerCal' -as [type])){Add-Type -TypeDefinition $cs -Language CSharp}
::TIMERPS     if($env:WINOPT_TIMER_GO){
::TIMERPS       $go=[Threading.EventWaitHandle]::OpenExisting($env:WINOPT_TIMER_GO)
::TIMERPS       while(-not $go.WaitOne(1000)){if(-not [IO.Directory]::Exists($env:WINOPT_PS_DIR)){throw 'Moteur ferme.'}}
::TIMERPS     }
::TIMERPS     $result=[WinOptTimerCal]::Run()
::TIMERPS     if($result -eq '0;ERROR;0'){$result=[WinOptTimerCal]::Run()}
::TIMERPS     if((Test-Measurement $result) -or ($result -match '^([0-9]{4,5});(LOCKED|RETRY);0$' -and [int]$Matches[1] -ge 5000 -and [int]$Matches[1] -le 10000)){return $result}
::TIMERPS   } catch {}
::TIMERPS   return '0;ERROR;0'
::TIMERPS }
::TIMERPS if($mode -eq 'direct'){
::TIMERPS   $result=Get-TimerCalibration
::TIMERPS   if(Test-Measurement $result){try{Save-Measurement $result}catch{[Console]::Error.WriteLine($_.Exception.Message)}}
::TIMERPS   [Console]::WriteLine($result)
::TIMERPS   exit 0
::TIMERPS }
::TIMERPS if($mode -ne 'startup'){exit 7}
::TIMERPS $log=Join-Path $PSScriptRoot 'timer_calibrate.log'
::TIMERPS Stop-Timer
::TIMERPS $blocker=''
::TIMERPS $result=Get-TimerCalibration
::TIMERPS if($result -like '*;LOCKED;0'){
::TIMERPS   $held=$result
::TIMERPS   if(-not [IO.File]::Exists($PSCommandPath)){exit 0}
::TIMERPS   $null=Start-Timer ($held.Split(';')[0])
::TIMERPS   Start-Sleep -Seconds 10
::TIMERPS   if(-not [IO.File]::Exists($PSCommandPath)){exit 0}
::TIMERPS   Stop-Timer
::TIMERPS   $result=Get-TimerCalibration
::TIMERPS   if($result -eq '0;ERROR;0'){$result=$held}
::TIMERPS   if($result -like '*;LOCKED;0'){$blocker=Get-TimerBlockers}
::TIMERPS }
::TIMERPS if(-not [IO.File]::Exists($PSCommandPath)){exit 0}
::TIMERPS $lnkNote=''
::TIMERPS $best=$result.Split(';')[0]
::TIMERPS if($best -eq '0'){$best=Read-Measurement}
::TIMERPS $rc=2
::TIMERPS try {
::TIMERPS   if(Test-Measurement $result){
::TIMERPS     try{Save-Measurement $result}catch{$lnkNote='Sauvegarde impossible. '}
::TIMERPS     try{Set-TimerShortcut $env:STR_EXE ('--resolution '+$best+' --no-console');$lnkNote+='Raccourci direct ecrit : '+$best}catch{$lnkNote='Raccourci direct echec'}
::TIMERPS   }
::TIMERPS   if($best){$rc=Start-Timer $best}
::TIMERPS } finally {
::TIMERPS   $msg="Calibrage : $result"
::TIMERPS   if($best){$msg+=[Environment]::NewLine+"Resolution demandee : $best (code lancement : $rc)"}else{$msg+=[Environment]::NewLine+'Echec : aucune resolution mesurable.'}
::TIMERPS   if($blocker){$msg+=[Environment]::NewLine+'Bloque par : '+$blocker}
::TIMERPS   if($lnkNote){$msg+=[Environment]::NewLine+$lnkNote}
::TIMERPS   [IO.File]::WriteAllText($log,$msg,[Text.Encoding]::ASCII)
::TIMERPS }
::TIMERPS exit $rc

::NETSTATEPS function Enter-NetState {
::NETSTATEPS     $mutex = [Threading.Mutex]::new($false, 'Global\WindowsOptimizer-NetworkState')
::NETSTATEPS     try {
::NETSTATEPS         try { $locked = $mutex.WaitOne(15000) } catch [Threading.AbandonedMutexException] { $locked = $true }
::NETSTATEPS         if (-not $locked) { throw 'Sauvegarde reseau occupee.' }
::NETSTATEPS         return $mutex
::NETSTATEPS     } catch { $mutex.Dispose(); throw }
::NETSTATEPS }
::NETSTATEPS $netStateKey = 'HKLM:\SOFTWARE\WindowsOptimizer\NetworkState'
::NETSTATEPS function Read-NetState($name) {
::NETSTATEPS     if (-not (Test-Path -LiteralPath $netStateKey -ErrorAction Stop)) { return }
::NETSTATEPS     $key = Get-Item -LiteralPath $netStateKey -ErrorAction Stop
::NETSTATEPS     try {
::NETSTATEPS         $json = $key.GetValue($name)
::NETSTATEPS         if ($null -eq $json) { return }
::NETSTATEPS         $state = ConvertFrom-Json -InputObject $json -ErrorAction Stop
::NETSTATEPS         if ($state.Version -ne 1) { throw 'Sauvegarde reseau invalide.' }
::NETSTATEPS         return $state
::NETSTATEPS     } finally { $key.Close() }
::NETSTATEPS }
::NETSTATEPS function Save-NetState($name, $state) {
::NETSTATEPS     foreach ($path in (Split-Path -Parent $netStateKey), $netStateKey) {
::NETSTATEPS         if (-not (Test-Path -LiteralPath $path -ErrorAction Stop)) { New-Item -Path $path -ErrorAction Stop | Out-Null }
::NETSTATEPS     }
::NETSTATEPS     $json = ConvertTo-Json -InputObject $state -Depth 5 -Compress -ErrorAction Stop
::NETSTATEPS     New-ItemProperty -LiteralPath $netStateKey -Name $name -PropertyType String -Value $json -Force -ErrorAction Stop | Out-Null
::NETSTATEPS     if ((Get-ItemPropertyValue -LiteralPath $netStateKey -Name $name -ErrorAction Stop) -cne $json) { throw 'Sauvegarde reseau non verifiee.' }
::NETSTATEPS }
::NETSTATEPS function Remove-NetState($name) {
::NETSTATEPS     Remove-ItemProperty -LiteralPath $netStateKey -Name $name -ErrorAction Stop
::NETSTATEPS }
::NETSTATEPS #NETSTATEPS_END

::TCPPS param($power, $usage, $ecoLap, $restoreOnly)
::TCPPS $ErrorActionPreference = 'Stop'
::TCPPS function Invoke-TcpCommand {
::TCPPS     & netsh.exe int tcp @args *> $null
::TCPPS     if ($LASTEXITCODE -ne 0) { throw ('Echec netsh TCP : ' + ($args -join ' ')) }
::TCPPS }
::TCPPS $templates = 'Internet','InternetCustom','Datacenter','DatacenterCustom','Compat'
::TCPPS function Get-TcpBaseline {
::TCPPS     $settings = @(Get-NetTCPSetting -ErrorAction Stop)
::TCPPS     $internet = $settings | Where-Object SettingName -eq Internet
::TCPPS     $providers = [ordered]@{}
::TCPPS     foreach ($template in $templates) {
::TCPPS         $setting = $settings | Where-Object SettingName -eq $template
::TCPPS         $providers[$template] = [string]$setting.CongestionProvider
::TCPPS     }
::TCPPS     [pscustomobject]@{
::TCPPS         Version = 1
::TCPPS         Rto = $internet.InitialRto
::TCPPS         Syn = $internet.MaxSynRetransmissions
::TCPPS         Rss = [string](Get-NetOffloadGlobalSetting -ErrorAction Stop).ReceiveSideScaling
::TCPPS         Providers = [pscustomobject]$providers
::TCPPS     }
::TCPPS }
::TCPPS function Assert-TcpBaseline($state) {
::TCPPS     if ([string]$state.Rto -notmatch '^\d{3,4}$' -or $state.Rto -lt 300 -or $state.Rto -gt 3000 -or
::TCPPS         [string]$state.Syn -notmatch '^[2-8]$' -or $state.Rss -notmatch '^(Enabled|Disabled)$') {
::TCPPS         throw 'Valeurs TCP globales non restaurables.'
::TCPPS     }
::TCPPS     foreach ($template in $templates) {
::TCPPS         if ($state.Providers.$template -notmatch '^(none|newreno|ctcp|dctcp|cubic|bbr2|default)$') {
::TCPPS             throw ('Fournisseur TCP non restaurable : ' + $template)
::TCPPS         }
::TCPPS     }
::TCPPS }
::TCPPS $failed = $false
::TCPPS if (-not $restoreOnly) {
::TCPPS     $rsc = if ($power -eq '0' -and $usage -eq '0') { 'disabled' } else { 'enabled' }
::TCPPS     $pacing = if ($usage -eq '0' -or $ecoLap -eq '1') { 'always' } else { 'off' }
::TCPPS     foreach ($command in @(
::TCPPS         'set global autotuninglevel=normal'
::TCPPS         'set heuristics forcews=enabled'
::TCPPS         'set global nonsackrttresiliency=disabled'
::TCPPS         "set global rsc=$rsc"
::TCPPS         "set global pacingprofile=$pacing"
::TCPPS         'set global ecncapability=disabled'
::TCPPS     )) {
::TCPPS         $arguments = $command.Split(' ')
::TCPPS         try { Invoke-TcpCommand @arguments } catch { $failed = $true }
::TCPPS     }
::TCPPS }
::TCPPS try {
::TCPPS     $source = @(foreach ($line in [IO.File]::ReadAllLines($env:WINOPT_SELF_BACKUP_SOURCE)) {
::TCPPS         if ($line.StartsWith('::NETSTATEPS ')) { $line.Substring(13) }
::TCPPS     })
::TCPPS     if ($source[-1] -ne '#NETSTATEPS_END') { return 1 }
::TCPPS     . ([scriptblock]::Create($source -join [Environment]::NewLine))
::TCPPS     $mutex = Enter-NetState
::TCPPS     try {
::TCPPS         $state = Read-NetState 'Tcp'
::TCPPS         if ($null -ne $state -and $state.Providers.Compat -eq 'cubic') { $state.Providers.Compat = 'newreno' }
::TCPPS         if ($power -eq '0' -and -not $restoreOnly) {
::TCPPS             if ($null -eq $state) {
::TCPPS                 $state = Get-TcpBaseline
::TCPPS                 Assert-TcpBaseline $state
::TCPPS                 Save-NetState 'Tcp' $state
::TCPPS             } else { Assert-TcpBaseline $state }
::TCPPS             Invoke-TcpCommand set global rss=enabled initialrto=1000 maxsynretransmissions=4
::TCPPS             $provider = if ($usage -eq '0') { 'bbr2' } else { 'cubic' }
::TCPPS             foreach ($template in $templates) {
::TCPPS                 try { Invoke-TcpCommand set supplemental "template=$template" "congestionprovider=$provider" }
::TCPPS                 catch { $failed = $true }
::TCPPS             }
::TCPPS         } elseif ($power -eq '1' -and $null -eq $state) {
::TCPPS             foreach ($setting in @(Get-NetTCPSetting -ErrorAction Stop | Where-Object { $templates -contains $_.SettingName -and ([string]$_.CongestionProvider -eq 'BBR2' -or ($_.SettingName -eq 'Compat' -and [string]$_.CongestionProvider -eq 'CUBIC')) })) {
::TCPPS                 try { Invoke-TcpCommand set supplemental "template=$($setting.SettingName)" 'congestionprovider=default' }
::TCPPS                 catch { $failed = $true }
::TCPPS             }
::TCPPS         } elseif ($power -eq '1') {
::TCPPS             Assert-TcpBaseline $state
::TCPPS             $current = Get-TcpBaseline
::TCPPS             $restoreFailed = $false
::TCPPS             if ($current.Rto -ne $state.Rto -or $current.Syn -ne $state.Syn -or $current.Rss -ne $state.Rss) {
::TCPPS                 try { Invoke-TcpCommand set global "rss=$($state.Rss)" "initialrto=$($state.Rto)" "maxsynretransmissions=$($state.Syn)" }
::TCPPS                 catch { $restoreFailed = $true }
::TCPPS             }
::TCPPS             foreach ($template in $templates) {
::TCPPS                 $provider = $state.Providers.$template
::TCPPS                 if ($current.Providers.$template -eq $provider) { continue }
::TCPPS                 try { Invoke-TcpCommand set supplemental "template=$template" "congestionprovider=$provider" }
::TCPPS                 catch { $restoreFailed = $true }
::TCPPS             }
::TCPPS             $after = Get-TcpBaseline
::TCPPS             if ($restoreFailed -or $after.Rto -ne $state.Rto -or $after.Syn -ne $state.Syn -or $after.Rss -ne $state.Rss) { return 1 }
::TCPPS             foreach ($template in $templates) {
::TCPPS                 if ($after.Providers.$template -ne $state.Providers.$template) { return 1 }
::TCPPS             }
::TCPPS             Remove-NetState 'Tcp'
::TCPPS         }
::TCPPS     } finally { $mutex.ReleaseMutex(); $mutex.Dispose() }
::TCPPS } catch { return 1 }
::TCPPS return [int]$failed
::TCPPS #TCPPS_END

::NICPS $ErrorActionPreference = 'SilentlyContinue'
::NICPS $eco = $env:WINOPT_NIC_POWER -eq '1'
::NICPS $gaming = -not $eco -and $env:WINOPT_NIC_USAGE -eq '0'
::NICPS $class = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4D36E972-E325-11CE-BFC1-08002bE10318}'
::NICPS $powerSaving = '*GreenGbe','*PacketCoalescing','EnableExtraPowerSaving','*EEE','AdvancedEEE','EEELinkAdvertisement','SipsEnabled','ULPMode','EnableGreenEthernet','PowerSavingMode','GigaLite','ReduceSpeedOnPowerDown','EnableDynamicPowerGating','AutoPowerSaveModeEnabled','EnableConnectedPowerGating','*NicAutoPowerSaver'
::NICPS $flowAndWake = '*FlowControl','*WakeOnMagicPacket','S5WakeOnLan','*ShutdownLinkSpeed','S3S4WolLinkSpeed'
::NICPS $managed = $powerSaving + $flowAndWake + '*RscIPv6','TxIntDelay','ITR','MIMOPowerSaveMode','uAPSDSupport','FatChannelIntolerant','*ReceiveBuffers','*TransmitBuffers','PendingReceives','PendingTransmits','*InterruptModeration'
::NICPS $moderation = 'ITR','TxIntDelay','*InterruptModerationRate','InterruptModerationRate','RxIntDelay'
::NICPS $checksums = '*IPChecksumOffloadIPv4','*TCPChecksumOffloadIPv4','*TCPChecksumOffloadIPv6','*UDPChecksumOffloadIPv4','*UDPChecksumOffloadIPv6'
::NICPS $script:changed = $false
::NICPS $script:failed = $false
::NICPS $script:rssPending = @{}
::NICPS $script:expectedUp = @{}
::NICPS $ndis = 'HKLM:\SYSTEM\CurrentControlSet\Services\Ndis\Parameters'
::NICPS function Get-RssBaseCpu {
::NICPS     $key = Get-Item -LiteralPath $ndis -ErrorAction Stop
::NICPS     try {
::NICPS         if ($key.GetValueNames() -contains 'RssBaseCpu') {
::NICPS             if ($key.GetValueKind('RssBaseCpu') -ne 'DWord') { throw 'Type de RssBaseCpu inattendu.' }
::NICPS             return $key.GetValue('RssBaseCpu')
::NICPS         }
::NICPS     } finally { $key.Close() }
::NICPS }
::NICPS function Set-RssBaseCpu($value) {
::NICPS     $current = Get-RssBaseCpu
::NICPS     if ($current -eq $value) { return }
::NICPS     if ($null -eq $value) {
::NICPS         Remove-ItemProperty -LiteralPath $ndis -Name RssBaseCpu -ErrorAction Stop
::NICPS     } else {
::NICPS         New-ItemProperty -LiteralPath $ndis -Name RssBaseCpu -PropertyType DWord -Value $value -Force -ErrorAction Stop | Out-Null
::NICPS     }
::NICPS     if ((Get-RssBaseCpu) -ne $value) { throw 'RssBaseCpu non applique.' }
::NICPS }
::NICPS function Assert-AdapterRss($row) {
::NICPS     if ($row.Enabled -isnot [bool] -or [string]$row.Group -notmatch '^\d{1,5}$' -or
::NICPS         [long]$row.Group -gt 65535 -or [string]$row.Number -notmatch '^\d{1,2}$' -or [int]$row.Number -gt 63) {
::NICPS         throw 'Sauvegarde RSS de carte invalide.'
::NICPS     }
::NICPS }
::NICPS function Set-AdapterRssProfile($adapter) {
::NICPS     $id = ([guid]$adapter.InterfaceGuid).ToString()
::NICPS     if (-not $rssTargets.ContainsKey($id)) { return }
::NICPS     $target = $rssTargets[$id]
::NICPS     $rssName = [WildcardPattern]::Escape($adapter.Name)
::NICPS     $rss = Get-NetAdapterRss -Name $rssName -ErrorAction Stop
::NICPS     if (-not $rss) { throw 'RSS de carte indisponible.' }
::NICPS     $group = if ($eco) { $target.Group } else { $rss.BaseProcessorGroup }
::NICPS     $number = if ($eco) { $target.Number } elseif ($null -ne $rssBase) { $rssBase } else { $rss.BaseProcessorNumber }
::NICPS     $reposition = $rss.BaseProcessorGroup -ne $group -or $rss.BaseProcessorNumber -ne $number
::NICPS     $toggle = $rss.Enabled -ne $target.Enabled
::NICPS     if ($reposition -or $toggle) {
::NICPS         if ($reposition) {
::NICPS             Set-NetAdapterRss -Name $rssName -BaseProcessorGroup $group -BaseProcessorNumber $number -NoRestart -ErrorAction Stop
::NICPS         }
::NICPS         if ($toggle) {
::NICPS             $action = if ($target.Enabled) { 'Enable' } else { 'Disable' }
::NICPS             & "$action-NetAdapterRss" -Name $rssName -NoRestart -ErrorAction Stop
::NICPS         }
::NICPS         $script:rssPending[$id] = @{ Group = $group; Number = $number; Enabled = $target.Enabled }
::NICPS     } else {
::NICPS         $rssTargets.Remove($id)
::NICPS     }
::NICPS }
::NICPS function Invoke-RssProfile {
::NICPS     $source = @(foreach ($line in [IO.File]::ReadAllLines($env:WINOPT_SELF_BACKUP_SOURCE)) {
::NICPS         if ($line.StartsWith('::NETSTATEPS ')) { $line.Substring(13) }
::NICPS     })
::NICPS     if ($source[-1] -ne '#NETSTATEPS_END') { throw 'Sauvegarde RSS indisponible.' }
::NICPS     . ([scriptblock]::Create($source -join [Environment]::NewLine))
::NICPS     $mutex = Enter-NetState
::NICPS     try {
::NICPS         $state = Read-NetState 'NicRss'
::NICPS         if ($eco -and $null -eq $state) {
::NICPS             if ((Get-RssBaseCpu) -in 1, 2) { Set-RssBaseCpu $null }
::NICPS             return
::NICPS         }
::NICPS         if ($null -ne $state -and ($null -eq $state.RssBasePresent -or
::NICPS             ($state.RssBasePresent -isnot [bool]) -or $state.Adapters -isnot [array] -or
::NICPS             ($state.RssBasePresent -and [string]$state.RssBase -notmatch '^-?\d{1,10}$'))) {
::NICPS             throw 'Sauvegarde RSS globale invalide.'
::NICPS         }
::NICPS         $saved = @{}
::NICPS         foreach ($row in $state.Adapters) {
::NICPS             Assert-AdapterRss $row
::NICPS             $id = ([guid]$row.Id).ToString()
::NICPS             if ($saved.ContainsKey($id)) { throw 'Carte RSS en double.' }
::NICPS             $saved[$id] = $row
::NICPS         }
::NICPS         $adapters = @(Get-NetAdapter -Physical -ErrorAction Stop | Where-Object AdminStatus -eq Up)
::NICPS         $rssTargets = @{}
::NICPS         $rssBase = $null
::NICPS         if ($eco) {
::NICPS             $rssTargets = $saved
::NICPS             $value = if ($state.RssBasePresent) { [int]$state.RssBase }
::NICPS             Set-RssBaseCpu $value
::NICPS         } else {
::NICPS             $cpu = @(Get-CimInstance Win32_Processor -Property NumberOfCores,NumberOfLogicalProcessors -ErrorAction Stop)
::NICPS             $cores = ($cpu | Measure-Object NumberOfCores -Sum).Sum
::NICPS             $logical = ($cpu | Measure-Object NumberOfLogicalProcessors -Sum).Sum
::NICPS             $rssBase = if ($logical -gt $cores -and $logical -ge 4) { 2 } elseif ($logical -ge 2) { 1 }
::NICPS             $supported = @(Get-NetAdapterRss -Name '*' -ErrorAction Stop)
::NICPS             $dirty = $null -eq $state
::NICPS             foreach ($adapter in $adapters) {
::NICPS                 $rss = $supported | Where-Object Name -eq $adapter.Name
::NICPS                 if (-not $rss) { continue }
::NICPS                 $id = ([guid]$adapter.InterfaceGuid).ToString()
::NICPS                 if (-not $saved.ContainsKey($id)) {
::NICPS                     $row = [pscustomobject]@{ Id = $id; Enabled = $rss.Enabled; Group = $rss.BaseProcessorGroup; Number = $rss.BaseProcessorNumber }
::NICPS                     Assert-AdapterRss $row
::NICPS                     $saved[$id] = $row
::NICPS                     $dirty = $true
::NICPS                 }
::NICPS                 $rssTargets[$id] = [pscustomobject]@{ Enabled = $true }
::NICPS             }
::NICPS             if ($dirty) {
::NICPS                 $baseline = if ($null -ne $state) { $state.RssBase } else { Get-RssBaseCpu }
::NICPS                 $state = [pscustomobject]@{ Version = 1; RssBasePresent = $null -ne $baseline; RssBase = $baseline; Adapters = @($saved.Values) }
::NICPS                 Save-NetState 'NicRss' $state
::NICPS             }
::NICPS             if ($null -ne $rssBase) { Set-RssBaseCpu $rssBase }
::NICPS         }
::NICPS         foreach ($adapter in $adapters) {
::NICPS             try { Set-AdapterRssProfile $adapter } catch { $script:failed = $true }
::NICPS         }
::NICPS         foreach ($id in @($script:rssPending.Keys)) { $rssTargets.Remove($id) }
::NICPS         if ($rssTargets.Count) { $script:failed = $true }
::NICPS         elseif ($eco -and -not $script:rssPending.Count) { Remove-NetState 'NicRss' }
::NICPS     } finally { $mutex.ReleaseMutex(); $mutex.Dispose() }
::NICPS }
::NICPS function Get-ClassKey($adapter) {
::NICPS     $id = ([string]$adapter.InterfaceGuid).ToUpper().Trim()
::NICPS     if ($id -notmatch '^\{[0-9A-F\-]+\}$') { return }
::NICPS     foreach ($key in Get-ChildItem -Path $class -ErrorAction SilentlyContinue) {
::NICPS         if ($key.PSChildName -match '^\d{4}$' -and (Get-ItemPropertyValue -LiteralPath $key.PSPath -Name NetCfgInstanceId -ErrorAction SilentlyContinue) -eq $id) { return $class + '\' + $key.PSChildName }
::NICPS     }
::NICPS }
::NICPS function Get-Properties($name) {
::NICPS     $esc = [WildcardPattern]::Escape($name)
::NICPS     $found = @{}
::NICPS     try { Get-NetAdapterAdvancedProperty -Name $esc -AllProperties -ErrorAction Stop | Where-Object RegistryKeyword | ForEach-Object { $found[$_.RegistryKeyword] = $_ } }
::NICPS     catch { $script:failed = $true }
::NICPS     $found
::NICPS }
::NICPS function Get-Fingerprint($name) {
::NICPS     $esc = [WildcardPattern]::Escape($name)
::NICPS     @(Get-NetAdapterAdvancedProperty -Name $esc -AllProperties -ErrorAction SilentlyContinue | Where-Object RegistryKeyword | Sort-Object RegistryKeyword | ForEach-Object { $_.RegistryKeyword + '=' + (@($_.RegistryValue) -join ',') }) -join ';'
::NICPS }
::NICPS function Test-Accepted($property, $value) {
::NICPS     $valid = @($property.ValidRegistryValues)
::NICPS     $null -eq $property.ValidRegistryValues -or $valid.Count -eq 0 -or $valid -contains [string]$value
::NICPS }
::NICPS function Set-Property($keyword, $value, [switch]$Optional) {
::NICPS     $property = $properties[$keyword]
::NICPS     if (-not $property) { return }
::NICPS     if (-not (Test-Accepted $property $value)) { if (-not $Optional) { $script:failed = $true }; return }
::NICPS     if ((@($property.RegistryValue) -join ',') -eq [string]$value) { return }
::NICPS     try { Set-NetAdapterAdvancedProperty -Name ([WildcardPattern]::Escape($name)) -RegistryKeyword $keyword -RegistryValue $value -AllProperties -NoRestart -ErrorAction Stop; $script:changed = $true }
::NICPS     catch { $script:failed = $true }
::NICPS }
::NICPS function Set-Lowest($keyword) {
::NICPS     $property = $properties[$keyword]
::NICPS     if (-not $property) { return }
::NICPS     $values = @($property.ValidRegistryValues | Where-Object { [string]$_ -match '^\d+$' } | ForEach-Object { [int]$_ })
::NICPS     if ($null -ne $property.NumericParameterMinValue -and $property.NumericParameterMaxValue -gt 0) { $values += [int]$property.NumericParameterMinValue }
::NICPS     if ($values.Count) { Set-Property $keyword ([string]($values | Measure-Object -Minimum).Minimum) }
::NICPS }
::NICPS function Set-Highest($keyword, $limit) {
::NICPS     $property = $properties[$keyword]
::NICPS     if ($property -and $property.NumericParameterMaxValue -gt 0) { Set-Property $keyword ([string][math]::Min([int]$property.NumericParameterMaxValue, $limit)) }
::NICPS }
::NICPS function Reset-Property($keyword) {
::NICPS     $property = $properties[$keyword]
::NICPS     if (-not $property) { return }
::NICPS     $default = @($property.DefaultRegistryValue)
::NICPS     if ($default.Count -gt 0 -and $null -ne $default[0] -and (@($property.RegistryValue) -join ',') -eq ($default -join ',')) { return }
::NICPS     try {
::NICPS         if ($property.DisplayName) { $property | Reset-NetAdapterAdvancedProperty -NoRestart -ErrorAction Stop }
::NICPS         else {
::NICPS             if ($default.Count -eq 0 -or $null -eq $default[0]) { return }
::NICPS             Set-NetAdapterAdvancedProperty -Name ([WildcardPattern]::Escape($name)) -RegistryKeyword $keyword -RegistryValue $default -AllProperties -NoRestart -ErrorAction Stop
::NICPS         }
::NICPS         $script:changed = $true
::NICPS     } catch { $script:failed = $true }
::NICPS }
::NICPS function Switch-Feature($feature, $state) {
::NICPS     $esc = [WildcardPattern]::Escape($name)
::NICPS     $cur = & "Get-NetAdapter$feature" -Name $esc -ErrorAction SilentlyContinue
::NICPS     if ($null -eq $cur) { return }
::NICPS     $want = ($state -eq 'Enable')
::NICPS     if ($feature -in 'Rsc','Lso') {
::NICPS         $flags = @('V1IPv4Enabled','IPv4Enabled','IPv6Enabled') | Where-Object { $cur.PSObject.Properties.Name -contains $_ -and $null -ne $cur.$_ }
::NICPS         if ($flags.Count -and -not ($flags | Where-Object { [bool]$cur.$_ -ne $want })) { return }
::NICPS     }
::NICPS     try { & "$state-NetAdapter$feature" -Name $esc -NoRestart -ErrorAction Stop; $script:changed = $true }
::NICPS     catch { $script:failed = $true }
::NICPS }
::NICPS function Set-PowerFeature($parameter, $keyword, $enabled, $current) {
::NICPS     $esc = [WildcardPattern]::Escape($name)
::NICPS     $choices = if ($key) { $key + '\Ndi\Params\' + $keyword }
::NICPS     $listed = $choices -and (Test-Path -LiteralPath $choices)
::NICPS     $state = if ($current) { [string]$current.$parameter }
::NICPS     if (-not ($properties.ContainsKey($keyword) -or $listed -or ($state -and $state -ne 'Unsupported'))) { return }
::NICPS     $want = if ($enabled) { 'Enabled' } else { 'Disabled' }
::NICPS     $value = if ($enabled) { '1' } else { '0' }
::NICPS     $regOk = -not $listed
::NICPS     if ($listed) {
::NICPS         try { $regOk = [string](Get-ItemPropertyValue -LiteralPath $key -Name $keyword -ErrorAction Stop) -eq $value } catch { $regOk = $false }
::NICPS     }
::NICPS     if (($state -eq $want -or -not $state -or $state -eq 'Unsupported') -and $regOk) { return }
::NICPS     $done = ($state -eq $want)
::NICPS     if (-not $done -and $state -and $state -ne 'Unsupported') {
::NICPS         $request = @{ Name = $esc; NoRestart = $true; ErrorAction = 'Stop'; $parameter = $want }
::NICPS         try { Set-NetAdapterPowerManagement @request; $done = $true; $script:changed = $true } catch {}
::NICPS     }
::NICPS     if ($listed) {
::NICPS         try { $done = [string](Get-ItemPropertyValue -LiteralPath $key -Name $keyword -ErrorAction Stop) -eq $value }
::NICPS         catch { $done = $false }
::NICPS         if (-not $done) {
::NICPS             try {
::NICPS                 New-ItemProperty -LiteralPath $key -Name $keyword -PropertyType String -Value $value -Force -ErrorAction Stop | Out-Null
::NICPS                 $done = [string](Get-ItemPropertyValue -LiteralPath $key -Name $keyword -ErrorAction Stop) -eq $value
::NICPS                 $script:changed = $true
::NICPS             } catch { $done = $false }
::NICPS         }
::NICPS     }
::NICPS     if (-not $done) { $script:failed = $true }
::NICPS }
::NICPS function Set-RealtekModeration($adapter, $key) {
::NICPS     if (-not $key -or $adapter.PnPDeviceID -notmatch '^PCI\\VEN_10EC&') { return }
::NICPS     $ErrorActionPreference = 'Stop'
::NICPS     if ($gaming) {
::NICPS         Remove-ItemProperty -LiteralPath $key -Name 'ITR','TxIntDelay' -ErrorAction SilentlyContinue
::NICPS         New-ItemProperty -LiteralPath $key -Name 'IntMitiInterval' -PropertyType DWord -Value 0 -Force | Out-Null
::NICPS         New-ItemProperty -LiteralPath $key -Name 'InterruptModerationLevel' -PropertyType String -Value '0' -Force | Out-Null
::NICPS     } else { Remove-ItemProperty -LiteralPath $key -Name 'ITR','TxIntDelay','IntMitiInterval','InterruptModerationLevel' -ErrorAction SilentlyContinue }
::NICPS }
::NICPS function Wait-AdapterUp($escName, $rawName, $wantLink) {
::NICPS     $ok = { param($ad) $ad -and $ad.AdminStatus -eq 'Up' -and $(if ($wantLink) { $ad.Status -eq 'Up' } else { $ad.Status -notin 'Disabled','Not Present','Error' }) }
::NICPS     for ($i = 0; $i -lt 15; $i++) {
::NICPS         $a = Get-NetAdapter -Name $escName -ErrorAction SilentlyContinue
::NICPS         if (& $ok $a) { return $true }
::NICPS         Start-Sleep -Seconds 1
::NICPS     }
::NICPS     $a = Get-NetAdapter -Name $escName -ErrorAction SilentlyContinue
::NICPS     if ($a -and ($a.AdminStatus -ne 'Up' -or $a.Status -eq 'Disabled')) {
::NICPS         try { Enable-NetAdapter -Name $escName -Confirm:$false -ErrorAction Stop } catch {}
::NICPS         for ($i = 0; $i -lt 10; $i++) {
::NICPS             $a = Get-NetAdapter -Name $escName -ErrorAction SilentlyContinue
::NICPS             if (& $ok $a) { return $true }
::NICPS             Start-Sleep -Seconds 1
::NICPS         }
::NICPS     }
::NICPS     if ($wantLink -and $a -and $a.AdminStatus -eq 'Up' -and [string]$a.PhysicalMediaType -match '802\.11') {
::NICPS         try { Restart-Service -Name WlanSvc -Force -ErrorAction Stop } catch {}
::NICPS         for ($i = 0; $i -lt 20; $i++) {
::NICPS             if (& $ok (Get-NetAdapter -Name $escName -ErrorAction SilentlyContinue)) { return $true }
::NICPS             Start-Sleep -Seconds 1
::NICPS         }
::NICPS     }
::NICPS     $script:failed = $true
::NICPS     Write-Warning ("Carte reseau non revenue active : $rawName. Verifiez ncpa.cpl ou reconnectez le Wi-Fi.")
::NICPS     return $false
::NICPS }
::NICPS function Set-Profile($adapter) {
::NICPS     $name = $adapter.Name
::NICPS     $esc = [WildcardPattern]::Escape($name)
::NICPS     $id = ([guid]$adapter.InterfaceGuid).ToString()
::NICPS     $wasLink = ($adapter.Status -eq 'Up')
::NICPS     $script:expectedUp[$id] = $wasLink
::NICPS     $script:changed = $false
::NICPS     $properties = Get-Properties $name
::NICPS     $before = @($properties.Values | Sort-Object RegistryKeyword | ForEach-Object { $_.RegistryKeyword + '=' + (@($_.RegistryValue) -join ',') }) -join ';'
::NICPS     $key = Get-ClassKey $adapter
::NICPS     if ($eco) { foreach ($keyword in $managed) { Reset-Property $keyword } }
::NICPS     elseif (-not $gaming) { foreach ($keyword in '*RscIPv6','ITR','TxIntDelay','*InterruptModeration') { Reset-Property $keyword } }
::NICPS     if (-not $gaming -and $key) {
::NICPS         $rk = Get-Item -LiteralPath $key -ErrorAction SilentlyContinue
::NICPS         if ($rk) {
::NICPS             $names = $rk.GetValueNames()
::NICPS             foreach ($kn in 'ITR','TxIntDelay') {
::NICPS                 if ($names -contains $kn) { Remove-ItemProperty -LiteralPath $key -Name $kn -ErrorAction SilentlyContinue; $script:changed = $true }
::NICPS             }
::NICPS         }
::NICPS     }
::NICPS     foreach ($feature in 'Rsc','Lso') { Switch-Feature $feature $(if ($gaming) { 'Disable' } else { 'Enable' }) }
::NICPS     if (-not $eco) { foreach ($keyword in $checksums) { Set-Property $keyword '3' } }
::NICPS     if (-not $eco) { foreach ($keyword in $powerSaving) { Set-Property $keyword '0' } }
::NICPS     if ($gaming) {
::NICPS         foreach ($keyword in $flowAndWake) { Set-Property $keyword '0' }
::NICPS         Switch-Feature PowerManagement Disable
::NICPS         Set-Property '*RscIPv6' '0'
::NICPS         Set-Property '*InterruptModeration' '1'
::NICPS         foreach ($keyword in 'ITR','TxIntDelay') {
::NICPS             if ($key -and -not (Test-Path -LiteralPath ($key + '\Ndi\Params\' + $keyword))) {
::NICPS                 $rk = Get-Item -LiteralPath $key -ErrorAction SilentlyContinue
::NICPS                 if ($rk -and ($rk.GetValueNames() -contains $keyword)) {
::NICPS                     Remove-ItemProperty -LiteralPath $key -Name $keyword -ErrorAction SilentlyContinue
::NICPS                     $properties.Remove($keyword); $script:changed = $true
::NICPS                 }
::NICPS             }
::NICPS         }
::NICPS         foreach ($keyword in $moderation) { Set-Lowest $keyword }
::NICPS         if ($adapter.InterfaceDescription -match 'Intel|Wireless|Wi-Fi|802\.11') {
::NICPS             Set-Property 'MIMOPowerSaveMode' '3'
::NICPS             Set-Property 'uAPSDSupport' '0'
::NICPS             Set-Property 'FatChannelIntolerant' '0'
::NICPS         }
::NICPS         foreach ($keyword in '*ReceiveBuffers','*TransmitBuffers') { Set-Highest $keyword 2048 }
::NICPS         foreach ($keyword in 'PendingReceives','PendingTransmits') { Set-Highest $keyword 64 }
::NICPS         Set-Property '*FlowControl' '0' -Optional
::NICPS         Set-Property '*InterruptModeration' '1' -Optional
::NICPS     } else {
::NICPS         foreach ($keyword in $flowAndWake) { Reset-Property $keyword }
::NICPS         foreach ($keyword in @('*RscIPv6') + $moderation + '*FlowControl','*InterruptModeration') { Reset-Property $keyword }
::NICPS     }
::NICPS     Set-RealtekModeration $adapter $key
::NICPS     $current = $null
::NICPS     try { $current = Get-NetAdapterPowerManagement -Name $esc -ErrorAction Stop } catch {}
::NICPS     Set-PowerFeature ArpOffload '*PMARPOffload' (-not $gaming) $current
::NICPS     Set-PowerFeature NSOffload '*PMNSOffload' (-not $gaming) $current
::NICPS     if (-not $eco) { Set-PowerFeature WakeOnPattern '*WakeOnPattern' (-not $gaming) $current }
::NICPS     if ($script:rssPending.ContainsKey($id) -or ($script:changed -and (Get-Fingerprint $name) -ne $before)) {
::NICPS         try {
::NICPS             Restart-NetAdapter -Name $esc -Confirm:$false -ErrorAction Stop
::NICPS             [void](Wait-AdapterUp $esc $name $wasLink)
::NICPS         } catch { $script:failed = $true }
::NICPS     }
::NICPS     if ($script:rssPending.ContainsKey($id)) {
::NICPS         $t = $script:rssPending[$id]
::NICPS         $after = Get-NetAdapterRss -Name $esc -ErrorAction SilentlyContinue
::NICPS         if (-not $after -or $after.Enabled -ne $t.Enabled -or $after.BaseProcessorGroup -ne $t.Group -or $after.BaseProcessorNumber -ne $t.Number) {
::NICPS             $script:failed = $true
::NICPS         }
::NICPS         $script:rssPending.Remove($id)
::NICPS     }
::NICPS }
::NICPS function Confirm-Profile($adapter) {
::NICPS     $id = ([guid]$adapter.InterfaceGuid).ToString()
::NICPS     if ($script:expectedUp.ContainsKey($id) -and ($adapter.AdminStatus -ne 'Up' -or ($script:expectedUp[$id] -and $adapter.Status -ne 'Up'))) {
::NICPS         $esc = [WildcardPattern]::Escape($adapter.Name)
::NICPS         [void](Wait-AdapterUp $esc $adapter.Name ([bool]$script:expectedUp[$id]))
::NICPS     }
::NICPS     if ($script:rssPending.ContainsKey($id)) {
::NICPS         $esc = [WildcardPattern]::Escape($adapter.Name)
::NICPS         $t = $script:rssPending[$id]
::NICPS         try {
::NICPS             Restart-NetAdapter -Name $esc -Confirm:$false -ErrorAction Stop
::NICPS             [void](Wait-AdapterUp $esc $adapter.Name $true)
::NICPS             $after = Get-NetAdapterRss -Name $esc -ErrorAction SilentlyContinue
::NICPS             if (-not $after -or $after.Enabled -ne $t.Enabled -or $after.BaseProcessorGroup -ne $t.Group -or $after.BaseProcessorNumber -ne $t.Number) {
::NICPS                 $script:failed = $true
::NICPS             }
::NICPS         } catch { $script:failed = $true }
::NICPS         $script:rssPending.Remove($id)
::NICPS     }
::NICPS }
::NICPS try { Invoke-RssProfile } catch { $script:failed = $true }
::NICPS try {
::NICPS     foreach ($adapter in Get-NetAdapter -Physical -ErrorAction Stop) {
::NICPS         if ($adapter.AdminStatus -eq 'Up' -and $adapter.PnPDeviceID -match '^PCI\\VEN_10EC&') {
::NICPS             try { Set-RealtekModeration $adapter (Get-ClassKey $adapter) } catch { $script:failed = $true }
::NICPS         }
::NICPS     }
::NICPS     foreach ($adapter in Get-NetAdapter -Physical -ErrorAction Stop) {
::NICPS         if ($adapter.AdminStatus -eq 'Up') {
::NICPS             try { Set-Profile $adapter } catch { $script:failed = $true }
::NICPS         }
::NICPS     }
::NICPS } catch { $script:failed = $true }
::NICPS $profileFailed = $script:failed
::NICPS $script:failed = $false
::NICPS try {
::NICPS     foreach ($adapter in Get-NetAdapter -Physical -ErrorAction Stop) {
::NICPS         try { Confirm-Profile $adapter } catch { $script:failed = $true }
::NICPS     }
::NICPS } catch { $script:failed = $true }
::NICPS if ($script:rssPending.Count) { $script:failed = $true }
::NICPS if ($profileFailed -and $script:failed) { exit 3 }
::NICPS if ($script:failed) { exit 2 }
::NICPS if ($profileFailed) { exit 1 }
::NICPS exit 0

::VALPS $ErrorActionPreference='Stop'
::VALPS if(Get-Process -Name 'VALORANT','VALORANT-Win64-Shipping' -ErrorAction SilentlyContinue) {
::VALPS     throw 'Fermez Valorant avant d appliquer le profil.'
::VALPS }
::VALPS $profile=@'
::VALPS [/Script/ShooterGame.ShooterGameUserSettings]
::VALPS LastConfirmedDefaultMonitorIndex=0
::VALPS bShouldLetterbox=True
::VALPS bLastConfirmedShouldLetterbox=True
::VALPS bUseVSync=False
::VALPS WindowPosX=0
::VALPS WindowPosY=0
::VALPS LastConfirmedFullscreenMode=0
::VALPS PreferredFullscreenMode=0
::VALPS AudioQualityLevel=0
::VALPS LastConfirmedAudioQualityLevel=0
::VALPS FrameRateLimit=0.000000
::VALPS LastCPUBenchmarkResult=-1.000000
::VALPS LastGPUBenchmarkResult=-1.000000
::VALPS LastGPUBenchmarkMultiplier=1.000000
::VALPS bUseHDRDisplayOutput=False
::VALPS HDRDisplayOutputNits=0
::VALPS [/Script/Engine.GameUserSettings]
::VALPS FullscreenMode=0
::VALPS MaxFPS=999
::VALPS bDisablePhysXHardwareSupport=True
::VALPS FocusMode=0
::VALPS OverallGraphicsQuality=0
::VALPS [ScalabilityGroups]
::VALPS sg.ViewDistanceQuality=0
::VALPS sg.AntiAliasingQuality=0
::VALPS sg.ShadowQuality=0
::VALPS sg.PostProcessQuality=0
::VALPS sg.TextureQuality=0
::VALPS sg.EffectsQuality=0
::VALPS sg.FoliageQuality=0
::VALPS sg.ShadingQuality=0
::VALPS sg.GlobalIlluminationQuality=0
::VALPS sg.ReflectionQuality=0
::VALPS '@
::VALPS $sections=[ordered]@{}
::VALPS $section=$null
::VALPS foreach($line in ($profile -split '\r?\n')) {
::VALPS     if($line -match '^\[(.+)\]$'){$section=$Matches[1]; $sections[$section]=[ordered]@{}}
::VALPS     elseif($line -match '^([^=]+)=(.*)$'){$sections[$section][$Matches[1]]=$Matches[2]}
::VALPS }
::VALPS function Merge-Profile([string[]]$lines) {
::VALPS     $out=New-Object 'System.Collections.Generic.List[string]'
::VALPS     $seenSections=@{}; $seenKeys=@{}; $current=''
::VALPS     foreach($line in $lines) {
::VALPS         if($line -match '^\s*\[(.+?)\]\s*$') {
::VALPS             if($sections.Contains($current)) {
::VALPS                 foreach($key in $sections[$current].Keys){if(-not $seenKeys.ContainsKey($key)){$out.Add($key+'='+$sections[$current][$key])}}
::VALPS             }
::VALPS             $current=$Matches[1]; $seenKeys=@{}; $seenSections[$current]=$true
::VALPS             $out.Add($line)
::VALPS         } elseif($sections.Contains($current) -and $line -match '^\s*([^;#=][^=]*?)\s*=(.*)$' -and $sections[$current].Contains($Matches[1])) {
::VALPS             $key=$Matches[1]; $out.Add($key+'='+$sections[$current][$key]); $seenKeys[$key]=$true
::VALPS         } else {$out.Add($line)}
::VALPS     }
::VALPS     if($sections.Contains($current)) {
::VALPS         foreach($key in $sections[$current].Keys){if(-not $seenKeys.ContainsKey($key)){$out.Add($key+'='+$sections[$current][$key])}}
::VALPS     }
::VALPS     foreach($name in $sections.Keys) {
::VALPS         if(-not $seenSections.ContainsKey($name)) {
::VALPS             $out.Add(''); $out.Add('['+$name+']')
::VALPS             foreach($key in $sections[$name].Keys){$out.Add($key+'='+$sections[$name][$key])}
::VALPS         }
::VALPS     }
::VALPS     return ,$out.ToArray()
::VALPS }
::VALPS $root=Join-Path $env:LOCALAPPDATA 'VALORANT\Saved\Config'
::VALPS $files=@()
::VALPS if(Test-Path -LiteralPath $root){$files=@(Get-ChildItem -LiteralPath $root -Filter GameUserSettings.ini -File -Recurse)}
::VALPS $done=0; $failed=0
::VALPS foreach($file in $files) {
::VALPS     $backup=$file.FullName+'.winopt-backup'
::VALPS     try {
::VALPS         if($file.IsReadOnly){throw 'Fichier en lecture seule : attribut conserve'}
::VALPS         $reader=New-Object IO.StreamReader($file.FullName, [Text.Encoding]::UTF8, $true)
::VALPS         try{$text=$reader.ReadToEnd(); $encoding=$reader.CurrentEncoding}finally{$reader.Dispose()}
::VALPS         $lines=$text -split '\r?\n'
::VALPS         if($lines.Count -eq 1 -and $lines[0] -eq ''){$lines=@()}
::VALPS         elseif($lines[-1] -eq ''){$lines=$lines[0..($lines.Count-2)]}
::VALPS         $output=(Merge-Profile $lines) -join "`r`n"
::VALPS         $output+="`r`n"
::VALPS         if(-not (Test-Path -LiteralPath $backup)){[IO.File]::Copy($file.FullName,$backup,$false)}
::VALPS         [IO.File]::WriteAllText($file.FullName,$output,$encoding)
::VALPS         if([IO.File]::ReadAllText($file.FullName) -cne $output){throw 'Verification apres ecriture en echec'}
::VALPS         $done++
::VALPS     } catch {
::VALPS         $failed++
::VALPS         Write-Warning ($file.FullName+' : '+$_.Exception.Message)
::VALPS     }
::VALPS }
::VALPS Write-Host ('[INFO] Fichiers appliques : '+$done+' ; echecs : '+$failed+'. Sauvegarde initiale : .winopt-backup')
::VALPS if($files.Count -eq 0){Write-Host '[INFO] Aucun fichier : connectez un compte, fermez le jeu puis relancez cette option.'}
::VALPS if($failed -gt 0){exit 1}
::VALPS exit 0

::PSHOST $ErrorActionPreference = 'Stop'
::PSHOST $dir = $env:WINOPT_PS_DIR
::PSHOST $id = $env:WINOPT_PS_ID
::PSHOST $pipeName = 'winopt_ps_' + $id
::PSHOST $reqFile = Join-Path $dir 'req.txt'
::PSHOST $outFile = Join-Path $dir 'out.txt'
::PSHOST $hwFile = Join-Path $dir 'hw.txt'
::PSHOST $startupFile = Join-Path $dir 'startup.txt'
::PSHOST $readyFile = Join-Path $dir 'ready'
::PSHOST $iss = [Management.Automation.Runspaces.InitialSessionState]::CreateDefault()
::PSHOST $iss.ExecutionPolicy = [Microsoft.PowerShell.ExecutionPolicy]::Bypass
::PSHOST $pool = [runspacefactory]::CreateRunspacePool($iss)
::PSHOST [void]$pool.SetMinRunspaces(1)
::PSHOST [void]$pool.SetMaxRunspaces(6)
::PSHOST $pool.Open()
::PSHOST $jobs = @{}
::PSHOST $shared = [hashtable]::Synchronized(@{ HostsRc = 1; WarmStop = $false; Dism = (New-Object Threading.SemaphoreSlim(1, 1)); HostsEvent = (New-Object Threading.ManualResetEventSlim($false)); StrDlEvent = (New-Object Threading.ManualResetEventSlim($true)) })
::PSHOST $script:batchText = [IO.File]::ReadAllText($env:WINOPT_SELF_BACKUP_SOURCE)
::PSHOST $script:blocks = @{}
::PSHOST 
::PSHOST # Parent-PID watchdog so daemon exits if cmd.exe is closed unexpectedly
::PSHOST if (-not $env:WINOPT_PS_ONCE) {
::PSHOST $wd = [powershell]::Create(); $wd.RunspacePool = $pool
::PSHOST [void]$wd.AddScript({
::PSHOST     param($myPid, $workDir)
::PSHOST     try {
::PSHOST         $ppid = (Get-CimInstance Win32_Process -Filter "ProcessId=$myPid" -ErrorAction Stop).ParentProcessId
::PSHOST         if ($ppid -gt 0) {
::PSHOST             $parent = [Diagnostics.Process]::GetProcessById([int]$ppid)
::PSHOST             while (-not $parent.WaitForExit(1000)) {
::PSHOST                 if (-not [IO.Directory]::Exists($workDir)) { return }
::PSHOST             }
::PSHOST             Remove-Item -LiteralPath $workDir -Recurse -Force -ErrorAction SilentlyContinue
::PSHOST             [Environment]::Exit(0)
::PSHOST         }
::PSHOST     } catch {}
::PSHOST }).AddArgument($PID).AddArgument($dir)
::PSHOST [void]$wd.BeginInvoke()
::PSHOST }
::PSHOST 
::PSHOST function Invoke-DetectHardware([string]$targetPath) {
::PSHOST     $ErrorActionPreference = 'SilentlyContinue'
::PSHOST     $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -EA SilentlyContinue
::PSHOST     $build = [string]$cv.CurrentBuildNumber; if (-not $build) { $build = [string]$cv.CurrentBuild }
::PSHOST     $ver = [Environment]::OSVersion.Version
::PSHOST     $verStr = if ($build) { '10.0.' + $build } else { $ver.ToString() }
::PSHOST     $cap = [string]$cv.ProductName
::PSHOST     if ($build -and [int]$build -ge 22000 -and $cap -match 'Windows 10') { $cap = $cap -replace 'Windows 10', 'Windows 11' }
::PSHOST     if (-not $cap) { $cap = 'Windows' }
::PSHOST     $c = (Get-ItemProperty 'HKLM:\HARDWARE\DESCRIPTION\System\CentralProcessor\0' -EA SilentlyContinue).ProcessorNameString
::PSHOST     $gpus = @()
::PSHOST     Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}' -EA SilentlyContinue | Where-Object { $_.PSChildName -match '^[0-9]{4}$' } | ForEach-Object {
::PSHOST         $d = (Get-ItemProperty $_.PSPath -Name DriverDesc -EA SilentlyContinue).DriverDesc
::PSHOST         if ($d) { $gpus += $d.Trim() }
::PSHOST     }
::PSHOST     $ramGb = 0; $b = 0
::PSHOST     try {
::PSHOST         $m = Get-CimInstance Win32_PhysicalMemory -Property Capacity -EA SilentlyContinue
::PSHOST         if ($m -and $m.Capacity) { $ramGb = [math]::Round((($m | Measure-Object Capacity -Sum).Sum) / 1GB, 0) }
::PSHOST         else {
::PSHOST             $cs = Get-CimInstance Win32_ComputerSystem -Property TotalPhysicalMemory -EA SilentlyContinue
::PSHOST             if ($cs -and $cs.TotalPhysicalMemory) { $ramGb = [math]::Round($cs.TotalPhysicalMemory / 1GB, 0) }
::PSHOST         }
::PSHOST         $lc = 8,9,10,11,14,30,31,32
::PSHOST         $enc = Get-CimInstance Win32_SystemEnclosure -Property ChassisTypes -EA SilentlyContinue
::PSHOST         if ($enc -and $enc.ChassisTypes) { foreach ($t in $enc.ChassisTypes) { if ($lc -contains $t) { $b = 1; break } } }
::PSHOST         if (-not $b -and (Get-CimInstance Win32_Battery -Property DeviceID -EA SilentlyContinue)) { $b = 1 }
::PSHOST         if (-not $b -and (Test-Path 'HKLM:\SYSTEM\CurrentControlSet\Enum\ACPI\PNP0C0A')) { $b = 1 }
::PSHOST     } catch {}
::PSHOST     $res = @('OS:' + $cap + ' (' + $verStr + ')')
::PSHOST     if ($c) { $res += 'CPU:' + $c.Trim() }
::PSHOST     if ($gpus.Count) {
::PSHOST         $gn = @($gpus | Where-Object { $_ -notmatch 'Parsec|Virtual Display|Microsoft Basic|Remote|Indirect|Mirror' } | Select-Object -Unique)
::PSHOST         if (-not $gn.Count) { $gn = @($gpus | Select-Object -Unique) }
::PSHOST         $res += 'GPU:' + ($gn -join ' / ')
::PSHOST     }
::PSHOST     if ($ramGb -gt 0) { $res += 'RAM:' + $ramGb }
::PSHOST     $res += 'LAPTOP:' + $b
::PSHOST     try {
::PSHOST         $sid=[Security.Principal.WindowsIdentity]::GetCurrent().User.Value
::PSHOST         $savedProfile=Get-ItemProperty -LiteralPath ('HKLM:\SOFTWARE\WindowsOptimizer\Profil\'+$sid) -EA Stop
::PSHOST         if($savedProfile.Usage -in '0','1' -and $savedProfile.Energie -in '0','1' -and $savedProfile.Valeurs){
::PSHOST             $res += 'SAVED:' + $savedProfile.Usage + $savedProfile.Energie
::PSHOST         }
::PSHOST     } catch {}
::PSHOST     $nv = 0
::PSHOST     if (@($gpus | Where-Object { $_ -match 'NVIDIA' -and $_ -notmatch 'Virtual|Parsec|Remote|Indirect|Mirror|Microsoft Basic' }).Count -gt 0) {
::PSHOST         $model = [string](Get-ItemProperty 'HKLM:\HARDWARE\DESCRIPTION\System\BIOS' -Name SystemProductName -EA SilentlyContinue).SystemProductName
::PSHOST         if ($model -notmatch 'Virtual|VMware|VirtualBox|KVM|QEMU|Xen|Parallels') { $nv = 1 }
::PSHOST     }
::PSHOST     $res += 'NVIDIA:' + $nv
::PSHOST     $res = @($res | ForEach-Object { $_ -replace [string][char]0x2019, [string][char]39 })
::PSHOST     [IO.File]::WriteAllLines($targetPath, $res, [Console]::OutputEncoding)
::PSHOST     return 0
::PSHOST }
::PSHOST 
::PSHOST $sbBackup = {
::PSHOST     param($d, $s)
::PSHOST     $ErrorActionPreference = 'Stop'
::PSHOST     try {
::PSHOST         if ([string]::IsNullOrWhiteSpace($s) -or -not (Test-Path -LiteralPath $s)) { return 1 }
::PSHOST         New-Item -ItemType Directory -Path $d -Force | Out-Null
::PSHOST         $dst = Join-Path $d ('All in One_' + [guid]::NewGuid().ToString('N') + '.cmd')
::PSHOST         Copy-Item -LiteralPath $s -Destination $dst -Force
::PSHOST         if (-not (Test-Path -LiteralPath $dst) -or ((Get-Item -LiteralPath $dst).Length -ne (Get-Item -LiteralPath $s).Length)) { return 1 }
::PSHOST         $k = @(Get-ChildItem -LiteralPath $d -Filter 'All in One_*.cmd' -Force -EA SilentlyContinue | Sort-Object CreationTime -Descending)
::PSHOST         if ($k.Count -gt 5) { $k[5..($k.Count - 1)] | Remove-Item -Force -EA SilentlyContinue }
::PSHOST         return 0
::PSHOST     } catch { return 1 }
::PSHOST }
::PSHOST 
::PSHOST if (-not $env:WINOPT_PS_ONCE) {
::PSHOST # Startup parallel init: self backup + hardware detect + internet check
::PSHOST $jBak = [powershell]::Create(); $jBak.RunspacePool = $pool
::PSHOST [void]$jBak.AddScript($sbBackup.ToString()).AddArgument($env:WINOPT_BACKUP_DIR).AddArgument($env:WINOPT_SELF_BACKUP_SOURCE)
::PSHOST $hBak = $jBak.BeginInvoke()
::PSHOST 
::PSHOST $jNet = [powershell]::Create(); $jNet.RunspacePool = $pool
::PSHOST [void]$jNet.AddScript({
::PSHOST     $status = 'offline'
::PSHOST     try {
::PSHOST         $req = [Net.HttpWebRequest]::Create('http://www.msftconnecttest.com/connecttest.txt')
::PSHOST         $req.Timeout = 2000; $req.ReadWriteTimeout = 2000
::PSHOST         $resp = $req.GetResponse()
::PSHOST         $sr = New-Object IO.StreamReader($resp.GetResponseStream())
::PSHOST         $txt = $sr.ReadToEnd(); $sr.Dispose(); $resp.Close()
::PSHOST         if ($txt -match 'Microsoft') { $status = 'online' }
::PSHOST     } catch {}
::PSHOST     if ($status -eq 'offline') {
::PSHOST         $ping = New-Object Net.NetworkInformation.Ping
::PSHOST         try { if ($ping.Send('1.1.1.1', 1000).Status -eq 'Success') { $status = 'online' } } catch {} finally { $ping.Dispose() }
::PSHOST     }
::PSHOST     [IO.File]::WriteAllText([IO.Path]::Combine($env:WINOPT_PS_DIR, $status), '')
::PSHOST })
::PSHOST $jobs['NET_INIT'] = @{ PS = $jNet; Handle = $jNet.BeginInvoke() }
::PSHOST 
::PSHOST [void](Invoke-DetectHardware $hwFile)
::PSHOST $bakRc = @($jBak.EndInvoke($hBak))[0]; $jBak.Dispose()
::PSHOST [IO.File]::WriteAllLines($startupFile, @("BACKUP_RC=$bakRc"), [Text.Encoding]::ASCII)
::PSHOST }
::PSHOST 
::PSHOST $sbHosts = {
::PSHOST     param($h, $backupDir, [bool]$unblock = $false)
::PSHOST     $ErrorActionPreference = 'Stop'
::PSHOST     $item = $null; $attrs = $null
::PSHOST     $tmp = [IO.Path]::Combine([IO.Path]::GetDirectoryName($h), ([IO.Path]::GetFileName($h) + '.' + [guid]::NewGuid().ToString('N') + '.tmp'))
::PSHOST     $enc = [Text.Encoding]::GetEncoding(28591)
::PSHOST     $crlf = [char]13 + [char]10
::PSHOST     $s = '# Telemetry Block Start'; $e = '# Telemetry Block End'
::PSHOST     $cur = $null
::PSHOST     if ($unblock) {
::PSHOST         if (-not (Test-Path -LiteralPath $h)) { return 3 }
::PSHOST         try {
::PSHOST             $cur = [IO.File]::ReadAllText($h, $enc)
::PSHOST             $pat = '(?ms)^[ \t]*' + [regex]::Escape($s) + '[ \t]*\r?\n.*?^[ \t]*' + [regex]::Escape($e) + '[ \t]*(?:\r?\n|$)'
::PSHOST             $next = $cur -creplace $pat, ''
::PSHOST             if ($next -ceq $cur) { return 3 }
::PSHOST             $cur = $next
::PSHOST         } catch { return 1 }
::PSHOST     }
::PSHOST     try {
::PSHOST         if (Test-Path -LiteralPath $h) {
::PSHOST             $bd = Join-Path $backupDir 'Hosts'
::PSHOST             New-Item -ItemType Directory -Path $bd -Force | Out-Null
::PSHOST             $dst = Join-Path $bd ('hosts_' + [guid]::NewGuid().ToString('N') + '.bak')
::PSHOST             Copy-Item -LiteralPath $h -Destination $dst -Force
::PSHOST             if (-not (Test-Path -LiteralPath $dst) -or ((Get-Item -LiteralPath $dst).Length -ne (Get-Item -LiteralPath $h).Length)) { return 2 }
::PSHOST             # One backup per distinct content: keep the oldest copy of each.
::PSHOST             try { Get-ChildItem -LiteralPath $bd -Filter 'hosts_*.bak' -Force | Sort-Object CreationTime | Get-FileHash -Algorithm SHA256 | Group-Object Hash | ForEach-Object { $_.Group | Select-Object -Skip 1 | Remove-Item -Force } } catch {}
::PSHOST         }
::PSHOST     } catch { return 2 }
::PSHOST     try {
::PSHOST         if (-not $unblock) {
::PSHOST             $domains = 'vortex.data.microsoft.com','vortex-win.data.microsoft.com','v10.vortex-win.data.microsoft.com','v10.events.data.microsoft.com','telecommand.telemetry.microsoft.com','oca.telemetry.microsoft.com','watson.telemetry.microsoft.com','watsonc.microsoft.com','settings.data.microsoft.com','settings-win.data.microsoft.com','mobile.events.data.microsoft.com','browser.events.data.microsoft.com','self.events.data.microsoft.com','v20.events.data.microsoft.com','telemetry.microsoft.com','telemetrycollector.microsoft.com','pipe.aria.microsoft.com','diagnostics.office.com','activity.windows.com','modern.watson.data.microsoft.com','applicationinsights.microsoft.com','azurewatson.microsoft.com'
::PSHOST             $nb = $crlf + $s + $crlf
::PSHOST             foreach ($d in $domains) { $nb += '0.0.0.0 ' + $d + $crlf }
::PSHOST             $nb += $e + $crlf
::PSHOST             $cur = if (Test-Path -LiteralPath $h) { [IO.File]::ReadAllText($h, $enc) } else { '' }
::PSHOST             $cur = $cur -replace ('(?s)' + [regex]::Escape($s) + '.*?' + [regex]::Escape($e)), ''
::PSHOST             foreach ($d in $domains) { $cur = $cur -replace ('(?m)^0\.0\.0\.0\s+' + [regex]::Escape($d) + '\s*$'), '' }
::PSHOST             $cur = $cur.TrimEnd() + $nb
::PSHOST         }
::PSHOST         if (Test-Path -LiteralPath $h) { $item = Get-Item -LiteralPath $h -Force; $attrs = $item.Attributes; $item.IsReadOnly = $false }
::PSHOST         [IO.File]::WriteAllText($tmp, $cur, $enc)
::PSHOST         [IO.File]::Copy($tmp, $h, $true)
::PSHOST         Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
::PSHOST     } catch {
::PSHOST         Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
::PSHOST         return 1
::PSHOST     } finally {
::PSHOST         if ($item -ne $null -and $attrs -ne $null) { $item.Attributes = $attrs }
::PSHOST     }
::PSHOST     return 0
::PSHOST }
::PSHOST 
::PSHOST $sbMemProfile = {
::PSHOST     param($power, $f, $ramStr)
::PSHOST     $ErrorActionPreference = 'Stop'
::PSHOST     $err = 0; $ram = 0; [void][int]::TryParse($ramStr, [ref]$ram)
::PSHOST     try {
::PSHOST         $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine, [Microsoft.Win32.RegistryView]::Default)
::PSHOST         try {
::PSHOST             if ($power -eq '0') {
::PSHOST                 $key = $base.OpenSubKey('SOFTWARE\Microsoft\FTH', $true)
::PSHOST                 if (-not $key) { $key = $base.CreateSubKey('SOFTWARE\Microsoft\FTH') }
::PSHOST                 try {
::PSHOST                     if (Test-Path -LiteralPath $f) {
::PSHOST                         $present = $key.GetValueNames() -contains 'Enabled'
::PSHOST                         if (-not ($present -and $key.GetValueKind('Enabled') -eq [Microsoft.Win32.RegistryValueKind]::DWord -and [int]$key.GetValue('Enabled') -eq 0)) { $err = 1 }
::PSHOST                     } else {
::PSHOST                         $present = $key.GetValueNames() -contains 'Enabled'
::PSHOST                         $state = [ordered]@{Present=$present;Kind='None';Value=$null}
::PSHOST                         if ($present) {
::PSHOST                             $kind = $key.GetValueKind('Enabled'); $state.Kind = [string]$kind
::PSHOST                             $value = $key.GetValue('Enabled', $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
::PSHOST                             if ($kind -eq [Microsoft.Win32.RegistryValueKind]::Binary) { $state.Value = [Convert]::ToBase64String([byte[]]$value) }
::PSHOST                             elseif ($kind -eq [Microsoft.Win32.RegistryValueKind]::MultiString) { $state.Value = @($value) }
::PSHOST                             else { $state.Value = $value }
::PSHOST                         }
::PSHOST                         [IO.File]::WriteAllText($f, ($state | ConvertTo-Json -Depth 5), [Text.Encoding]::UTF8)
::PSHOST                         $key.SetValue('Enabled', 0, [Microsoft.Win32.RegistryValueKind]::DWord)
::PSHOST                         if ($key.GetValueKind('Enabled') -ne [Microsoft.Win32.RegistryValueKind]::DWord -or [int]$key.GetValue('Enabled') -ne 0) { $err = 1 }
::PSHOST                     }
::PSHOST                 } finally { if ($key) { $key.Dispose() } }
::PSHOST             } else {
::PSHOST                 if (-not (Test-Path -LiteralPath $f)) {
::PSHOST                     $key = $base.OpenSubKey('SOFTWARE\Microsoft\FTH', $true)
::PSHOST                     if ($key) {
::PSHOST                         try {
::PSHOST                             $present = $key.GetValueNames() -contains 'Enabled'
::PSHOST                             if (-not ($present -and $key.GetValueKind('Enabled') -eq [Microsoft.Win32.RegistryValueKind]::DWord -and [int]$key.GetValue('Enabled') -eq 1)) {
::PSHOST                                 if ($present) { $key.SetValue('Enabled', 1, [Microsoft.Win32.RegistryValueKind]::DWord) } else { $key.DeleteValue('Enabled', $false) }
::PSHOST                                 if (($key.GetValueNames() -contains 'Enabled') -and ($key.GetValueKind('Enabled') -ne [Microsoft.Win32.RegistryValueKind]::DWord -or [int]$key.GetValue('Enabled') -ne 1)) { $err = 1 }
::PSHOST                             }
::PSHOST                         } finally { if ($key) { $key.Dispose() } }
::PSHOST                     }
::PSHOST                 } else {
::PSHOST                     $state = Get-Content -LiteralPath $f -Raw | ConvertFrom-Json
::PSHOST                     $key = $base.OpenSubKey('SOFTWARE\Microsoft\FTH', $true)
::PSHOST                     try {
::PSHOST                         $present = $key -and ($key.GetValueNames() -contains 'Enabled')
::PSHOST                         if ($present -and ($key.GetValueKind('Enabled') -ne [Microsoft.Win32.RegistryValueKind]::DWord -or [int]$key.GetValue('Enabled') -ne 0)) { $err = 1 }
::PSHOST                         else {
::PSHOST                             if ($state.Present) {
::PSHOST                                 if (-not $key) { $key = $base.CreateSubKey('SOFTWARE\Microsoft\FTH') }
::PSHOST                                 $kind = [Microsoft.Win32.RegistryValueKind]::Parse([Microsoft.Win32.RegistryValueKind], [string]$state.Kind)
::PSHOST                                 $value = $state.Value
::PSHOST                                 if ($kind -eq [Microsoft.Win32.RegistryValueKind]::Binary) { $value = [Convert]::FromBase64String([string]$state.Value) }
::PSHOST                                 elseif ($kind -eq [Microsoft.Win32.RegistryValueKind]::DWord) { $value = [uint32]$state.Value }
::PSHOST                                 elseif ($kind -eq [Microsoft.Win32.RegistryValueKind]::QWord) { $value = [uint64]$state.Value }
::PSHOST                                 elseif ($kind -eq [Microsoft.Win32.RegistryValueKind]::MultiString) { $value = @($state.Value) }
::PSHOST                                 $key.SetValue('Enabled', $value, $kind)
::PSHOST                             } elseif ($key -and $present) { $key.DeleteValue('Enabled', $false) }
::PSHOST                             Remove-Item -LiteralPath $f -Force -ErrorAction Stop
::PSHOST                         }
::PSHOST                     } finally { if ($key) { $key.Dispose() } }
::PSHOST                 }
::PSHOST             }
::PSHOST         } finally { $base.Dispose() }
::PSHOST     } catch { $err = 1 }
::PSHOST     if ($ram -le 0) { try { $ram = [int][math]::Round(((Get-CimInstance Win32_PhysicalMemory -Property Capacity -ErrorAction Stop | Measure-Object Capacity -Sum).Sum) / 1GB, 0) } catch { $ram = 0 } }
::PSHOST     if ($ram -le 0) { $err = 1 }
::PSHOST     try {
::PSHOST         if ($ram -le 8) { Enable-MMAgent -MemoryCompression -ErrorAction Stop }
::PSHOST         else { Disable-MMAgent -MemoryCompression -ErrorAction Stop }
::PSHOST     } catch { $err = 1 }
::PSHOST     return $err
::PSHOST }
::PSHOST 
::PSHOST $sbMsi = {
::PSHOST     param($class, $usage)
::PSHOST     $ErrorActionPreference = 'Stop'
::PSHOST     try {
::PSHOST         $gaming = ($usage -eq '0')
::PSHOST         $pdir = Join-Path $env:ProgramData 'WindowsOptimizer'
::PSHOST         $file = Join-Path $pdir ('msi_' + $class + '_baseline.clixml')
::PSHOST         $devices = @(Get-PnpDevice -Class $class -ErrorAction Stop)
::PSHOST         if ($gaming) {
::PSHOST             New-Item -ItemType Directory -Path $pdir -Force | Out-Null
::PSHOST             $items = if (Test-Path -LiteralPath $file) { @(Import-Clixml -LiteralPath $file) } else { @() }
::PSHOST             $known = @{}; foreach ($item in $items) { $known[[string]$item.Path] = $true }
::PSHOST             foreach ($d in $devices) {
::PSHOST                 $p = 'HKLM:\SYSTEM\CurrentControlSet\Enum\' + $d.InstanceId + '\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties'
::PSHOST                 if (-not (Test-Path -LiteralPath $p) -or $known.ContainsKey($p)) { continue }
::PSHOST                 $k = Get-Item -LiteralPath $p; $present = $k.GetValueNames() -contains 'MSISupported'
::PSHOST                 $items += [pscustomobject]@{Path=$p;Present=$present;Kind=if($present){[string]$k.GetValueKind('MSISupported')}else{$null};Value=if($present){$k.GetValue('MSISupported',$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)}else{$null}}
::PSHOST                 $known[$p] = $true
::PSHOST             }
::PSHOST             $items | Export-Clixml -LiteralPath $file -Force
::PSHOST             foreach ($d in $devices) {
::PSHOST                 $p = 'HKLM:\SYSTEM\CurrentControlSet\Enum\' + $d.InstanceId + '\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties'
::PSHOST                 if (Test-Path -LiteralPath $p) { New-ItemProperty -LiteralPath $p -Name MSISupported -PropertyType DWord -Value 1 -Force | Out-Null }
::PSHOST             }
::PSHOST             return 0
::PSHOST         }
::PSHOST         if (-not (Test-Path -LiteralPath $file)) { return 0 }
::PSHOST         $items = @(Import-Clixml -LiteralPath $file)
::PSHOST         foreach ($item in $items) {
::PSHOST             if (-not (Test-Path -LiteralPath $item.Path)) { continue }
::PSHOST             if ($item.Present) { New-ItemProperty -LiteralPath $item.Path -Name MSISupported -PropertyType ([string]$item.Kind) -Value $item.Value -Force | Out-Null }
::PSHOST             else { Remove-ItemProperty -LiteralPath $item.Path -Name MSISupported -ErrorAction SilentlyContinue }
::PSHOST         }
::PSHOST         Remove-Item -LiteralPath $file -Force
::PSHOST         return 0
::PSHOST     } catch { return 1 }
::PSHOST }
::PSHOST 
::PSHOST $sbNative = {
::PSHOST     if (-not ('WinOptNative' -as [type])) {
::PSHOST         Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; public static class WinOptNative { [DllImport("powrprof.dll")] public static extern uint PowerGetActiveScheme(IntPtr UserRootPowerKey, out IntPtr ActivePolicyGuid); [DllImport("powrprof.dll")] public static extern uint PowerWriteACValueIndex(IntPtr RootPowerKey, ref Guid SchemeGuid, ref Guid SubGroupOfPowerSettingsGuid, ref Guid PowerSettingGuid, uint AcValueIndex); [DllImport("powrprof.dll")] public static extern uint PowerWriteDCValueIndex(IntPtr RootPowerKey, ref Guid SchemeGuid, ref Guid SubGroupOfPowerSettingsGuid, ref Guid PowerSettingGuid, uint DcValueIndex); [DllImport("powrprof.dll")] public static extern uint PowerSetUserConfiguredACPowerMode(ref Guid g); [DllImport("powrprof.dll")] public static extern uint PowerSetUserConfiguredDCPowerMode(ref Guid g); [DllImport("user32.dll")] public static extern bool SystemParametersInfo(uint a, uint b, IntPtr c, uint d); [DllImport("kernel32.dll")] public static extern IntPtr LocalFree(IntPtr hMem); }' -ErrorAction SilentlyContinue
::PSHOST     }
::PSHOST }
::PSHOST 
::PSHOST function Test-Native {
::PSHOST     if ($hNat) { [void]$hNat.AsyncWaitHandle.WaitOne(30000) }
::PSHOST     if (-not ('WinOptNative' -as [type])) { & $sbNative }
::PSHOST     return [bool]('WinOptNative' -as [type])
::PSHOST }
::PSHOST 
::PSHOST $sbResvStorage = {
::PSHOST     param($sh)
::PSHOST     [void]$sh.Dism.Wait()
::PSHOST     try { Set-WindowsReservedStorageState -State Disabled -ErrorAction SilentlyContinue } catch {} finally { [void]$sh.Dism.Release() }
::PSHOST     return 0
::PSHOST }
::PSHOST 
::PSHOST function Get-Payload([string]$name) {
::PSHOST     $tag = [char]10 + '::' + $name + ' '
::PSHOST     $from = $script:batchText.IndexOf($tag, [StringComparison]::Ordinal)
::PSHOST     $last = $script:batchText.LastIndexOf($tag, [StringComparison]::Ordinal)
::PSHOST     if ($from -lt 0) { throw 'Bloc absent : ' + $name }
::PSHOST     $to = $script:batchText.IndexOf([string][char]10, $last + 1, [StringComparison]::Ordinal)
::PSHOST     if ($to -lt 0) { $to = $script:batchText.Length }
::PSHOST     return ($script:batchText.Substring($from + 1, $to - $from - 1) -replace ('(?m)^::' + $name + ' ?'), '').TrimEnd()
::PSHOST }
::PSHOST 
::PSHOST function Get-Block([string]$name, [string]$end) {
::PSHOST     if (-not $script:blocks.ContainsKey($name)) {
::PSHOST         $text = Get-Payload $name
::PSHOST         if (-not $text.EndsWith($end, [StringComparison]::Ordinal)) { throw 'Bloc incomplet : ' + $name }
::PSHOST         $script:blocks[$name] = [scriptblock]::Create(($text -replace '(?m)\bexit\s+([^\r\n};]+)', 'return $1'))
::PSHOST     }
::PSHOST     return $script:blocks[$name]
::PSHOST }
::PSHOST 
::PSHOST function Write-Shown([scriptblock]$code) {
::PSHOST     $esc = [string][char]27; $ansi = @{ Red = 31; Green = 32; Yellow = 33; Cyan = 36; DarkGray = 90 }
::PSHOST     $text = New-Object Text.StringBuilder; $rc = @()
::PSHOST     try {
::PSHOST         & $code 3>&1 6>&1 | ForEach-Object {
::PSHOST             if ($_ -is [Management.Automation.WarningRecord]) { [void]$text.Append($esc + '[33mAVERTISSEMENT : ' + $_.Message + $esc + '[0m' + [Environment]::NewLine) }
::PSHOST             elseif ($_ -is [Management.Automation.InformationRecord]) {
::PSHOST                 $said = $_.MessageData
::PSHOST                 if ($said -isnot [Management.Automation.HostInformationMessage]) { [void]$text.Append([string]$said + [Environment]::NewLine); return }
::PSHOST                 $tint = if ($null -ne $said.ForegroundColor) { $ansi[[string]$said.ForegroundColor] }
::PSHOST                 [void]$text.Append($(if ($tint) { $esc + '[' + $tint + 'm' + $said.Message + $esc + '[0m' } else { $said.Message }))
::PSHOST                 if (-not $said.NoNewLine) { [void]$text.Append([Environment]::NewLine) }
::PSHOST             } else { $rc = @($_) }
::PSHOST         }
::PSHOST     } catch { [void]$text.Append('[ERREUR] ' + $_.Exception.Message + [Environment]::NewLine); $rc = @(1) }
::PSHOST     $outDir = [IO.Path]::GetDirectoryName($outFile)
::PSHOST     if ($outDir -and -not [IO.Directory]::Exists($outDir)) { [void][IO.Directory]::CreateDirectory($outDir) }
::PSHOST     [IO.File]::WriteAllText($outFile, $text.ToString(), [Console]::OutputEncoding)
::PSHOST     if ($rc.Count) { return [int]$rc[-1] }
::PSHOST     return 1
::PSHOST }
::PSHOST 
::PSHOST $sbWarm = {
::PSHOST     param($shown, $out, $code, $sh)
::PSHOST     $global:outFile = $out
::PSHOST     Set-Item function:global:Write-Shown $shown
::PSHOST     $global:histBlock = [scriptblock]::Create($code)
::PSHOST     for ($i = 0; -not $sh.WarmStop; $i += 40) {
::PSHOST         $amorce = 'amorce' + $i
::PSHOST         try { if (@(& $global:histBlock 3>$null 6>$null)[-1]) { return } } catch { return }
::PSHOST     }
::PSHOST }
::PSHOST function Start-Warm {
::PSHOST     if ($script:warm) { return }
::PSHOST     $space = [runspacefactory]::CreateRunspace($iss); $space.Open()
::PSHOST     $ps = [powershell]::Create(); $ps.Runspace = $space
::PSHOST     $code = Get-Block 'HISTPS' 'exit $bilan.Code'
::PSHOST     [void]$ps.AddScript($sbWarm.ToString(), $true).AddArgument(${function:Write-Shown}.ToString()).AddArgument($outFile).AddArgument($code.ToString()).AddArgument($shared)
::PSHOST     $script:warm = @{ PS = $ps; Space = $space; Handle = $ps.BeginInvoke() }
::PSHOST }
::PSHOST function Invoke-History {
::PSHOST     $shared.WarmStop = $true
::PSHOST     Start-Warm
::PSHOST     if ($script:warm.Handle) { [void]$script:warm.PS.EndInvoke($script:warm.Handle); $script:warm.Handle = $null; $script:warm.PS.Dispose() }
::PSHOST     $ps = [powershell]::Create(); $ps.Runspace = $script:warm.Space
::PSHOST     try { return [int]@($ps.AddScript('Write-Shown $global:histBlock').Invoke())[-1] } finally { $ps.Dispose() }
::PSHOST }
::PSHOST 
::PSHOST $sbTcp = {
::PSHOST     param($code, $power, $usage, $ecoLap, $restoreOnly)
::PSHOST     return (& ([scriptblock]::Create($code)) $power $usage $ecoLap $restoreOnly)
::PSHOST }
::PSHOST 
::PSHOST $sbRecallOff = {
::PSHOST     param($sh)
::PSHOST     $ProgressPreference = 'SilentlyContinue'
::PSHOST     [void]$sh.Dism.Wait()
::PSHOST     try {
::PSHOST         $f = Get-WindowsOptionalFeature -Online -FeatureName 'Recall' -ErrorAction SilentlyContinue
::PSHOST         if ($null -ne $f -and $f.State -ne 'DisabledWithPayloadRemoved') { Disable-WindowsOptionalFeature -Online -FeatureName 'Recall' -Remove -NoRestart -ErrorAction Stop *> $null }
::PSHOST         return 0
::PSHOST     } catch { return 1 } finally { [void]$sh.Dism.Release() }
::PSHOST }
::PSHOST 
::PSHOST $sbCleanStop = {
::PSHOST     param($file)
::PSHOST     Add-Type -AssemblyName System.ServiceProcess
::PSHOST     $first = -not [IO.File]::Exists($file)
::PSHOST     $all = New-Object Collections.Generic.List[object]; $running = New-Object Collections.Generic.List[string]
::PSHOST     foreach ($n in 'wuauserv','bits','dosvc','FontCache','WSearch') {
::PSHOST         try {
::PSHOST             $s = New-Object ServiceProcess.ServiceController($n)
::PSHOST             if ($s.Status -eq 'Running') { $running.Add($n) }
::PSHOST             foreach ($d in $s.DependentServices) { if ($d.Status -eq 'Running') { $running.Add($d.ServiceName) } }
::PSHOST             $all.Add($s)
::PSHOST         } catch {}
::PSHOST     }
::PSHOST     if ($first) { [IO.File]::WriteAllLines($file, $running, [Text.Encoding]::ASCII) }
::PSHOST     $clock = [Diagnostics.Stopwatch]::StartNew()
::PSHOST     while ($clock.ElapsedMilliseconds -lt 30000) {
::PSHOST         $left = 0
::PSHOST         foreach ($s in $all) {
::PSHOST             try {
::PSHOST                 $s.Refresh()
::PSHOST                 if ($s.Status -eq 'Stopped') { continue }
::PSHOST                 $left++
::PSHOST                 if ($s.Status -in 'Running','Paused') { $s.Stop() }
::PSHOST             } catch {}
::PSHOST         }
::PSHOST         if (-not $left) { return 0 }
::PSHOST         Start-Sleep -Milliseconds 40
::PSHOST     }
::PSHOST     return 1
::PSHOST }
::PSHOST 
::PSHOST $sbCleanStart = {
::PSHOST     param($file)
::PSHOST     if (-not [IO.File]::Exists($file)) { return 0 }
::PSHOST     Add-Type -AssemblyName System.ServiceProcess
::PSHOST     $names = @([IO.File]::ReadAllLines($file)); $rc = 0
::PSHOST     foreach ($n in $names) { try { (New-Object ServiceProcess.ServiceController($n)).Start() } catch {} }
::PSHOST     foreach ($n in $names) { try { (New-Object ServiceProcess.ServiceController($n)).WaitForStatus('Running', [TimeSpan]::FromSeconds(30)) } catch { $rc = 1 } }
::PSHOST     [IO.File]::Delete($file)
::PSHOST     return $rc
::PSHOST }
::PSHOST 
::PSHOST $sbCleanMgr = {
::PSHOST     $root = 'SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches'
::PSHOST     $names = 'Active Setup Temp Folders','BranchCache','Content Indexer Cleaner','Delivery Optimization Files','Device Driver Packages','Diagnostic Data Viewer database files','Downloaded Program Files','GameNewsFiles','GameStatisticsFiles','GameUpdateFiles','Language Pack','Memory Dump Files','Offline Pages Files','Old ChkDsk Files','RetailDemo Offline Content','Service Pack Cleanup','Setup Log Files','System error memory dump files','System error minidump files','Temporary Files','Temporary Setup Files','Temporary Sync Files','Thumbnail Cache','Update Cleanup','Upgrade Discarded Files','Windows Defender','Windows Error Reporting Archive Files','Windows Error Reporting Files','Windows Error Reporting Queue Files','Windows Error Reporting System Archive Files','Windows Error Reporting System Queue Files','Windows Error Reporting Temp Files','Windows Upgrade Log Files'
::PSHOST     $hklm = [Microsoft.Win32.RegistryKey]::OpenBaseKey('LocalMachine', 'Default'); $flag = $null; $keys = @()
::PSHOST     try {
::PSHOST         $top = $hklm.OpenSubKey($root, $false)
::PSHOST         if (-not $top) { return 1 }
::PSHOST         $keys = @($top.GetSubKeyNames())
::PSHOST         $used = @{}
::PSHOST         foreach ($n in $keys) { try { $k = $top.OpenSubKey($n, $false); foreach ($x in $k.GetValueNames()) { $used[$x] = 1 }; $k.Dispose() } catch {} }
::PSHOST         foreach ($try in 1..50) { $id = Get-Random -Minimum 1000 -Maximum 31000; if (-not $used.ContainsKey('StateFlags' + $id)) { $flag = 'StateFlags' + $id; break } }
::PSHOST         if (-not $flag) { return 3 }
::PSHOST         foreach ($n in $names) {
::PSHOST             if ($keys -notcontains $n) { continue }
::PSHOST             try { $k = $hklm.OpenSubKey($root + '\' + $n, $true); $k.SetValue($flag, 2, [Microsoft.Win32.RegistryValueKind]::DWord); $k.Dispose() } catch {}
::PSHOST         }
::PSHOST         $p = Start-Process -FilePath 'cleanmgr' -ArgumentList ('/sagerun:' + $id) -NoNewWindow -PassThru -ErrorAction Stop
::PSHOST         try { $w = Add-Type -PassThru -Name CleanmgrWake -MemberDefinition '[DllImport("user32.dll")] public static extern bool PostThreadMessage(int thread,int message,IntPtr wParam,IntPtr lParam);' -ErrorAction Stop } catch { $w = $null }
::PSHOST         $t = [Diagnostics.Stopwatch]::StartNew()
::PSHOST         while (-not $p.WaitForExit(1000)) {
::PSHOST             if ($t.ElapsedMilliseconds -ge 120000) { try { $p.Kill(); $p.WaitForExit() } catch {}; return 2 }
::PSHOST             if ($w) { try { $p.Refresh(); foreach ($h in $p.Threads) { [void]$w::PostThreadMessage($h.Id, 0, [IntPtr]::Zero, [IntPtr]::Zero) } } catch {} }
::PSHOST         }
::PSHOST         return [int]$p.ExitCode
::PSHOST     } catch { return 1 } finally {
::PSHOST         if ($flag) { foreach ($n in $keys) { try { $k = $hklm.OpenSubKey($root + '\' + $n, $true); $k.DeleteValue($flag, $false); $k.Dispose() } catch {} } }
::PSHOST         $hklm.Dispose()
::PSHOST     }
::PSHOST }
::PSHOST 
::PSHOST function Invoke-Action([string]$action, [hashtable]$v) {
::PSHOST     if ([IO.File]::Exists($outFile)) { [IO.File]::Delete($outFile) }
::PSHOST     switch ($action) {
::PSHOST         'DETECT_HARDWARE' { return (Invoke-DetectHardware $v['ARG1']) }
::PSHOST         'TASKS' {
::PSHOST             $lines = New-Object Collections.Generic.List[string]
::PSHOST             try {
::PSHOST                 $names = @($v['WINOPT_TASK_NAME'].Split(';', [StringSplitOptions]::RemoveEmptyEntries))
::PSHOST                 if (-not $names.Count) { throw 'Liste de taches vide' }
::PSHOST                 $svc = New-Object -ComObject Schedule.Service; $svc.Connect()
::PSHOST                 $want = $v['WINOPT_TASK_ENABLED'] -eq 'true'
::PSHOST                 $confirmed = 0; $absent = 0; $failed = 0
::PSHOST                 foreach ($n in $names) {
::PSHOST                     try {
::PSHOST                         $idx = $n.LastIndexOf('\')
::PSHOST                         $fp = if ($idx -ge 0) { '\' + $n.Substring(0, $idx) } else { '\' }
::PSHOST                         $leaf = if ($idx -ge 0) { $n.Substring($idx + 1) } else { $n }
::PSHOST                         $task = $null
::PSHOST                         try { $folder = $svc.GetFolder($fp); $task = $folder.GetTask($leaf) } catch {
::PSHOST                             $hr = $_.Exception.HResult
::PSHOST                             if ($hr -eq -2147024894 -or $hr -eq -2147024893 -or $_.Exception -is [IO.FileNotFoundException] -or $_.Exception -is [IO.DirectoryNotFoundException]) {
::PSHOST                                 $absent++; $lines.Add('[IGNORE] Tache absente : ' + $n); continue
::PSHOST                             }
::PSHOST                             throw
::PSHOST                         }
::PSHOST                         if ([bool]$task.Enabled -ne $want) { $task.Enabled = $want }
::PSHOST                         $task = $folder.GetTask($leaf)
::PSHOST                         if ([bool]$task.Enabled -ne $want) { throw 'Etat final different' }
::PSHOST                         $confirmed++
::PSHOST                     } catch { $failed++; $lines.Add('[ERREUR] Tache ' + $n + ' : ' + $_.Exception.Message) }
::PSHOST                 }
::PSHOST                 $lines.Add('[INFO] Taches confirmees=' + $confirmed + ' absentes=' + $absent + ' en echec=' + $failed)
::PSHOST                 [IO.File]::WriteAllLines($outFile, $lines, [Text.Encoding]::ASCII)
::PSHOST                 if ($failed) { return 1 }; return 0
::PSHOST             } catch {
::PSHOST                 $lines.Add('[ERREUR] Taches : ' + $_.Exception.Message)
::PSHOST                 [IO.File]::WriteAllLines($outFile, $lines, [Text.Encoding]::ASCII)
::PSHOST                 return 1
::PSHOST             }
::PSHOST         }
::PSHOST         'HOSTS_BLOCK' { return (& $sbHosts $v['HOSTS'] $env:WINOPT_BACKUP_DIR) }
::PSHOST         'HOSTS_UNBLOCK' { return (& $sbHosts $v['HOSTS'] $env:WINOPT_BACKUP_DIR $true) }
::PSHOST         'AWAIT_HOSTS' {
::PSHOST             if (-not $jobs.ContainsKey('HOSTS_BLOCK')) { return (& $sbHosts $v['HOSTS'] $env:WINOPT_BACKUP_DIR) }
::PSHOST             if (-not $shared.HostsEvent.Wait(60000)) { return 1 }
::PSHOST             return [int]$shared.HostsRc
::PSHOST         }
::PSHOST         'SERVICES' {
::PSHOST             $lines = New-Object Collections.Generic.List[string]
::PSHOST             $sk = 0; $fa = 0
::PSHOST             $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey('LocalMachine', 'Default')
::PSHOST             $ck = $null
::PSHOST             $saved = @{}
::PSHOST             try {
::PSHOST                 foreach ($st in @(2, 3, 4)) {
::PSHOST                     $rawList = $v['WINOPT_SVC_' + $st]
::PSHOST                     if ([string]::IsNullOrEmpty($rawList)) { continue }
::PSHOST                     foreach ($s in $rawList.Split(';', [StringSplitOptions]::RemoveEmptyEntries)) {
::PSHOST                         $path = 'SYSTEM\CurrentControlSet\Services\' + $s
::PSHOST                         $k = $base.OpenSubKey($path, $false)
::PSHOST                         if ($null -eq $k) { $sk++; continue }
::PSHOST                         $cur = $k.GetValue('Start', $null); $k.Dispose()
::PSHOST                         if ($cur -is [int] -and $cur -eq $st) { continue }
::PSHOST                         try {
::PSHOST                             $kw = $base.OpenSubKey($path, $true); if ($null -eq $kw) { throw 'open' }
::PSHOST                             try {
::PSHOST                                 if ($cur -is [int]) {
::PSHOST                                     if ($null -eq $ck) {
::PSHOST                                         $ck = $base.CreateSubKey('SOFTWARE\WindowsOptimizer\Services')
::PSHOST                                         if ($null -eq $ck) { throw 'backup' }
::PSHOST                                         foreach ($sn in $ck.GetValueNames()) { $saved[$sn.ToLowerInvariant()] = $true }
::PSHOST                                     }
::PSHOST                                     $sl = $s.ToLowerInvariant()
::PSHOST                                     if (-not $saved.ContainsKey($sl)) {
::PSHOST                                         $ck.SetValue($s, [int]$cur, [Microsoft.Win32.RegistryValueKind]::DWord)
::PSHOST                                         $saved[$sl] = $true
::PSHOST                                     }
::PSHOST                                 }
::PSHOST                                 $kw.SetValue('Start', $st, [Microsoft.Win32.RegistryValueKind]::DWord)
::PSHOST                             } finally { $kw.Dispose() }
::PSHOST                             $kr = $base.OpenSubKey($path, $false)
::PSHOST                             $chk = if ($kr) { try { $kr.GetValue('Start', $null) } finally { $kr.Dispose() } } else { $null }
::PSHOST                             if (-not ($chk -is [int] -and $chk -eq $st)) { throw 'verify' }
::PSHOST                         } catch { $fa++; $lines.Add('[ERREUR] Demarrage du service ' + $s + ' non confirme : Start attendu ' + $st + '.') }
::PSHOST                     }
::PSHOST                 }
::PSHOST             } finally { if ($ck) { $ck.Dispose() }; $base.Dispose() }
::PSHOST             [IO.File]::WriteAllText($v['WINOPT_SVC_RES'], ($sk.ToString() + '|' + $fa.ToString()), [Text.Encoding]::ASCII)
::PSHOST             if ($lines.Count) { [IO.File]::WriteAllLines($outFile, $lines, [Text.Encoding]::ASCII) }
::PSHOST             if ($fa -gt 0) { return 1 }; return 0
::PSHOST         }
::PSHOST         { $_ -in 'CAPTURE_RUNAS','RESTORE_RUNAS' } {
::PSHOST             $ErrorActionPreference = 'Stop'; $tmp = $null
::PSHOST             $rows = @(@('*\shell\runas', $env:WINOPT_RUNAS_BACKUP), @('Directory\shell\runas', $env:WINOPT_DIR_RUNAS_BACKUP))
::PSHOST             $proof = $env:WINOPT_RUNAS_BACKUP + '.capture.json'
::PSHOST             function Scope($p, $k) {
::PSHOST                 $s = [IO.File]::ReadAllText($p); $root = 'HKEY_CLASSES_ROOT\' + $k; $seen = $false
::PSHOST                 if (-not $s.StartsWith('Windows Registry Editor Version 5.00' + [Environment]::NewLine)) { throw 'Export header invalid' }
::PSHOST                 foreach ($line in ($s -split '[\r\n]+')) {
::PSHOST                     $val = $line.Trim()
::PSHOST                     if ($val.StartsWith('[')) {
::PSHOST                         if ($val -notmatch '^\[(.+)\]$') { throw 'Export section invalid' }
::PSHOST                         $section = $Matches[1]
::PSHOST                         if ([string]::Equals($section, $root, [StringComparison]::OrdinalIgnoreCase)) { $seen = $true }
::PSHOST                         elseif (-not $section.StartsWith($root + '\', [StringComparison]::OrdinalIgnoreCase)) { throw 'Foreign export section' }
::PSHOST                     }
::PSHOST                 }
::PSHOST                 if (-not $seen) { throw 'Export root missing' }
::PSHOST             }
::PSHOST             function ReadProof {
::PSHOST                 if (-not (Test-Path -LiteralPath $proof)) { return $null }
::PSHOST                 $j = Get-Content -LiteralPath $proof -Raw | ConvertFrom-Json
::PSHOST                 $n = @($j.entries).Count
::PSHOST                 if ($j.v -ne 1 -or $j.phase -notin @('capturing','captured','restored') -or $n -lt 1 -or $n -gt 2 -or ($j.phase -eq 'capturing' -and $n -ne 1) -or ($j.phase -ne 'capturing' -and $n -ne 2)) { throw 'Capture receipt invalid' }
::PSHOST                 for ($i = 0; $i -lt $n; $i++) {
::PSHOST                     $e = $j.entries[$i]
::PSHOST                     if ($e.key -cne $rows[$i][0] -or $e.path -cne $rows[$i][1] -or $e.kind -notin @('file','absent') -or $e.hash -cnotmatch '^[A-F0-9]{64}$') { throw 'Capture receipt entry invalid' }
::PSHOST                 }
::PSHOST                 return $j
::PSHOST             }
::PSHOST             function Check($e, $missing) {
::PSHOST                 $p = $e.path
::PSHOST                 if ($e.kind -eq 'absent') { $p += '.absent'; $other = $e.path } else { $other = $p + '.absent' }
::PSHOST                 if (Test-Path -LiteralPath $other) { throw 'Conflicting capture' }
::PSHOST                 if (-not (Test-Path -LiteralPath $p)) { if ($missing) { return }; throw 'Capture missing' }
::PSHOST                 if ((Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash -cne $e.hash) { throw 'Capture integrity mismatch' }
::PSHOST                 if ($e.kind -eq 'file') { Scope $p $e.key } elseif ([IO.File]::ReadAllText($p) -cne 'absent') { throw 'Absence marker invalid' }
::PSHOST                 return $p
::PSHOST             }
::PSHOST             function Save($j) {
::PSHOST                 $t = $proof + '.pending-' + [guid]::NewGuid().ToString('N')
::PSHOST                 try {
::PSHOST                     [IO.File]::WriteAllText($t, ($j | ConvertTo-Json -Depth 5 -Compress), [Text.Encoding]::UTF8)
::PSHOST                     if ([IO.File]::Exists($proof)) { [IO.File]::Replace($t, $proof, [NullString]::Value) } else { Move-Item -LiteralPath $t -Destination $proof -ErrorAction Stop }
::PSHOST                 } finally { if (Test-Path -LiteralPath $t) { Remove-Item -LiteralPath $t -Force -ErrorAction SilentlyContinue } }
::PSHOST             }
::PSHOST             function Import-Verb($file) {
::PSHOST                 $ErrorActionPreference = 'Continue'
::PSHOST                 & reg.exe import $file *> $null
::PSHOST                 return $LASTEXITCODE
::PSHOST             }
::PSHOST             if ($action -eq 'RESTORE_RUNAS') {
::PSHOST                 try {
::PSHOST                     $j = ReadProof
::PSHOST                     if (-not $j) {
::PSHOST                         foreach ($row in $rows) { if ((Test-Path -LiteralPath $row[1]) -or (Test-Path -LiteralPath ($row[1] + '.absent'))) { throw 'Unproven legacy capture retained' } }
::PSHOST                         return 2
::PSHOST                     }
::PSHOST                     if ($j.phase -eq 'capturing') { throw 'Incomplete capture' }
::PSHOST                     if ($j.phase -eq 'captured') {
::PSHOST                         foreach ($e in $j.entries) { $null = Check $e $false }
::PSHOST                         foreach ($e in $j.entries) {
::PSHOST                             $k = $e.key; $p = $e.path
::PSHOST                             if ($e.kind -eq 'file' -and (Import-Verb $p) -ne 0) { throw 'Import refused' }
::PSHOST                             [Microsoft.Win32.Registry]::ClassesRoot.DeleteSubKeyTree($k, $false)
::PSHOST                             $key = [Microsoft.Win32.Registry]::ClassesRoot.OpenSubKey($k)
::PSHOST                             if ($key) { $key.Dispose(); throw 'Delete not verified' }
::PSHOST                             if ($e.kind -eq 'file') {
::PSHOST                                 if ((Import-Verb $p) -ne 0) { throw 'Restore failed' }
::PSHOST                                 $tmp = $p + '.verify-' + [guid]::NewGuid().ToString('N')
::PSHOST                                 & reg.exe export ('HKCR\' + $k) $tmp /y *> $null
::PSHOST                                 if ($LASTEXITCODE -ne 0) { throw 'Readback failed' }
::PSHOST                                 $expected = [IO.File]::ReadAllText($p).Replace([string][char]13, '').TrimEnd()
::PSHOST                                 $actual = [IO.File]::ReadAllText($tmp).Replace([string][char]13, '').TrimEnd()
::PSHOST                                 if (-not [string]::Equals($expected, $actual, [StringComparison]::Ordinal)) { throw 'Restore mismatch' }
::PSHOST                                 Remove-Item -LiteralPath $tmp -Force; $tmp = $null
::PSHOST                             }
::PSHOST                         }
::PSHOST                         $j.phase = 'restored'; Save $j
::PSHOST                     }
::PSHOST                     foreach ($e in $j.entries) { $p = Check $e $true; if ($p) { Remove-Item -LiteralPath $p -Force -ErrorAction Stop } }
::PSHOST                     Remove-Item -LiteralPath $proof -Force -ErrorAction Stop
::PSHOST                     return 0
::PSHOST                 } catch { return 1 } finally { if ($tmp) { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue } }
::PSHOST             }
::PSHOST             try {
::PSHOST                 foreach ($row in $rows) { if ([string]::IsNullOrWhiteSpace($row[1])) { throw 'Backup path missing' } }
::PSHOST                 $j = ReadProof
::PSHOST                 if ($j) { if ($j.phase -eq 'restored') { throw 'Restore cleanup pending' } }
::PSHOST                 else {
::PSHOST                     foreach ($row in $rows) { if ((Test-Path -LiteralPath $row[1]) -or (Test-Path -LiteralPath ($row[1] + '.absent'))) { throw 'Unproven legacy capture retained' } }
::PSHOST                     $j = @{v=1;phase='capturing';entries=@()}
::PSHOST                 }
::PSHOST                 function Stale($k) {
::PSHOST                     $c = [Microsoft.Win32.Registry]::ClassesRoot.OpenSubKey($k + '\command')
::PSHOST                     if (-not $c) { return $false }
::PSHOST                     try { return [string]$c.GetValue('') -match '^cmd\.exe /c takeown /f "%1".* && icacls "%1" /grant administrators:F( /t)?$' } finally { $c.Dispose() }
::PSHOST                 }
::PSHOST                 for ($i = 0; $i -lt 2; $i++) {
::PSHOST                     $k = $rows[$i][0]; $p = $rows[$i][1]
::PSHOST                     if ($i -lt @($j.entries).Count) { $null = Check $j.entries[$i] $false; continue }
::PSHOST                     if ((Test-Path -LiteralPath $p) -or (Test-Path -LiteralPath ($p + '.absent'))) { throw 'Unproven partial capture retained' }
::PSHOST                     $key = [Microsoft.Win32.Registry]::ClassesRoot.OpenSubKey($k)
::PSHOST                     try { $present = $null -ne $key; if ($present -and $key.GetValue('') -eq 'Devenir Proprietaire') { if (Stale $k) { $present = $false } else { return 3 } } } finally { if ($key) { $key.Dispose() } }
::PSHOST                     $tmp = $p + '.pending-' + [guid]::NewGuid().ToString('N')
::PSHOST                     if ($present) {
::PSHOST                         & reg.exe export ('HKCR\' + $k) $tmp /y *> $null
::PSHOST                         if ($LASTEXITCODE -ne 0 -or -not [IO.File]::Exists($tmp)) { throw 'Export failed' }
::PSHOST                         Scope $tmp $k; $dst = $p; $kind = 'file'
::PSHOST                     } else {
::PSHOST                         [IO.File]::WriteAllText($tmp, 'absent', [Text.Encoding]::ASCII)
::PSHOST                         if ([IO.File]::ReadAllText($tmp) -cne 'absent') { throw 'Marker write failed' }
::PSHOST                         $dst = $p + '.absent'; $kind = 'absent'
::PSHOST                     }
::PSHOST                     $hash = (Get-FileHash -LiteralPath $tmp -Algorithm SHA256).Hash
::PSHOST                     Move-Item -LiteralPath $tmp -Destination $dst -ErrorAction Stop; $tmp = $null
::PSHOST                     $j.entries += @{key=$k;path=$p;kind=$kind;hash=$hash}
::PSHOST                     if (@($j.entries).Count -eq 2) { $j.phase = 'captured' }
::PSHOST                     Save $j
::PSHOST                 }
::PSHOST                 return 0
::PSHOST             } catch { return 1 } finally { if ($tmp) { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue } }
::PSHOST         }
::PSHOST         'RESV_STORAGE' { return (& $sbResvStorage $shared) }
::PSHOST         'MEM_PROFILE' { return (& $sbMemProfile $v['PROFIL_POWER'] $env:WINOPT_FTH_BACKUP $v['RAM_GB']) }
::PSHOST         'MSI_PROFILE' { return (& $sbMsi $v['ARG1'] $v['ARG2']) }
::PSHOST         'SELF_BACKUP' { return (& $sbBackup $env:WINOPT_BACKUP_DIR $env:WINOPT_SELF_BACKUP_SOURCE) }
::PSHOST         'WAIT_PID' {
::PSHOST             try {
::PSHOST                 $p = Get-Process -Id ([int]$v['AIO_RUNTIME_PID']) -ErrorAction SilentlyContinue
::PSHOST                 if ($p) { $p.WaitForExit() }
::PSHOST                 return 0
::PSHOST             } catch { return 1 }
::PSHOST         }
::PSHOST         'NAGLE_RESET' {
::PSHOST             foreach ($base in 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces','HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters\Interfaces') {
::PSHOST                 Get-ChildItem $base -ErrorAction SilentlyContinue | ForEach-Object {
::PSHOST                     Remove-ItemProperty -LiteralPath $_.PSPath -Name TcpAckFrequency,TcpDelAckTicks -ErrorAction SilentlyContinue
::PSHOST                 }
::PSHOST             }
::PSHOST             return 0
::PSHOST         }
::PSHOST         'NIC_PROFILE' {
::PSHOST             $env:WINOPT_NIC_POWER = $v['WINOPT_NIC_POWER']
::PSHOST             $env:WINOPT_NIC_USAGE = $v['WINOPT_NIC_USAGE']
::PSHOST             $rc = & (Get-Block 'NICPS' 'exit 0')
::PSHOST             return [int](@($rc)[-1])
::PSHOST         }
::PSHOST         'NIC_BINDINGS' {
::PSHOST             $ErrorActionPreference = 'SilentlyContinue'
::PSHOST             if ($v['PROFIL_USAGE'] -eq '0') {
::PSHOST                 Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Up' -and $_.Virtual -eq $false } | ForEach-Object { Disable-NetAdapterBinding -Name ([WildcardPattern]::Escape($_.Name)) -ComponentID 'ms_lldp','ms_implat' -ErrorAction SilentlyContinue }
::PSHOST             } else {
::PSHOST                 Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Up' -and $_.Virtual -eq $false } | ForEach-Object { $n = [WildcardPattern]::Escape($_.Name); Enable-NetAdapterBinding -Name $n -ComponentID 'ms_lldp' -ErrorAction SilentlyContinue; Disable-NetAdapterBinding -Name $n -ComponentID 'ms_implat' -ErrorAction SilentlyContinue }
::PSHOST             }
::PSHOST             return 0
::PSHOST         }
::PSHOST         'USB_POWER' {
::PSHOST             $ErrorActionPreference = 'SilentlyContinue'
::PSHOST             $want = ($v['ARG1'] -eq '1')
::PSHOST             $filter = if ($want) { 'Enable=false' } else { 'Enable=true' }
::PSHOST             $usb = (Get-PNPDevice -Class USB -ErrorAction SilentlyContinue).InstanceId
::PSHOST             Get-CimInstance -ClassName MSPower_DeviceEnable -Namespace root\wmi -Filter $filter -ErrorAction SilentlyContinue | Where-Object { $_.InstanceName -replace '_0$' -in $usb } | Set-CimInstance -Property @{Enable = $want} -ErrorAction SilentlyContinue
::PSHOST             return 0
::PSHOST         }
::PSHOST         'STR_COPY_VERIFY' {
::PSHOST             try {
::PSHOST                 $src = Join-Path $env:WINOPT_SOURCE_DIR 'Tools\Timer & Interrupt\SetTimerResolution.exe'
::PSHOST                 $dst = $v['STR_TMP']
::PSHOST                 if (-not [IO.File]::Exists($src)) { return 1 }
::PSHOST                 Copy-Item -LiteralPath $src -Destination $dst -Force
::PSHOST                 $b = [IO.File]::ReadAllBytes($dst)
::PSHOST                 if ($b.Length -lt 10000 -or $b[0] -ne 77 -or $b[1] -ne 90) { return 1 }
::PSHOST                 $o = [BitConverter]::ToInt32($b, 60)
::PSHOST                 if ($o -lt 64 -or $o + 4 -gt $b.Length -or $b[$o] -ne 80 -or $b[$o + 1] -ne 69 -or $b[$o + 2] -ne 0 -or $b[$o + 3] -ne 0) { return 1 }
::PSHOST                 return 0
::PSHOST             } catch { return 1 }
::PSHOST         }
::PSHOST         'STR_VALIDATE' {
::PSHOST             try {
::PSHOST                 $b = [IO.File]::ReadAllBytes($v['STR_TMP'])
::PSHOST                 if ($b.Length -lt 10000 -or $b[0] -ne 77 -or $b[1] -ne 90) { return 1 }
::PSHOST                 $o = [BitConverter]::ToInt32($b, 60)
::PSHOST                 if ($o -lt 64 -or $o + 4 -gt $b.Length -or $b[$o] -ne 80 -or $b[$o + 1] -ne 69 -or $b[$o + 2] -ne 0 -or $b[$o + 3] -ne 0) { return 1 }
::PSHOST                 return 0
::PSHOST             } catch { return 1 }
::PSHOST         }
::PSHOST         'REG_BLOCK' {
::PSHOST             $tag = $v['ARG1']
::PSHOST             $startMark = 'REM WINOPT_REG_START ' + $tag
::PSHOST             $endMark = 'REM WINOPT_REG_END ' + $tag
::PSHOST             $from = $script:batchText.IndexOf([char]10 + $startMark + [char]13, [StringComparison]::Ordinal)
::PSHOST             $to = $script:batchText.IndexOf([char]10 + $endMark + [char]13, [StringComparison]::Ordinal)
::PSHOST             if ($from -lt 0 -or $to -le $from) { return 99 }
::PSHOST             $from += $startMark.Length + 2
::PSHOST             $block = $script:batchText.Substring($from, $to - $from) -split '\r?\n'
::PSHOST             $script:regFailed = 0
::PSHOST             function Get-RegRoot([string]$path, [ref]$sub) {
::PSHOST                 $idx = $path.IndexOf('\')
::PSHOST                 if ($idx -lt 0) { return $null }
::PSHOST                 $h = $path.Substring(0, $idx).ToUpperInvariant()
::PSHOST                 $sub.Value = $path.Substring($idx + 1)
::PSHOST                 switch ($h) {
::PSHOST                     'HKLM' { return [Microsoft.Win32.Registry]::LocalMachine }
::PSHOST                     'HKEY_LOCAL_MACHINE' { return [Microsoft.Win32.Registry]::LocalMachine }
::PSHOST                     'HKCU' { return [Microsoft.Win32.Registry]::CurrentUser }
::PSHOST                     'HKEY_CURRENT_USER' { return [Microsoft.Win32.Registry]::CurrentUser }
::PSHOST                     'HKCR' { return [Microsoft.Win32.Registry]::ClassesRoot }
::PSHOST                     'HKEY_CLASSES_ROOT' { return [Microsoft.Win32.Registry]::ClassesRoot }
::PSHOST                     'HKU' { return [Microsoft.Win32.Registry]::Users }
::PSHOST                     'HKEY_USERS' { return [Microsoft.Win32.Registry]::Users }
::PSHOST                     'HKCC' { return [Microsoft.Win32.Registry]::CurrentConfig }
::PSHOST                     'HKEY_CURRENT_CONFIG' { return [Microsoft.Win32.Registry]::CurrentConfig }
::PSHOST                     default { return $null }
::PSHOST                 }
::PSHOST             }
::PSHOST             function Eval-RegLine([string]$cmd) {
::PSHOST                 $strict = $cmd -match '\|\|'
::PSHOST                 if ($strict) { $cmd = $cmd.Substring(0, $cmd.IndexOf('||')) }
::PSHOST                 $cmd = $cmd -replace '\s*(?:2>&1|>nul|2>nul|\s)+$', ''
::PSHOST                 if ($cmd -match '(?i)^reg\s+add\s+"([^"]+)"(.*)$') {
::PSHOST                     $keyPath = [Environment]::ExpandEnvironmentVariables($Matches[1])
::PSHOST                     $rest = $Matches[2]
::PSHOST                     $valName = ''; $hasVe = $rest -match '(?i)(?:^|\s)/ve(?:\s|$)'
::PSHOST                     if (-not $hasVe -and $rest -match '(?i)(?:^|\s)/v\s+(?:"([^"]*)"|(\S+))') {
::PSHOST                         $valName = if ($Matches[1] -ne $null -and $Matches[1] -ne '') { $Matches[1] } else { [string]$Matches[2] }
::PSHOST                     }
::PSHOST                     $regType = 'REG_SZ'
::PSHOST                     if ($rest -match '(?i)(?:^|\s)/t\s+(\S+)') { $regType = $Matches[1].ToUpperInvariant() }
::PSHOST                     $rawData = ''
::PSHOST                     if ($rest -match '(?i)(?:^|\s)/d\s+(?:"((?:[^"\\]|\\.)*)"|(\S+))') {
::PSHOST                         $rawData = if ($Matches[1] -ne $null) { $Matches[1] -replace '\\"', '"' } else { [string]$Matches[2] }
::PSHOST                     }
::PSHOST                     $sub = ''; $root = Get-RegRoot $keyPath ([ref]$sub)
::PSHOST                     if (-not $root) { return }
::PSHOST                     try {
::PSHOST                         $k = $root.CreateSubKey($sub, $true)
::PSHOST                         if (-not $k) { throw 'refus' }
::PSHOST                         try {
::PSHOST                             switch ($regType) {
::PSHOST                                 'REG_DWORD' {
::PSHOST                                     $u = if ($rawData -match '^0[xX]([0-9A-Fa-f]+)$') { [Convert]::ToUInt32($Matches[1], 16) } else { [uint32]([int64]$rawData -band 0xFFFFFFFFL) }
::PSHOST                                     $k.SetValue($valName, [BitConverter]::ToInt32([BitConverter]::GetBytes($u), 0), [Microsoft.Win32.RegistryValueKind]::DWord)
::PSHOST                                 }
::PSHOST                                 'REG_QWORD' {
::PSHOST                                     $q = if ($rawData -match '^0[xX]([0-9A-Fa-f]+)$') { [Convert]::ToInt64($Matches[1], 16) } else { [int64]$rawData }
::PSHOST                                     $k.SetValue($valName, $q, [Microsoft.Win32.RegistryValueKind]::QWord)
::PSHOST                                 }
::PSHOST                                 'REG_EXPAND_SZ' { $k.SetValue($valName, [Environment]::ExpandEnvironmentVariables($rawData), [Microsoft.Win32.RegistryValueKind]::ExpandString) }
::PSHOST                                 'REG_BINARY' {
::PSHOST                                     $hex = $rawData.Trim(); $bytes = New-Object byte[] ($hex.Length / 2)
::PSHOST                                     for ($bi = 0; $bi -lt $bytes.Length; $bi++) { $bytes[$bi] = [Convert]::ToByte($hex.Substring($bi * 2, 2), 16) }
::PSHOST                                     $k.SetValue($valName, $bytes, [Microsoft.Win32.RegistryValueKind]::Binary)
::PSHOST                                 }
::PSHOST                                 'REG_NONE' { $k.SetValue($valName, [byte[]]@(), [Microsoft.Win32.RegistryValueKind]::None) }
::PSHOST                                 default { $k.SetValue($valName, [Environment]::ExpandEnvironmentVariables($rawData), [Microsoft.Win32.RegistryValueKind]::String) }
::PSHOST                             }
::PSHOST                         } finally { $k.Dispose() }
::PSHOST                     } catch { if ($strict) { $script:regFailed = 1 } }
::PSHOST                     return
::PSHOST                 }
::PSHOST                 if ($cmd -match '(?i)^reg\s+delete\s+"([^"]+)"(.*)$') {
::PSHOST                     $keyPath = [Environment]::ExpandEnvironmentVariables($Matches[1])
::PSHOST                     $rest = $Matches[2]
::PSHOST                     $sub = ''; $root = Get-RegRoot $keyPath ([ref]$sub)
::PSHOST                     if (-not $root) { return }
::PSHOST                     try {
::PSHOST                         if ($rest -match '(?i)(?:^|\s)/v\s+(?:"([^"]*)"|(\S+))') {
::PSHOST                             $vn = if ($Matches[1] -ne $null -and $Matches[1] -ne '') { $Matches[1] } else { [string]$Matches[2] }
::PSHOST                             $k = $root.OpenSubKey($sub, $true)
::PSHOST                             if ($k) { try { $k.DeleteValue($vn, $false) } finally { $k.Dispose() } }
::PSHOST                         } else {
::PSHOST                             $root.DeleteSubKeyTree($sub, $false)
::PSHOST                         }
::PSHOST                     } catch {}
::PSHOST                 }
::PSHOST             }
::PSHOST             $condStack = New-Object Collections.Generic.List[bool]
::PSHOST             $forVar = $null; $forVals = @(); $forBody = New-Object Collections.Generic.List[string]
::PSHOST             foreach ($ln in $block) {
::PSHOST                 $st = $ln.Trim()
::PSHOST                 if (-not $st -or $st -match '(?i)^(rem|::)(\s|$)') { continue }
::PSHOST                 if ($forVar) {
::PSHOST                     if ($st -eq ')') {
::PSHOST                         $active = ($condStack -notcontains $false)
::PSHOST                         if ($active) {
::PSHOST                             foreach ($fv in $forVals) {
::PSHOST                                 foreach ($bl in $forBody) { Eval-RegLine ($bl -replace ('%%~?' + $forVar), $fv) }
::PSHOST                             }
::PSHOST                         }
::PSHOST                         $forVar = $null; $forVals = @(); $forBody.Clear(); continue
::PSHOST                     }
::PSHOST                     $forBody.Add($st); continue
::PSHOST                 }
::PSHOST                 if ($st -match '(?i)^\)\s*else\s*\($') {
::PSHOST                     if ($condStack.Count) { $condStack[$condStack.Count - 1] = -not $condStack[$condStack.Count - 1] }
::PSHOST                     continue
::PSHOST                 }
::PSHOST                 if ($st -eq ')') {
::PSHOST                     if ($condStack.Count) { $condStack.RemoveAt($condStack.Count - 1) }
::PSHOST                     continue
::PSHOST                 }
::PSHOST                 if ($st -match '(?i)^if\s+(not\s+)?"!([A-Z0-9_]+)!"=="([^"]+)"\s*\($') {
::PSHOST                     $neg = [bool]$Matches[1]; $actual = [string]$v[$Matches[2]]; $exp = $Matches[3]
::PSHOST                     $ok = ($actual -eq $exp); if ($neg) { $ok = -not $ok }
::PSHOST                     $condStack.Add($ok); continue
::PSHOST                 }
::PSHOST                 if ($condStack -contains $false) { continue }
::PSHOST                 if ($st -match '(?i)^if\s+(not\s+)?"!([A-Z0-9_]+)!"=="([^"]+)"\s+(reg\s+.+)$') {
::PSHOST                     $neg = [bool]$Matches[1]; $actual = [string]$v[$Matches[2]]; $exp = $Matches[3]; $subCmd = $Matches[4]
::PSHOST                     $ok = ($actual -eq $exp); if ($neg) { $ok = -not $ok }
::PSHOST                     if ($ok) { Eval-RegLine $subCmd }
::PSHOST                     continue
::PSHOST                 }
::PSHOST                 if ($st -match '(?i)^for\s+%%([A-Za-z])\s+in\s+\(([^)]*)\)\s+do\s*\($') {
::PSHOST                     $forVar = $Matches[1]
::PSHOST                     $forVals = @([regex]::Matches($Matches[2], '"[^"]*"|\S+') | ForEach-Object { $_.Value.Trim('"') })
::PSHOST                     $forBody.Clear(); continue
::PSHOST                 }
::PSHOST                 if ($st -match '(?i)^for\s+%%([A-Za-z])\s+in\s+\(([^)]*)\)\s+do\s+(reg\s+.+)$') {
::PSHOST                     $fvName = $Matches[1]; $subCmd = $Matches[3]
::PSHOST                     foreach ($fv in @([regex]::Matches($Matches[2], '"[^"]*"|\S+') | ForEach-Object { $_.Value.Trim('"') })) {
::PSHOST                         Eval-RegLine ($subCmd -replace ('%%~?' + $fvName), $fv)
::PSHOST                     }
::PSHOST                     continue
::PSHOST                 }
::PSHOST                 Eval-RegLine $st
::PSHOST             }
::PSHOST             return $script:regFailed
::PSHOST         }
::PSHOST         'NETSH_TCP' {
::PSHOST             return (& (Get-Block 'TCPPS' '#TCPPS_END') $v['PROFIL_POWER'] $v['PROFIL_USAGE'] $v['IS_NORMAL_ECO_LAPTOP'] ($v['ARG1'] -eq 'RESTORE'))
::PSHOST         }
::PSHOST         'POWERCFG_ACDC' {
::PSHOST             if (-not (Test-Native)) { return 1 }
::PSHOST             $ptr = [IntPtr]::Zero
::PSHOST             if ([WinOptNative]::PowerGetActiveScheme([IntPtr]::Zero, [ref]$ptr) -ne 0 -or $ptr -eq [IntPtr]::Zero) { return 1 }
::PSHOST             $rc = 0
::PSHOST             try {
::PSHOST                 $scheme = [Runtime.InteropServices.Marshal]::PtrToStructure($ptr, [type][Guid])
::PSHOST                 foreach ($one in $v['ARG1'].Split(';')) {
::PSHOST                     $sg, $st, $val = $one.Trim().Split(' ')
::PSHOST                     $sg = [Guid]$sg; $st = [Guid]$st; $val = [uint32]$val
::PSHOST                     if ([WinOptNative]::PowerWriteACValueIndex([IntPtr]::Zero, [ref]$scheme, [ref]$sg, [ref]$st, $val) -ne 0) { $rc = 1 }
::PSHOST                     if ([WinOptNative]::PowerWriteDCValueIndex([IntPtr]::Zero, [ref]$scheme, [ref]$sg, [ref]$st, $val) -ne 0) { $rc = 1 }
::PSHOST                 }
::PSHOST                 return $rc
::PSHOST             } catch { return 1 } finally { [void][WinOptNative]::LocalFree($ptr) }
::PSHOST         }
::PSHOST         'CHECK_RUNTIMES' {
::PSHOST             $is64 = [Environment]::Is64BitOperatingSystem
::PSHOST             $sys = $env:SystemRoot
::PSHOST             function Test-Vc($arch, $view, $dll) {
::PSHOST                 if (-not [IO.File]::Exists($dll)) { return $false }
::PSHOST                 $b = [Microsoft.Win32.RegistryKey]::OpenBaseKey('LocalMachine', $view)
::PSHOST                 try {
::PSHOST                     $k = $b.OpenSubKey('SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\' + $arch, $false)
::PSHOST                     if (-not $k) { return $false }
::PSHOST                     try { return (([int]$k.GetValue('Installed', 0) -eq 1) -and ([int]$k.GetValue('Minor', 0) -ge 40)) } finally { $k.Dispose() }
::PSHOST                 } finally { $b.Dispose() }
::PSHOST             }
::PSHOST             if ($is64) {
::PSHOST                 if (-not (Test-Vc 'x86' 'Registry32' (Join-Path $sys 'SysWOW64\vcruntime140.dll'))) { return 1 }
::PSHOST                 if (-not (Test-Vc 'x64' 'Registry64' (Join-Path $sys 'System32\vcruntime140.dll'))) { return 1 }
::PSHOST                 $dirs = @('System32', 'SysWOW64')
::PSHOST             } else {
::PSHOST                 if (-not (Test-Vc 'x86' 'Default' (Join-Path $sys 'System32\vcruntime140.dll'))) { return 1 }
::PSHOST                 $dirs = @('System32')
::PSHOST             }
::PSHOST             foreach ($d in $dirs) {
::PSHOST                 $base = Join-Path $sys $d
::PSHOST                 foreach ($n in 24..43) { if (-not [IO.File]::Exists((Join-Path $base ("d3dx9_$n.dll")))) { return 1 } }
::PSHOST                 foreach ($n in 33..43) { if (-not [IO.File]::Exists((Join-Path $base ("d3dx10_$n.dll"))) -or -not [IO.File]::Exists((Join-Path $base ("D3DCompiler_$n.dll")))) { return 1 } }
::PSHOST                 foreach ($n in @(42,43)) { if (-not [IO.File]::Exists((Join-Path $base ("d3dx11_$n.dll"))) -or -not [IO.File]::Exists((Join-Path $base ("d3dcsx_$n.dll")))) { return 1 } }
::PSHOST                 foreach ($n in 0..7) { if (-not [IO.File]::Exists((Join-Path $base ("XAudio2_$n.dll"))) -or -not [IO.File]::Exists((Join-Path $base ("X3DAudio1_$n.dll"))) -or -not [IO.File]::Exists((Join-Path $base ("xactengine3_$n.dll")))) { return 1 } }
::PSHOST                 foreach ($n in 0..5) { if (-not [IO.File]::Exists((Join-Path $base ("XAPOFX1_$n.dll")))) { return 1 } }
::PSHOST                 foreach ($n in 0..10) { if (-not [IO.File]::Exists((Join-Path $base ("xactengine2_$n.dll")))) { return 1 } }
::PSHOST                 foreach ($n in 1..3) { if (-not [IO.File]::Exists((Join-Path $base ("xinput1_$n.dll")))) { return 1 } }
::PSHOST             }
::PSHOST             return 0
::PSHOST         }
::PSHOST         'BROWSER_POLICIES' {
::PSHOST             $prev = $env:WINOPT_BROWSER_MODE
::PSHOST             $env:WINOPT_BROWSER_MODE = $v['WINOPT_BROWSER_MODE']
::PSHOST             try {
::PSHOST                 & ([scriptblock]::Create((Get-Payload 'BROWSERPS')))
::PSHOST                 return 0
::PSHOST             } catch { return 1 } finally { $env:WINOPT_BROWSER_MODE = $prev }
::PSHOST         }
::PSHOST         'TIMER_PREP' { return (Start-TimerPrep) }
::PSHOST         'TIMER_CAL' { return (Invoke-TimerPrep) }
::PSHOST         'TIMER_PS' {
::PSHOST             $saved = @{}
::PSHOST             foreach ($k in 'WINOPT_TIMER_MODE','STR_RES','STR_DIR','STR_EXE','STR_STARTUP_LNK','STR_DEFER_TIMER') {
::PSHOST                 $saved[$k] = [Environment]::GetEnvironmentVariable($k)
::PSHOST                 [Environment]::SetEnvironmentVariable($k, $v[$k])
::PSHOST             }
::PSHOST             try {
::PSHOST                 $c = @((Get-Payload 'TIMERPS') -split '\r?\n')
::PSHOST                 if ($c.Count -lt 20) { return 7 }
::PSHOST                 $src = ($c -join [Environment]::NewLine) -replace '(?m)\bexit\s+([^\r\n};]+)', 'return $1'
::PSHOST                 $r = & ([scriptblock]::Create($src))
::PSHOST                 if (@($r).Count) { return [int](@($r)[-1]) }
::PSHOST                 return 0
::PSHOST             } catch { return 7 } finally {
::PSHOST                 foreach ($k in $saved.Keys) { [Environment]::SetEnvironmentVariable($k, $saved[$k]) }
::PSHOST             }
::PSHOST         }
::PSHOST         'SUIVI_PROFIL' {
::PSHOST             $prev = $env:WINOPT_HISTORY_MODE, $env:PROFIL_USAGE, $env:DESACTIVER_UAC, $env:DESACTIVER_ANIMATIONS
::PSHOST             $env:WINOPT_HISTORY_MODE = $v['ARG1']; $env:PROFIL_USAGE = $v['PROFIL_USAGE']; $env:DESACTIVER_UAC = $v['DESACTIVER_UAC']; $env:DESACTIVER_ANIMATIONS = $v['DESACTIVER_ANIMATIONS']
::PSHOST             try { return (Invoke-History) }
::PSHOST             catch { return 1 } finally { $env:WINOPT_HISTORY_MODE, $env:PROFIL_USAGE, $env:DESACTIVER_UAC, $env:DESACTIVER_ANIMATIONS = $prev }
::PSHOST         }
::PSHOST         'BCD_DTICK' {
::PSHOST             try {
::PSHOST                 $s = ([wmiclass]'root\wmi:BcdStore').OpenStore('')
::PSHOST                 if (-not $s.ReturnValue) { return 2 }
::PSHOST                 $o = $s.Store.OpenObject('{fa926493-6f1c-4193-a414-58f0b2456d1e}')
::PSHOST                 if (-not $o.ReturnValue) { return 2 }
::PSHOST                 $e = $o.Object.EnumerateElements()
::PSHOST                 if (-not $e.ReturnValue) { return 2 }
::PSHOST                 if ($e.Elements | Where-Object { $_.Type -eq 0x260000a5 -and $_.Boolean }) { return 0 }
::PSHOST                 return 1
::PSHOST             } catch { return 2 }
::PSHOST         }
::PSHOST         'COINSTALLERS_CAPTURE' {
::PSHOST             $ErrorActionPreference = 'Stop'
::PSHOST             try {
::PSHOST                 $lm = [Microsoft.Win32.Registry]::LocalMachine
::PSHOST                 $ck = $lm.CreateSubKey('SOFTWARE\WindowsOptimizer\DeviceInstaller')
::PSHOST                 try {
::PSHOST                     if ($ck.GetValue('Captured') -eq 1) { return 0 }
::PSHOST                     $dk = $lm.OpenSubKey('SOFTWARE\Microsoft\Windows\CurrentVersion\Device Installer', $false)
::PSHOST                     try {
::PSHOST                         $present = $dk -and ($dk.GetValueNames() -contains 'DisableCoInstallers')
::PSHOST                         $ck.SetValue('Present', [int]$present, [Microsoft.Win32.RegistryValueKind]::DWord)
::PSHOST                         if ($present) {
::PSHOST                             $kind = $dk.GetValueKind('DisableCoInstallers')
::PSHOST                             $val = $dk.GetValue('DisableCoInstallers', $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
::PSHOST                             $ck.SetValue('Kind', [string]$kind, [Microsoft.Win32.RegistryValueKind]::String)
::PSHOST                             $ck.SetValue('Value', $val, $kind)
::PSHOST                         }
::PSHOST                         $ck.SetValue('Captured', 1, [Microsoft.Win32.RegistryValueKind]::DWord)
::PSHOST                     } finally { if ($dk) { $dk.Dispose() } }
::PSHOST                 } finally { $ck.Dispose() }
::PSHOST                 return 0
::PSHOST             } catch { return 1 }
::PSHOST         }
::PSHOST         'ECO_POWER_OVERLAY' {
::PSHOST             $ErrorActionPreference = 'SilentlyContinue'
::PSHOST             $p = 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes'
::PSHOST             $z = '00000000-0000-0000-0000-000000000000'
::PSHOST             $curAc = (Get-ItemProperty -LiteralPath $p -Name 'ActiveOverlayAcPowerScheme' -ErrorAction SilentlyContinue).ActiveOverlayAcPowerScheme
::PSHOST             $curDc = (Get-ItemProperty -LiteralPath $p -Name 'ActiveOverlayDcPowerScheme' -ErrorAction SilentlyContinue).ActiveOverlayDcPowerScheme
::PSHOST             if (($curAc -and $curAc -ne $z) -or ($curDc -and $curDc -ne $z)) {
::PSHOST                 $ck = [Microsoft.Win32.Registry]::LocalMachine.CreateSubKey('SOFTWARE\WindowsOptimizer\PowerOverlay')
::PSHOST                 try {
::PSHOST                     if ($ck.GetValue('Captured') -ne 1) {
::PSHOST                         $ck.SetValue('AcPresent', [int]($null -ne $curAc), [Microsoft.Win32.RegistryValueKind]::DWord)
::PSHOST                         if ($null -ne $curAc) { $ck.SetValue('AcValue', [string]$curAc, [Microsoft.Win32.RegistryValueKind]::String) }
::PSHOST                         $ck.SetValue('DcPresent', [int]($null -ne $curDc), [Microsoft.Win32.RegistryValueKind]::DWord)
::PSHOST                         if ($null -ne $curDc) { $ck.SetValue('DcValue', [string]$curDc, [Microsoft.Win32.RegistryValueKind]::String) }
::PSHOST                         $ck.SetValue('Captured', 1, [Microsoft.Win32.RegistryValueKind]::DWord)
::PSHOST                     }
::PSHOST                 } finally { $ck.Dispose() }
::PSHOST             }
::PSHOST             foreach ($n in 'ActiveOverlayAcPowerScheme','ActiveOverlayDcPowerScheme') {
::PSHOST                 $cur = (Get-ItemProperty -LiteralPath $p -Name $n -ErrorAction SilentlyContinue).$n
::PSHOST                 if ($cur -ne $z) {
::PSHOST                     if ($null -eq $cur) { New-ItemProperty -LiteralPath $p -Name $n -PropertyType String -Value $z -Force | Out-Null }
::PSHOST                     else { Set-ItemProperty -LiteralPath $p -Name $n -Value $z -ErrorAction SilentlyContinue }
::PSHOST                 }
::PSHOST             }
::PSHOST             $rc = 0
::PSHOST             try {
::PSHOST                 if (-not (Test-Native)) { return 1 }
::PSHOST                 $g = [Guid]::Empty
::PSHOST                 if ([WinOptNative]::PowerSetUserConfiguredACPowerMode([ref]$g) -ne 0) { $rc = 1 }
::PSHOST                 if ([WinOptNative]::PowerSetUserConfiguredDCPowerMode([ref]$g) -ne 0) { $rc = 1 }
::PSHOST             } catch { $rc = 1 }
::PSHOST             & powercfg.exe /setactive SCHEME_CURRENT *> $null
::PSHOST             if ($LASTEXITCODE -ne 0) { $rc = 1 }
::PSHOST             return $rc
::PSHOST         }
::PSHOST         'ECO_HPET' {
::PSHOST             try { Get-PnpDevice -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -like 'ACPI\PNP0103\*' -and $_.Problem -eq 22 } | Enable-PnpDevice -Confirm:$false -ErrorAction SilentlyContinue } catch {}
::PSHOST             return 0
::PSHOST         }
::PSHOST         'UI_ANIMATIONS' {
::PSHOST             if (-not (Test-Native)) { return 1 }
::PSHOST             $f = 0; $val = [IntPtr][int]$v['ARG1']
::PSHOST             foreach ($a in 0x1003,0x1005,0x1007,0x1013,0x1015,0x1017,0x1043) {
::PSHOST                 if (-not [WinOptNative]::SystemParametersInfo($a, 0, $val, 3)) { $f = 1 }
::PSHOST             }
::PSHOST             return $f
::PSHOST         }
::PSHOST         'DIRECTX' {
::PSHOST             $prev = $env:PROFIL_USAGE; $env:PROFIL_USAGE = $v['PROFIL_USAGE']
::PSHOST             try { [void](& ([scriptblock]::Create((Get-Payload 'DXPS')))); return 0 } catch { return 1 } finally { $env:PROFIL_USAGE = $prev }
::PSHOST         }
::PSHOST         'HISTORIQUE' {
::PSHOST             $prev = $env:WINOPT_HISTORY_MODE; $env:WINOPT_HISTORY_MODE = $v['ARG1']
::PSHOST             try { return (Invoke-History) } finally { $env:WINOPT_HISTORY_MODE = $prev }
::PSHOST         }
::PSHOST         'DEFENDER_TAMPER' {
::PSHOST             try { if ((Get-CimInstance -Namespace root/Microsoft/Windows/Defender -ClassName MSFT_MpComputerStatus -ErrorAction Stop).IsTamperProtected -eq $true) { return 1 } } catch {}
::PSHOST             return 0
::PSHOST         }
::PSHOST         'DEFENDER_STATE' {
::PSHOST             try {
::PSHOST                 $s = Get-MpComputerStatus -ErrorAction Stop
::PSHOST                 if (-not ($s.AntivirusEnabled -and $s.RealTimeProtectionEnabled)) { return 3 }
::PSHOST                 if ((Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Services\WinDefend' -Name Start -ErrorAction Stop).Start -eq 2) { return 0 }
::PSHOST                 return 1
::PSHOST             } catch { return 1 }
::PSHOST         }
::PSHOST         'DEFENDER_OFF' {
::PSHOST             $ErrorActionPreference = 'Stop'
::PSHOST             try {
::PSHOST                 Set-MpPreference -DisableRealtimeMonitoring $true -DisableBehaviorMonitoring $true -DisableBlockAtFirstSeen $true -DisableIOAVProtection $true -DisableScriptScanning $true -DisableArchiveScanning $true -DisableEmailScanning $true -DisableRemovableDriveScanning $true -PUAProtection Disabled -MAPSReporting Disabled -SubmitSamplesConsent 2 -EnableNetworkProtection Disabled -ErrorAction Stop
::PSHOST                 return 0
::PSHOST             } catch { return 1 }
::PSHOST         }
::PSHOST         'DEFENDER_ON' {
::PSHOST             $ErrorActionPreference = 'Stop'
::PSHOST             try {
::PSHOST                 Set-MpPreference -DisableRealtimeMonitoring $false -DisableBehaviorMonitoring $false -DisableBlockAtFirstSeen $false -DisableIOAVProtection $false -DisableScriptScanning $false -DisableArchiveScanning $false -DisableEmailScanning $true -DisableRemovableDriveScanning $true -PUAProtection AuditMode -MAPSReporting Advanced -SubmitSamplesConsent SendSafeSamples -EnableNetworkProtection Disabled -ErrorAction Stop
::PSHOST                 return 0
::PSHOST             } catch { return 1 }
::PSHOST         }
::PSHOST         'DEFENDER_LIGHT' {
::PSHOST             $ErrorActionPreference = 'Stop'
::PSHOST             try {
::PSHOST                 $k='HKLM:\SOFTWARE\WindowsOptimizer\DefenderPerf'
::PSHOST                 $cap=(Get-ItemProperty -Path $k -Name Captured -ErrorAction SilentlyContinue).Captured
::PSHOST                 if($cap -ne 1){$p=Get-MpPreference;New-Item -Path $k -Force|Out-Null;$t=$p.ScanScheduleQuickScanTime;if($t -is [datetime]){$q=$t.ToString('HH:mm:ss')}else{$q=$t.ToString()};$m=[ordered]@{ScanAvgCPULoadFactor=[int]$p.ScanAvgCPULoadFactor;EnableLowCpuPriority=[int]$p.EnableLowCpuPriority;DisableCpuThrottleOnIdleScans=[int]$p.DisableCpuThrottleOnIdleScans;ScanScheduleDay=[int]$p.ScanScheduleDay;DisableEmailScanning=[int]$p.DisableEmailScanning;DisableRemovableDriveScanning=[int]$p.DisableRemovableDriveScanning;DisableScanningNetworkFiles=[int]$p.DisableScanningNetworkFiles;DisableScanningMappedNetworkDrivesForFullScan=[int]$p.DisableScanningMappedNetworkDrivesForFullScan;EnableFileHashComputation=[int]$p.EnableFileHashComputation};foreach($n in $m.Keys){New-ItemProperty -Path $k -Name $n -Value $m[$n] -PropertyType DWord -Force|Out-Null};New-ItemProperty -Path $k -Name QuickScan -Value $q -PropertyType String -Force|Out-Null;New-ItemProperty -Path $k -Name Captured -Value 1 -PropertyType DWord -Force|Out-Null}
::PSHOST                 $p=Get-CimInstance -Namespace root/Microsoft/Windows/Defender -ClassName MSFT_MpPreference -ErrorAction Stop
::PSHOST                 if($p.ScanAvgCPULoadFactor -eq 5 -and $p.EnableLowCpuPriority -eq $true -and $p.DisableCpuThrottleOnIdleScans -eq $false -and $p.ScanScheduleDay -eq 8 -and $p.DisableScanningNetworkFiles -eq $true -and $p.DisableScanningMappedNetworkDrivesForFullScan -eq $true -and $p.DisableEmailScanning -eq $true -and $p.DisableRemovableDriveScanning -eq $true -and $p.EnableFileHashComputation -eq $false){return 0}
::PSHOST                 Set-MpPreference -ScanAvgCPULoadFactor 5 -EnableLowCpuPriority $true -DisableCpuThrottleOnIdleScans $false -ScanScheduleDay 8 -DisableEmailScanning $true -DisableRemovableDriveScanning $true -DisableScanningNetworkFiles $true -DisableScanningMappedNetworkDrivesForFullScan $true -EnableFileHashComputation $false -ErrorAction Stop
::PSHOST                 $p=Get-MpPreference
::PSHOST                 if($p.ScanAvgCPULoadFactor -eq 5 -and $p.EnableLowCpuPriority -eq $true -and $p.DisableCpuThrottleOnIdleScans -eq $false -and $p.ScanScheduleDay -eq 8 -and $p.DisableScanningNetworkFiles -eq $true -and $p.DisableScanningMappedNetworkDrivesForFullScan -eq $true -and $p.DisableEmailScanning -eq $true -and $p.DisableRemovableDriveScanning -eq $true -and $p.EnableFileHashComputation -eq $false){return 0}
::PSHOST                 return 1
::PSHOST             } catch { return 1 }
::PSHOST         }
::PSHOST         'DEFENDER_UNLIGHT' {
::PSHOST             $ErrorActionPreference = 'Stop'
::PSHOST             try {
::PSHOST                 $k='HKLM:\SOFTWARE\WindowsOptimizer\DefenderPerf'
::PSHOST                 if(-not(Test-Path -LiteralPath $k)){return 2}
::PSHOST                 $r=Get-ItemProperty -LiteralPath $k
::PSHOST                 if($r.Captured -ne 1){return 1}
::PSHOST                 $m=@{}
::PSHOST                 foreach($n in 'ScanAvgCPULoadFactor','ScanScheduleDay','EnableLowCpuPriority','DisableCpuThrottleOnIdleScans','DisableEmailScanning','DisableRemovableDriveScanning','DisableScanningNetworkFiles','DisableScanningMappedNetworkDrivesForFullScan','EnableFileHashComputation'){if($null -eq $r.$n){return 1};$m[$n]=[int]$r.$n}
::PSHOST                 $m.ScanAvgCPULoadFactor=[byte]$m.ScanAvgCPULoadFactor
::PSHOST                 $m.ScanScheduleDay=[int]$m.ScanScheduleDay
::PSHOST                 foreach($n in @($m.Keys)){if($n -ne 'ScanAvgCPULoadFactor' -and $n -ne 'ScanScheduleDay'){if($m[$n] -notin 0,1){return 1};$m[$n]=[bool]$m[$n]}}
::PSHOST                 Set-MpPreference @m
::PSHOST                 $p=Get-MpPreference
::PSHOST                 foreach($n in $m.Keys){if($null -eq $p.$n -or [int]$p.$n -ne [int]$m[$n]){return 1}}
::PSHOST                 Remove-Item -LiteralPath $k
::PSHOST                 return 0
::PSHOST             } catch { return 1 }
::PSHOST         }
::PSHOST         'SECURITY_CAPTURE' {
::PSHOST             $ErrorActionPreference = 'Stop'
::PSHOST             try {
::PSHOST                 $r=$env:WINOPT_SECURITY_BACKUP+'.pending'
::PSHOST                 $b=$env:WINOPT_SECURITY_BCD_BACKUP+'.pending'
::PSHOST                 New-Item -ItemType Directory -Path (Split-Path -Parent $r) -Force|Out-Null
::PSHOST                 . ([scriptblock]::Create((Get-Payload 'SECTARGETPS')))
::PSHOST                 $base=[Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine,[Microsoft.Win32.RegistryView]::Default)
::PSHOST                 $lines=@('Windows Registry Editor Version 5.00','')
::PSHOST                 foreach($x in $targets){$lines+=('[HKEY_LOCAL_MACHINE\'+$x.Path+']');$key=$base.OpenSubKey($x.Path,$false);foreach($n in $x.Names){$present=$key-and($key.GetValueNames()-contains$n);if(-not$present){$lines+=([char]34+$n+[char]34+'=-');continue};$kind=$key.GetValueKind($n);$value=$key.GetValue($n,$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames);if($kind-eq[Microsoft.Win32.RegistryValueKind]::DWord){$lines+=('{0}=dword:{1:x8}'-f([char]34+$n+[char]34),([BitConverter]::ToUInt32([BitConverter]::GetBytes([int]$value),0)))}elseif($kind-eq[Microsoft.Win32.RegistryValueKind]::QWord){$lines+=('{0}=hex(b):{1}'-f([char]34+$n+[char]34),(([BitConverter]::GetBytes([long]$value)|ForEach-Object{$_.ToString('x2')})-join','))}elseif($kind-eq[Microsoft.Win32.RegistryValueKind]::Binary){$lines+=('{0}=hex:{1}'-f([char]34+$n+[char]34),(([byte[]]$value|ForEach-Object{$_.ToString('x2')})-join','))}elseif($kind-eq[Microsoft.Win32.RegistryValueKind]::String){$data=([string]$value).Replace('\','\\').Replace([string][char]34,'\'+[char]34);$lines+=([char]34+$n+[char]34+'='+[char]34+$data+[char]34)}else{throw 'Unsupported registry value kind'}};if($key){$key.Dispose()};$lines+=''}
::PSHOST                 $base.Dispose()
::PSHOST                 [IO.File]::WriteAllLines($r,$lines,[Text.Encoding]::Unicode)
::PSHOST                 $bt=(& bcdedit.exe /enum '{current}' 2>$null)-join[Environment]::NewLine
::PSHOST                 if($LASTEXITCODE-ne0){throw 'BCD read failed'}
::PSHOST                 $data='__ABSENT__'
::PSHOST                 if($bt-match'(?mi)^\s*hypervisorlaunchtype\s+(\S+)'){$data=$Matches[1];if($data-notmatch'^(?i:Auto|Off)$'){throw 'Unexpected BCD value'}}
::PSHOST                 [IO.File]::WriteAllText($b,$data,[Text.Encoding]::ASCII)
::PSHOST                 Move-Item -LiteralPath $r -Destination $env:WINOPT_SECURITY_BACKUP -ErrorAction Stop
::PSHOST                 Move-Item -LiteralPath $b -Destination $env:WINOPT_SECURITY_BCD_BACKUP -ErrorAction Stop
::PSHOST                 return 0
::PSHOST             } catch { Remove-Item -LiteralPath @($r,$b) -Force -ErrorAction SilentlyContinue;return 1 }
::PSHOST         }
::PSHOST         'MITIGATION_RESET' {
::PSHOST             try {
::PSHOST                 $p='HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel'
::PSHOST                 [byte[]]$b=(Get-ItemProperty $p -EA 0).MitigationOptions
::PSHOST                 if(-not $b){return 0}
::PSHOST                 $b[5]=$b[5]-band 252
::PSHOST                 $b[9]=$b[9]-band 252
::PSHOST                 $b[0]=$b[0]-band 207
::PSHOST                 if($b -ne 0){Set-ItemProperty $p MitigationOptions $b -EA Stop}else{Remove-ItemProperty $p MitigationOptions -EA Stop}
::PSHOST                 return 0
::PSHOST             } catch { return 1 }
::PSHOST         }
::PSHOST         'APP_PRESENT' {
::PSHOST             try { if (@(Get-AppxPackage -Name $v['ARG1'] -ErrorAction Stop).Count) { return 2 }; return 0 } catch { return 1 }
::PSHOST         }
::PSHOST         'RECALL_OFF' { return (& $sbRecallOff $shared) }
::PSHOST         'STOP_PROCESS' {
::PSHOST             $list = @(Get-Process -Name $v['ARG1'].Split(';') -ErrorAction SilentlyContinue)
::PSHOST             foreach ($p in $list) { try { $p.Kill() } catch {} }
::PSHOST             foreach ($p in $list) { try { [void]$p.WaitForExit(5000) } catch {} }
::PSHOST             return 0
::PSHOST         }
::PSHOST         'ONEDRIVE_TASKS' {
::PSHOST             try {
::PSHOST                 $svc = New-Object -ComObject Schedule.Service; $svc.Connect()
::PSHOST                 $left = New-Object Collections.Generic.Stack[object]; $left.Push($svc.GetFolder('\'))
::PSHOST                 while ($left.Count) {
::PSHOST                     $dir = $left.Pop()
::PSHOST                     foreach ($sub in $dir.GetFolders(0)) { $left.Push($sub) }
::PSHOST                     foreach ($task in @($dir.GetTasks(1) | Where-Object { $_.Name -like '*OneDrive*' })) { try { $dir.DeleteTask($task.Name, 0) } catch {} }
::PSHOST                 }
::PSHOST                 return 0
::PSHOST             } catch { return 1 }
::PSHOST         }
::PSHOST         'EDGE_LINKS' {
::PSHOST             Get-ChildItem -Path (Join-Path $env:APPDATA 'Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar\*.lnk') -ErrorAction SilentlyContinue | ForEach-Object { try { $sh = (New-Object -ComObject WScript.Shell).CreateShortcut($_.FullName); if ($sh.TargetPath -match 'msedge\.exe') { Remove-Item $_.FullName -Force -ErrorAction SilentlyContinue } } catch {} }
::PSHOST             return 0
::PSHOST         }
::PSHOST         'EDGE_PACKAGE' {
::PSHOST             $ErrorActionPreference='SilentlyContinue'
::PSHOST             $n='Microsoft.MicrosoftEdge.Stable'
::PSHOST             $pkg=@(Get-AppxPackage -AllUsers -Name $n)
::PSHOST             $prov=@(Get-AppxProvisionedPackage -Online|Where-Object{$_.DisplayName-eq$n})
::PSHOST             if(-not $pkg.Count -and -not $prov.Count){return 0}
::PSHOST             foreach($p in $pkg){Remove-AppxPackage -Package $p.PackageFullName -AllUsers}
::PSHOST             foreach($p in $prov){Remove-AppxProvisionedPackage -Online -PackageName $p.PackageName|Out-Null}
::PSHOST             if(@(Get-AppxPackage -AllUsers -Name $n).Count-gt 0-or@(Get-AppxProvisionedPackage -Online|Where-Object{$_.DisplayName-eq$n}).Count-gt 0){return 1}
::PSHOST             return 0
::PSHOST         }
::PSHOST         'RESTORE_ENABLE' { try { Enable-ComputerRestore -Drive ($env:SystemDrive + '\') -ErrorAction Stop; return 0 } catch { return 1 } }
::PSHOST         'RESTORE_POINT' {
::PSHOST             $ProgressPreference='SilentlyContinue'
::PSHOST             $ErrorActionPreference='Stop'
::PSHOST             $ts=Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'
::PSHOST             $key='HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore'
::PSHOST             $name='SystemRestorePointCreationFrequency'
::PSHOST             $had=$false
::PSHOST             $old=$null
::PSHOST             $ok=$false
::PSHOST             try { $p=Get-ItemProperty -LiteralPath $key -ErrorAction Stop; $had=$p.PSObject.Properties.Name -contains $name; if($had){$old=$p.$name; Set-ItemProperty -LiteralPath $key -Name $name -Value 0 -ErrorAction Stop}else{New-ItemProperty -LiteralPath $key -Name $name -PropertyType DWord -Value 0 -Force -ErrorAction Stop | Out-Null}; Checkpoint-Computer -Description ('Optimizations_'+$ts) -RestorePointType 'MODIFY_SETTINGS' -ErrorAction Stop; $ok=$true } catch { $ok=$false } finally { try { if($had){Set-ItemProperty -LiteralPath $key -Name $name -Value $old -ErrorAction Stop}else{Remove-ItemProperty -LiteralPath $key -Name $name -ErrorAction SilentlyContinue} } catch { $ok=$false } }
::PSHOST             if($ok){[IO.File]::WriteAllText($outFile,$ts,[Text.Encoding]::ASCII); return 0}else{return 1}
::PSHOST         }
::PSHOST         'FREE_SPACE' {
::PSHOST             if (-not [IO.Directory]::Exists($dir)) { [void][IO.Directory]::CreateDirectory($dir) }
::PSHOST             $mb = [int]([IO.DriveInfo]::new($env:SystemDrive).AvailableFreeSpace / 1MB)
::PSHOST             if ($v['ARG1']) {
::PSHOST                 $before = [long]$v['ARG1'] * 1MB; $after = [long]$mb * 1MB
::PSHOST                 [IO.File]::WriteAllText($outFile, ('{0} {1} {2}' -f [math]::Round($before / 1GB, 2), [math]::Round($after / 1GB, 2), [math]::Round([math]::Max(0, $after - $before) / 1GB, 2)), [Text.Encoding]::ASCII)
::PSHOST                 return 0
::PSHOST             }
::PSHOST             [IO.File]::WriteAllText($outFile, [string]$mb, [Text.Encoding]::ASCII)
::PSHOST             return 0
::PSHOST         }
::PSHOST         'CLEAN_TEMP' {
::PSHOST             $ErrorActionPreference = 'SilentlyContinue'
::PSHOST             $keep = @($env:WINOPT_SELF_BACKUP_SOURCE, $dir) | Where-Object { $_ } | ForEach-Object { [IO.Path]::GetFullPath($_) }
::PSHOST             Get-ChildItem -LiteralPath $v['ARG1'] -Force | Where-Object { $p = $_.FullName; $_.Name -notlike 'winopt_ps_*' -and -not ($keep | Where-Object { $_ -eq $p -or $_.StartsWith($p + '\', [StringComparison]::OrdinalIgnoreCase) }) } | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
::PSHOST             return 0
::PSHOST         }
::PSHOST         'CLEAN_BIN' { Clear-RecycleBin -Force -ErrorAction SilentlyContinue; return 0 }
::PSHOST         'CLEAN_APPS' {
::PSHOST             foreach ($d in @(Get-ChildItem -LiteralPath (Join-Path $env:LOCALAPPDATA 'Packages') -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -notmatch 'Edge|WebView|Microsoft\.Windows' })) {
::PSHOST                 foreach ($sub in 'AC\INetCache','AC\Temp','LocalState\Cache') {
::PSHOST                     $p = Join-Path $d.FullName $sub
::PSHOST                     if ([IO.Directory]::Exists($p)) { Get-ChildItem -LiteralPath $p -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue }
::PSHOST                 }
::PSHOST             }
::PSHOST             return 0
::PSHOST         }
::PSHOST         'CLEAN_NPM' {
::PSHOST             if (-not (Get-Command npm -CommandType Application -ErrorAction SilentlyContinue)) { return 0 }
::PSHOST             $cache = ([string](npm config get cache 2>$null | Select-Object -First 1)).Trim()
::PSHOST             if ($cache -and [IO.Path]::IsPathRooted($cache) -and (Test-Path -LiteralPath $cache -PathType Container)) {
::PSHOST                 foreach ($n in '_cacache','_npx','_logs') { $d = Join-Path $cache $n; if (Test-Path -LiteralPath $d -PathType Container) { Remove-Item -LiteralPath $d -Recurse -Force -ErrorAction SilentlyContinue } }
::PSHOST             }
::PSHOST             return 0
::PSHOST         }
::PSHOST         'CLEAN_STOP' { return (& $sbCleanStop (Join-Path $dir 'services.txt')) }
::PSHOST         'CLEAN_START' { return (& $sbCleanStart (Join-Path $dir 'services.txt')) }
::PSHOST         'CLEAN_MANAGER' { return (& $sbCleanMgr) }
::PSHOST         default { return 1 }
::PSHOST     }
::PSHOST }
::PSHOST 
::PSHOST function Start-AsyncJob([string]$jobName, [string]$action, [hashtable]$v) {
::PSHOST     $ps = [powershell]::Create()
::PSHOST     if ($action -in 'NETSH_TCP','AIO_NIC_CHAIN') {
::PSHOST         if (-not $script:netSpace) { $script:netSpace = [runspacefactory]::CreateRunspace($iss); $script:netSpace.Open() }
::PSHOST         $ps.Runspace = $script:netSpace
::PSHOST     } else { $ps.RunspacePool = $pool }
::PSHOST     switch ($action) {
::PSHOST         'MEM_PROFILE' { [void]$ps.AddScript($sbMemProfile.ToString()).AddArgument($v['PROFIL_POWER']).AddArgument($env:WINOPT_FTH_BACKUP).AddArgument($v['RAM_GB']) }
::PSHOST         'RESV_STORAGE' { [void]$ps.AddScript($sbResvStorage.ToString()).AddArgument($shared) }
::PSHOST         'AIO_NIC_CHAIN' {
::PSHOST             [void]$ps.AddScript({
::PSHOST                 param($srcPath, $power, $usage, $sh)
::PSHOST                 $ErrorActionPreference = 'SilentlyContinue'
::PSHOST                 try {
::PSHOST                 if (-not $sh.StrDlEvent.Wait(180000)) { return 1 }
::PSHOST                 $env:WINOPT_NIC_POWER = $power
::PSHOST                 $env:WINOPT_NIC_USAGE = $usage
::PSHOST                 $nicRc = 0
::PSHOST                 try {
::PSHOST                     $c = @(foreach($line in [IO.File]::ReadAllLines($srcPath)){if($line.StartsWith('::NICPS ')){$line.Substring(8)}})
::PSHOST                     if ($c.Count -and $c[-1] -eq 'exit 0') {
::PSHOST                         $src = ($c -join [Environment]::NewLine) -replace '(?m)\bexit\s+(\d+)\b', 'return $1'
::PSHOST                         $r = & ([scriptblock]::Create($src))
::PSHOST                         $nicRc = [int](@($r)[-1])
::PSHOST                     } else { $nicRc = 1 }
::PSHOST                 } catch { $nicRc = 1 }
::PSHOST                 $links = @(Get-NetAdapter -ErrorAction Stop | Where-Object { $_.Status -eq 'Up' -and $_.Virtual -eq $false })
::PSHOST                 foreach ($link in $links) {
::PSHOST                     $name = [WildcardPattern]::Escape($link.Name)
::PSHOST                     try {
::PSHOST                         $bindings = @(Get-NetAdapterBinding -Name $name -ComponentID 'ms_lldp','ms_implat' -ErrorAction Stop)
::PSHOST                         foreach ($binding in $bindings) {
::PSHOST                             $enable = $binding.ComponentID -eq 'ms_lldp' -and $usage -ne '0'
::PSHOST                             if ($binding.Enabled -eq $enable) { continue }
::PSHOST                             if ($enable) { $binding | Enable-NetAdapterBinding -ErrorAction Stop }
::PSHOST                             else { $binding | Disable-NetAdapterBinding -ErrorAction Stop }
::PSHOST                             $after = Get-NetAdapterBinding -Name $name -ComponentID $binding.ComponentID -ErrorAction Stop
::PSHOST                             if ($after.Enabled -ne $enable) { $nicRc = 1 }
::PSHOST                         }
::PSHOST                     } catch { $nicRc = 1 }
::PSHOST                 }
::PSHOST                 & ipconfig.exe /flushdns *> $null
::PSHOST                 & nbtstat.exe -R *> $null
::PSHOST                 & nbtstat.exe -RR *> $null
::PSHOST                 return $nicRc
::PSHOST                 } catch { return 1 }
::PSHOST             }, $true).AddArgument($env:WINOPT_SELF_BACKUP_SOURCE).AddArgument($v['PROFIL_POWER']).AddArgument($v['PROFIL_USAGE']).AddArgument($shared)
::PSHOST         }
::PSHOST         'AIO_STR_FILE' {
::PSHOST             $shared.StrDlEvent.Reset()
::PSHOST             [void]$ps.AddScript({
::PSHOST                 param($srcDir, $baseUrl, $sdir, $exe, $sh)
::PSHOST                 $ErrorActionPreference = 'Stop'
::PSHOST                 try {
::PSHOST                     if (-not (Test-Path -LiteralPath $sdir)) { New-Item -ItemType Directory -Path $sdir -Force | Out-Null }
::PSHOST                     $oldDir = Join-Path $env:ProgramFiles 'OptimizerAllInOne'
::PSHOST                     if (-not (Test-Path -LiteralPath $exe) -and (Test-Path -LiteralPath (Join-Path $oldDir 'SetTimerResolution.exe'))) {
::PSHOST                         Move-Item -LiteralPath (Join-Path $oldDir 'SetTimerResolution.exe') -Destination $exe -Force -EA SilentlyContinue
::PSHOST                     }
::PSHOST                     if ((Test-Path -LiteralPath $exe) -and (Get-Item -LiteralPath $exe).Length -lt 10000) { Remove-Item -LiteralPath $exe -Force -EA SilentlyContinue }
::PSHOST                     if (-not (Test-Path -LiteralPath $exe)) {
::PSHOST                         $tmp = $exe + '.download'
::PSHOST                         $localSrc = Join-Path $srcDir 'Tools\Timer & Interrupt\SetTimerResolution.exe'
::PSHOST                         $have = $false
::PSHOST                         if ([IO.File]::Exists($localSrc)) { Copy-Item -LiteralPath $localSrc -Destination $tmp -Force; $have = $true }
::PSHOST                         if (-not $have) {
::PSHOST                             $url = $baseUrl + '/Tools/Timer%20%26%20Interrupt/SetTimerResolution.exe'
::PSHOST                             [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
::PSHOST                             $req = [Net.HttpWebRequest]::Create($url)
::PSHOST                             $req.Timeout = 20000; $req.ReadWriteTimeout = 20000; $req.AllowAutoRedirect = $true
::PSHOST                             $resp = $req.GetResponse(); $in = $null; $out = $null
::PSHOST                             try {
::PSHOST                                 $in = $resp.GetResponseStream()
::PSHOST                                 $out = [IO.File]::Create($tmp)
::PSHOST                                 $in.CopyTo($out)
::PSHOST                             } finally {
::PSHOST                                 if ($out) { $out.Dispose() }
::PSHOST                                 if ($in) { $in.Dispose() }
::PSHOST                                 $resp.Close()
::PSHOST                             }
::PSHOST                         }
::PSHOST                         $b = [IO.File]::ReadAllBytes($tmp)
::PSHOST                         if ($b.Length -lt 10000 -or $b[0] -ne 77 -or $b[1] -ne 90) { Remove-Item -LiteralPath $tmp -Force -EA SilentlyContinue; return 1 }
::PSHOST                         $o = [BitConverter]::ToInt32($b, 60)
::PSHOST                         if ($o -lt 64 -or $o + 4 -gt $b.Length -or $b[$o] -ne 80 -or $b[$o+1] -ne 69 -or $b[$o+2] -ne 0 -or $b[$o+3] -ne 0) { Remove-Item -LiteralPath $tmp -Force -EA SilentlyContinue; return 1 }
::PSHOST                         Move-Item -LiteralPath $tmp -Destination $exe -Force
::PSHOST                     }
::PSHOST                     return 0
::PSHOST                 } catch { return 1 } finally { $sh.StrDlEvent.Set() }
::PSHOST             }).AddArgument($env:WINOPT_SOURCE_DIR).AddArgument($env:WINOPT_RELEASE_BASE_URL).AddArgument($v['STR_DIR']).AddArgument($v['STR_EXE']).AddArgument($shared)
::PSHOST         }
::PSHOST         'TRIM_VOLUMES' {
::PSHOST             [void]$ps.AddScript({
::PSHOST                 param($srcPath)
::PSHOST                 & fsutil behavior set disabledeletenotify 0 *> $null
::PSHOST                 & fsutil behavior set disabledeletenotify refs 0 *> $null
::PSHOST                 $c = @(foreach($line in [IO.File]::ReadAllLines($srcPath)){if($line.StartsWith('::TRIMPS ')){$line.Substring(9)}})
::PSHOST                 if (-not $c.Count -or $c[-1] -ne 'exit 0') { return 1 }
::PSHOST                 $src = ($c -join [Environment]::NewLine) -replace '(?m)\bexit\s+(\d+)\b', 'return $1'
::PSHOST                 $rc = & ([scriptblock]::Create($src))
::PSHOST                 return [int](@($rc)[-1])
::PSHOST             }).AddArgument($env:WINOPT_SELF_BACKUP_SOURCE)
::PSHOST         }
::PSHOST         'MSI_PROFILE' {
::PSHOST             [void]$ps.AddScript($sbMsi.ToString()).AddArgument($v['ARG1']).AddArgument($v['ARG2'])
::PSHOST         }
::PSHOST         'AIO_HOSTS' {
::PSHOST             $shared.HostsEvent.Reset(); $shared.HostsRc = 1
::PSHOST             [void]$ps.AddScript({
::PSHOST                 param($sbHStr, $h, $bdir, $sh)
::PSHOST                 try { $sh.HostsRc = & ([scriptblock]::Create($sbHStr)) $h $bdir }
::PSHOST                 finally { $sh.HostsEvent.Set() }
::PSHOST                 return 0
::PSHOST             }).AddArgument($sbHosts.ToString()).AddArgument($v['HOSTS']).AddArgument($env:WINOPT_BACKUP_DIR).AddArgument($shared)
::PSHOST         }
::PSHOST         'NETSH_TCP' { [void]$ps.AddScript($sbTcp.ToString(), $true).AddArgument((Get-Payload 'TCPPS')).AddArgument($v['PROFIL_POWER']).AddArgument($v['PROFIL_USAGE']).AddArgument($v['IS_NORMAL_ECO_LAPTOP']).AddArgument($false) }
::PSHOST         'RECALL_OFF' { [void]$ps.AddScript($sbRecallOff.ToString()).AddArgument($shared) }
::PSHOST         'CLEAN_STOP' { [void]$ps.AddScript($sbCleanStop.ToString()).AddArgument((Join-Path $dir 'services.txt')) }
::PSHOST         'CLEAN_START' { [void]$ps.AddScript($sbCleanStart.ToString()).AddArgument((Join-Path $dir 'services.txt')) }
::PSHOST         'CLEAN_MANAGER' { [void]$ps.AddScript($sbCleanMgr.ToString()) }
::PSHOST         'TIMER_PS' {
::PSHOST             $set = @{}
::PSHOST             foreach ($k in 'WINOPT_TIMER_MODE','STR_RES','STR_DIR','STR_EXE','STR_STARTUP_LNK','STR_DEFER_TIMER') { $set[$k] = $v[$k] }
::PSHOST             [void]$ps.AddScript({
::PSHOST                 param($code, $set)
::PSHOST                 foreach ($k in $set.Keys) { [Environment]::SetEnvironmentVariable($k, $set[$k]) }
::PSHOST                 try { $r = @(& ([scriptblock]::Create($code))); if ($r.Count) { return [int]$r[-1] }; return 0 }
::PSHOST                 catch { return 7 } finally { foreach ($k in $set.Keys) { [Environment]::SetEnvironmentVariable($k, $null) } }
::PSHOST             }).AddArgument(((Get-Payload 'TIMERPS') -replace '(?m)\bexit\s+([^\r\n};]+)', 'return $1')).AddArgument($set)
::PSHOST         }
::PSHOST         default { $ps.Dispose(); return 1 }
::PSHOST     }
::PSHOST     if ($jobs.ContainsKey($jobName)) {
::PSHOST         $old = $jobs[$jobName]
::PSHOST         try { if ($old.Handle.IsCompleted) { [void]$old.PS.EndInvoke($old.Handle) } } catch {}
::PSHOST         try { $old.PS.Dispose() } catch {}
::PSHOST     }
::PSHOST     $jobs[$jobName] = @{ PS = $ps; Handle = $ps.BeginInvoke() }
::PSHOST     return 0
::PSHOST }
::PSHOST 
::PSHOST # Own process on purpose: a collection in this host would delay the measured sleeps.
::PSHOST function Start-TimerPrep {
::PSHOST     if ($script:timerPrep) { return 0 }
::PSHOST     $goName = 'Local\winopt_timer_' + $id
::PSHOST     $script:timerGo = New-Object Threading.EventWaitHandle($false, [Threading.EventResetMode]::ManualReset, $goName)
::PSHOST     $si = New-Object Diagnostics.ProcessStartInfo
::PSHOST     $si.FileName = Join-Path $PSHOME 'powershell.exe'
::PSHOST     $si.Arguments = '-NoProfile -Command "$c=@([IO.File]::ReadAllLines($env:WINOPT_TIMER_SOURCE)|Where-Object{$_.StartsWith(''::TIMERPS '')}|ForEach-Object{$_.Substring(10)});if($c.Count-lt 20){exit 7};& ([scriptblock]::Create($c-join[Environment]::NewLine))"'
::PSHOST     $si.UseShellExecute = $false; $si.RedirectStandardOutput = $true
::PSHOST     $si.EnvironmentVariables['WINOPT_TIMER_SOURCE'] = $env:WINOPT_SELF_BACKUP_SOURCE
::PSHOST     $si.EnvironmentVariables['WINOPT_TIMER_MODE'] = 'direct'
::PSHOST     $si.EnvironmentVariables['WINOPT_TIMER_GO'] = $goName
::PSHOST     $script:timerPrep = [Diagnostics.Process]::Start($si)
::PSHOST     return 0
::PSHOST }
::PSHOST function Invoke-TimerPrep {
::PSHOST     if (-not $script:timerPrep) { return 1 }
::PSHOST     $p = $script:timerPrep; $script:timerPrep = $null
::PSHOST     try {
::PSHOST         $text = $p.StandardOutput.ReadToEndAsync()
::PSHOST         [void]$script:timerGo.Set()
::PSHOST         if (-not $p.WaitForExit(60000)) { $p.Kill(); return 1 }
::PSHOST         [IO.File]::WriteAllText($outFile, $text.Result, [Text.Encoding]::ASCII)
::PSHOST         return $p.ExitCode
::PSHOST     } finally { $p.Dispose(); $script:timerGo.Dispose() }
::PSHOST }
::PSHOST 
::PSHOST function Read-Request {
::PSHOST     $v = @{}
::PSHOST     if ([IO.File]::Exists($reqFile)) {
::PSHOST         foreach ($line in [IO.File]::ReadAllLines($reqFile, [Console]::OutputEncoding)) {
::PSHOST             $eq = $line.IndexOf('=')
::PSHOST             if ($eq -gt 0) { $v[$line.Substring(0, $eq)] = $line.Substring($eq + 1) }
::PSHOST         }
::PSHOST     }
::PSHOST     return $v
::PSHOST }
::PSHOST 
::PSHOST if ($env:WINOPT_PS_ONCE) {
::PSHOST     try { $v = Read-Request; $rc = [int]@(Invoke-Action $v['ACTION'] $v)[-1] } catch { $rc = 1 }
::PSHOST     exit $rc
::PSHOST }
::PSHOST 
::PSHOST function New-Pipe { return (New-Object IO.Pipes.NamedPipeServerStream($pipeName, [IO.Pipes.PipeDirection]::Out, 4, [IO.Pipes.PipeTransmissionMode]::Byte, [IO.Pipes.PipeOptions]::Asynchronous)) }
::PSHOST $cur = New-Pipe
::PSHOST [IO.File]::WriteAllText($readyFile, '1', [Text.Encoding]::ASCII)
::PSHOST $jNat = [powershell]::Create(); $jNat.RunspacePool = $pool
::PSHOST [void]$jNat.AddScript($sbNative.ToString())
::PSHOST $hNat = $jNat.BeginInvoke()
::PSHOST try { Start-Warm } catch {}
::PSHOST while ($true) {
::PSHOST     $link = $cur.BeginWaitForConnection($null, $null)
::PSHOST     $cur.EndWaitForConnection($link)
::PSHOST     $next = New-Pipe
::PSHOST     $v = Read-Request
::PSHOST     $op = $v['OP']; $rc = 0
::PSHOST     if ($op -eq 'QUIT') {
::PSHOST         $sw = New-Object IO.StreamWriter($cur, [Text.Encoding]::ASCII, 1024, $true)
::PSHOST         $sw.WriteLine('0'); $sw.Flush(); $cur.WaitForPipeDrain(); $sw.Dispose(); $cur.Dispose(); $next.Dispose()
::PSHOST         break
::PSHOST     }
::PSHOST     try {
::PSHOST         if ($op -eq 'EXEC') { $rc = Invoke-Action $v['ACTION'] $v }
::PSHOST         elseif ($op -eq 'ASYNC') { $rc = Start-AsyncJob $v['JOB'] $v['ACTION'] $v }
::PSHOST         elseif ($op -eq 'AWAIT') {
::PSHOST             $jn = $v['JOB']
::PSHOST             if ($jobs.ContainsKey($jn)) {
::PSHOST                 $j = $jobs[$jn]; $jobs.Remove($jn)
::PSHOST                 $res = @()
::PSHOST                 try { $res = @($j.PS.EndInvoke($j.Handle)) } finally { $j.PS.Dispose() }
::PSHOST                 $rc = if ($res.Count) { [int]$res[-1] } else { 1 }
::PSHOST             } else { $rc = 1 }
::PSHOST         } else { $rc = 1 }
::PSHOST     } catch { $rc = 1 }
::PSHOST     $sw = New-Object IO.StreamWriter($cur, [Text.Encoding]::ASCII, 1024, $true)
::PSHOST     $sw.WriteLine([string]$rc); $sw.Flush(); $cur.WaitForPipeDrain(); $sw.Dispose(); $cur.Dispose()
::PSHOST     $cur = $next
::PSHOST }
::PSHOST if ($script:timerPrep) { try { $script:timerPrep.Kill() } catch {} }
::PSHOST try { $jNat.Dispose() } catch {}
::PSHOST foreach ($k in @($jobs.Keys)) { try { $jobs[$k].PS.Dispose() } catch {} }
::PSHOST try { $pool.Close(); $pool.Dispose() } catch {}
::PSHOST #PSHOST_END

