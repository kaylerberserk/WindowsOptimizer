@echo off
setlocal EnableExtensions DisableDelayedExpansion
if not defined WINOPT_SOURCE_DIR set "WINOPT_SOURCE_DIR=%~dp0"
if not defined WINOPT_RELEASE_BASE_URL set "WINOPT_RELEASE_BASE_URL=https://raw.githubusercontent.com/kaylerberserk/WindowsOptimizer/a6792029bf48379e003b44f519b52c9c0107d16e"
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

title Windows Optimizer

for /f %%a in ('"prompt $E ^& echo on & for %%b in (1) do rem"') do set "ESC=%%a"

if not defined ESC (
    for /f "delims=" %%a in ('powershell -NoProfile -Command "$([char]27)"') do set "ESC=%%a"
)

if not defined ESC set "ESC="

if not "%ESC%"=="" (
    set "COLOR_GREEN=%ESC%[92m" & set "COLOR_YELLOW=%ESC%[38;2;255;184;64m" & set "COLOR_RED=%ESC%[91m"
    set "COLOR_CYAN=%ESC%[96m"  & set "COLOR_WHITE=%ESC%[97m"  & set "COLOR_BLUE=%ESC%[38;2;120;175;220m"
    set "COLOR_MAGENTA=%ESC%[95m" & set "COLOR_RESET=%ESC%[0m" & set "STYLE_BOLD=%ESC%[1m"
    set "STYLE_GRIS=%ESC%[38;2;177;187;198m" & set "STYLE_TITRE=%ESC%[1;97;48;2;24;64;93m" & set "STYLE_TOUCHE=%ESC%[1;96m"
) else (
    set "COLOR_GREEN=" & set "COLOR_YELLOW=" & set "COLOR_RED="
    set "COLOR_CYAN="  & set "COLOR_WHITE="  & set "COLOR_BLUE="
    set "COLOR_MAGENTA=" & set "COLOR_RESET=" & set "STYLE_BOLD="
    set "STYLE_GRIS=" & set "STYLE_TITRE=" & set "STYLE_TOUCHE="
)

for %%A in ("EA=e" "EG=e" "EX=e" "AG=a" "AX=a" "CC=c" "IX=i" "OX=o" "UX=u" "EM=E" "EN=E" "AM=A") do set %%A

set "HAS_INTERNET=0"
set "PROFIL_USAGE=0"
set "PROFIL_POWER=0"
set "IS_GAMING_ECO=0"
set "IS_NORMAL_ECO_LAPTOP=0"
set "DETECTE_PORTABLE=0"
set "HAS_NVIDIA=0"
set "DESACTIVER_ANIMATIONS=0"
set "DESACTIVER_IA=0"
set "AIO_MODE=0"
set "STEP_ERRORS=0"

set "WINOPT_QUERY_GPU_CLASS=reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}" /f "" /k 2^>nul ^| findstr /r "\\[0-9][0-9][0-9][0-9]$""
set "WINOPT_QUERY_PCIE_CLASS=reg query "HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e97d-e325-11ce-bfc1-08002be10318}" /f "" /k 2^>nul ^| findstr /r "\\[0-9][0-9][0-9][0-9]$""

set "HW_OS=Detection..."
set "HW_RAM=Detection..."




call :SCREEN_HEADER " WINDOWS OPTIMIZER"

set /a "LOAD_TOTAL=5"
set /a "LOAD_STEP=0"

set /a "LOAD_STEP+=1"
call :PROGRESS_BAR %LOAD_STEP% %LOAD_TOTAL% "Droits administrateur"
whoami /groups 2>nul | findstr /c:"S-1-16-12288" /c:"S-1-16-16384" >nul 2>&1
if !errorlevel! NEQ 0 (
    echo.
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Le script n'est pas ex%EA%cut%EA% avec une %EA%l%EA%vation suffisante.%COLOR_RESET%
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%V%EA%rifiez que l'UAC est active et r%EA%ex%EA%cutez en tant qu'administrateur.%COLOR_RESET%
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
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% Impossible de sauvegarder All in One.cmd avant ex%EA%cution.
    pause
    exit /b 1
)

set /a "LOAD_STEP+=1"
call :PROGRESS_BAR %LOAD_STEP% %LOAD_TOTAL% "Sauvegarde du script"

set /a "LOAD_STEP+=1"
call :PROGRESS_BAR %LOAD_STEP% %LOAD_TOTAL% "Internet"
if defined WINOPT_PS_PIPE (set "HAS_INTERNET=pending") else call :REFRESH_INTERNET_STATUS

set /a "LOAD_STEP+=1"
call :PROGRESS_BAR %LOAD_STEP% %LOAD_TOTAL% "Analyse de votre PC"
call :DETECT_HARDWARE

set /a "LOAD_STEP+=1"
call :PROGRESS_BAR %LOAD_STEP% %LOAD_TOTAL% "Menu"
set "LOAD_STEP="
set "LOAD_TOTAL="

goto :MENU_PRINCIPAL

:TOUT_OPTIMISER
setlocal
set "AIO_TOUCHES="
set "AIO_EDITION="
if defined AIO_SAVED if defined AIO_PREFS goto :AIO_PRET

:AIO_QUESTIONS
if defined AIO_EDITION (
    call :DEMANDER_USAGE "TOUT OPTIMISER  /  MODIFIER L'USAGE"
) else (
    call :DEMANDER_USAGE "TOUT OPTIMISER  /  %EM%TAPE 1 SUR 2"
)
if !errorlevel! NEQ 0 (
    if defined AIO_EDITION goto :AIO_PRET
    goto :AIO_ANNULER
)
if not defined AIO_EXTRAS set "AIO_EXTRAS=C"
if not defined AIO_ALLURE (
    set "AIO_ALLURE=A"
    if !RAM_GB! GTR 0 if !RAM_GB! LEQ 8 set "AIO_ALLURE=B"
)
if not defined AIO_SECURITE set "AIO_SECURITE=A"
if not defined AIO_VALORANT set "AIO_VALORANT=A"
if not defined AIO_NVME set "AIO_NVME=A"
goto :AIO_PRET

:AIO_EXTRAS_CHOIX
call :AIO_QUESTION 2
echo   %STYLE_BOLD%%COLOR_WHITE%Que voulez-vous retirer ?%COLOR_RESET%
echo   %STYLE_GRIS%L'IA comprend Copilot, Recall et les fonctions IA d'Edge et Chrome.%COLOR_RESET%
echo.
set "AIO_CONSEIL=!AIO_EXTRAS!"
set "AIO_CONSEIL_TEXTE=votre choix actuel"
call :REPONSE A "IA, widgets et applis" "Coupe les widgets et retire ces applis si elles sont install%EA%es."
call :AIO_LISTE_APPLIS
echo       %STYLE_GRIS%Edge et Chrome ferm%EA%s, vous ne recevrez plus de notifications.%COLOR_RESET%
echo.
call :REPONSE B "L'IA uniquement" "Conserve les widgets et les autres applis."
echo.
call :REPONSE C "Ne rien retirer" "En cas de doute, choisissez cette option."
echo.
echo   %COLOR_YELLOW%Attention - Avec A ou B, les captures de Recall seront effac%EA%es.%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[M]%COLOR_RESET% Retour
echo.
call :AZCHOICE ABCM "Extras [A/B/C/M] : "
set "AIO_REP=!errorlevel!"
if !AIO_REP! GEQ 4 goto :AIO_PRET
for /f "tokens=%AIO_REP%" %%A in ("A B C") do set "AIO_EXTRAS=%%A"
goto :AIO_PRET

:AIO_APPARENCE
call :AIO_QUESTION 3
echo   %STYLE_BOLD%%COLOR_WHITE%Comment les fen%EX%tres doivent-elles s'ouvrir ?%COLOR_RESET%
echo.
set "AIO_CONSEIL=!AIO_ALLURE!"
set "AIO_CONSEIL_TEXTE=votre choix actuel"
if not defined AIO_ALLURE (
    set "AIO_CONSEIL_TEXTE=conseill%EA% pour ce PC"
    set "AIO_CONSEIL=A"
    if !RAM_GB! GTR 0 if !RAM_GB! LEQ 8 set "AIO_CONSEIL=B"
)
call :REPONSE A "Avec animations" "Transitions et effets de transparence de Windows."
echo.
call :REPONSE B "Sans animations" "Ouverture directe des fen%EX%tres, sans transparence."
echo.
echo   %STYLE_TOUCHE%[M]%COLOR_RESET% Retour
echo.
call :AZCHOICE ABM "Apparence [A/B/M] : "
set "AIO_REP=!errorlevel!"
if !AIO_REP! GEQ 3 goto :AIO_PRET
if !AIO_REP! EQU 2 set "AIO_ALLURE=B"
if !AIO_REP! EQU 1 set "AIO_ALLURE=A"
goto :AIO_PRET

:AIO_SECURITE_CHOIX
call :AIO_QUESTION 4
echo   %STYLE_BOLD%%COLOR_WHITE%Que faire des protections de Windows ?%COLOR_RESET%
echo   %STYLE_GRIS%Les r%EA%duire peut donner un peu de vitesse. Le gain d%EA%pend du PC.%COLOR_RESET%
echo.
set "AIO_CONSEIL=!AIO_SECURITE!"
set "AIO_CONSEIL_TEXTE=votre choix actuel"
if not defined AIO_SECURITE (
    set "AIO_CONSEIL=A"
    set "AIO_CONSEIL_TEXTE=conseill%EA%"
)
if "!AIO_SECU_AVANT!"=="A" (
    call :REPONSE A "Ne rien changer" "L'antivirus et les autres protections restent comme ils sont."
) else (
    call :REPONSE A "Remettre les protections normales" "Annule la r%EA%duction faite par le script, antivirus compris."
)
echo.
call :REPONSE B "R%EA%duire, mais garder l'antivirus" "Processeur moins prot%EA%g%EA%, analyses de Defender plus discr%EG%tes."
echo       %STYLE_GRIS%Garde ce que demandent les anti-triche r%EA%cents.%COLOR_RESET%
echo.
call :REPONSE C "R%EA%duire et couper l'antivirus Defender" "Seulement si un autre antivirus prot%EG%ge d%EA%j%AG% ce PC."
if defined HW_AV_TIERS (
    echo       %COLOR_GREEN%Antivirus tiers actif d%EA%tect%EA% : !HW_AV_TIERS!.%COLOR_RESET%
) else (
    echo       %COLOR_RED%Aucun autre antivirus actif d%EA%tect%EA% : ce PC resterait sans antivirus.%COLOR_RESET%
)
echo.
echo   %COLOR_YELLOW%Attention - B et C exposent davantage le PC. Pour revenir en arri%EG%re, choisissez A.%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[M]%COLOR_RESET% Retour
echo.
call :AZCHOICE ABCM "Protection [A/B/C/M] : "
set "AIO_REP=!errorlevel!"
if !AIO_REP! GEQ 4 goto :AIO_PRET
for /f "tokens=%AIO_REP%" %%A in ("A B C") do set "AIO_SECURITE=%%A"
goto :AIO_PRET

:AIO_JEU
call :AIO_QUESTION 5
echo   %STYLE_BOLD%%COLOR_WHITE%Valorant est install%EA%. Que faire de ses graphismes ?%COLOR_RESET%
echo.
set "AIO_CONSEIL=!AIO_VALORANT!"
set "AIO_CONSEIL_TEXTE=votre choix actuel"
call :REPONSE A "Garder mes r%EA%glages" "Rien ne change dans le jeu."
echo.
call :REPONSE B "Viser le maximum d'images par seconde" "Plein %EA%cran, qualit%EA% minimale. R%EA%solution gard%EA%e, profil sauvegard%EA%."
echo.
echo   %STYLE_TOUCHE%[M]%COLOR_RESET% %COLOR_WHITE%Retour%COLOR_RESET%
echo.
call :AZCHOICE ABM "Valorant [A/B/M] : "
set "AIO_REP=!errorlevel!"
if !AIO_REP! GEQ 3 goto :AIO_PRET
if !AIO_REP! EQU 2 set "AIO_VALORANT=B"
if !AIO_REP! EQU 1 set "AIO_VALORANT=A"
goto :AIO_PRET

:AIO_LISTE_APPLIS
if not defined HW_APPLIS (
    echo       %STYLE_GRIS%Liste indisponible. Choisissez B ou C pour garder vos applis.%COLOR_RESET%
    exit /b 0
)
echo       %STYLE_GRIS%Applis : !HW_APPLIS!%COLOR_RESET%
if defined HW_APPLIS_SUITE echo                %STYLE_GRIS%!HW_APPLIS_SUITE!%COLOR_RESET%
if defined HW_APPLIS_FIN echo                %STYLE_GRIS%!HW_APPLIS_FIN!%COLOR_RESET%
exit /b 0

:AIO_QUESTION
call :SCREEN_HEADER " TOUT OPTIMISER  /  MODIFIER UN CHOIX"
exit /b 0

:AIO_ANNULER
endlocal
goto :MENU_PRINCIPAL

:DEMANDER_USAGE
call :SCREEN_HEADER " %~1"
echo   %STYLE_BOLD%%COLOR_WHITE%%AM% quoi sert surtout ce PC ?%COLOR_RESET%
echo.
set "AIO_CONSEIL=!HW_CONSEIL!"
set "AIO_CONSEIL_TEXTE=conseill%EA% pour ce PC"
if defined AIO_TOUCHES (
    set "AIO_CONSEIL_TEXTE=votre choix actuel"
    call :USAGE_LETTRE
)
call :REPONSE A "Jeux  /  Performance" "Priorit%EA% %AG% la r%EA%activit%EA%. Le PC peut chauffer et faire plus de bruit."
echo.
call :REPONSE B "Jeux  /  %EM%quilibre" "R%EA%glages de jeu avec les %EA%conomies d'%EA%nergie de Windows."
echo.
call :REPONSE C "Internet, films et bureautique" "Mode %EA%quilibr%EA% pour limiter la consommation et le bruit."
echo.
call :REPONSE D "Montage vid%EA%o et cr%EA%ation 3D" "Mode performance sans les r%EA%glages propres aux jeux."
echo.
if not defined AIO_TOUCHES if defined HW_RAISON (
    echo   %STYLE_GRIS%D%EA%tection : !HW_RAISON!.%COLOR_RESET%
    echo.
)
echo   %STYLE_TOUCHE%[M]%COLOR_RESET% %COLOR_WHITE%Annuler%COLOR_RESET%
echo.
call :AZCHOICE ABCDM "Usage [A/B/C/D/M] : "
set "AIO_REP=!errorlevel!"
if !AIO_REP! GEQ 5 exit /b 1
for /f "tokens=%AIO_REP%" %%U in ("A B C D") do call :USAGE_PROFIL %%U
call :INIT_PROFILS
exit /b 0

:USAGE_LETTRE
set "AIO_CONSEIL=A"
if "!PROFIL_USAGE!!PROFIL_POWER!"=="01" set "AIO_CONSEIL=B"
if "!PROFIL_USAGE!!PROFIL_POWER!"=="11" set "AIO_CONSEIL=C"
if "!PROFIL_USAGE!!PROFIL_POWER!"=="10" set "AIO_CONSEIL=D"
exit /b 0

:REPONSE
set "REPONSE_NOTE="
if "%~1"=="!AIO_CONSEIL!" set "REPONSE_NOTE=   %COLOR_GREEN%[!AIO_CONSEIL_TEXTE!]"
echo   %STYLE_TOUCHE%[%~1]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%%~2%COLOR_RESET%!REPONSE_NOTE!%COLOR_RESET%
echo       %STYLE_GRIS%%~3%COLOR_RESET%
set "REPONSE_NOTE="
exit /b 0

:AIO_CHOIX_LISTE
set "AIO_T1=      "
set "AIO_T2=      "
set "AIO_T3=      "
set "AIO_T4=      "
set "AIO_T5=      "
set "AIO_T6=      "
if "%~1"=="1" (
    set "AIO_T1=  %STYLE_TOUCHE%[U]%COLOR_RESET% "
    set "AIO_T2=  %STYLE_TOUCHE%[I]%COLOR_RESET% "
    set "AIO_T3=  %STYLE_TOUCHE%[F]%COLOR_RESET% "
    set "AIO_T4=  %STYLE_TOUCHE%[S]%COLOR_RESET% "
    set "AIO_T5=  %STYLE_TOUCHE%[V]%COLOR_RESET% "
    set "AIO_T6=  %STYLE_TOUCHE%[N]%COLOR_RESET% "
)
set "AIO_TOUCHES=OUIF"
echo !AIO_T1!Usage            %COLOR_WHITE%!AIO_USAGE_NAME!%COLOR_RESET%
set "AIO_LIGNE=Tout garder"
if "!AIO_EXTRAS!"=="B" set "AIO_LIGNE=IA de Windows, d'Edge et de Chrome retir%EA%e"
if "!AIO_EXTRAS!"=="A" set "AIO_LIGNE=IA, widgets et applis inutiles retir%EA%s"
echo !AIO_T2!IA et applis     %COLOR_WHITE%!AIO_LIGNE!%COLOR_RESET%
if "%~1"=="1" if "!AIO_EXTRAS!"=="A" call :AIO_LISTE_APPLIS
if "%~1"=="1" if not "!AIO_EXTRAS!"=="C" echo       %COLOR_YELLOW%Les captures de Recall seront effac%EA%es.%COLOR_RESET%
set "AIO_LIGNE=Avec animations"
if "!AIO_ALLURE!"=="B" set "AIO_LIGNE=Sans animations, plus direct"
echo !AIO_T3!Fen%EX%tres         %COLOR_WHITE%!AIO_LIGNE!%COLOR_RESET%
if not "!PROFIL_USAGE!!PROFIL_POWER!"=="11" (
    set "AIO_TOUCHES=!AIO_TOUCHES!S"
    set "AIO_LIGNE=%COLOR_WHITE%Protections inchang%EA%es%COLOR_RESET%"
    if not "!AIO_SECU_AVANT!"=="A" set "AIO_LIGNE=%COLOR_WHITE%Protections normales remises%COLOR_RESET%"
    if "!AIO_SECURITE!"=="B" set "AIO_LIGNE=%COLOR_YELLOW%Protections r%EA%duites, antivirus gard%EA%%COLOR_RESET%"
    if "!AIO_SECURITE!"=="C" set "AIO_LIGNE=%COLOR_RED%Protections r%EA%duites, antivirus coup%EA%%COLOR_RESET%"
    echo !AIO_T4!S%EA%curit%EA%         !AIO_LIGNE!
    if "%~1"=="1" if "!AIO_SECURITE!"=="C" if not defined HW_AV_TIERS echo       %COLOR_RED%Attention - Aucun autre antivirus actif d%EA%tect%EA% : PC sans protection.%COLOR_RESET%
)
if "!PROFIL_USAGE!!HW_VALORANT!"=="01" (
    set "AIO_TOUCHES=!AIO_TOUCHES!V"
    set "AIO_LIGNE=Mes graphismes gard%EA%s"
    if "!AIO_VALORANT!"=="B" set "AIO_LIGNE=Maximum d'images par seconde"
    echo !AIO_T5!Valorant         %COLOR_WHITE%!AIO_LIGNE!%COLOR_RESET%
)
if defined HW_NVME if not "!PROFIL_USAGE!!PROFIL_POWER!"=="11" (
    if not "!HW_NVME!"=="bitlocker" (
        set "AIO_TOUCHES=!AIO_TOUCHES!N"
        set "AIO_LIGNE=Mode rapide"
        if "!AIO_NVME!"=="B" (
            set "AIO_LIGNE=Mode normal"
        ) else if not "!HW_NVME!"=="natif" set "AIO_LIGNE=Mode rapide, apr%EG%s le red%EA%marrage"
        echo !AIO_T6!Disque SSD       %COLOR_WHITE%!AIO_LIGNE!%COLOR_RESET%
    )
)
set "AIO_TOUCHES=!AIO_TOUCHES!M"
for %%V in (AIO_T1 AIO_T2 AIO_T3 AIO_T4 AIO_T5 AIO_T6 AIO_LIGNE) do set "%%V="
exit /b 0

:NOMMER_PROFIL
set "AIO_USAGE_NAME=Jeux / Performance"
if "!PROFIL_USAGE!!PROFIL_POWER!"=="01" set "AIO_USAGE_NAME=Jeux / %EM%quilibre"
if "!PROFIL_USAGE!!PROFIL_POWER!"=="11" set "AIO_USAGE_NAME=Internet, films et bureautique"
if "!PROFIL_USAGE!!PROFIL_POWER!"=="10" set "AIO_USAGE_NAME=Montage vid%EA%o et cr%EA%ation 3D"
exit /b 0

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
for %%V in (AIO_SAVED AIO_DATE AIO_PREFS AIO_EXTRAS AIO_ALLURE AIO_VALORANT AIO_SECURITE AIO_NVME HW_NVME HW_CPU HW_CONSEIL HW_RAISON HW_APPLIS HW_APPLIS_SUITE HW_APPLIS_FIN HW_AV_TIERS AIO_TOUCHES) do set "%%V="
set "HW_OS=Windows" & set "HW_GPU=Inconnu" & set "HW_RAM=0" & set "HAS_NVIDIA=0" & set "HW_VALORANT=0"
set "PROFIL_USAGE=1"
set "PROFIL_POWER=1"
set "DETECTE_PORTABLE=0"
set "AIO_SECU_AVANT=A"
if defined WINOPT_STARTUP_HW_FILE if exist "!WINOPT_STARTUP_HW_FILE!" (
    set "WINOPT_HW_FILE=!WINOPT_STARTUP_HW_FILE!"
    set "WINOPT_STARTUP_HW_FILE="
    goto :DETECT_HARDWARE_PARSE
)
set "WINOPT_HW_FILE=%TEMP%\hw_info_%RANDOM%_%RANDOM%.tmp"
set "WINOPT_PS_ARG1=!WINOPT_HW_FILE!"
call :PS_CALL DETECT_HARDWARE
:DETECT_HARDWARE_PARSE
if exist "%WINOPT_HW_FILE%" (
    for /f "usebackq tokens=1* delims=:" %%a in ("%WINOPT_HW_FILE%") do (
        if /i "%%a"=="ACCENTS" for /f "tokens=1-12" %%c in ("%%b") do for %%A in ("EA=%%c" "EG=%%d" "EX=%%e" "AG=%%f" "AX=%%g" "CC=%%h" "IX=%%i" "OX=%%j" "UX=%%k" "EM=%%l" "EN=%%m" "AM=%%n") do set %%A
        if /i "%%a"=="OS" set "HW_OS=%%b"
        if /i "%%a"=="CPU" set "HW_CPU=%%b"
        if /i "%%a"=="GPU" set "HW_GPU=%%b"
        if /i "%%a"=="RAM" set "HW_RAM=%%b"
        if /i "%%a"=="NVIDIA" set "HAS_NVIDIA=%%b"
        if /i "%%a"=="LAPTOP" set "DETECTE_PORTABLE=%%b"
        if /i "%%a"=="RAISON" set "HW_RAISON=%%b"
        if /i "%%a"=="APPLIS" set "HW_APPLIS=%%b"
        if /i "%%a"=="APPLIS2" set "HW_APPLIS_SUITE=%%b"
        if /i "%%a"=="APPLIS3" set "HW_APPLIS_FIN=%%b"
        if /i "%%a"=="VALORANT" set "HW_VALORANT=%%b"
        if /i "%%a"=="CONSEIL" for %%s in (A B C D) do if "%%b"=="%%s" set "HW_CONSEIL=%%s"
        if /i "%%a"=="SAVED" for %%s in (00 01 10 11) do if "%%b"=="%%s" set "AIO_SAVED=%%s"
        if /i "%%a"=="DATE" set "AIO_DATE=%%b"
        if /i "%%a"=="PREFS" set "AIO_PREFS=%%b"
        if /i "%%a"=="NVME" set "HW_NVME=%%b"
        if /i "%%a"=="AVTIERS" set "HW_AV_TIERS=%%b"
    )
    del "%WINOPT_HW_FILE%" >nul 2>&1
)
set "WINOPT_HW_FILE="
if not "!HAS_NVIDIA!"=="1" set "HAS_NVIDIA=0"
set "RAM_GB=0"
for /f "delims=0123456789" %%X in ("x!HW_RAM!") do if "%%X"=="x" set "RAM_GB=!HW_RAM!"
if /i "%HW_OS%"=="Windows" for /f "tokens=2 delims=[]" %%i in ('ver') do set "HW_OS=%%i"
if defined HW_CONSEIL call :USAGE_PROFIL !HW_CONSEIL!
if defined AIO_SAVED (
    set "PROFIL_USAGE=!AIO_SAVED:~0,1!"
    set "PROFIL_POWER=!AIO_SAVED:~1,1!"
)
if defined AIO_PREFS (
    set "AIO_EXTRAS=!AIO_PREFS:~0,1!"
    set "AIO_ALLURE=!AIO_PREFS:~1,1!"
    set "AIO_VALORANT=!AIO_PREFS:~2,1!"
    set "AIO_SECURITE=!AIO_PREFS:~3,1!"
    set "AIO_SECU_AVANT=!AIO_PREFS:~3,1!"
    if "!AIO_PREFS:~4,1!"=="B" set "AIO_NVME=B"
)
exit /b

:USAGE_PROFIL
set "PROFIL_USAGE=0"
set "PROFIL_POWER=0"
if "%~1"=="C" set "PROFIL_USAGE=1"
if "%~1"=="D" set "PROFIL_USAGE=1"
if "%~1"=="B" set "PROFIL_POWER=1"
if "%~1"=="C" set "PROFIL_POWER=1"
exit /b 0

:APPLIQUER_PACING_TCP
if "!PROFIL_USAGE!"=="0" (
    netsh int tcp set global pacingprofile=always >nul 2>&1
) else if "!IS_NORMAL_ECO_LAPTOP!"=="1" (
    netsh int tcp set global pacingprofile=always >nul 2>&1
) else (
    netsh int tcp set global pacingprofile=off >nul 2>&1
)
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

:AFFICHER_RESUME_OPTIMISATION
set "AIO_JOURNAL=%ProgramData%\WindowsOptimizer\Journal.txt"
set "WINOPT_PS_ARG1=!AIO_DIR!"
set "WINOPT_PS_ARG2=!AIO_RUNTIME_LOG!"
call :PS_CALL JOURNAL
set "WINOPT_PS_ARG2="
set "AIO_RUNTIME_LOG="
call :NOMMER_PROFIL
call :SCREEN_HEADER " TOUT OPTIMISER  /  TERMIN%EM%"
if "!AIO_ALERTES!"=="0" (
    echo   %STYLE_BOLD%%COLOR_GREEN%[ OK ] Optimisation termin%EA%e.%COLOR_RESET%
) else (
    echo   %COLOR_YELLOW%Certaines %EA%tapes sont %AG% v%EA%rifier. Voir les alertes ci-dessous.%COLOR_RESET%
)
echo.
echo   %COLOR_BLUE%CE QUI A %EM%T%EM% FAIT%COLOR_RESET%
set "AIO_LIGNE=Espace lib%EA%r%EA% non mesur%EA%"
if "!AIO_CLEAN_RC!"=="0" set "AIO_LIGNE=D%EA%j%AG% propre"
if not "!AIO_CLEAN_RC!"=="0" set "AIO_LIGNE=Nettoyage incomplet"
if defined AIO_LIBERE_TXT set "AIO_LIGNE=!AIO_LIBERE_TXT! lib%EA%r%EA%s"
if defined AIO_LIBERE_TXT if !AIO_LIBERE! GTR 1 set "AIO_LIGNE=!AIO_LIBERE_TXT! lib%EA%r%EA%s (caches, logs, mises %AG% jour)"
echo       Nettoyage        %COLOR_WHITE%!AIO_LIGNE!%COLOR_RESET%
if !AIO_PRECLEAN_RC! GEQ 100 (
    set /a "AIO_ANCIENS=(AIO_PRECLEAN_RC-100)%%1000"
    if !AIO_ANCIENS! EQU 1 echo       Remise %AG% niveau  %COLOR_WHITE%1 ancien r%EA%glage remis %AG% niveau%COLOR_RESET%
    if !AIO_ANCIENS! GTR 1 echo       Remise %AG% niveau  %COLOR_WHITE%!AIO_ANCIENS! anciens r%EA%glages remis %AG% niveau%COLOR_RESET%
)
if defined AIO_NB echo       Windows          %COLOR_WHITE%!AIO_NB! r%EA%glages contr%OX%l%EA%s et enregistr%EA%s%COLOR_RESET%
set "AIO_LIGNE=R%EA%glages de Windows"
if "!PROFIL_USAGE!"=="0" set "AIO_LIGNE=R%EA%gl%EA%e pour jouer"
if "!HAS_NVIDIA!!PROFIL_USAGE!!PROFIL_POWER!"=="100" set "AIO_LIGNE=R%EA%gl%EA%e pour jouer, profil NVIDIA appliqu%EA%"
echo       Carte graphique  %COLOR_WHITE%!AIO_LIGNE!%COLOR_RESET%
set "AIO_LIGNE=%EM%quilibr%EA%e, %EA%conomies d'%EA%nergie actives"
if "!PROFIL_POWER!"=="0" set "AIO_LIGNE=Puissance maximale"
echo       %EM%nergie          %COLOR_WHITE%!AIO_LIGNE!%COLOR_RESET%
if "!AIO_POINT_RC!"=="0" (
    set "AIO_LIGNE=Point de restauration cr%EA%%EA%"
    call :PS_CALL POINT_DATE
    if !errorlevel! EQU 0 for /f "usebackq tokens=1 delims=|" %%D in ("!WINOPT_PS_DIR!\out.txt") do set "AIO_LIGNE=Point de restauration du %%D"
    echo       Retour arri%EG%re   %COLOR_WHITE%!AIO_LIGNE!%COLOR_RESET%
) else if "!AIO_POINT_RC!"=="4" (
    echo       Retour arri%EG%re   %COLOR_YELLOW%Point Windows cr%EA%%EA%, r%EA%glages personnels non sauvegard%EA%s%COLOR_RESET%
) else (
    echo       Retour arri%EG%re   %COLOR_YELLOW%Aucun point de restauration cr%EA%%EA%%COLOR_RESET%
)
echo.
echo   %COLOR_BLUE%VOS CHOIX%COLOR_RESET%
call :AIO_CHOIX_LISTE
set "WINOPT_PS_ARG1="
call :PS_CALL FREE_SPACE
if !errorlevel! EQU 0 (
    set "AIO_PLACE="
    set /p AIO_PLACE=<"!WINOPT_PS_DIR!\out.txt"
    if defined AIO_PLACE if !AIO_PLACE! LSS 15360 call :AIO_ALERTE "Disque presque plein : menu [A] puis [N] fait plus de place."
    set "AIO_PLACE="
)
if "!AIO_WINOLD!"=="1" call :AIO_ALERTE "Ancien Windows (Windows.old) pr%EA%sent : menu [A] puis [N] pour le supprimer."
if not "!AIO_ALERTES!"=="0" (
    echo.
    echo   %COLOR_YELLOW%%AM% V%EM%RIFIER%COLOR_RESET%
    for /l %%L in (1,1,!AIO_ALERTES!) do echo   %COLOR_YELLOW%!AIO_ALERTE_%%L!%COLOR_RESET%
    echo       %STYLE_GRIS%D%EA%tails : !AIO_JOURNAL!%COLOR_RESET%
)
echo.
echo   %STYLE_GRIS%Pour v%EA%rifier ou revenir en arri%EG%re plus tard : menu [V].%COLOR_RESET%
echo.
for %%V in (AIO_LIGNE AIO_ANCIENS) do set "%%V="
rd /s /q "!AIO_DIR!" >nul 2>&1
call :AZCHOICE ON "Dernier geste : red%EA%marrer maintenant ? [O/N] : "
if !errorlevel! EQU 1 (
    shutdown /r /t 3 /c "Redemarrage demande par WindowsOptimizer"
    if !errorlevel! EQU 0 (
        ping -n 5 127.0.0.1 >nul
    ) else (
        echo   %COLOR_YELLOW%Windows a refus%EA%. Red%EA%marrez depuis le menu D%EA%marrer.%COLOR_RESET%
        call :ATTENDRE
    )
)
exit /b


:ASK_CONFIRM
call :AZCHOICE ON "%~1"
if !errorlevel! NEQ 1 exit /b 1
exit /b 0

:ATTENDRE
<nul set /p "=!STYLE_GRIS!  Appuyez sur une touche pour continuer...!COLOR_RESET!"
pause >nul
echo.
exit /b 0

:RELANCER_EXPLORATEUR
ping -n 3 127.0.0.1 >nul
tasklist /fi "imagename eq explorer.exe" 2>nul | find /i "explorer.exe" >nul || start "" explorer.exe
exit /b 0

:OUTIL_DEBUT
set "ETAPE_REFUSEE="
set "OUTIL_NOM=%~2"
set "AIO_DIR=!WINOPT_PS_DIR!"
if not defined AIO_DIR set "AIO_DIR=%TEMP%"
set "AIO_DIR=!AIO_DIR!\outil_%RANDOM%%RANDOM%"
mkdir "!AIO_DIR!" >nul 2>&1
set "AIO_LOG=!AIO_DIR!\1.txt"
call :SCREEN_HEADER " %~1"
if defined ESC <nul set /p "=!ESC![1G  !COLOR_CYAN![ .. ]!COLOR_RESET! !COLOR_WHITE!Un instant, le script s'en occupe.!COLOR_RESET!"
exit /b 0

:OUTIL_FIN
if defined ESC <nul set /p "=!ESC![2K!ESC![1G"
set "WINOPT_PS_ARG1=!AIO_DIR!"
set "WINOPT_PS_ARG2=+!OUTIL_NOM!"
call :PS_CALL JOURNAL
set "WINOPT_PS_ARG1="
set "WINOPT_PS_ARG2="
if "%~1!ETAPE_REFUSEE!"=="0" (
    echo   %COLOR_GREEN%[ OK ]%COLOR_RESET% %COLOR_WHITE%!OUTIL_NOM!%COLOR_RESET%
    echo.
    if not "%~2"=="" echo   %COLOR_WHITE%%~2%COLOR_RESET%
) else (
    echo   %COLOR_YELLOW%[VOIR]%COLOR_RESET% %COLOR_WHITE%Pas termin%EA%%COLOR_RESET%
    echo.
    if not "%~3"=="" echo   %COLOR_YELLOW%%~3%COLOR_RESET%
    if not "%~4"=="" echo   %COLOR_YELLOW%%~4%COLOR_RESET%
    echo   %STYLE_GRIS%D%EA%tails : %ProgramData%\WindowsOptimizer\Journal.txt%COLOR_RESET%
)
echo.
rd /s /q "!AIO_DIR!" >nul 2>&1
for %%V in (AIO_DIR AIO_LOG OUTIL_NOM) do set "%%V="
call :ATTENDRE
exit /b 0

:MENU_REGLAGES
set "AIO_MODE=0"
call :LIRE_ETATS
if defined AIO_PREFS (
    if "!AIO_EXTRAS!"=="A" if "!ETAT_WIDGETS:COUP%EM%=!"=="!ETAT_WIDGETS!" set "AIO_EXTRAS=B"
    if not "!AIO_EXTRAS!"=="C" if "!ETAT_COPILOT:COUP%EM%=!"=="!ETAT_COPILOT!" if "!ETAT_IANAV:COUP%EM%=!"=="!ETAT_IANAV!" set "AIO_EXTRAS=C"
    if "!ETAT_ANIMATIONS:COUP%EM%=!"=="!ETAT_ANIMATIONS!" (set "AIO_ALLURE=A") else (set "AIO_ALLURE=B")
    if "!AIO_SECURITE!"=="C" if "!ETAT_DEFENDER:COUP%EM%=!"=="!ETAT_DEFENDER!" set "AIO_SECURITE=B"
    if not "!ETAT_CPU:NORMAL=!"=="!ETAT_CPU!" set "AIO_SECURITE=A"
    set "AIO_SECU_AVANT=!AIO_SECURITE!"
    set "AIO_PREFS=!AIO_EXTRAS!!AIO_ALLURE!!AIO_VALORANT!!AIO_SECURITE!!AIO_NVME!"
)
call :SCREEN_HEADER " R%EM%GLAGES RAPIDES"
echo   %STYLE_GRIS%Tout optimiser r%EG%gle d%EA%j%AG% tout. Ici, une lettre change une seule chose.%COLOR_RESET%
echo.
echo   %COLOR_BLUE%WINDOWS ET IA%COLOR_RESET%
echo    %STYLE_TOUCHE%[I]%COLOR_RESET% !ETAT_IA_GROUPE!  IA, Edge et Widgets   %STYLE_GRIS%Copilot, Recall, navigateurs...%COLOR_RESET%
echo    %STYLE_TOUCHE%[B]%COLOR_RESET% !ETAT_ANIMATIONS!  Animations et transparence
echo    %STYLE_TOUCHE%[P]%COLOR_RESET% !ETAT_ENERGIE!  %EM%nergie
if defined HW_NVME echo    %STYLE_TOUCHE%[N]%COLOR_RESET% !ETAT_NVME!  Vitesse du disque SSD
echo.
echo   %COLOR_BLUE%S%EM%CURIT%EM%%COLOR_RESET%
echo    %STYLE_TOUCHE%[D]%COLOR_RESET% !ETAT_DEFENDER!  Antivirus Defender
echo    %STYLE_TOUCHE%[K]%COLOR_RESET% !ETAT_CPU!  Protections du processeur
echo    %STYLE_TOUCHE%[U]%COLOR_RESET% !ETAT_UAC!  Confirmations administrateur
echo.
echo   %COLOR_BLUE%%AM% REMETTRE COMME AVANT%COLOR_RESET%
echo    %STYLE_TOUCHE%[F]%COLOR_RESET% Confidentialit%EA% et navigateurs
echo    %STYLE_TOUCHE%[V]%COLOR_RESET% Graphismes de Valorant
echo    %STYLE_TOUCHE%[H]%COLOR_RESET% Store, licences, Edge ou fichier hosts bloqu%EA%s
echo.
echo   %STYLE_TOUCHE%[M]%COLOR_RESET% Retour au menu
echo.
call :AZCHOICE IBPDKUFVHNM "Changer [une lettre] : "
set "REGLAGE=!errorlevel!"
if !REGLAGE! EQU 1 goto :MENU_IA
if !REGLAGE! EQU 2 goto :BASCULE_ANIMATIONS
if !REGLAGE! EQU 3 goto :BASCULE_ENERGIE
if !REGLAGE! EQU 4 goto :TOGGLE_DEFENDER
if !REGLAGE! EQU 5 goto :TOGGLE_PROTECTIONS_NOYAU
if !REGLAGE! EQU 6 goto :BASCULE_UAC
if !REGLAGE! EQU 7 goto :MENU_CONFIDENTIALITE
if !REGLAGE! EQU 8 goto :MENU_VALORANT
if !REGLAGE! EQU 9 goto :MENU_RECUPERATION
if !REGLAGE! EQU 10 goto :BASCULE_NVME
goto :MENU_PRINCIPAL

:MENU_IA
call :LIRE_ETATS
call :SCREEN_HEADER " IA, EDGE ET WIDGETS"
echo   %STYLE_GRIS%Une lettre coupe ou remet un %EA%l%EA%ment. Couper Recall efface ses captures.%COLOR_RESET%
echo.
echo    %STYLE_TOUCHE%[C]%COLOR_RESET% !ETAT_COPILOT!  Copilot
echo    %STYLE_TOUCHE%[G]%COLOR_RESET% !ETAT_IANAV!  IA d'Edge et de Chrome
echo    %STYLE_TOUCHE%[L]%COLOR_RESET% !ETAT_RECALL!  Recall
echo    %STYLE_TOUCHE%[W]%COLOR_RESET% !ETAT_WIDGETS!  Widgets
echo.
if !IA_COUPES! LSS 4 (
    echo    %STYLE_TOUCHE%[T]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%Tout couper%COLOR_RESET%   %STYLE_GRIS%Copilot, IA navigateurs, Recall et Widgets%COLOR_RESET%
) else (
    echo    %STYLE_TOUCHE%[T]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%Tout remettre%COLOR_RESET%   %STYLE_GRIS%Copilot, IA navigateurs, Recall et Widgets%COLOR_RESET%
)
call :SUBMENU_CHOICE "IA [C/G/L/W/T/M] : " CGLWTM
set "IA_CHOIX=!errorlevel!"
if !IA_CHOIX! EQU 1 goto :BASCULE_COPILOT
if !IA_CHOIX! EQU 2 goto :BASCULE_IA_NAV
if !IA_CHOIX! EQU 3 goto :BASCULE_RECALL
if !IA_CHOIX! EQU 4 goto :BASCULE_WIDGETS
if !IA_CHOIX! EQU 5 goto :BASCULE_TOUT_IA
goto :MENU_REGLAGES

:MENU_OUTILS
set "AIO_MODE=0"
call :SCREEN_HEADER " NETTOYAGE ET OUTILS"
echo   %STYLE_GRIS%Ce que Tout optimiser ne fait pas sans vous le demander.%COLOR_RESET%
echo.
echo   %COLOR_BLUE%FAIRE DE LA PLACE%COLOR_RESET%
echo    %STYLE_TOUCHE%[N]%COLOR_RESET% %COLOR_WHITE%Nettoyer en profondeur%COLOR_RESET%      %STYLE_GRIS%Corbeille, ancien Windows, composants%COLOR_RESET%
echo    %STYLE_TOUCHE%[A]%COLOR_RESET% %COLOR_WHITE%D%EA%sinstaller des applis%COLOR_RESET%     %STYLE_GRIS%Teams, Outlook, Clipchamp...%COLOR_RESET%
echo    %STYLE_TOUCHE%[O]%COLOR_RESET% %COLOR_WHITE%D%EA%sinstaller OneDrive%COLOR_RESET%
echo    %STYLE_TOUCHE%[E]%COLOR_RESET% %COLOR_WHITE%D%EA%sinstaller Edge%COLOR_RESET%
echo.
echo   %COLOR_BLUE%D%EM%PANNER%COLOR_RESET%
echo    %STYLE_TOUCHE%[R]%COLOR_RESET% %COLOR_WHITE%Cr%EA%er un point de restauration%COLOR_RESET%
echo    %STYLE_TOUCHE%[S]%COLOR_RESET% %COLOR_WHITE%Refaire une seule partie%COLOR_RESET%    %STYLE_GRIS%Internet, carte graphique, composants...%COLOR_RESET%
echo.
echo   %COLOR_BLUE%PROGRAMMES EXTERNES%COLOR_RESET%
echo    %STYLE_TOUCHE%[X]%COLOR_RESET% %COLOR_WHITE%Activer Windows ou Office%COLOR_RESET%   %STYLE_GRIS%Script MAS%COLOR_RESET%
echo    %STYLE_TOUCHE%[T]%COLOR_RESET% %COLOR_WHITE%WinUtil%COLOR_RESET%                     %STYLE_GRIS%Outil de Chris Titus%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[M]%COLOR_RESET% Retour au menu
echo.
call :AZCHOICE NAOERSXTM "Outils [une lettre] : "
set "OUTIL=!errorlevel!"
if !OUTIL! EQU 1 goto :NETTOYAGE_AVANCE_WINDOWS
if !OUTIL! EQU 2 goto :SUPPRIMER_BLOATWARES
if !OUTIL! EQU 3 goto :DESINSTALLER_ONEDRIVE
if !OUTIL! EQU 4 goto :DESINSTALLER_EDGE
if !OUTIL! EQU 5 goto :CREER_POINT_RESTAURATION
if !OUTIL! EQU 6 goto :MENU_SECTIONS
if !OUTIL! EQU 7 goto :OUTIL_ACTIVATION
if !OUTIL! EQU 8 goto :OUTIL_CHRIS_TITUS
goto :MENU_PRINCIPAL

:LIRE_ETATS
call :ETAT ETAT_ANIMATIONS "HKCU\Control Panel\Desktop\WindowMetrics" MinAnimate "REG_SZ    0"
call :ETAT ETAT_COPILOT "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" TurnOffWindowsCopilot "0x1"
call :ETAT ETAT_IANAV "HKLM\SOFTWARE\Policies\Google\Chrome" GeminiSettings "0x1"
if "!ETAT_IANAV:COUP%EM%=!"=="!ETAT_IANAV!" call :ETAT ETAT_IANAV "HKLM\SOFTWARE\Policies\Microsoft\Edge" GenAILocalFoundationalModelSettings "0x1"
call :ETAT ETAT_WIDGETS "HKLM\SOFTWARE\Policies\Microsoft\Dsh" AllowNewsAndInterests "0x0"
if "!ETAT_WIDGETS:COUP%EM%=!"=="!ETAT_WIDGETS!" call :ETAT ETAT_WIDGETS "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Feeds" EnableFeeds "0x0"
call :ETAT ETAT_RECALL "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" AllowRecallEnablement "0x0"
set "IA_COUPES=0"
if not "!ETAT_COPILOT:COUP%EM%=!"=="!ETAT_COPILOT!" set /a "IA_COUPES+=1"
if not "!ETAT_IANAV:COUP%EM%=!"=="!ETAT_IANAV!" set /a "IA_COUPES+=1"
if not "!ETAT_RECALL:COUP%EM%=!"=="!ETAT_RECALL!" set /a "IA_COUPES+=1"
if not "!ETAT_WIDGETS:COUP%EM%=!"=="!ETAT_WIDGETS!" set /a "IA_COUPES+=1"
set "ETAT_IA_GROUPE=%COLOR_GREEN%ACTIF %COLOR_RESET%"
if !IA_COUPES! EQU 4 set "ETAT_IA_GROUPE=%STYLE_GRIS%COUP%EM% %COLOR_RESET%"
if !IA_COUPES! GTR 0 if !IA_COUPES! LSS 4 set "ETAT_IA_GROUPE=%COLOR_YELLOW%!IA_COUPES!/4   %COLOR_RESET%"
call :ETAT ETAT_UAC "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" EnableLUA "0x0"
if not "!ETAT_UAC:COUP%EM%=!"=="!ETAT_UAC!" set "ETAT_UAC=%COLOR_RED%COUP%EM% %COLOR_RESET%"
set "ETAT_CPU=%COLOR_GREEN%NORMAL%COLOR_RESET%"
reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v FeatureSettingsOverride 2>nul | findstr /I /C:"0x2000003" >nul && set "ETAT_CPU=%COLOR_YELLOW%R%EM%DUIT%COLOR_RESET%"
set "ETAT_DEFENDER=%COLOR_RED%COUP%EM% %COLOR_RESET%"
sc query WinDefend 2>nul | findstr /R /I ": 4  *[^0-9(]" >nul && set "ETAT_DEFENDER=%COLOR_GREEN%ACTIF %COLOR_RESET%"
set "ETAT_NVME=%COLOR_GREEN%NORMAL%COLOR_RESET%"
reg query "HKLM\SYSTEM\CurrentControlSet\Policies\Microsoft\FeatureManagement\Overrides" /v 3244671118 2>nul | findstr /C:"0x1" >nul && set "ETAT_NVME=%COLOR_CYAN%RAPIDE%COLOR_RESET%"
set "ETAT_ENERGIE=%COLOR_GREEN%ECO   %COLOR_RESET%"
powercfg /getactivescheme 2>nul | findstr /C:"99999999-9999-9999-9999-999999999999" >nul && set "ETAT_ENERGIE=%COLOR_CYAN%MAXI  %COLOR_RESET%"
exit /b 0

:ETAT
set "%~1=%COLOR_GREEN%ACTIF %COLOR_RESET%"
reg query "%~2" /v %~3 2>nul | findstr /R /C:"%~4 *$" >nul && set "%~1=%STYLE_GRIS%COUP%EM% %COLOR_RESET%"
exit /b 0

:BASCULE_ANIMATIONS
if "!ETAT_ANIMATIONS:COUP%EM%=!"=="!ETAT_ANIMATIONS!" (
    call :OUTIL_DEBUT "ANIMATIONS" "Animations et transparence coup%EA%es"
    call :DESACTIVER_ANIMATIONS_SECTION >"!AIO_LOG!" 2>&1
) else (
    call :OUTIL_DEBUT "ANIMATIONS" "Animations et transparence remises"
    call :ACTIVER_ANIMATIONS_SECTION >"!AIO_LOG!" 2>&1
)
call :OUTIL_FIN !errorlevel! "Complet apr%EG%s un red%EA%marrage. La m%EX%me touche fait l'inverse." "Windows a refus%EA% une partie du changement."
goto :MENU_REGLAGES

:BASCULE_UAC
if not "!ETAT_UAC:COUP%EM%=!"=="!ETAT_UAC!" (
    call :OUTIL_DEBUT "CONFIRMATIONS UAC" "Confirmations remises"
    call :ACTIVER_UAC_SECTION >"!AIO_LOG!" 2>&1
    call :OUTIL_FIN !errorlevel! "Complet apr%EG%s un red%EA%marrage." "Windows a refus%EA% une partie du changement."
    goto :MENU_REGLAGES
)
call :SCREEN_HEADER " CONFIRMATIONS UAC"
echo   %COLOR_WHITE%Windows ne demandera plus votre accord avant un changement important.%COLOR_RESET%
echo   %COLOR_YELLOW%Un programme malveillant pourrait tout modifier sans vous pr%EA%venir.%COLOR_RESET%
echo.
call :ASK_CONFIRM "Couper les confirmations ? [O/N] : "
if !errorlevel! NEQ 0 goto :MENU_REGLAGES
call :OUTIL_DEBUT "CONFIRMATIONS UAC" "Confirmations coup%EA%es"
call :DESACTIVER_UAC_SECTION >"!AIO_LOG!" 2>&1
call :OUTIL_FIN !errorlevel! "Complet apr%EG%s un red%EA%marrage. La m%EX%me touche les remet." "Windows a refus%EA% une partie du changement."
goto :MENU_REGLAGES

:BASCULE_NVME
if not defined HW_NVME goto :MENU_REGLAGES
if not "!ETAT_NVME:RAPIDE=!"=="!ETAT_NVME!" (
    call :OUTIL_DEBUT "VITESSE DU DISQUE SSD" "Mode normal remis"
    call :REGLER_NVME off >"!AIO_LOG!" 2>&1
    set "AIO_NVME=B"
) else (
    call :OUTIL_DEBUT "VITESSE DU DISQUE SSD" "Mode rapide demand%EA%"
    call :REGLER_NVME on >"!AIO_LOG!" 2>&1
    set "AIO_NVME=A"
)
if "!NVME_RC!"=="4" (
    set "AIO_NVME=B"
    call :OUTIL_FIN 1 "" "Ce disque est chiffr%EA% par BitLocker : il reste en mode normal, par s%EA%curit%EA%."
) else (
    call :OUTIL_FIN !NVME_RC! "Complet apr%EG%s un red%EA%marrage. La m%EX%me touche fait l'inverse." "Windows a refus%EA% le changement."
)
goto :MENU_REGLAGES

:BASCULE_ENERGIE
if not "!ETAT_ENERGIE:MAXI=!"=="!ETAT_ENERGIE!" (
    call :OUTIL_DEBUT "%EM%NERGIE  -  %EM%CO" "Retour aux %EA%conomies d'%EA%nergie"
    call :RESTAURER_ECONOMIES_ENERGIE >"!AIO_LOG!" 2>&1
    set "OUTIL_RC=!errorlevel!"
    call :SUIVI_PROFIL suivi >nul 2>&1
    call :OUTIL_FIN !OUTIL_RC! "Complet apr%EG%s un red%EA%marrage. La m%EX%me touche fait l'inverse." "Windows a refus%EA% une partie du changement."
    goto :MENU_REGLAGES
)
call :SCREEN_HEADER " %EM%NERGIE  -  TOUTE LA PUISSANCE"
echo   %COLOR_WHITE%Le processeur, les disques et la carte r%EA%seau ne ralentissent plus.%COLOR_RESET%
echo   %COLOR_WHITE%Le PC consomme et chauffe davantage. La m%EX%me touche revient en %EM%co.%COLOR_RESET%
echo.
call :ASK_CONFIRM "Passer en puissance maximale ? [O/N] : "
if !errorlevel! NEQ 0 goto :MENU_REGLAGES
call :OUTIL_DEBUT "%EM%NERGIE  -  TOUTE LA PUISSANCE" "Passage en puissance maximale"
call :DESACTIVER_ECONOMIES_ENERGIE >"!AIO_LOG!" 2>&1
set "OUTIL_RC=!errorlevel!"
call :SUIVI_PROFIL suivi >nul 2>&1
call :OUTIL_FIN !OUTIL_RC! "Complet apr%EG%s un red%EA%marrage. La m%EX%me touche fait l'inverse." "Windows a refus%EA% une partie du changement."
goto :MENU_REGLAGES

:MENU_SECTIONS
call :INIT_PROFILS
call :NOMMER_PROFIL
call :SCREEN_HEADER " REFAIRE UNE SEULE PARTIE"
echo   %COLOR_WHITE%Usage :%COLOR_RESET% %STYLE_BOLD%!AIO_USAGE_NAME!%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[A]%COLOR_RESET% Windows
echo   %STYLE_TOUCHE%[B]%COLOR_RESET% M%EA%moire
echo   %STYLE_TOUCHE%[C]%COLOR_RESET% Disques
echo   %STYLE_TOUCHE%[D]%COLOR_RESET% Carte graphique
echo   %STYLE_TOUCHE%[E]%COLOR_RESET% Internet   %STYLE_GRIS%(la connexion se coupe un instant)%COLOR_RESET%
echo   %STYLE_TOUCHE%[F]%COLOR_RESET% Clavier et souris
echo   %STYLE_TOUCHE%[G]%COLOR_RESET% Visual C++ et DirectX
echo.
echo   %STYLE_TOUCHE%[U]%COLOR_RESET% Changer d'usage
echo   %STYLE_TOUCHE%[M]%COLOR_RESET% Retour
echo.
call :AZCHOICE ABCDEFGUM "Partie [A-G, U, M] : "
set "PARTIE=!errorlevel!"
if !PARTIE! GEQ 9 goto :MENU_OUTILS
if !PARTIE! EQU 7 goto :DO_INSTALLER_VISUAL_REDIST
if !PARTIE! EQU 8 (
    call :DEMANDER_USAGE "REFAIRE UNE SEULE PARTIE"
    goto :MENU_SECTIONS
)
if !PARTIE! EQU 1 set "PARTIE_NOM=Windows"
if !PARTIE! EQU 2 set "PARTIE_NOM=Memoire"
if !PARTIE! EQU 3 set "PARTIE_NOM=Disques"
if !PARTIE! EQU 4 set "PARTIE_NOM=Carte graphique"
if !PARTIE! EQU 5 set "PARTIE_NOM=Internet"
if !PARTIE! EQU 6 set "PARTIE_NOM=Clavier et souris"
call :OUTIL_DEBUT "REFAIRE UNE SEULE PARTIE" "!PARTIE_NOM!"
set "OUTIL_RC=0"
if !PARTIE! EQU 1 call :OPTIMISATIONS_SYSTEME >"!AIO_LOG!" 2>&1 || set "OUTIL_RC=1"
if !PARTIE! EQU 2 call :OPTIMISATIONS_MEMOIRE >"!AIO_LOG!" 2>&1 || set "OUTIL_RC=1"
if !PARTIE! EQU 3 call :OPTIMISATIONS_DISQUES >"!AIO_LOG!" 2>&1 || set "OUTIL_RC=1"
if !PARTIE! EQU 4 call :OPTIMISATIONS_GPU >"!AIO_LOG!" 2>&1 || set "OUTIL_RC=1"
if !PARTIE! EQU 5 call :OPTIMISATIONS_RESEAU >"!AIO_LOG!" 2>&1 || set "OUTIL_RC=1"
if !PARTIE! EQU 6 call :OPTIMISATIONS_PERIPHERIQUES >"!AIO_LOG!" 2>&1 || set "OUTIL_RC=1"
set "PARTIE="
set "PARTIE_NOM="
call :SUIVI_PROFIL suivi >nul 2>&1
call :OUTIL_FIN !OUTIL_RC! "Complet apr%EG%s un red%EA%marrage." "Windows a refus%EA% une partie du changement."
goto :MENU_SECTIONS

:SUBMENU_CHOICE
echo.
echo   %STYLE_TOUCHE%[M]%COLOR_RESET% Retour
echo.
call :AZCHOICE %~2 "%~1"
exit /b !errorlevel!

:DO_INSTALLER_VISUAL_REDIST
call :OUTIL_DEBUT "VISUAL C++ ET DIRECTX" "Composants des jeux et logiciels"
call :INSTALLER_VISUAL_REDIST >"!AIO_LOG!" 2>&1
call :OUTIL_FIN !errorlevel! "Tout est install%EA%." "Installation incompl%EG%te : v%EA%rifiez Internet, puis r%EA%essayez."
goto :MENU_SECTIONS

:MENU_CONFIDENTIALITE
call :SCREEN_HEADER " CONFIDENTIALIT%EM% ET NAVIGATEURS"
echo   %COLOR_WHITE%Tout optimiser s'en charge d%EA%j%AG%. Ici, rien d'autre n'est modifi%EA%.%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[A]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%Moins de publicit%EA%s et de collecte%COLOR_RESET%
echo       %STYLE_GRIS%Suggestions, identifiant publicitaire et diagnostics facultatifs.%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[B]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%Fermer vraiment Edge et Chrome%COLOR_RESET%
echo       %STYLE_GRIS%Plus d'activit%EA% ni de notifications une fois ferm%EA%s.%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[C]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%Les deux%COLOR_RESET%
echo   %STYLE_TOUCHE%[R]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%Remettre comme avant%COLOR_RESET%
echo.
echo   %STYLE_GRIS%Les valeurs d'origine sont sauvegard%EA%es. Compte modifi%EA% : !USERNAME!.%COLOR_RESET%
echo   %STYLE_GRIS%Certains r%EA%glages valent pour tous les comptes du PC.%COLOR_RESET%
call :SUBMENU_CHOICE "Vie priv%EA%e [A/B/C/R/M] : " ABCRM
set "SAFE_CHOIX=!errorlevel!"
if !SAFE_CHOIX! GEQ 5 goto :MENU_REGLAGES
set "WINOPT_SAFE_GROUPS="
if !SAFE_CHOIX! EQU 1 set "WINOPT_SAFE_GROUPS=privacy"
if !SAFE_CHOIX! EQU 2 set "WINOPT_SAFE_GROUPS=background"
if !SAFE_CHOIX! EQU 3 set "WINOPT_SAFE_GROUPS=privacy background"
if !SAFE_CHOIX! EQU 4 (
    call :OUTIL_DEBUT "CONFIDENTIALIT%EM% ET NAVIGATEURS" "Anciens r%EA%glages remis"
    call :SAFE_SETTINGS restore >"!AIO_LOG!" 2>&1
) else (
    call :OUTIL_DEBUT "CONFIDENTIALIT%EM% ET NAVIGATEURS" "R%EA%glages appliqu%EA%s"
    call :SAFE_SETTINGS apply >"!AIO_LOG!" 2>&1
)
call :OUTIL_FIN !errorlevel! "Fermez puis rouvrez vos navigateurs." "R%EA%sultat partiel. Vos anciens r%EA%glages restent sauvegard%EA%s."
set "WINOPT_SAFE_GROUPS="
set "SAFE_CHOIX="
goto :MENU_REGLAGES

:MENU_RECUPERATION
call :SCREEN_HEADER " R%EM%PARER D'ANCIENS R%EM%GLAGES"
echo   %STYLE_GRIS%Pour revenir en arri%EG%re d'un coup : menu principal, [V].%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[A]%COLOR_RESET% %COLOR_WHITE%Microsoft Store, famille, synchronisation ou licences bloqu%EA%s%COLOR_RESET%
echo   %STYLE_TOUCHE%[B]%COLOR_RESET% %COLOR_WHITE%Edge : retrouver Shopping, Rewards et le nouvel onglet%COLOR_RESET%
echo   %STYLE_TOUCHE%[C]%COLOR_RESET% %COLOR_WHITE%Fichier hosts : retirer le blocage de la t%EA%l%EA%m%EA%trie%COLOR_RESET%
echo   %STYLE_TOUCHE%[D]%COLOR_RESET% %COLOR_WHITE%Fichier hosts : le faire %AG% nouveau analyser par Defender%COLOR_RESET%
call :SUBMENU_CHOICE "D%EA%pannage [A/B/C/D/M] : " ABCDM
if !errorlevel! GEQ 5 goto :MENU_REGLAGES
if !errorlevel! EQU 4 goto :RECUPERATION_HOSTS
if !errorlevel! EQU 3 goto :RECUPERATION_HOSTS_BLOCK
if !errorlevel! EQU 2 goto :RECUPERATION_EDGE
if !errorlevel! EQU 1 goto :RECUPERATION_LEGACY
goto :MENU_REGLAGES

:RECUPERATION_EDGE
call :OUTIL_DEBUT "R%EM%PARER D'ANCIENS R%EM%GLAGES" "Shopping, Rewards et nouvel onglet d'Edge"
call :SAFE_SETTINGS edge >"!AIO_LOG!" 2>&1
call :OUTIL_FIN !errorlevel! "Remis pour tous les comptes. Rouvrez Edge." "Aucun ancien r%EA%glage d'Edge %AG% remettre, ou Windows a refus%EA%."
goto :MENU_RECUPERATION

:SUIVI_PROFIL
set "WINOPT_PS_ARG1=%~1"
call :PS_CALL SUIVI_PROFIL
exit /b !errorlevel!

:VERIFIER_PC
call :SCREEN_HEADER " V%EM%RIFIER OU ANNULER"
echo   %STYLE_GRIS%Cette analyse ne modifie aucun r%EA%glage.%COLOR_RESET%
echo.
set "WINOPT_HISTORY_MODE=bilan"
call :EXECUTER_HISTORIQUE
set "VERIF_RC=!errorlevel!"
if !VERIF_RC! LSS 100 goto :VERIF_INCOMPLETE
if !VERIF_RC! GTR 227 goto :VERIF_INCOMPLETE
set /a "VERIF_RC-=100"
set /a "VERIF_RESTES=VERIF_RC&1"
set /a "VERIF_ECARTS=(VERIF_RC>>1)&1"
set /a "VERIF_USAGE=(VERIF_RC>>2)&1"
set /a "VERIF_ENERGIE=(VERIF_RC>>3)&1"
set /a "VERIF_JAMAIS=(VERIF_RC>>4)&1"
set /a "VERIF_NEUF=(VERIF_RC>>6)&1"
set "VERIF_POINT="
set "VERIF_POINT_COMPTE=0"
call :PS_CALL POINT_DATE
if !errorlevel! EQU 0 for /f "usebackq tokens=1-3 delims=|" %%D in ("!WINOPT_PS_DIR!\out.txt") do (set "VERIF_POINT=%%D" & set "VERIF_POINT_COMPTE=%%E" & set "VERIF_POINT_ID=%%F")
echo.
set "VERIF_ACTION=C"
if "!VERIF_RESTES!!VERIF_ECARTS!"=="00" set "VERIF_ACTION="
if "!VERIF_RESTES!!VERIF_ECARTS!!VERIF_JAMAIS!"=="001" set "VERIF_ACTION=O"
if "!VERIF_NEUF!"=="1" set "VERIF_ACTION=O"
if "!VERIF_ACTION!"=="O" echo   %STYLE_TOUCHE%[O]%COLOR_RESET% %STYLE_BOLD%%COLOR_GREEN%Tout optimiser%COLOR_RESET%   %COLOR_GREEN%^<-- conseill%EA%%COLOR_RESET%
if "!VERIF_ACTION!"=="C" echo   %STYLE_TOUCHE%[C]%COLOR_RESET% %STYLE_BOLD%%COLOR_GREEN%Tout corriger%COLOR_RESET%   %COLOR_GREEN%^<-- conseill%EA%%COLOR_RESET%
set "VERIF_ACTION="
if defined VERIF_POINT echo   %STYLE_TOUCHE%[A]%COLOR_RESET% %COLOR_WHITE%Revenir en arri%EG%re%COLOR_RESET%   %STYLE_GRIS%Point du !VERIF_POINT!%COLOR_RESET%
echo   %STYLE_TOUCHE%[D]%COLOR_RESET% %COLOR_WHITE%Autres options%COLOR_RESET%
echo   %STYLE_TOUCHE%[M]%COLOR_RESET% %COLOR_WHITE%Retour%COLOR_RESET%
echo.
call :AZCHOICE CADMO "Suite [une lettre] : "
set "VERIF_CHOIX=!errorlevel!"
if !VERIF_CHOIX! EQU 5 goto :TOUT_OPTIMISER
if !VERIF_CHOIX! GEQ 4 goto :MENU_PRINCIPAL
if !VERIF_CHOIX! EQU 3 goto :VERIFIER_DETAILS
if !VERIF_CHOIX! EQU 2 goto :REVENIR_EN_ARRIERE
if "!VERIF_RESTES!!VERIF_ECARTS!"=="00" goto :VERIFIER_PC
if "!VERIF_ECARTS!"=="0" goto :VERIFIER_NETTOYER
setlocal
set "PROFIL_USAGE=!VERIF_USAGE!"
set "PROFIL_POWER=!VERIF_ENERGIE!"
goto :AIO_PRET

:VERIF_INCOMPLETE
echo   %COLOR_YELLOW%V%EA%rification interrompue. Aucun correctif appliqu%EA%.%COLOR_RESET%
echo   Relancez le script pour r%EA%essayer.
call :ATTENDRE
goto :MENU_PRINCIPAL

:VERIFIER_NETTOYER
echo.
call :SUIVI_PROFIL pre
set "VERIF_RC=!errorlevel!"
if !VERIF_RC! GEQ 100 if !VERIF_RC! LSS 1000000 (
    echo   %COLOR_GREEN%C'est corrig%EA%.%COLOR_RESET% %COLOR_WHITE%Red%EA%marrez le PC quand vous pourrez.%COLOR_RESET%
    call :ATTENDRE
    goto :VERIFIER_PC
)
echo   %COLOR_YELLOW%Une partie n'a pas pu %EX%tre corrig%EA%e. Red%EA%marrez le PC, puis r%EA%essayez.%COLOR_RESET%
call :ATTENDRE
goto :VERIFIER_PC

:VERIFIER_DETAILS
call :SCREEN_HEADER " V%EM%RIFIER OU ANNULER  /  AUTRES OPTIONS"
echo   %STYLE_TOUCHE%[A]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%Annuler la derni%EG%re correction%COLOR_RESET%
echo       %STYLE_GRIS%Remet les r%EA%glages que le script vient de corriger.%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[B]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%Revoir les r%EA%glages inhabituels de Windows%COLOR_RESET%
echo       %STYLE_GRIS%Quelques questions sur ce que Tout optimiser ne change pas tout seul.%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[C]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%Cr%EA%er un rapport technique%COLOR_RESET%
echo       %STYLE_GRIS%Utile seulement si quelqu'un vous aide %AG% d%EA%panner ce PC.%COLOR_RESET%
call :SUBMENU_CHOICE "Option [A/B/C/M] : " ABCM
set "VERIF_CHOIX=!errorlevel!"
if !VERIF_CHOIX! GEQ 4 goto :VERIFIER_PC
if !VERIF_CHOIX! EQU 3 goto :VERIFIER_RAPPORT
if !VERIF_CHOIX! EQU 1 (
    call :SCREEN_HEADER " ANNULER LA DERNI%EN%RE CORRECTION"
    set "WINOPT_HISTORY_MODE=restore"
) else (
    call :SCREEN_HEADER " R%EM%GLAGES INHABITUELS"
    set "WINOPT_HISTORY_MODE=one"
)
call :EXECUTER_HISTORIQUE
echo.
call :ATTENDRE
goto :VERIFIER_DETAILS

:VERIFIER_RAPPORT
call :OUTIL_DEBUT "RAPPORT TECHNIQUE" "Rapport technique"
call :ECRIRE_RAPPORT >"!AIO_LOG!" 2>&1
if defined ESC <nul set /p "=!ESC![2K!ESC![1G"
set "WINOPT_PS_ARG1=!AIO_DIR!"
set "WINOPT_PS_ARG2==RAPPORT"
call :PS_CALL JOURNAL
set "VERIF_RC=!errorlevel!"
set "WINOPT_PS_ARG1="
set "WINOPT_PS_ARG2="
rd /s /q "!AIO_DIR!" >nul 2>&1
for %%V in (AIO_DIR AIO_LOG OUTIL_NOM) do set "%%V="
if "!VERIF_RC!"=="0" (
    echo   %COLOR_GREEN%[ OK ]%COLOR_RESET% %COLOR_WHITE%Le rapport s'ouvre dans le Bloc-notes.%COLOR_RESET%
    echo   %STYLE_GRIS%Fichier : %ProgramData%\WindowsOptimizer\Rapport.txt%COLOR_RESET%
    start "" notepad.exe "%ProgramData%\WindowsOptimizer\Rapport.txt"
) else (
    echo   %COLOR_YELLOW%[VOIR] Le rapport n'a pas pu %EX%tre cr%EA%%EA%. Red%EA%marrez le PC, puis r%EA%essayez.%COLOR_RESET%
)
echo.
call :ATTENDRE
goto :VERIFIER_DETAILS

:ECRIRE_RAPPORT
set "WINOPT_HISTORY_MODE=audit"
for /f "tokens=*" %%K in ('%WINOPT_QUERY_GPU_CLASS%') do reg query "%%K" /v ProviderName 2>nul | findstr /i "NVIDIA" >nul 2>&1 && set "WINOPT_HISTORY_NV=1"
if defined WINOPT_HISTORY_NV call :PREPARER_NPI ""
call :EXECUTER_HISTORIQUE
call :PS_CALL DISQUE_WINDOWS SHOW
if defined WINOPT_HISTORY_NV call :NETTOYER_NPI
set "WINOPT_HISTORY_NV="
exit /b 0

:REVENIR_EN_ARRIERE
if not defined VERIF_POINT goto :VERIFIER_PC
call :SCREEN_HEADER " REVENIR EN ARRI%EN%RE"
echo   %COLOR_WHITE%Windows, les pilotes et les programmes redeviennent comme au%COLOR_RESET%
echo   %STYLE_BOLD%%COLOR_WHITE%!VERIF_POINT!%COLOR_RESET%
echo.
if "!VERIF_POINT_COMPTE!"=="1" (
    echo   %COLOR_WHITE%Vos r%EA%glages aussi : apparence, souris, confidentialit%EA%.%COLOR_RESET%
) else (
    echo   %COLOR_YELLOW%Vos r%EA%glages d'apparence et de souris resteront comme maintenant.%COLOR_RESET%
)
echo   %COLOR_WHITE%Vos documents, photos et musiques ne changent pas.%COLOR_RESET%
echo   %COLOR_YELLOW%Attention - Les programmes install%EA%s depuis cette date seront retir%EA%s.%COLOR_RESET%
echo   %COLOR_YELLOW%Attention - Le PC red%EA%marre tout seul et travaille quelques minutes.%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[O]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%Revenir %AG% cette date%COLOR_RESET%
echo   %STYLE_TOUCHE%[D]%COLOR_RESET% %COLOR_WHITE%Choisir une autre date%COLOR_RESET%
echo   %STYLE_TOUCHE%[M]%COLOR_RESET% %COLOR_WHITE%Annuler%COLOR_RESET%
echo.
call :AZCHOICE ODM "Retour [O/D/M] : "
if !errorlevel! EQU 2 (
    start "" rstrui.exe
    goto :VERIFIER_PC
)
if !errorlevel! NEQ 1 goto :VERIFIER_PC
echo.
echo   %COLOR_WHITE%Pr%EA%paration. Le PC va red%EA%marrer, ne l'%EA%teignez pas.%COLOR_RESET%
set "WINOPT_PS_ARG1=!VERIF_POINT_ID!"
call :PS_CALL POINT_RESTAURER
set "POINT_RC=!errorlevel!"
set "WINOPT_PS_ARG1="
if "!POINT_RC!"=="4" (
    echo   %COLOR_YELLOW%Le point ou sa sauvegarde a chang%EA%. V%EA%rifiez la date.%COLOR_RESET%
    call :ATTENDRE
    goto :VERIFIER_PC
)
if not "!POINT_RC!"=="0" (
    echo   %COLOR_YELLOW%Windows n'a pas pu lancer la restauration. Choisissez la date vous-m%EX%me.%COLOR_RESET%
    start "" rstrui.exe
    call :ATTENDRE
    goto :VERIFIER_PC
)
ping -n 60 127.0.0.1 >nul
goto :VERIFIER_PC

:EXECUTER_HISTORIQUE
if "!WINOPT_HISTORY_MODE!"=="bilan" goto :HISTORIQUE_LECTURE
if "!WINOPT_HISTORY_MODE!!WINOPT_HISTORY_NV!"=="audit" goto :HISTORIQUE_LECTURE
setlocal DisableDelayedExpansion
powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{$c=@([IO.File]::ReadAllLines($env:WINOPT_SELF_BACKUP_SOURCE)|Where-Object{$_.StartsWith('::HISTPS ')}|ForEach-Object{$_.Substring(9)});if($c[-1] -cne 'exit $bilan.Code'){throw 'Inventaire incomplet'};& ([scriptblock]::Create($c-join[Environment]::NewLine))}catch{Write-Host ('[ERREUR] '+$_.Exception.Message);exit 1}"
set "HISTORY_RC=%errorlevel%"
if "%HISTORY_RC%"=="1" echo [ERREUR] Op%EA%ration interrompue. Les sauvegardes d%EA%j%AG% cr%EA%%EA%es sont conserv%EA%es.
endlocal & set "WINOPT_HISTORY_MODE=" & exit /b %HISTORY_RC%

:HISTORIQUE_LECTURE
set "WINOPT_PS_ARG1=!WINOPT_HISTORY_MODE!"
set "WINOPT_HISTORY_MODE="
call :PS_CALL HISTORIQUE SHOW
exit /b !errorlevel!

:RECUPERATION_HOSTS
echo.
echo   %COLOR_YELLOW%Si vous avez ajout%EA% cette exception vous-m%EX%me, elle dispara%IX%t aussi.%COLOR_RESET%
call :ASK_CONFIRM "Retirer l'exception ? [O/N] : "
if !errorlevel! NEQ 0 goto :MENU_RECUPERATION
call :OUTIL_DEBUT "R%EM%PARER D'ANCIENS R%EM%GLAGES" "Fichier hosts de nouveau analys%EA% par Defender"
powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{$h=Join-Path $env:SystemRoot 'System32\drivers\etc\hosts';if((Get-MpPreference).ExclusionPath -contains $h){Remove-MpPreference -ExclusionPath $h;if((Get-MpPreference).ExclusionPath -contains $h){exit 1}};exit 0}catch{exit 1}" >nul 2>&1 >"!AIO_LOG!" 2>&1
call :OUTIL_FIN !errorlevel! "Plus aucune exception pour ce fichier." "Windows a refus%EA% une partie du changement."
goto :MENU_RECUPERATION

:RECUPERATION_HOSTS_BLOCK
call :OUTIL_DEBUT "R%EM%PARER D'ANCIENS R%EM%GLAGES" "Blocage de la t%EA%l%EA%m%EA%trie retir%EA% du fichier hosts"
set "HOSTS=%SystemRoot%\System32\drivers\etc\hosts"
call :PS_CALL HOSTS_UNBLOCK
set "HOSTS_RC=!errorlevel!"
set "HOSTS="
if "!HOSTS_RC!"=="3" set "HOSTS_RC=0"
if "!HOSTS_RC!"=="0" ipconfig /flushdns >nul 2>&1
call :OUTIL_FIN !HOSTS_RC! "Vos autres lignes du fichier sont conserv%EA%es." "Windows a refus%EA%. Le fichier n'a pas chang%EA%."
set "HOSTS_RC="
goto :MENU_RECUPERATION

:RECUPERATION_LEGACY
call :OUTIL_DEBUT "R%EM%PARER D'ANCIENS R%EM%GLAGES" "Store, famille, synchronisation, licences"
call :REPARER_LEGACY >"!AIO_LOG!" 2>&1
call :OUTIL_FIN !errorlevel! "Tout ce qui existe sur ce PC est de nouveau actif." "Windows a refus%EA% une partie du changement."
goto :MENU_RECUPERATION

:REPARER_LEGACY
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
exit /b !LEGACY_ERRORS!

:MENU_VALORANT
call :SCREEN_HEADER " GRAPHISMES DE VALORANT"
echo   %COLOR_WHITE%Fermez le jeu avant. Compte Windows modifi%EA% : !USERNAME!.%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[A]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%Viser le maximum d'images par seconde%COLOR_RESET%
echo       %STYLE_GRIS%Qualit%EA% minimale, plein %EA%cran, sans VSync ni HDR.%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[B]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%Remettre mes anciens graphismes%COLOR_RESET%
echo       %STYLE_GRIS%Ceux d'avant la premi%EG%re application du profil.%COLOR_RESET%
call :SUBMENU_CHOICE "Valorant [A/B/M] : " ABM
if !errorlevel! EQU 3 goto :MENU_REGLAGES
if !errorlevel! EQU 2 goto :RESTAURER_VALORANT
if !errorlevel! NEQ 1 goto :MENU_REGLAGES
call :OUTIL_DEBUT "GRAPHISMES DE VALORANT" "Profil pour le maximum d'images par seconde"
if exist "%LOCALAPPDATA%\VALORANT\Saved\Config\" (
    call :APPLIQUER_VALORANT >"!AIO_LOG!" 2>&1
    call :OUTIL_FIN !errorlevel! "Vos anciens graphismes sont sauvegard%EA%s." "Fermez Valorant, puis r%EA%essayez."
) else (
    call :OUTIL_FIN 1 "" "Valorant n'a pas encore %EA%t%EA% lanc%EA% avec ce compte Windows."
)
goto :MENU_VALORANT

:RESTAURER_VALORANT
call :OUTIL_DEBUT "GRAPHISMES DE VALORANT" "Anciens graphismes remis"
powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{if(Get-Process -Name 'VALORANT','VALORANT-Win64-Shipping' -EA SilentlyContinue){throw 'Fermez Valorant avant restauration'};$d=Join-Path $env:LOCALAPPDATA 'VALORANT\Saved\Config';$fs=@(Get-ChildItem -LiteralPath $d -Filter 'GameUserSettings.ini.winopt-backup' -Recurse -File -EA SilentlyContinue);if(-not$fs.Count){throw 'Aucune sauvegarde Valorant'};foreach($f in $fs){$t=$f.FullName.Substring(0,$f.FullName.Length-14);Copy-Item -LiteralPath $f.FullName -Destination $t -Force;if((Get-FileHash -LiteralPath $t).Hash-ne(Get-FileHash -LiteralPath $f.FullName).Hash){throw 'Verification de restauration echouee'}};Write-Host ('[OK] Configurations restaurees : '+$fs.Count);exit 0}catch{Write-Host ('[ERREUR] '+$_.Exception.Message);exit 1}" >"!AIO_LOG!" 2>&1
call :OUTIL_FIN !errorlevel! "" "Fermez Valorant. Si rien n'a %EA%t%EA% chang%EA% avant, il n'y a rien %AG% remettre."
goto :MENU_VALORANT

:SAFE_SETTINGS
setlocal DisableDelayedExpansion
set "WINOPT_SAFE_ACTION=%~1"
set "WINOPT_SAFE_SOURCE=%~f0"
powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{$c=@(foreach($line in [IO.File]::ReadAllLines($env:WINOPT_SAFE_SOURCE)){if($line.StartsWith('::SAFEPS ')){$line.Substring(9)}});if($c.Count-lt 50){throw 'Helper incomplet'};& ([scriptblock]::Create($c-join[Environment]::NewLine))}catch{Write-Host ('[ERREUR] '+$_.Exception.Message);exit 1}"
endlocal & exit /b %errorlevel%

:AIO_PRET
if not defined AIO_EXTRAS set "AIO_EXTRAS=C"
if not defined AIO_ALLURE (
    set "AIO_ALLURE=A"
    if !RAM_GB! GTR 0 if !RAM_GB! LEQ 8 set "AIO_ALLURE=B"
)
if not defined AIO_VALORANT set "AIO_VALORANT=A"
if not defined AIO_SECURITE set "AIO_SECURITE=A"
if not defined AIO_NVME set "AIO_NVME=A"
if "!PROFIL_USAGE!!PROFIL_POWER!"=="11" set "AIO_SECURITE=A"
call :INIT_PROFILS
call :NOMMER_PROFIL
set "AIO_EDITION=1"
call :SCREEN_HEADER " TOUT OPTIMISER  /  AVANT DE LANCER"
echo   %COLOR_BLUE%VOS CHOIX%COLOR_RESET%   %STYLE_GRIS%R%EA%glages par d%EA%faut pr%EX%ts. Une lettre pour modifier une ligne.%COLOR_RESET%
echo.
call :AIO_CHOIX_LISTE 1
echo.
echo   %COLOR_BLUE%CE QUE LE SCRIPT VA FAIRE%COLOR_RESET%
echo   %STYLE_GRIS%- Cr%EA%ation d'un point de restauration si Windows le permet.%COLOR_RESET%
echo   %STYLE_GRIS%- Optimisation Windows, m%EA%moire, disques, graphismes, r%EA%seau, %EA%nergie.%COLOR_RESET%
echo   %STYLE_GRIS%- Nettoyage l%EA%ger : temporaires, journaux, caches (complet : [A] -^> [N]).%COLOR_RESET%
echo.
echo   %COLOR_YELLOW%Attention - Enregistrez votre travail.%COLOR_RESET% %STYLE_GRIS%Le r%EA%seau peut se couper bri%EG%vement.%COLOR_RESET%
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\SessionInfo" >nul 2>&1
if !errorlevel! NEQ 0 (
    echo.
    echo   %COLOR_YELLOW%Attention : le script applique les pr%EA%f%EA%rences au compte !USERNAME!.%COLOR_RESET%
    echo   %COLOR_YELLOW%Pour les votres, lancez le script depuis un compte administrateur.%COLOR_RESET%
)
echo.
echo   %STYLE_TOUCHE%[O]%COLOR_RESET% %STYLE_BOLD%%COLOR_GREEN%Lancer l'optimisation%COLOR_RESET%     %STYLE_TOUCHE%[M]%COLOR_RESET% Retour au menu
echo.
call :AZCHOICE !AIO_TOUCHES! "Votre choix [une lettre] : "
set "AIO_REP=!errorlevel!"
set /a "AIO_REP-=1"
for %%N in (!AIO_REP!) do set "AIO_REP=!AIO_TOUCHES:~%%N,1!"
if "!AIO_REP!"=="U" goto :AIO_QUESTIONS
if "!AIO_REP!"=="I" goto :AIO_EXTRAS_CHOIX
if "!AIO_REP!"=="F" goto :AIO_APPARENCE
if "!AIO_REP!"=="S" goto :AIO_SECURITE_CHOIX
if "!AIO_REP!"=="V" goto :AIO_JEU
if "!AIO_REP!"=="N" (
    if "!AIO_NVME!"=="B" (set "AIO_NVME=A") else set "AIO_NVME=B"
    goto :AIO_PRET
)
if not "!AIO_REP!"=="O" goto :AIO_ANNULER
if "!AIO_EXTRAS!"=="A" if not defined HW_APPLIS goto :AIO_EXTRAS_CHOIX
endlocal & set "PROFIL_USAGE=%PROFIL_USAGE%" & set "PROFIL_POWER=%PROFIL_POWER%" & set "AIO_EXTRAS=%AIO_EXTRAS%" & set "AIO_ALLURE=%AIO_ALLURE%" & set "AIO_VALORANT=%AIO_VALORANT%" & set "AIO_SECURITE=%AIO_SECURITE%" & set "AIO_NVME=%AIO_NVME%"
call :INIT_PROFILS

set "AIO_MODE=1"
set "DESACTIVER_ANIMATIONS=0"
if "!AIO_ALLURE!"=="B" set "DESACTIVER_ANIMATIONS=1"
set "DESACTIVER_IA=1"
if "!AIO_EXTRAS!"=="C" set "DESACTIVER_IA=0"
set "AIO_ETAPE=0"
set "AIO_ALERTES=0"
set "AIO_DIR=!WINOPT_PS_DIR!"
if not defined AIO_DIR set "AIO_DIR=%TEMP%"
set "AIO_DIR=!AIO_DIR!\aio_%RANDOM%%RANDOM%"
mkdir "!AIO_DIR!" >nul 2>&1
call :SCREEN_HEADER " TOUT OPTIMISER  /  TRAVAIL EN COURS"
echo   %COLOR_WHITE%Vous n'avez rien %AG% faire. Laissez cette fen%EX%tre ouverte.%COLOR_RESET%
echo.
call :AIO_DEBUT "Point de restauration"
set "AIO_POINT_ASYNC=0"
set "AIO_CLEAN_ASYNC=0"
set "AIO_LIBERE=0"
set "AIO_LIBERE_TXT="
set "AIO_WINOLD=0"
call :PS_ASYNC POINT AIO_POINT
if !errorlevel! EQU 0 set "AIO_POINT_ASYNC=1"
call :PS_ASYNC CLEAN CLEAN_AIO
if !errorlevel! EQU 0 set "AIO_CLEAN_ASYNC=1"
if "!AIO_POINT_ASYNC!"=="1" (call :PS_AWAIT POINT AIO_POINT) else (call :PS_CALL AIO_POINT)
set "AIO_POINT_RC=!errorlevel!"
if "!AIO_POINT_RC!"=="3" (
    set "AIO_TITRE=Point de restauration conserv%EA%, moins de 24 h"
    set "AIO_POINT_RC=0"
)
if "!AIO_POINT_RC!"=="4" (
    call :AIO_FIN 4 "Point Windows cr%EA%%EA%, mais vos r%EA%glages personnels ne sont pas sauvegard%EA%s."
) else call :AIO_FIN !AIO_POINT_RC! "Windows n'a pas cr%EA%%EA% de point de restauration."
if not "!AIO_POINT_RC!"=="0" if not "!AIO_POINT_RC!"=="4" (
    echo.
    echo   %COLOR_YELLOW%Attention - Aucun point de restauration n'a %EA%t%EA% cr%EA%%EA%.%COLOR_RESET%
    echo   %STYLE_GRIS%Sans point de restauration, seul le retour manuel reste possible.%COLOR_RESET%
    call :ASK_CONFIRM "Continuer sans point de restauration ? [O/N] : "
    if !errorlevel! NEQ 0 (
        if "!AIO_CLEAN_ASYNC!"=="1" call :PS_AWAIT CLEAN CLEAN_AIO
        rd /s /q "!AIO_DIR!" >nul 2>&1
        for %%V in (AIO_ETAPE AIO_ALERTES AIO_DIR AIO_LOG AIO_TITRE AIO_POINT_ASYNC AIO_POINT_RC AIO_CLEAN_ASYNC AIO_LIBERE AIO_LIBERE_TXT AIO_WINOLD DESACTIVER_IA DESACTIVER_ANIMATIONS) do set "%%V="
        set "AIO_MODE=0"
        goto :MENU_PRINCIPAL
    )
    echo.
)

set "AIO_POWER_PRESELECTED=0"
call :SELECT_TARGET_POWER_SCHEME !PROFIL_POWER!
if !errorlevel! NEQ 0 (
    if "!AIO_CLEAN_ASYNC!"=="1" call :PS_AWAIT CLEAN CLEAN_AIO
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Mode d'%EA%nergie refus%EA%. Arr%EX%t apr%EG%s le nettoyage.%COLOR_RESET%
    rd /s /q "!AIO_DIR!" >nul 2>&1
    set "AIO_MODE=0"
    set "AIO_POWER_PRESELECTED="
    call :ATTENDRE
    goto :MENU_PRINCIPAL
)
set "AIO_POWER_PRESELECTED=1"
call :INIT_PROFILS

call :AIO_DEBUT "Restes des anciennes versions"
call :SUIVI_PROFIL pre >"!AIO_LOG!" 2>&1
set "AIO_PRECLEAN_RC=!errorlevel!"
set "AIO_PRECLEAN_KO=0"
if !AIO_PRECLEAN_RC! LSS 100 set "AIO_PRECLEAN_KO=1"
if !AIO_PRECLEAN_RC! GEQ 1000000 set "AIO_PRECLEAN_KO=1"
call :AIO_FIN !AIO_PRECLEAN_KO! "Certains anciens r%EA%glages restent : menu [V] pour les revoir."

call :AIO_DEBUT "Nettoyage intelligent (caches, logs, temporaires)"
if "!AIO_CLEAN_ASYNC!"=="1" (call :PS_AWAIT CLEAN CLEAN_AIO) else (call :PS_CALL CLEAN_AIO)
set "AIO_CLEAN_RC=!errorlevel!"
if "!AIO_CLEAN_RC!"=="0" if exist "!WINOPT_PS_DIR!\clean.txt" (
    for /f "usebackq tokens=1-3 delims=|" %%a in ("!WINOPT_PS_DIR!\clean.txt") do (
        set "AIO_LIBERE=%%a"
        set "AIO_LIBERE_TXT=%%b"
        set "AIO_WINOLD=%%c"
    )
)
if "!AIO_LIBERE_TXT!"=="-" set "AIO_LIBERE_TXT="
if defined AIO_LIBERE_TXT set "AIO_TITRE=Nettoyage intelligent (!AIO_LIBERE_TXT!)"
call :AIO_FIN !AIO_CLEAN_RC! "Des fichiers temporaires n'ont pas pu %EX%tre effac%EA%s."

set "AIO_TRIM_IN_PSHOST="
set "AIO_HOSTS_ASYNC=0"
set "AIO_BG_JOBS=0"
if defined WINOPT_PS_PIPE (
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
call :AIO_DEBUT "Windows : vitesse, publicit%EA%s, services"
call :START_AIO_RUNTIMES >"!AIO_LOG!.composants" 2>&1
set "AIO_TCP_ASYNC="
if "!AIO_BG_JOBS!!AIO_RUNTIME_FALLBACK_RC!"=="10" (
    call :PS_ASYNC TCP NETSH_TCP
    if !errorlevel! EQU 0 set "AIO_TCP_ASYNC=1"
)
set "AIO_RECALL_ASYNC="
if "!AIO_BG_JOBS!!DESACTIVER_IA!"=="11" (
    call :PS_ASYNC RECALL RECALL_OFF
    if !errorlevel! EQU 0 set "AIO_RECALL_ASYNC=1"
)
call :OPTIMISATIONS_SYSTEME >"!AIO_LOG!" 2>&1
call :AIO_FIN !errorlevel! "Quelques r%EA%glages de Windows ont %EA%t%EA% refus%EA%s."
call :AIO_DEBUT "M%EA%moire"
call :OPTIMISATIONS_MEMOIRE >"!AIO_LOG!" 2>&1
call :AIO_FIN !errorlevel! "Quelques r%EA%glages de la m%EA%moire ont %EA%t%EA% refus%EA%s."
call :AIO_DEBUT "Disques"
call :OPTIMISATIONS_DISQUES >"!AIO_LOG!" 2>&1
call :AIO_FIN !errorlevel! "Quelques r%EA%glages des disques ont %EA%t%EA% refus%EA%s."
call :AIO_DEBUT "Carte graphique"
call :OPTIMISATIONS_GPU >"!AIO_LOG!" 2>&1
call :AIO_FIN !errorlevel! "Quelques r%EA%glages de la carte graphique ont %EA%t%EA% refus%EA%s."
call :AIO_DEBUT "Composants pour les jeux et logiciels"
call :WAIT_AIO_RUNTIMES >"!AIO_LOG!" 2>&1
call :AIO_FIN !errorlevel! "Visual C++ ou DirectX n'a pas pu %EX%tre install%EA% : v%EA%rifiez Internet."
call :AIO_DEBUT "Internet"
call :OPTIMISATIONS_RESEAU >"!AIO_LOG!" 2>&1
set "AIO_NETWORK_RC=!errorlevel!"
call :AIO_FIN !AIO_NETWORK_RC! "Carte r%EA%seau : reconnectez le Wi-Fi ou red%EA%marrez si Internet manque."
call :AIO_DEBUT "Clavier, souris et USB"
call :OPTIMISATIONS_PERIPHERIQUES >"!AIO_LOG!" 2>&1
call :AIO_FIN !errorlevel! "Quelques r%EA%glages du clavier ou de la souris ont %EA%t%EA% refus%EA%s."
call :AIO_DEBUT "%EM%nergie"
if "!PROFIL_POWER!"=="0" (
    call :DESACTIVER_ECONOMIES_ENERGIE >"!AIO_LOG!" 2>&1
    set "AIO_POWER_RC=!errorlevel!"
) else (
    if "!AIO_BG_JOBS!!AIO_NIC_ASYNC!"=="11" call :AIO_ATTENDRE_CARTE
    call :RESTAURER_ECONOMIES_ENERGIE >"!AIO_LOG!" 2>&1
    set "AIO_POWER_RC=!errorlevel!"
)
call :AIO_FIN !AIO_POWER_RC! "Quelques r%EA%glages d'%EA%nergie ont %EA%t%EA% refus%EA%s."
call :AIO_DEBUT "Vos pr%EA%f%EA%rences"
call :AIO_PREFERENCES >"!AIO_LOG!" 2>&1
call :AIO_FIN !errorlevel! "Certaines pr%EA%f%EA%rences n'ont pas %EA%t%EA% accept%EA%es par Windows."
call :AIO_DEBUT "Protections de Windows"
call :AIO_SECURITE_APPLIQUER >"!AIO_LOG!" 2>&1
set "AIO_SECU_RC=!errorlevel!"
if "!AIO_SECU_RC!"=="2" (
    call :AIO_FIN 1 "Defender reste actif, Windows le prot%EG%ge. Menu [R] puis [D] pour finir."
) else (
    call :AIO_FIN !AIO_SECU_RC! "Certaines protections n'ont pas pu %EX%tre chang%EA%es."
)
set "AIO_SECU_RC="
call :AIO_DEBUT "V%EA%rification finale"
if "!AIO_BG_JOBS!"=="1" (
    if "!AIO_NIC_ASYNC!"=="1" call :AIO_ATTENDRE_CARTE
    if "!AIO_HOSTS_ASYNC!"=="1" if defined WINOPT_PS_PIPE call :PS_AWAIT HOSTS_BLOCK
    call :PS_AWAIT RESV RESV_STORAGE
    if "!AIO_TRIM_IN_PSHOST!"=="1" (
        call :PS_AWAIT TRIM
        if !errorlevel! NEQ 0 if not defined WINOPT_PS_PIPE call :TRIM_SSD_VOLUMES
        call :SHOW_TRIM_RESULT !errorlevel! >"!AIO_LOG!" 2>&1
    )
)
if "!PROFIL_USAGE!!PROFIL_POWER!"=="11" set "AIO_NVME=N"
if not defined HW_NVME set "AIO_NVME=N"
set "AIO_PREFS=!AIO_EXTRAS!!AIO_ALLURE!!AIO_VALORANT!!AIO_SECURITE!!AIO_NVME!"
call :SUIVI_PROFIL save
set "AIO_NB=!errorlevel!"
if !AIO_NB! GEQ 1000 (set "AIO_SAVE_RC=0") else (set "AIO_SAVE_RC=1")
if "!AIO_SAVE_RC!"=="0" (
    set "AIO_SAVED=!PROFIL_USAGE!!PROFIL_POWER!"
    set "AIO_DATE=aujourd'hui"
    set /a "AIO_NB-=1000"
) else set "AIO_NB="
call :AIO_FIN !AIO_SAVE_RC! "Vos r%EA%ponses n'ont pas pu %EX%tre enregistr%EA%es."

call :AFFICHER_RESUME_OPTIMISATION
for %%V in (AIO_BG_JOBS AIO_POWER_PRESELECTED AIO_PRECLEAN_RC AIO_PRECLEAN_KO AIO_NETWORK_RC AIO_POWER_RC AIO_NIC_ASYNC AIO_TCP_ASYNC AIO_RECALL_ASYNC AIO_HOSTS_ASYNC AIO_TRIM_IN_PSHOST AIO_POINT_ASYNC AIO_POINT_RC AIO_CLEAN_ASYNC AIO_CLEAN_RC AIO_LIBERE AIO_LIBERE_TXT AIO_WINOLD AIO_NB AIO_SAVE_RC AIO_DIR AIO_LOG AIO_TITRE AIO_ETAPE AIO_ALERTES DESACTIVER_IA DESACTIVER_ANIMATIONS) do set "%%V="
set "AIO_MODE=0"
goto :MENU_PRINCIPAL

:AIO_ATTENDRE_CARTE
call :PS_AWAIT NIC_CHAIN
if !errorlevel! EQU 0 (
    set "AIO_NIC_ASYNC=0"
    exit /b 0
)
if not defined WINOPT_PS_PIPE (
    call :SET_NIC_PROFILE !PROFIL_POWER! !PROFIL_USAGE!
    if !errorlevel! NEQ 0 set "AIO_NETWORK_RC=1"
    call :PS_CALL NIC_BINDINGS
) else (
    set "AIO_NETWORK_RC=1"
)
set "AIO_NIC_ASYNC=0"
if not "!AIO_NETWORK_RC!"=="0" call :AIO_ALERTE "Carte r%EA%seau : reconnectez le Wi-Fi ou red%EA%marrez si Internet manque."
exit /b 0

:AIO_SECURITE_APPLIQUER
set "SECU_RC=0"
if "!AIO_SECURITE!!AIO_SECU_AVANT!"=="AA" exit /b 0
if "!AIO_SECURITE!"=="A" (
    call :RESTAURER_PROTECTIONS_SECURITE || set "SECU_RC=1"
    if "!AIO_SECU_AVANT!"=="C" (
        call :ACTIVER_DEFENDER_SECTION || set "SECU_RC=1"
    ) else (
        call :RESTORE_DEFENDER_PERF_SECTION || set "SECU_RC=1"
    )
) else (
    call :APPLIQUER_PROFIL_SECURITE || set "SECU_RC=1"
    if "!AIO_SECURITE!!AIO_SECU_AVANT!"=="BC" call :ACTIVER_DEFENDER_SECTION || set "SECU_RC=1"
    if "!AIO_SECURITE!"=="B" call :ALLEGER_DEFENDER_SECTION || set "SECU_RC=1"
    if "!AIO_SECURITE!"=="C" (
        call :DESACTIVER_DEFENDER_SECTION
        if !errorlevel! NEQ 0 (
            call :ALLEGER_DEFENDER_SECTION
            set "SECU_RC=2"
            set "AIO_SECURITE=B"
        )
    )
)
set "AIO_SECU_AVANT=!AIO_SECURITE!"
exit /b !SECU_RC!

:AIO_PREFERENCES
set "AIO_PREF_ERREURS=0"
call :LIRE_ETATS
set "AIO_AVANT=!AIO_PREFS!"
if not defined AIO_AVANT set "AIO_AVANT=CAAA"
if "!AIO_AVANT:~0,1!"=="A" if not "!AIO_EXTRAS!"=="A" call :SAFE_SETTINGS restore
set "WINOPT_SAFE_GROUPS=privacy"
if "!AIO_EXTRAS!"=="A" set "WINOPT_SAFE_GROUPS=privacy background"
call :SAFE_SETTINGS apply
if !errorlevel! NEQ 0 set /a "AIO_PREF_ERREURS+=1"
set "WINOPT_SAFE_GROUPS="
call :SET_BROWSER_POLICIES setup
if !errorlevel! NEQ 0 set /a "AIO_PREF_ERREURS+=1"
if not "!AIO_EXTRAS!"=="C" (
    set "WINOPT_PS_ARG1=!AIO_EXTRAS!"
    call :PS_CALL RETIRER_APPLIS SHOW
    if !errorlevel! NEQ 0 set /a "AIO_PREF_ERREURS+=1"
    call :CORE_DESACTIVER_COPILOT
    if !errorlevel! NEQ 0 set /a "AIO_PREF_ERREURS+=1"
    call :CORE_DESACTIVER_RECALL
    if !errorlevel! NEQ 0 set /a "AIO_PREF_ERREURS+=1"
    call :CORE_DESACTIVER_IA_NAVIGATEURS
    if !errorlevel! NEQ 0 set /a "AIO_PREF_ERREURS+=1"
)
if "!AIO_EXTRAS!"=="A" (
    call :CORE_DESACTIVER_WIDGETS
    if !errorlevel! NEQ 0 set /a "AIO_PREF_ERREURS+=1"
)
if "!AIO_AVANT:~0,1!"=="A" if not "!AIO_EXTRAS!"=="A" call :CORE_ACTIVER_WIDGETS
if not "!AIO_AVANT:~0,1!"=="C" if "!AIO_EXTRAS!"=="C" (
    call :CORE_ACTIVER_COPILOT
    if !errorlevel! NEQ 0 set /a "AIO_PREF_ERREURS+=1"
    call :CORE_ACTIVER_IA_NAVIGATEURS
)
if "!AIO_ALLURE!"=="B" (
    call :DESACTIVER_ANIMATIONS_SECTION
    if !errorlevel! NEQ 0 set /a "AIO_PREF_ERREURS+=1"
) else if not "!ETAT_ANIMATIONS:COUP%EM%=!"=="!ETAT_ANIMATIONS!" (
    call :ACTIVER_ANIMATIONS_SECTION
    if !errorlevel! NEQ 0 set /a "AIO_PREF_ERREURS+=1"
)
if "!PROFIL_USAGE!!HW_VALORANT!!AIO_VALORANT!"=="01B" (
    call :APPLIQUER_VALORANT
    if !errorlevel! NEQ 0 set /a "AIO_PREF_ERREURS+=1"
)
exit /b !AIO_PREF_ERREURS!

:AIO_DEBUT
set "ETAPE_REFUSEE="
set /a "AIO_ETAPE+=1"
set "AIO_TITRE=%~1"
set "AIO_LOG=!AIO_DIR!\!AIO_ETAPE!.txt"
if defined ESC <nul set /p "=!ESC![2K!ESC![1G  !COLOR_CYAN![ .. ]!COLOR_RESET! !COLOR_WHITE!!AIO_TITRE!!COLOR_RESET!   !STYLE_GRIS!%EA%tape !AIO_ETAPE! sur 14!COLOR_RESET!"
exit /b 0

:AIO_FIN
if defined ESC <nul set /p "=!ESC![2K!ESC![1G"
if "%~1!ETAPE_REFUSEE!"=="0" (
    echo   !COLOR_GREEN![ OK ]!COLOR_RESET! !COLOR_WHITE!!AIO_TITRE!!COLOR_RESET!
    exit /b 0
)
echo   !COLOR_YELLOW![VOIR]!COLOR_RESET! !COLOR_WHITE!!AIO_TITRE!!COLOR_RESET!
call :AIO_ALERTE "%~2"
exit /b 0

:AIO_ALERTE
set /a "AIO_ALERTES+=1"
set "AIO_ALERTE_!AIO_ALERTES!=  - %~1"
exit /b 0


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

:MENU_PRINCIPAL
set "AIO_MODE=0"
if defined WINOPT_PS_PIPE if exist "!WINOPT_PS_DIR!\offline" set "HAS_INTERNET=0"
if defined WINOPT_PS_PIPE if exist "!WINOPT_PS_DIR!\online" set "HAS_INTERNET=1"
call :SCREEN_HEADER " WINDOWS OPTIMIZER"
set "HW_TYPE=PC fixe"
if "!DETECTE_PORTABLE!"=="1" set "HW_TYPE=PC portable"
if not "!HW_RAM!"=="0" set "HW_TYPE=!HW_TYPE!  -  !HW_RAM! Go RAM"
set "HW_NET="
if "!HAS_INTERNET!"=="1" set "HW_NET=  -  %COLOR_GREEN%En ligne%COLOR_RESET%"
if "!HAS_INTERNET!"=="0" set "HW_NET=  -  %COLOR_YELLOW%Hors ligne%COLOR_RESET%"
echo   %STYLE_GRIS%!HW_TYPE!!HW_NET!%COLOR_RESET%
set "HW_NET="
if defined AIO_SAVED if defined AIO_DATE (
    call :NOMMER_PROFIL
    echo   %COLOR_GREEN%Optimis%EA% !AIO_DATE!%COLOR_RESET%  %STYLE_GRIS%-  !AIO_USAGE_NAME!%COLOR_RESET%
)
echo.
echo   %STYLE_TOUCHE%[O]%COLOR_RESET% %STYLE_BOLD%%COLOR_GREEN%Tout optimiser%COLOR_RESET%   %COLOR_GREEN%^<- Recommand%EA%%COLOR_RESET%
if defined AIO_PREFS (
    echo       %STYLE_GRIS%Vos choix sont enregistr%EA%s. Relisez-les, puis lancez.%COLOR_RESET%
) else (
    echo       %STYLE_GRIS%Quelques questions simples, puis le script s'occupe de tout.%COLOR_RESET%
)
echo.
echo   %STYLE_GRIS%-------------------------------------------------------------------------%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[V]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%V%EA%rifier ou annuler%COLOR_RESET%
echo       %STYLE_GRIS%Contr%OX%ler votre PC ou revenir %AG% une date pass%EA%e.%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[R]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%R%EA%glages rapides%COLOR_RESET%
echo       %STYLE_GRIS%Couper ou remettre une option (IA, Defender, animations, %EA%nergie...).%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[A]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%Nettoyage et outils%COLOR_RESET%
echo       %STYLE_GRIS%Grand nettoyage, d%EA%sinstaller des applis, Edge, OneDrive.%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[Q]%COLOR_RESET% %STYLE_GRIS%Quitter%COLOR_RESET%
echo.
call :AZCHOICE OVRAQ "Menu [O/V/R/A/Q] : "
if !errorlevel! EQU 5 goto :END_SCRIPT
if !errorlevel! EQU 4 goto :MENU_OUTILS
if !errorlevel! EQU 3 goto :MENU_REGLAGES
if !errorlevel! EQU 2 goto :VERIFIER_PC
if !errorlevel! EQU 1 goto :TOUT_OPTIMISER
goto :END_SCRIPT

:AZCHOICE
<nul set /p "=!STYLE_BOLD!!COLOR_YELLOW!  "
choice /c %~1 /n /m "%~2"
if not errorlevel 1 exit 255
if errorlevel 250 (
    echo.
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Saisie clavier indisponible : arr%EX%t du script.%COLOR_RESET%
    exit 255
)
set "AZ_RC=!errorlevel!"
<nul set /p "=!COLOR_RESET!"
exit /b !AZ_RC!

:OPTIMISATIONS_SYSTEME
set "SYSTEM_SECTION_ERROR=0"
call :INIT_PROFILS
call :SCREEN_HEADER " SECTION 1 : OPTIMISATIONS SYST%EN%ME"
echo %COLOR_WHITE%  Ajuste la r%EA%activit%EA%, l'interface et la confidentialit%EA%,%COLOR_RESET%
echo %COLOR_WHITE%  les services et le d%EA%marrage de Windows.%COLOR_RESET%
echo.
if "!PROFIL_USAGE!"=="0" (
    echo %COLOR_WHITE%  Profil actif : %STYLE_BOLD%JEU%COLOR_RESET%%COLOR_WHITE% : R%EA%activit%EA% maximale%COLOR_RESET%
) else (
    echo %COLOR_WHITE%  Profil actif : %STYLE_BOLD%QUOTIDIEN%COLOR_RESET%%COLOR_WHITE% : Usage quotidien, stabilit%EA% et confort%COLOR_RESET%
)
echo.

REM  1.0 - Surcharges BCD des timers : suppression pour tous les profils.
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Suppression des surcharges BCD de diagnostic des timers...%COLOR_RESET%
call :RESET_BCD_TIMER_OVERRIDES
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Horloges platform et synchronisation TSC rendues a Windows.%COLOR_RESET%

REM  1.1 - Priorites CPU et planification
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%R%EA%glage de la r%EA%activit%EA% du syst%EG%me...%COLOR_RESET%
call :REG_BLOCK RBLK_19 && goto :REG_DONE_RBLK_19
REM WINOPT_REG_START RBLK_19
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v "Win32PrioritySeparation" /t REG_DWORD /d 38 /f >nul 2>&1 || set "STEP_ERRORS=1"
) else (
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\PriorityControl" /v "Win32PrioritySeparation" /t REG_DWORD /d 2 /f >nul 2>&1 || set "STEP_ERRORS=1"
)
REM WINOPT_REG_END RBLK_19
:REG_DONE_RBLK_19
call :GAME_PREFS ENERGIE !PROFIL_POWER!
call :STEP_RESULT "R%EA%glages de r%EA%activit%EA% appliqu%EA%s" "" "R%EA%glages de r%EA%activit%EA% appliqu%EA%s en partie"

REM  1.2 - Profil Gaming MMCSS SystemProfile\Tasks\Games
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Configuration du profil de jeu et de la r%EA%activit%EA% multim%EA%dia...%COLOR_RESET%
call :REG_BLOCK RBLK_20 && goto :REG_DONE_RBLK_20
REM WINOPT_REG_START RBLK_20
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Scheduling Category" /t REG_SZ /d "High" /f >nul 2>&1 || set "STEP_ERRORS=1"
) else (
    reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Scheduling Category" /t REG_SZ /d "Medium" /f >nul 2>&1 || set "STEP_ERRORS=1"
)
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile\Tasks\Games" /v "Priority" /t REG_DWORD /d 2 /f >nul 2>&1 || set "STEP_ERRORS=1"
REM WINOPT_REG_END RBLK_20
:REG_DONE_RBLK_20
call :STEP_RESULT "Profil de jeu et r%EA%activit%EA% multim%EA%dia configur%EA%s"

REM  1.3 - Interface Windows
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Optimisation de l'interface Windows...%COLOR_RESET%
call :REG_BLOCK RBLK_21 && goto :REG_DONE_RBLK_21
REM WINOPT_REG_START RBLK_21
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "ShowTaskViewButton" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "TaskbarMn" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "HideFileExt" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "DontPrettyPath" /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "IconsOnly" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "SeparateProcess" /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Chat" /v ChatIcon /t REG_DWORD /d 3 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v DisableSearchBoxSuggestions /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" /ve /t REG_SZ /d "" /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v Start_IrisRecommendations /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Start" /v ShowRecentList /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
if "!PROFIL_USAGE!"=="0" (
    reg add "HKCU\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v HideRecommendedSection /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoStartMenuMorePrograms /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
) else (
    reg delete "HKCU\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v HideRecommendedSection /f >nul 2>&1
    reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoStartMenuMorePrograms /f >nul 2>&1
)
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer" /v ShowFrequent /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer" /v DesktopProcess /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings" /v TaskbarEndTask /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
REM WINOPT_REG_END RBLK_21
:REG_DONE_RBLK_21

REM  1.4 - Telemetrie et vie privee
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation de la t%EA%l%EA%m%EA%trie et des publicit%EA%s...%COLOR_RESET%
call :REG_BLOCK RBLK_4 && goto :REG_DONE_RBLK_4
REM WINOPT_REG_START RBLK_4
reg add "HKCU\Software\Microsoft\InputPersonalization" /v "RestrictImplicitInkCollection" /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\InputPersonalization" /v "RestrictImplicitTextCollection" /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\InputPersonalization\TrainedDataStore" /v HarvestContacts /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Personalization\Settings" /v AcceptedPrivacyPolicy /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Control Panel\International\User Profile" /v HttpAcceptLanguageOptOut /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\SearchSettings" /v IsDeviceSearchHistoryEnabled /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\AutoplayHandlers" /v DisableAutoplay /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Windows.SystemToast.Suggested" /v Enabled /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\SystemSettings\AccountNotifications" /v EnableAccountNotifications /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v Start_AccountNotifications /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v Start_RecoPersonalizedSites /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"

reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "Max Cached Icons" /t REG_DWORD /d 8192 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v DisableThumbsDBOnNetworkFolders /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"

reg add "HKCU\Control Panel\Desktop" /v JPEGImportQuality /t REG_DWORD /d 100 /f >nul 2>&1 || set "STEP_ERRORS=1"
REM WINOPT_REG_END RBLK_4
:REG_DONE_RBLK_4
call :STEP_RESULT "Interface et confidentialit%EA% de base optimis%EA%es"

REM  1.5 - Telemetrie systeme et vie privee approfondie
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation de la t%EA%l%EA%m%EA%trie et des traceurs...%COLOR_RESET%
call :REG_BLOCK RBLK_5 && goto :REG_DONE_RBLK_5
REM WINOPT_REG_START RBLK_5
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DataCollection" /v "MaxTelemetryAllowed" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" /v "AllowTelemetry" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo" /v "Enabled" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\CloudContent" /v "DisableWindowsConsumerFeatures" /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\CloudContent" /v "DisableConsumerAccountStateContent" /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\CloudContent" /v "DisableSoftLanding" /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\SOFTWARE\Microsoft\Siuf\Rules" /v "NumberOfSIUFInPeriod" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting" /v "Disabled" /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Feedback" /v "AllowTelemetry" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Input\TIPC" /v "Enabled" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Device Metadata" /v "PreventDeviceMetadataFromNetwork" /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "ShowSyncProviderNotifications" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"

for %%V in (ContentDeliveryAllowed FeatureManagementEnabled OemPreInstalledAppsEnabled PreInstalledAppsEnabled PreInstalledAppsEverEnabled RemediationRequired RotatingLockScreenEnabled RotatingLockScreenOverlayEnabled SoftLandingEnabled SubscribedContentEnabled SubscribedContent-310093Enabled SubscribedContent-314563Enabled SubscribedContent-338380Enabled SubscribedContent-338381Enabled SubscribedContent-338387Enabled SubscribedContent-338393Enabled SubscribedContent-353694Enabled SubscribedContent-353696Enabled SubscribedContent-353698Enabled) do (
  reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v %%V /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
)

reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "AllowCortana" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "ShowCortanaButton" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" /v "BingSearchEnabled" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" /v "CortanaConsent" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
REM WINOPT_REG_END RBLK_5
:REG_DONE_RBLK_5
reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Appx\AppxAllUserStore" /s /k /f "Microsoft.549981C3F5F10" 2>nul | findstr /l /i "549981C3F5F10" | findstr /v /l /i "\\Config\\ \\Deprovisioned\\ \\Deleted\\ \\EndOfLife\\" >nul
if !errorlevel! EQU 0 powershell -NoProfile -Command "$ErrorActionPreference='SilentlyContinue'; Get-AppxPackage -AllUsers Microsoft.549981C3F5F10 -ErrorAction SilentlyContinue | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue; Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -eq 'Microsoft.549981C3F5F10' } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue" >nul 2>&1
call :REG_BLOCK RBLK_6 && goto :REG_DONE_RBLK_6
REM WINOPT_REG_START RBLK_6
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "ConnectedSearchUseWeb" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "AllowCloudSearch" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "AllowSearchToUseLocation" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\SearchSettings" /v "SafeSearchMode" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\SearchSettings" /v "IsAADCloudSearchEnabled" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\SearchSettings" /v "IsMSACloudSearchEnabled" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"

reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v "EnableActivityFeed" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v "PublishUserActivities" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v "UploadUserActivities" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
REM WINOPT_REG_END RBLK_6
:REG_DONE_RBLK_6
call :STEP_RESULT "R%EA%duction des diagnostics et suggestions demand%EA%e - selon l'%EA%dition"

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation des t%AX%ches planifi%EA%es de t%EA%l%EA%m%EA%trie...%COLOR_RESET%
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
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Certaines t%AX%ches de diagnostic n'ont pas pu %EX%tre d%EA%sactiv%EA%es.
) else (
    echo %COLOR_GREEN%[OK]%COLOR_RESET% T%AX%ches de diagnostic pr%EA%sentes confirm%EA%es d%EA%sactiv%EA%es.
)
set "WINOPT_TELEMETRY_TASKS="

for %%L in (AppModel Cellcore SQMLogger Diagtrack-Listener) do (
  reg add "HKLM\SYSTEM\CurrentControlSet\Control\WMI\Autologger\%%~L" /v Start /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
)
if "!IS_NORMAL_ECO_LAPTOP!"=="1" (
  reg add "HKLM\SYSTEM\CurrentControlSet\Control\WMI\Autologger\DiagLog" /v Start /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
) else (
  reg add "HKLM\SYSTEM\CurrentControlSet\Control\WMI\Autologger\DiagLog" /v Start /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
)
reg add "HKLM\SYSTEM\CurrentControlSet\Control\WMI\Autologger\ReadyBoot" /v Start /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
call :STEP_RESULT "Journaux de diagnostic r%EA%duits"


echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Pr%EA%paration du blocage de la t%EA%l%EA%m%EA%trie...%COLOR_RESET%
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
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Fichier hosts non modifie. Les autres r%EA%glages continuent.%COLOR_RESET%
) else if "!HOSTS_RC!"=="0" (
    echo %COLOR_GREEN%[OK]%COLOR_RESET% %COLOR_WHITE%Bloc de t%EA%l%EA%m%EA%trie ajout%EA% au fichier hosts%COLOR_RESET%
    if not "!AIO_MODE!"=="1" ipconfig /flushdns >nul 2>&1
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Defender peut signaler le bloc de t%EA%l%EA%m%EA%trie du fichier hosts. Retrait : [R], [H], [C].%COLOR_RESET%
) else (
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Fichier hosts non modifie. Les autres r%EA%glages continuent.%COLOR_RESET%
)
set "HOSTS_RC="
set "HOSTS="

REM  1.6 - Services optimises
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Pr%EA%paration du r%EA%glage des services Windows...%COLOR_RESET%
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
  echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% V%EA%rification des services indisponible.
  set "SYSTEM_SECTION_ERROR=1"
) else if "!SERVICE_CONFIG_FAILED!"=="0" (
  echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%R%EA%glages des services confirmes. V%EA%rifiez vos usages avant red%EA%marrage.%COLOR_RESET%
) else (
  echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Services non confirmes : !SERVICE_CONFIG_FAILED!.
  set "SYSTEM_SECTION_ERROR=1"
)
if !SERVICE_CONFIG_SKIPPED! GTR 0 echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Services absents ignor%EA%s : !SERVICE_CONFIG_SKIPPED!. Aucune entr%EA%e cr%EA%%EA%e%COLOR_RESET%
set "SERVICE_CONFIG_SKIPPED="
set "SERVICE_CONFIG_FAILED="

REM  1.7 - Optimisations demarrage et systeme
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Optimisations syst%EG%me diverses...%COLOR_RESET%
call :REG_BLOCK RBLK_7 && goto :REG_DONE_RBLK_7
REM WINOPT_REG_START RBLK_7
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize" /v "StartupDelayInMSec" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize" /v "WaitForIdleState" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\AppCompat" /v "DisableInventory" /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\AppCompat" /v "DisableUAR" /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\AppCompat" /v "AITEnable" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Configuration Manager" /v EnablePeriodicBackup /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
REM WINOPT_REG_END RBLK_7
:REG_DONE_RBLK_7
call :STEP_RESULT "Optimisations d%EA%marrage et stockage termin%EA%es"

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
        echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Option Devenir Proprietaire ajout%EA%e au menu contextuel.%COLOR_RESET%
    ) else (
        echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Verbe runas : ajout incomplet, capture conserv%EA%e.%COLOR_RESET%
    )
) else (
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Verbe runas inchang%EA% : capture incompl%EG%te ou ancien %EA%tat inconnu.%COLOR_RESET%
)
set "RUNAS_CAPTURE_RC="
set "RUNAS_APPLY_RC="

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Application des r%EA%glages de confidentialit%EA% avances...%COLOR_RESET%
call :REG_BLOCK RBLK_8 && goto :REG_DONE_RBLK_8
REM WINOPT_REG_START RBLK_8
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Handwriting" /v Enabled /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\TabletPC" /v PreventHandwritingDataSharing /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\PerfTrack" /v Disabled /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Diagnostics\PerfTrack" /v Enabled /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
REM WINOPT_REG_END RBLK_8
:REG_DONE_RBLK_8
call :STEP_RESULT "R%EA%glages de confidentialit%EA% avanc%EA%s appliqu%EA%s"

REM  1.9 - Navigateurs
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Optimisation navigateurs...%COLOR_RESET%
call :REG_BLOCK RBLK_9 && goto :REG_DONE_RBLK_9
REM WINOPT_REG_START RBLK_9
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v HideFirstRunExperience /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Policies\Microsoft\Edge" /v UserFeedbackAllowed /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
REM WINOPT_REG_END RBLK_9
:REG_DONE_RBLK_9
for %%B in ("Microsoft\Edge" "Google\Chrome") do (
    reg query "HKCU\Software\Policies\%%~B" /v DnsOverHttpsTemplates 2>nul | findstr /i /r /c:"REG_SZ  *https://cloudflare-dns\.com/dns-query$" >nul 2>&1
    if !errorlevel! EQU 0 reg delete "HKCU\Software\Policies\%%~B" /v DnsOverHttpsTemplates /f >nul 2>&1
)
if not "!AIO_MODE!"=="1" (
    set "WINOPT_SAFE_GROUPS=privacy"
    call :SAFE_SETTINGS apply
    if !errorlevel! NEQ 0 set "SYSTEM_SECTION_ERROR=1"
    set "WINOPT_SAFE_GROUPS="
    call :SET_BROWSER_POLICIES setup
    if !errorlevel! EQU 0 (
        call :STEP_RESULT "Optimisation des navigateurs demand%EA%e"
    ) else (
        echo %COLOR_YELLOW%[ATTENTION]%COLOR_RESET% %COLOR_WHITE%Strat%EA%gies des navigateurs appliqu%EA%es partiellement.%COLOR_RESET%
    )
) else (
    call :STEP_RESULT "Optimisation des navigateurs demand%EA%e"
)

REM  1.10 - Desactivation du stockage reserve
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation du stockage r%EA%serv%EA% Windows...%COLOR_RESET%
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\ReserveManager" /v PassedPolicy /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
if "!AIO_BG_JOBS!"=="1" if defined WINOPT_PS_PIPE (
    rem RESV runs in parallel and is awaited before AIO summary
) else (
    call :PS_CALL RESV_STORAGE
)
call :STEP_RESULT "D%EA%sactivation du stockage r%EA%serv%EA% demand%EA%e"
echo %COLOR_WHITE%Windows appliquera ce r%EA%glage selon son %EA%tat.%COLOR_RESET%

REM  1.11 - Desactivation P2P Windows Update (Delivery Optimization)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation du P2P Windows Update...%COLOR_RESET%
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" /v DODownloadMode /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
call :STEP_RESULT "Mises a jour Windows t%EA%l%EA%charg%EA%es depuis Microsoft uniquement"

REM  1.12 - Le Store reste accessible. Ancien refus NTFS retire du profil.

REM  1.13 - Affichage du code erreur BSoD
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation de l'affichage des cod%EA%s erreur BSoD...%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\CrashControl" /v DisplayParameters /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
call :STEP_RESULT "Cod%EA%s d'erreur BSoD visibles pour faciliter le diagnostic"

REM  1.14 - F1 et les inscriptions COM restent intacts.

REM  1.15 - Optimisations audio (latence)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation de l'att%EA%nuation audio Windows...%COLOR_RESET%
reg add "HKCU\Software\Microsoft\Multimedia\Audio" /v UserDuckingPreference /t REG_DWORD /d 3 /f >nul 2>&1 || set "STEP_ERRORS=1"
call :STEP_RESULT "Att%EA%nuation audio d%EA%sactiv%EA%e, y compris pendant les appels"

REM  1.16 - Desactivation Windows Platform Binary Table (WPBT)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation de WPBT pour limiter les logiciels pr%EA%install%EA%s...%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager" /v DisableWpbtExecution /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
call :STEP_RESULT "WPBT d%EA%sactive"

REM  1.17 - Intel Thread Director / Core Parking
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Configuration de la planification des coeurs du processeur...%COLOR_RESET%
set "STEP_ERRORS=0"
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\93b8b6dc-0698-4d1c-9ee4-0644e900c85d" /v Attributes /t REG_DWORD /d 2 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318584" /v Attributes /t REG_DWORD /d 2 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318583" /v Attributes /t REG_DWORD /d 2 /f >nul 2>&1 || set "STEP_ERRORS=1"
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

exit /b !SYSTEM_SECTION_ERROR!

:OPTIMISATIONS_MEMOIRE
call :INIT_PROFILS
call :SCREEN_HEADER " SECTION 2 : OPTIMISATIONS M%EM%MOIRE"
echo %COLOR_WHITE%  Configure la RAM, le fichier d'%EA%change, Prefetch, FTH et la%COLOR_RESET%
echo %COLOR_WHITE%  compression m%EA%moire selon la RAM d%EA%tect%EA%e.%COLOR_RESET%
echo.
if "!PROFIL_POWER!"=="0" (
    echo %COLOR_WHITE%  %EM%nergie active : %STYLE_BOLD%Performance max%COLOR_RESET%
) else (
    echo %COLOR_WHITE%  %EM%nergie active : %STYLE_BOLD%%EM%CO%COLOR_RESET%
)
echo %COLOR_WHITE%  Compression m%EA%moire d%EA%sactiv%EA%e si la RAM d%EA%passe 8 Gio.%COLOR_RESET%
echo.

REM  2.1 - Memory Management
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Optimisation de la gestion m%EA%moire...%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v "ClearPageFileAtShutdown" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
call :STEP_RESULT "Gestion m%EA%moire optimis%EA%e"

REM  2.2 - Prefetch/SysMain
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Configuration de Prefetch et SuperFetch...%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" /v EnableSuperfetch /t REG_DWORD /d 3 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" /v EnablePrefetcher /t REG_DWORD /d 3 /f >nul 2>&1 || set "STEP_ERRORS=1"
call :STEP_RESULT "Prefetch et SuperFetch configur%EA%s pour acc%EA%l%EA%rer le chargement"

call :SET_MEMORY_POWER_PROFILE
set "MEMORY_POWER_PROFILE_RC=!errorlevel!"
if not "!MEMORY_POWER_PROFILE_RC!"=="0" echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Le profil m%EA%moire reste partiellement appliqu%EA%.%COLOR_RESET%

exit /b !MEMORY_POWER_PROFILE_RC!

:OPTIMISATIONS_DISQUES
call :INIT_PROFILS
call :SCREEN_HEADER " SECTION 3 : OPTIMISATIONS DISQUES ET STOCKAGE"
echo %COLOR_WHITE%  Cette section conserve le TRIM et la maintenance Windows,%COLOR_RESET%
echo %COLOR_WHITE%  puis adapte NTFS et les chemins longs au profil choisi.%COLOR_RESET%
echo.
echo.

REM  3.1 - TRIM et restauration des heuristiques NTFS
set "NTFS_RC=0"
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation du TRIM et r%EA%glages NTFS du profil...%COLOR_RESET%
fsutil behavior set disabledeletenotify 0 >nul 2>&1
fsutil behavior set disabledeletenotify refs 0 >nul 2>&1
call :REG_BLOCK RBLK_22 && goto :REG_DONE_RBLK_22
REM WINOPT_REG_START RBLK_22
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v NtfsDisableLastAccessUpdate /t REG_DWORD /d 0x80000001 /f >nul 2>&1 || set "NTFS_RC=1"
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v NtfsDisable8dot3NameCreation /t REG_DWORD /d 1 /f >nul 2>&1 || set "NTFS_RC=1"
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v NtfsMemoryUsage /t REG_DWORD /d 2 /f >nul 2>&1 || set "NTFS_RC=1"
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v NtfsMftZoneReservation /t REG_DWORD /d 2 /f >nul 2>&1 || set "NTFS_RC=1"
) else (
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v NtfsDisableLastAccessUpdate /t REG_DWORD /d 0x80000002 /f >nul 2>&1 || set "NTFS_RC=1"
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v NtfsDisable8dot3NameCreation /t REG_DWORD /d 2 /f >nul 2>&1 || set "NTFS_RC=1"
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v NtfsMemoryUsage /t REG_DWORD /d 0 /f >nul 2>&1 || set "NTFS_RC=1"
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\FileSystem" /v NtfsMftZoneReservation /t REG_DWORD /d 0 /f >nul 2>&1 || set "NTFS_RC=1"
)
REM WINOPT_REG_END RBLK_22
:REG_DONE_RBLK_22
if not "!NTFS_RC!"=="0" (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Windows a refus%EA% un r%EA%glage NTFS.%COLOR_RESET%
) else if "!PROFIL_USAGE!"=="0" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%NTFS all%EA%g%EA% pour Gaming : dates d'acc%EG%s et noms courts coup%EA%s, caches doubles%COLOR_RESET%
) else (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%R%EA%glages NTFS rendus a Windows%COLOR_RESET%
)
set "NTFS_RC="
call :GAME_PREFS DISQUE !PROFIL_POWER!
if "!PROFIL_USAGE!"=="0" (
    call :STEP_RESULT "Compression NTFS : choix adapt%EA% %AG% ce PC" "" "Compression NTFS non r%EA%gl%EA%e"
) else (
    call :STEP_RESULT "Compression NTFS rendue %AG% son %EA%tat d'origine" "" "Compression NTFS non r%EA%tablie"
)

REM  3.2 - Chemins longs NTFS
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Chemins longs de plus de 260 caract%EG%res...%COLOR_RESET%
call :GAME_PREFS CHEMINS !PROFIL_POWER!
if "!PROFIL_USAGE!"=="0" (call :STEP_RESULT "Support des chemins longs activ%EA% pour Gaming") else (call :STEP_RESULT "Chemins longs rendus %AG% leur %EA%tat d'origine")

REM  3.3 - TRIM sur volumes SSD
if "!AIO_MODE!"=="1" if "!AIO_TRIM_IN_PSHOST!"=="1" (
    echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%TRIM des SSD en arri%EG%re-plan pendant les optimisations.%COLOR_RESET%
    goto :TRIM_DEFERRED
)
if "!AIO_MODE!"=="1" if defined AIO_RUNTIME_PID (
    echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%TRIM des SSD en arri%EG%re-plan pendant les optimisations.%COLOR_RESET%
    goto :TRIM_DEFERRED
)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Pr%EA%paration de la v%EA%rification du TRIM...%COLOR_RESET%
call :TRIM_SSD_VOLUMES
call :SHOW_TRIM_RESULT !errorlevel!
:TRIM_DEFERRED

REM  3.4 - Pile NVMe prise en charge par Windows
set "DISQUES_RC=0"
set "NVME_ACTION=off"
if defined HW_NVME if not "!AIO_NVME!"=="B" if not "!PROFIL_USAGE!!PROFIL_POWER!"=="11" set "NVME_ACTION=on"
call :REGLER_NVME !NVME_ACTION!
if !errorlevel! EQU 4 (
    echo %COLOR_YELLOW%[IGNORE]%COLOR_RESET% %COLOR_WHITE%BitLocker actif sur %SystemDrive% : pilote NVMe natif ignor%EA% ^(risque de cl%EA% de r%EA%cup%EA%ration^).%COLOR_RESET%
) else if !errorlevel! NEQ 0 (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Windows a refus%EA% le changement de pilote NVMe.%COLOR_RESET%
    set "DISQUES_RC=1"
) else if "!NVME_ACTION!"=="on" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Pilote NVMe natif de Windows demand%EA%, actif au prochain d%EA%marrage%COLOR_RESET%
) else (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Pilote NVMe standard de Windows%COLOR_RESET%
)
set "NVME_ACTION="

REM  3.5 - Defragmentation automatique geree par Windows (TRIM automatique)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation de la maintenance automatique des disques...%COLOR_RESET%
schtasks /Change /TN "Microsoft\Windows\Defrag\ScheduledDefrag" /Enable >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Activation demand%EA%e : maintenance automatique des disques.%COLOR_RESET%

exit /b !DISQUES_RC!

:REGLER_NVME
set "WINOPT_PS_ARG1=%~1"
call :PS_CALL NVME_NATIF
set "NVME_RC=!errorlevel!"
set "WINOPT_PS_ARG1="
exit /b !NVME_RC!

:TRIM_SSD_VOLUMES
if "%~1"=="worker" (
    fsutil behavior set disabledeletenotify 0 >nul 2>&1
    fsutil behavior set disabledeletenotify refs 0 >nul 2>&1
)
powershell -NoProfile -ExecutionPolicy Bypass -Command "$c=@(foreach($line in [IO.File]::ReadAllLines($env:WINOPT_SELF_BACKUP_SOURCE)){if($line.StartsWith('::TRIMPS ')){$line.Substring(9)}});if($c[-1] -ne 'exit 0'){exit 1};& ([scriptblock]::Create($c-join[Environment]::NewLine))" >nul 2>&1
exit /b !errorlevel!

:SHOW_TRIM_RESULT
if "%~1"=="0" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%TRIM ex%EA%cut%EA% sur les volumes SSD. Prochain passage dans 30 jours%COLOR_RESET%
) else if "%~1"=="2" (
    echo %COLOR_CYAN%[IGNORE]%COLOR_RESET% %COLOR_WHITE%TRIM ignor%EA%. Passage d%EA%j%AG% effectu%EA% il y a moins de 30 jours%COLOR_RESET%
) else if "%~1"=="3" (
    echo %COLOR_CYAN%[IGNORE]%COLOR_RESET% %COLOR_WHITE%Aucun volume SSD trait%EA% par l'op%EA%ration TRIM%COLOR_RESET%
) else (
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Passage TRIM ignore ; le script continue.%COLOR_RESET%
)
exit /b 0

:PREPARER_NPI
set "NPI_DIR=%SystemRoot%\Temp\NPI_%~1%RANDOM%_%RANDOM%"
if not exist "!NPI_DIR!" mkdir "!NPI_DIR!" >nul 2>&1
set "NPI_TMP=!NPI_DIR!\nvidiaProfileInspector.exe.tmp"
set "NPI_NIP_TMP=!NPI_DIR!\Kaylers_profile.nip.tmp"
powershell -NoProfile -Command "try{$b=Join-Path $env:WINOPT_SOURCE_DIR 'Tools\NVIDIA Inspector';$s=Join-Path $b 'nvidiaProfileInspector.exe';if([IO.File]::Exists($s)){Copy-Item -LiteralPath $s -Destination $env:NPI_TMP -Force};$s2=Join-Path $b 'Kaylers_profile.nip';if([IO.File]::Exists($s2)){Copy-Item -LiteralPath $s2 -Destination $env:NPI_NIP_TMP -Force}}catch{}"
if exist "!NPI_TMP!" (
    set "WINOPT_PS_ARG1=!NPI_TMP!"
    call :PS_CALL NPI_VALIDATE
    if !errorlevel! EQU 0 (
        move /y "!NPI_TMP!" "!NPI_DIR!\nvidiaProfileInspector.exe" >nul 2>&1
    ) else del /f /q "!NPI_TMP!" >nul 2>&1
)
if not exist "!NPI_DIR!\nvidiaProfileInspector.exe" (
    curl.exe -fsSL --retry 2 --connect-timeout 15 --max-time 60 "!WINOPT_RELEASE_BASE_URL!/Tools/NVIDIA%%20Inspector/nvidiaProfileInspector.exe" -o "!NPI_TMP!" >nul 2>&1
    if !errorlevel! EQU 0 if exist "!NPI_TMP!" (
        set "WINOPT_PS_ARG1=!NPI_TMP!"
        call :PS_CALL NPI_VALIDATE
        if !errorlevel! EQU 0 (
            move /y "!NPI_TMP!" "!NPI_DIR!\nvidiaProfileInspector.exe" >nul 2>&1
        ) else del /f /q "!NPI_TMP!" >nul 2>&1
    ) else if exist "!NPI_TMP!" del /f /q "!NPI_TMP!" >nul 2>&1
)
if exist "!NPI_NIP_TMP!" move /y "!NPI_NIP_TMP!" "!NPI_DIR!\Kaylers_profile.nip" >nul 2>&1
if not exist "!NPI_DIR!\Kaylers_profile.nip" (
    curl.exe -fsSL --retry 2 --connect-timeout 15 --max-time 60 "!WINOPT_RELEASE_BASE_URL!/Tools/NVIDIA%%20Inspector/Kaylers_profile.nip" -o "!NPI_NIP_TMP!" >nul 2>&1
    if !errorlevel! EQU 0 if exist "!NPI_NIP_TMP!" (
        move /y "!NPI_NIP_TMP!" "!NPI_DIR!\Kaylers_profile.nip" >nul 2>&1
    ) else if exist "!NPI_NIP_TMP!" del /f /q "!NPI_NIP_TMP!" >nul 2>&1
)
set "WINOPT_PS_ARG1="
set "NPI_TMP="
set "NPI_NIP_TMP="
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
if not exist "!NPI_DIR!\nvidiaProfileInspector.exe" (
    echo [ERREUR] NVIDIA : nvidiaProfileInspector.exe absent ou integrite invalide.
    call :NETTOYER_NPI
    endlocal & exit /b 1
)
powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{$c=@([IO.File]::ReadAllLines($env:WINOPT_SELF_BACKUP_SOURCE)|Where-Object{$_.StartsWith('::NPIPS ')}|ForEach-Object{$_.Substring(8)});& ([scriptblock]::Create($c-join[Environment]::NewLine))}catch{Write-Host ('[ERREUR] NVIDIA : '+$_.Exception.GetBaseException().Message);exit 1}"
set "NPI_RC=!errorlevel!"
call :NETTOYER_NPI
endlocal & exit /b %NPI_RC%

:OPTIMISATIONS_GPU
call :INIT_PROFILS
set "GPU_SECTION_ERROR=0"
call :SCREEN_HEADER " SECTION 4 : OPTIMISATIONS GPU"
echo %COLOR_WHITE%  Am%EA%liore la r%EA%activit%EA% des jeux et r%EA%duit les captures en arri%EG%re-plan.%COLOR_RESET%
echo %COLOR_WHITE%  Les r%EA%glages s'adaptent %AG% votre profil et %AG% votre carte graphique.%COLOR_RESET%
echo.

if "!PROFIL_USAGE!"=="0" (
    echo %COLOR_WHITE%  Profil actif : %STYLE_BOLD%JEU%COLOR_RESET%%COLOR_WHITE% : Priorit%EA% %AG% la latence et %AG% la r%EA%activit%EA% du GPU%COLOR_RESET%
) else (
    echo %COLOR_WHITE%  Profil actif : %STYLE_BOLD%QUOTIDIEN%COLOR_RESET%%COLOR_WHITE% : Priorit%EA% %AG% la stabilit%EA% et %AG% la veille du GPU%COLOR_RESET%
)
echo.

REM  4.1 - GameDVR desactive - Game Mode ON
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation de l'enregistrement automatique de gameplay...%COLOR_RESET%
call :REG_BLOCK RBLK_13 && goto :REG_DONE_RBLK_13
REM WINOPT_REG_START RBLK_13
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR" /v "AppCaptureEnabled" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR" /v "AudioCaptureEnabled" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR" /v "CursorCaptureEnabled" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR" /v "HistoricalCaptureEnabled" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\GameBar" /v AutoGameModeEnabled /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\GameBar" /v UseNexusForGameBarEnabled /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\GameBar" /v "AllowAutoGameMode" /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\GameBar" /v "ShowStartupPanel" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v "AllowGameDVR" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
REM WINOPT_REG_END RBLK_13
:REG_DONE_RBLK_13
call :GAME_PREFS JEU !PROFIL_POWER!
if not "!STEP_ERRORS!"=="0" set "GPU_SECTION_ERROR=1"
call :STEP_RESULT "GameDVR d%EA%sactiv%EA%. Le mode Jeu reste actif pour les performances"

REM  4.2 - Preferences DirectX (profil-aware : Gaming=latence, Normal=confort visuel)
call :PS_CALL DIRECTX
if errorlevel 1 (
    set "GPU_SECTION_ERROR=1"
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Pr%EA%f%EA%rences DirectX non confirm%EA%es.
) else (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% Pr%EA%f%EA%rences DirectX trait%EA%es.
)

REM  4.3 - Mode MSI (GPU) et telemetrie NVIDIA
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%R%EA%glage des interruptions GPU...%COLOR_RESET%
set "STEP_ERRORS=0"
call :SET_DEVICE_MSI_PROFILE Display !PROFIL_USAGE!
if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1"
call :REG_BLOCK RBLK_23 && goto :REG_DONE_RBLK_23
REM WINOPT_REG_START RBLK_23
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SOFTWARE\NVIDIA Corporation\NvControlPanel2\Client" /v "OptInOrOutPreference" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
    reg add "HKLM\SOFTWARE\NVIDIA Corporation\Global\NvSvc\Telemetry" /v "FeatureControl" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
    reg add "HKLM\SOFTWARE\NVIDIA Corporation\Global\NvSvc\Telemetry" /v "NvMessageBus" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
) else (
    reg delete "HKLM\SOFTWARE\NVIDIA Corporation\NvControlPanel2\Client" /v "OptInOrOutPreference" /f >nul 2>&1
    for %%V in (FeatureControl NvMessageBus) do reg delete "HKLM\SOFTWARE\NVIDIA Corporation\Global\NvSvc\Telemetry" /v "%%V" /f >nul 2>&1
)
REM WINOPT_REG_END RBLK_23
:REG_DONE_RBLK_23
if not "!STEP_ERRORS!"=="0" set "GPU_SECTION_ERROR=1"
call :STEP_RESULT "Interruptions GPU reglees" "" "Reglage MSI GPU applique partiellement"

REM  4.4 - Desactivation AMD telemetry
if "!PROFIL_USAGE!"=="0" (echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation de la t%EA%l%EA%m%EA%trie AMD...%COLOR_RESET%) else (echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration des overrides de t%EA%l%EA%m%EA%trie AMD...%COLOR_RESET%)
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SOFTWARE\AMD\CN" /v "CollectGIData" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
    reg add "HKLM\SOFTWARE\ATI ACE\AUEPLauncher" /v "ReportProcessedEvents" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
) else (
    reg delete "HKLM\SOFTWARE\AMD\CN" /v "CollectGIData" /f >nul 2>&1
    reg delete "HKLM\SOFTWARE\ATI ACE\AUEPLauncher" /v "ReportProcessedEvents" /f >nul 2>&1
)
if "!PROFIL_USAGE!"=="0" (call :STEP_RESULT "T%EA%l%EA%m%EA%trie AMD d%EA%sactiv%EA%e") else (call :STEP_RESULT "Overrides AMD retir%EA%s")

REM  4.5 - NVIDIA Low Latency
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Nettoyage des anciens r%EA%glages de latence NVIDIA...%COLOR_RESET%
for /f "tokens=*" %%K in ('%WINOPT_QUERY_GPU_CLASS%') do (
    reg query "%%K" /v ProviderName 2>nul | findstr /i "NVIDIA" >nul 2>&1
    if !errorlevel! EQU 0 (
        for %%V in (LOWLATENCY Node3DLowLatency D3PCLatency F1TransitionLatency) do reg delete "%%K" /v "%%V" /f >nul 2>&1
    )
)
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Latence NVIDIA rendue au pilote.%COLOR_RESET%

REM  4.6 - HAGS Enable
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation de la planification GPU acc%EA%l%EA%r%EA%e...%COLOR_RESET%
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v HwSchMode /t REG_DWORD /d 2 /f >nul 2>&1 || set "STEP_ERRORS=1"
) else (
    reg delete "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers" /v HwSchMode /f >nul 2>&1
)
if "!PROFIL_USAGE!"=="0" (call :STEP_RESULT "Planification GPU acc%EA%l%EA%r%EA%e demand%EA%e") else (call :STEP_RESULT "Planification GPU rendue au comportement natif")
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Le gain d%EA%pend du GPU, du pilote et du jeu.%COLOR_RESET%
echo %COLOR_WHITE%Des saccades sont possibles selon la configuration.%COLOR_RESET%

REM  4.7 - Preemption GPU
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation de la gestion des priorit%EA%s GPU...%COLOR_RESET%
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Scheduler" /v EnablePreemption /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
) else (
    reg delete "HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Scheduler" /v EnablePreemption /f >nul 2>&1
)
call :STEP_RESULT "R%EA%glage des priorit%EA%s demand%EA% au pilote GPU"

REM  4.8 - NVIDIA Profile Inspector
if not "!HAS_NVIDIA!"=="1" (
    echo %COLOR_CYAN%[IGNORE]%COLOR_RESET% %COLOR_WHITE%NVIDIA Profile Inspector ignore. Aucun GPU NVIDIA detecte.%COLOR_RESET%
) else if "!PROFIL_USAGE!!PROFIL_POWER!"=="00" (
    call :APPLIQUER_PROFIL_NPI apply
    if !errorlevel! NEQ 0 set "GPU_SECTION_ERROR=1"
) else (
    call :APPLIQUER_PROFIL_NPI restore
    if !errorlevel! NEQ 0 set "GPU_SECTION_ERROR=1"
)

exit /b !GPU_SECTION_ERROR!

:OPTIMISATIONS_RESEAU
call :INIT_PROFILS
set "NETWORK_SECTION_ERROR=0"
call :SCREEN_HEADER " SECTION 5 : OPTIMISATIONS R%EM%SEAU ET INTERNET"
echo %COLOR_WHITE%  Am%EA%liore la r%EA%activit%EA% et la stabilit%EA% de la connexion.%COLOR_RESET%
echo %COLOR_WHITE%  R%EG%gle aussi l'%EA%nergie USB selon le profil choisi.%COLOR_RESET%
echo.

if "!PROFIL_USAGE!"=="0" (
    echo %COLOR_WHITE%  Profil actif : %STYLE_BOLD%JEU%COLOR_RESET%%COLOR_WHITE% : connexion et carte r%EA%seau r%EA%gl%EA%es pour la r%EA%activit%EA%.%COLOR_RESET%
) else (
    echo %COLOR_WHITE%  Profil actif : %STYLE_BOLD%QUOTIDIEN%COLOR_RESET%%COLOR_WHITE% : connexion et stabilit%EA% pr%EA%serv%EA%es.%COLOR_RESET%
)
if "!PROFIL_POWER!"=="0" (
    echo %COLOR_WHITE%  %EM%nergie active : %STYLE_BOLD%Performance max%COLOR_RESET%%COLOR_WHITE% : %EA%conomies de la carte r%EA%duites.%COLOR_RESET%
) else (
    echo %COLOR_WHITE%  %EM%nergie active : %STYLE_BOLD%%EM%CO%COLOR_RESET%%COLOR_WHITE% : %EA%conomie et autonomie prioritaires.%COLOR_RESET%
)
if "!IS_GAMING_ECO!"=="1" (
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Gaming et %EM%co combines : latence pr%EA%serv%EA%e.%COLOR_RESET%
    echo %COLOR_WHITE%La stabilit%EA% mobile et l'autonomie restent prioritaires.%COLOR_RESET%
    echo %COLOR_WHITE%     RSC et LSO activ%EA%s. Param%EG%tres Nagle et DelACK conserv%EA%s.%COLOR_RESET%
)
echo.

REM  5.1 - MMCSS reseau
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%R%EA%glage de la priorit%EA% r%EA%seau pour les applications multim%EA%dia...%COLOR_RESET%
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v SystemResponsiveness /t REG_DWORD /d 10 /f >nul 2>&1 || set "STEP_ERRORS=1"
) else (
    reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v SystemResponsiveness /t REG_DWORD /d 20 /f >nul 2>&1 || set "STEP_ERRORS=1"
)
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" /v NetworkThrottlingIndex /t REG_DWORD /d 10 /f >nul 2>&1 || set "STEP_ERRORS=1"
call :STEP_RESULT "Priorit%EA% r%EA%seau configur%EA%e selon l'usage"

REM  5.2 - Pile TCP/IP Win11
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%R%EA%glage de la connexion pour r%EA%duire les d%EA%lais...%COLOR_RESET%
if "!AIO_TCP_ASYNC!"=="1" (call :PS_AWAIT TCP NETSH_TCP) else call :SET_TCP_PROFILE
if errorlevel 1 (
    set "NETWORK_SECTION_ERROR=1"
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%R%EA%glages ou restauration TCP incomplets.%COLOR_RESET%
) else (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%R%EA%glages TCP appliqu%EA%s.%COLOR_RESET%
)

REM  5.3 - Parametres TCP registre
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Param%EG%tres TCP registre...%COLOR_RESET%
if "!PROFIL_USAGE!"=="0" (
    netsh int ipv4 set global loopbacklargemtu=disabled >nul 2>&1 || set "STEP_ERRORS=1"
    netsh int ipv6 set global loopbacklargemtu=disabled >nul 2>&1 || set "STEP_ERRORS=1"
) else (
    netsh int ipv4 set global loopbacklargemtu=enabled >nul 2>&1 || set "STEP_ERRORS=1"
    netsh int ipv6 set global loopbacklargemtu=enabled >nul 2>&1 || set "STEP_ERRORS=1"
)
call :REG_BLOCK RBLK_24 && goto :REG_DONE_RBLK_24
REM WINOPT_REG_START RBLK_24
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v EnablePMTUDiscovery /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v TcpMaxDataRetransmissions /t REG_DWORD /d 5 /f >nul 2>&1 || set "STEP_ERRORS=1"
) else (
    for %%V in (EnablePMTUDiscovery TcpMaxDataRetransmissions) do reg delete "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters" /v "%%V" /f >nul 2>&1
)
REM WINOPT_REG_END RBLK_24
:REG_DONE_RBLK_24
call :STEP_RESULT "Registre TCP configure"
REM  5.4 - MSI Mode cartes reseau
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%R%EA%glage des interruptions r%EA%seau...%COLOR_RESET%
call :SET_DEVICE_MSI_PROFILE Net !PROFIL_USAGE!
if !errorlevel! NEQ 0 (
    set "NETWORK_SECTION_ERROR=1"
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%R%EA%glage MSI r%EA%seau applique partiellement.%COLOR_RESET%
) else (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Interruptions r%EA%seau r%EA%gl%EA%es.%COLOR_RESET%
)


REM  5.6 - Nagle/DelACK (ECO/Normal->defaut natif, Gaming+MaxPerf->agressif)
echo %COLOR_WHITE%  Param%EG%tres TCP personnalis%EA%s conserv%EA%s. Pour les revoir : [V] - [D] - [B].%COLOR_RESET%

REM  5.7 - Optimisation cartes reseau
if "!PROFIL_POWER!"=="0" (
    if "!PROFIL_USAGE!"=="0" (
        echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%R%EA%glage de la connexion pour Gaming et Performance max...
        echo %COLOR_WHITE%Latence r%EA%duite, %EA%conomie d'%EA%nergie limit%EA%e.%COLOR_RESET%
    ) else (
        echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%R%EA%glage de la connexion pour Normal et Performance max...
        echo %COLOR_WHITE%Stabilit%EA% et performances privil%EA%gi%EA%es.%COLOR_RESET%
    )
) else (
    echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%R%EA%glage de la carte r%EA%seau pour le mode %EM%co...%COLOR_RESET%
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
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Certains r%EA%glages de la carte r%EA%seau non appliqu%EA%s.%COLOR_RESET%
) else if "!PROFIL_POWER!"=="0" (
    if "!PROFIL_USAGE!"=="0" (
        echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Profil r%EA%seau Gaming + Performance max demand%EA%.%COLOR_RESET%
    ) else (
        echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Profil r%EA%seau Normal + Performance max demand%EA%.%COLOR_RESET%
    )
) else (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Profil NIC %EM%co demande%COLOR_RESET%
)
if "!NIC_CONVERGENCE!"=="1" (
    set "NETWORK_SECTION_ERROR=1"
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%La convergence des cartes r%EA%seau reste partielle.%COLOR_RESET%
)
:NIC_PROFILE_ASYNC_STARTED
REM  5.8 - Gestion energie USB (impacte adaptateurs Wi-Fi USB, clavier, souris)
set "USB_POWER_DEFERRED=0"
if "!AIO_MODE!"=="1" set "USB_POWER_DEFERRED=1"
if "!USB_POWER_DEFERRED!"=="1" (
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Gestion USB diff%EA%r%EA%e a la section %EM%nergie pour %EA%viter un double passage.%COLOR_RESET%
) else (
    if "!PROFIL_POWER!"=="1" (
        echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Conservation de l'%EA%conomie d'%EA%nergie USB...%COLOR_RESET%
    ) else (
        echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%R%EA%duction de la gestion d'%EA%nergie USB pour limiter la latence...%COLOR_RESET%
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
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Priorit%EA% r%EA%seau de Fortnite...%COLOR_RESET%
call :GAME_PREFS "RESEAU CARTE" !PROFIL_POWER!
if not "!STEP_ERRORS!"=="0" set "NETWORK_SECTION_ERROR=1"
if "!PROFIL_USAGE!"=="0" (
    call :STEP_RESULT "Priorit%EA% r%EA%seau de Fortnite trait%EA%e" "" "Priorit%EA% r%EA%seau de Fortnite non r%EA%gl%EA%e"
) else (
    call :STEP_RESULT "Priorit%EA% r%EA%seau de Fortnite rendue %AG% son %EA%tat d'origine" "" "Priorit%EA% r%EA%seau de Fortnite non r%EA%tablie"
)

REM  5.10 - Nettoyage des protocoles reseau
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Configuration des composants r%EA%seau...%COLOR_RESET%
if "!AIO_NIC_ASYNC!"=="1" (
    rem NIC_BINDINGS runs in AIO_NIC_CHAIN after NICPS
) else (
    call :PS_CALL NIC_BINDINGS
)
if "!PROFIL_USAGE!"=="0" (echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%LLDP et Microsoft Network Adapter Multiplexor d%EA%sactiv%EA%s.%COLOR_RESET%) else (echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Bindings r%EA%seau rendus au stock mesure.%COLOR_RESET%)

REM  5.11 - Desactivation NetBIOS over TCP/IP
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation de NetBIOS sur TCP/IP...%COLOR_RESET%
for /f "tokens=*" %%i in ('reg query "HKLM\SYSTEM\CurrentControlSet\Services\NetBT\Parameters\Interfaces" /s ^| findstr /i /r "\\Tcpip_.*$" 2^>nul') do (
  if "!PROFIL_USAGE!"=="0" (
    reg add "%%i" /v NetbiosOptions /t REG_DWORD /d 2 /f >nul 2>&1 || set "STEP_ERRORS=1"
  ) else (
    reg add "%%i" /v NetbiosOptions /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
  )
)
if "!PROFIL_USAGE!"=="0" (call :STEP_RESULT "NetBIOS d%EA%sactive") else (call :STEP_RESULT "NetBIOS rendu au stock Windows")

REM  5.12 - RssBaseCpu (interrupts NIC decales du core 0)

if not "!AIO_NIC_ASYNC!"=="1" (
    ipconfig /flushdns >nul 2>&1
    nbtstat -R >nul 2>&1
    nbtstat -RR >nul 2>&1
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Caches de connexion purges.%COLOR_RESET%
) else (
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Purge des caches de connexion planifi%EA%e apr%EG%s le r%EA%glage r%EA%seau.%COLOR_RESET%
)

exit /b !NETWORK_SECTION_ERROR!

:OPTIMISATIONS_PERIPHERIQUES
call :INIT_PROFILS
set "PERIPH_SECTION_ERROR=0"
call :SCREEN_HEADER " SECTION 6 : OPTIMISATIONS CLAVIER ET SOURIS"
echo %COLOR_WHITE%  Configure la souris, le clavier, l'affichage DPI et les interruptions USB.%COLOR_RESET%
echo %COLOR_WHITE%  D%EA%sactive aussi certains raccourcis d'accessibilit%EA% selon le profil.%COLOR_RESET%
echo.

if "!PROFIL_USAGE!"=="0" (
    echo %COLOR_WHITE%  Profil actif : %STYLE_BOLD%JEU%COLOR_RESET%%COLOR_WHITE% : souris 1:1 sans acc%EA%l%EA%ration.%COLOR_RESET%
) else if "!IS_NORMAL_ECO_LAPTOP!"=="1" (
    echo %COLOR_WHITE%  Profil actif : %STYLE_BOLD%QUOTIDIEN + %EM%CO%COLOR_RESET%%COLOR_WHITE% : comportement pointeur Windows conserv%EA%.%COLOR_RESET%
) else (
    echo %COLOR_WHITE%  Profil actif : %STYLE_BOLD%QUOTIDIEN%COLOR_RESET%%COLOR_WHITE% : souris 1:1 sans acc%EA%l%EA%ration.%COLOR_RESET%
)
echo.

REM  6.1 - Souris optimisee
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Pr%EA%paration de la r%EA%activit%EA% souris...%COLOR_RESET%
if "!PROFIL_USAGE!"=="0" echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation de l'acc%EA%l%EA%ration de la souris...%COLOR_RESET%
call :REG_BLOCK RBLK_26 && goto :REG_DONE_RBLK_26
REM WINOPT_REG_START RBLK_26
if "!IS_NORMAL_ECO_LAPTOP!"=="1" (
    reg add "HKCU\Control Panel\Mouse" /v "MouseSpeed" /t REG_SZ /d "1" /f >nul 2>&1 || set "STEP_ERRORS=1"
    reg add "HKCU\Control Panel\Mouse" /v "MouseThreshold1" /t REG_SZ /d "6" /f >nul 2>&1 || set "STEP_ERRORS=1"
    reg add "HKCU\Control Panel\Mouse" /v "MouseThreshold2" /t REG_SZ /d "10" /f >nul 2>&1 || set "STEP_ERRORS=1"
) else (
    reg add "HKCU\Control Panel\Mouse" /v "MouseSpeed" /t REG_SZ /d "0" /f >nul 2>&1 || set "STEP_ERRORS=1"
    reg add "HKCU\Control Panel\Mouse" /v "MouseThreshold1" /t REG_SZ /d "0" /f >nul 2>&1 || set "STEP_ERRORS=1"
    reg add "HKCU\Control Panel\Mouse" /v "MouseThreshold2" /t REG_SZ /d "0" /f >nul 2>&1 || set "STEP_ERRORS=1"
)
reg add "HKCU\Control Panel\Mouse" /v "SnapToDefaultButton" /t REG_SZ /d "0" /f >nul 2>&1 || set "STEP_ERRORS=1"
if "!PROFIL_USAGE!"=="0" (
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\mouhid\Parameters" /v "TreatAbsolutePointerAsAbsolute" /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\mouhid\Parameters" /v "TreatAbsoluteAsRelative" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
) else (
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\mouhid\Parameters" /v "TreatAbsolutePointerAsAbsolute" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\mouhid\Parameters" /v "TreatAbsoluteAsRelative" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
)
REM WINOPT_REG_END RBLK_26
:REG_DONE_RBLK_26
if "!PROFIL_USAGE!"=="0" (
    call :STEP_RESULT "Acc%EA%l%EA%ration souris d%EA%sactiv%EA%e - Mouvement 1:1 actif"
) else if "!IS_NORMAL_ECO_LAPTOP!"=="1" (
    call :STEP_RESULT "Comportement pointeur Windows conserv%EA% pour Normal + %EM%co sur portable"
) else (
    call :STEP_RESULT "Acc%EA%l%EA%ration souris conserv%EA%e d%EA%sactiv%EA%e pour ce profil Normal"
)
call :STEP_RESULT "Files d'attente souris et clavier demand%EA%es aux valeurs Windows"
call :STEP_RESULT "Param%EG%tres souris et HID optimis%EA%s"

REM  6.2 - Clavier optimise
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Optimisation de la r%EA%activit%EA% clavier...%COLOR_RESET%
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%File clavier demand%EA%e a 100 entr%EA%es, valeur de Windows.%COLOR_RESET%

REM  6.3 - Win8 Scaling (Profil GAMING uniquement)
echo %COLOR_CYAN%[IGNORE]%COLOR_RESET% %COLOR_WHITE%Mise %AG% l'%EA%chelle Windows conserv%EA%e.%COLOR_RESET%

REM  6.4 - MSI Mode Universel (Latence Peripheriques)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%R%EA%glage des interruptions USB, Audio HD et affinit%EA% IRQ...%COLOR_RESET%
set "STEP_ERRORS=0"
call :SET_DEVICE_MSI_PROFILE USB !PROFIL_USAGE!
if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1"
call :SET_DEVICE_MSI_PROFILE Audio !PROFIL_USAGE!
if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1"
call :SET_IRQ_AFFINITY_PROFILE !PROFIL_USAGE!
if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1"
if not "!STEP_ERRORS!"=="0" set "PERIPH_SECTION_ERROR=1"
call :STEP_RESULT "Interruptions USB, Audio HD et affinite IRQ reglees" "" "Reglage MSI/IRQ applique partiellement"



REM  6.5 - Raccourcis d'accessibilite selon le profil
if "!PROFIL_USAGE!"=="0" (echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation des raccourcis d'accessibilit%EA%...%COLOR_RESET%) else (echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration des raccourcis d'accessibilit%EA%...%COLOR_RESET%)
call :GAME_PREFS CLAVIER !PROFIL_POWER!
if not "!STEP_ERRORS!"=="0" (
    set "PERIPH_SECTION_ERROR=1"
    call :STEP_RESULT "" "" "Touches filtres r%EA%gl%EA%es en partie"
)
call :REG_BLOCK RBLK_27 && goto :REG_DONE_RBLK_27
REM WINOPT_REG_START RBLK_27
if "!PROFIL_USAGE!"=="0" (
    reg add "HKCU\Control Panel\Accessibility\StickyKeys" /v "Flags" /t REG_SZ /d "0" /f >nul 2>&1 || set "STEP_ERRORS=1"
    reg add "HKCU\Control Panel\Accessibility\FilterKeys" /v "Flags" /t REG_SZ /d "0" /f >nul 2>&1 || set "STEP_ERRORS=1"
    reg add "HKCU\Control Panel\Accessibility\ToggleKeys" /v "Flags" /t REG_SZ /d "0" /f >nul 2>&1 || set "STEP_ERRORS=1"
) else (
    reg add "HKCU\Control Panel\Accessibility\StickyKeys" /v "Flags" /t REG_SZ /d "510" /f >nul 2>&1 || set "STEP_ERRORS=1"
    reg add "HKCU\Control Panel\Accessibility\ToggleKeys" /v "Flags" /t REG_SZ /d "62" /f >nul 2>&1 || set "STEP_ERRORS=1"
)
REM WINOPT_REG_END RBLK_27
:REG_DONE_RBLK_27
if "!PROFIL_USAGE!"=="0" (call :STEP_RESULT "Raccourcis d'accessibilit%EA% d%EA%sactiv%EA%s") else (call :STEP_RESULT "Raccourcis d'accessibilit%EA% rendus au stock Windows")

REM  6.6 - HID parse optimise

exit /b !PERIPH_SECTION_ERROR!

:DESACTIVER_ECONOMIES_ENERGIE
set "PROFIL_POWER=0"
call :INIT_PROFILS
call :PREPARE_TIMER
call :SCREEN_HEADER " APPLICATION DU MODE PERFORMANCE MAX"
echo %COLOR_WHITE%  Performance max garde le processeur et le GPU disponibles.%COLOR_RESET%
echo %COLOR_WHITE%  Le stockage, l'USB, le PCIe et le r%EA%seau restent plus r%EA%actifs.%COLOR_RESET%
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Consommation, temp%EA%rature et bruit peuvent augmenter.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Le mode %EM%co limite la consommation et l'action reste r%EA%versible.%COLOR_RESET%
echo.

REM  7.1 - Activation du plan Ultimate Performance
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation du plan Ultimate Performance...%COLOR_RESET%
set "POWER_PLAN_ALREADY_ACTIVE=0"
if "!AIO_MODE!"=="1" if "!AIO_POWER_PRESELECTED!"=="1" set "POWER_PLAN_ALREADY_ACTIVE=1"
if "!POWER_PLAN_ALREADY_ACTIVE!"=="1" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Plan Ultimate Performance d%EA%j%AG% actif pour Tout optimiser%COLOR_RESET%
) else (
    call :SELECT_TARGET_POWER_SCHEME 0
    if !errorlevel! NEQ 0 (
        echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Impossible de cr%EA%er ou d'activer le plan Ultimate Performance.%COLOR_RESET%
        set "POWER_PLAN_ALREADY_ACTIVE="
        exit /b 1
    )
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Plan Ultimate Performance activ%EA% et v%EA%rifi%EA%.%COLOR_RESET%
)
set "POWER_PLAN_ALREADY_ACTIVE="

REM  7.2 - GPU Power Management (ULPS & PowerMizer)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%R%EA%glage de la gestion d'%EA%nergie du GPU AMD et NVIDIA...%COLOR_RESET%
set "STEP_ERRORS=0"
for /f "tokens=*" %%K in ('%WINOPT_QUERY_GPU_CLASS%') do (
  reg query "%%K" /v ProviderName 2>nul | findstr /i /c:"Advanced Micro Devices" /c:"ATI Technologies" >nul 2>&1
  if !errorlevel! EQU 0 (
    reg add "%%K" /v EnableUlps /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
    reg add "%%K" /v EnableUlps_NA /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
  )
  reg query "%%K" /v ProviderName 2>nul | findstr /i "NVIDIA" >nul 2>&1
  if !errorlevel! EQU 0 (
    reg add "%%K" /v DisableDynamicPstate /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
    reg delete "%%K" /v RmDisableRegistryCaching /f >nul 2>&1
  )
)
call :STEP_RESULT "Gestion d'%EA%nergie du GPU r%EA%gl%EA%e pour les performances" "" "Gestion d'%EA%nergie du GPU r%EA%gl%EA%e en partie"

REM  7.3 - Parametres avances du plan d'alimentation (user standard)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Configuration avanc%EA%e du plan d'alimentation...%COLOR_RESET%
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
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Le processeur reste pr%EX%t a r%EA%pondre rapidement...%COLOR_RESET%
set "STEP_ERRORS=0"

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Les coeurs du processeur restent disponibles.%COLOR_RESET%
call :SET_POWERCFG_ACDC "54533251-82be-4824-96c1-47b60b740d00 0cc5b647-c1df-4637-891a-dec35c318583 100" "54533251-82be-4824-96c1-47b60b740d00 4d2b0152-7d5c-498b-88e2-34345392a2c5 5000"
call :STEP_RESULT "Coeurs de processeur maintenus disponibles" "" "Reglages de repartition des coeurs partiellement appliques"

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Le processeur %EA%vite la mise en veille automatique des coeurs.%COLOR_RESET%
call :SET_POWERCFG_ACDC "54533251-82be-4824-96c1-47b60b740d00 0cc5b647-c1df-4637-891a-dec35c318584 100"
call :STEP_RESULT "Reglage des coeurs demande" "" "Reglage des coeurs partiellement applique"

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Verrouillage du boost CPU, EPP et C-States...%COLOR_RESET%
call :SET_POWERCFG_ACDC "54533251-82be-4824-96c1-47b60b740d00 36687f9e-e3a5-4dbf-b1dc-15eb381c6863 0" "54533251-82be-4824-96c1-47b60b740d00 36687f9e-e3a5-4dbf-b1dc-15eb381c6864 0" "54533251-82be-4824-96c1-47b60b740d00 be337238-0d82-4146-a960-4f3749d470c7 2" "54533251-82be-4824-96c1-47b60b740d00 5d76a2ca-e8c0-402f-a133-2158492d58ad 0"
call :STEP_RESULT "Boost CPU, EPP et C-States verrouilles pour Performance max" "" "Reglages boost CPU / EPP partiellement appliques"

REM  7.5 - Desactivation economies d'energie USB et peripheriques HID/USB
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%R%EA%duction de la mise en veille des p%EA%riph%EA%riques...%COLOR_RESET%
set "STEP_ERRORS=0"
call :SET_USB_POWER 0 1
if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1"
call :STEP_RESULT "Mise en veille des peripheriques HID et USB reduite" "" "Mise en veille des peripheriques HID et USB partiellement reduite"


REM  7.8 - Configuration generale du systeme d'alimentation
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Configuration du syst%EG%me d'alimentation...%COLOR_RESET%
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WcmSvc\GroupPolicy" /v fDisablePowerManagement /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Power" /v SleepStudyDisabled /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" /v SleepStudyDisabled /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
call :STEP_RESULT "Syst%EG%me d'alimentation r%EA%gl%EA% pour les performances"

REM  7.9 - Desactivation des Timer Coalescing et DPC
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Les interruptions du processeur sont r%EA%duites.%COLOR_RESET%
set "WINOPT_GTR_WAS_ON=0"
reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel" /v GlobalTimerResolutionRequests 2>nul | findstr /i "0x1" >nul 2>&1 && set "WINOPT_GTR_WAS_ON=1"
call :REG_BLOCK RBLK_17 && goto :REG_DONE_RBLK_17
REM WINOPT_REG_START RBLK_17
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel" /v GlobalTimerResolutionRequests /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power" /v EnergyEstimationEnabled /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
REM WINOPT_REG_END RBLK_17
:REG_DONE_RBLK_17
set "WINOPT_GTR_SET=0"
reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel" /v GlobalTimerResolutionRequests 2>nul | findstr /i "0x1" >nul 2>&1 && set "WINOPT_GTR_SET=1"
set "STR_TIMER_ERROR=0"
set "WINOPT_DTICK_WAS_ON=0"
call :PS_CALL BCD_DTICK
set "WINOPT_DTICK_RC=!errorlevel!"
if "!WINOPT_DTICK_RC!"=="0" set "WINOPT_DTICK_WAS_ON=1"
if "!WINOPT_DTICK_RC!"=="2" echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%%EM%tat pr%EA%c%EA%dent de Dynamic Tick inconnu.%COLOR_RESET%
set "WINOPT_DTICK_RC="
call :RESET_BCD_TIMER_OVERRIDES
set "WINOPT_DTICK_SET=0"
bcdedit /set disabledynamictick yes >nul 2>&1
if errorlevel 1 (
    set "STR_TIMER_ERROR=1"
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%%EM%chec de la configuration de Dynamic Tick dans le BCD.%COLOR_RESET%
) else (
    set "WINOPT_DTICK_SET=1"
    call :STEP_RESULT "D%EA%sactivation de Dynamic Tick inscrite dans le BCD. Red%EA%marrez pour appliquer un changement"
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
set "STR_VALID=0"
if exist "%STR_EXE%" (
    set "STR_TMP=%STR_EXE%"
    call :PS_CALL STR_VALIDATE
    if !errorlevel! EQU 0 set "STR_VALID=1"
    set "STR_TMP="
)
if "!STR_VALID!"=="1" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%SetTimerResolution d%EA%j%AG% installe dans %STR_DIR%%COLOR_RESET%
) else (
    call :INSTALL_STR_BINARY
    if !errorlevel! EQU 0 (
        set "STR_VALID=1"
        echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%SetTimerResolution installe dans %STR_DIR%%COLOR_RESET%
    ) else (
        set "STR_TIMER_ERROR=1"
        echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%SetTimerResolution non installe ; timer automatique indisponible.%COLOR_RESET%
    )
)
if "!STR_VALID!"=="1" (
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
    echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Mesure automatique de la r%EA%solution timer...%COLOR_RESET%
    call :CALIBRATE_TIMER_RESOLUTION
    if "!STR_BCD_CHANGED!"=="1" set "STR_DEFER_TIMER=1"
    if "!AIO_BG_JOBS!"=="1" set "STR_DEFER_TIMER=1"
    if "!STR_CAL_DELTA!"=="LOCKED" (
        set "STR_DEFER_TIMER=1"
        echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Timer contraint par un autre programme. Mesure limit%EA%e aux valeurs disponibles.%COLOR_RESET%
    )
    if "!STR_CAL_DELTA!"=="RETRY" (
        set "STR_DEFER_TIMER=1"
        echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Mesure bruit%EA%e. R%EA%solution mesur%EA%e provisoire activ%EA%e apr%EG%s le test.%COLOR_RESET%
    )
    if "!STR_CAL_DELTA!"=="ERROR" set "STR_DEFER_TIMER=1"
    if "!STR_DEFER_TIMER!"=="1" (
        call :RUN_STR_TIMER_PS install
        if errorlevel 1 (
            set "STR_TIMER_ERROR=1"
            echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Calibrage diff%EA%r%EA% non programme. Relancez %EM%nergie.%COLOR_RESET%
        ) else if "!STR_BCD_CHANGED!"=="1" (
            echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Calibrage automatique programme au prochain d%EA%marrage ^(apr%EG%s red%EA%marrage^).%COLOR_RESET%
        ) else (
            echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Calibrage automatique programme au prochain d%EA%marrage.%COLOR_RESET%
        )
    ) else (
        echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%R%EA%solution timer calibr%EA%e pour ce PC : !STR_RES! ^(ecart moyen !STR_CAL_DELTA! ms, ecart type !STR_CAL_STDEV! ms^).%COLOR_RESET%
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
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" /v PowerThrottlingOff /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
call :STEP_RESULT "R%EA%glage de la limitation automatique demand%EA%"

REM  7.12 - Desactivation ASPM
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Lien PCI Express g%EA%r%EA% par le plan d'alimentation.%COLOR_RESET%

REM  7.13 - Optimisations stockage et disques
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%R%EA%glage de la gestion d'%EA%nergie du stockage...%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Storage" /v StorageD3InModernStandby /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
call :SET_POWERCFG_ACDC "0012ee47-9041-4b5d-9b77-535fba8b1442 fc95af4d-40e7-4b6d-835a-56d131dbc80e 0" "0012ee47-9041-4b5d-9b77-535fba8b1442 dbc9e238-6de9-49e3-92cd-8c2b4946b472 0"
call :STEP_RESULT "Gestion d'%EA%nergie du stockage r%EA%gl%EA%e pour les performances"

REM  7.15 - GPU PreferMaxPerf

REM  7.17 - Energie PCIe
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation gestion d'%EA%nergie PCIe...%COLOR_RESET%
set "STEP_ERRORS=0"
call :SET_POWERCFG_ACDC "501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 0"
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\501a4d13-42af-4429-9fd1-a8218c268e20\ee12f906-d277-404b-b6da-e5fa1a576df5" /v Attributes /t REG_DWORD /d 0 /f >nul 2>&1
if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1"
call :STEP_RESULT "Gestion d'energie PCIe desactivee" "" "Gestion d'energie PCIe partiellement desactivee"

REM  7.18 - Convergence reseau du profil Energie (parcours manuel uniquement)
set "NIC_PROFILE_ERROR=0"
if not "!AIO_MODE!"=="1" (
    echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Synchronisation du profil r%EA%seau avec Performance max...%COLOR_RESET%
    if "!PROFIL_USAGE!"=="0" (
        netsh int tcp set global rsc=disabled >nul 2>&1 || set "NIC_PROFILE_ERROR=1"
    ) else (
        netsh int tcp set global rsc=enabled >nul 2>&1 || set "NIC_PROFILE_ERROR=1"
    )
    call :APPLIQUER_PACING_TCP
    call :GAME_PREFS "ENERGIE CARTE" 0
    if not "!STEP_ERRORS!"=="0" call :STEP_RESULT "" "" "R%EA%glages de r%EA%activit%EA% appliqu%EA%s en partie"
    call :SET_NIC_PROFILE 0 !PROFIL_USAGE!
    if !errorlevel! NEQ 0 set "NIC_PROFILE_ERROR=1"
    if "!NIC_PROFILE_ERROR!"=="1" (
        echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Synchronisation r%EA%seau appliqu%EA%e partiellement.%COLOR_RESET%
    ) else (
        echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Synchronisation avec Performance max demand%EA%e.%COLOR_RESET%
    )
    if "!NIC_CONVERGENCE!"=="1" (
        set "NIC_PROFILE_ERROR=1"
        echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%La convergence des cartes r%EA%seau reste partielle.%COLOR_RESET%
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
set "STR_VALID="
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
exit /b !ENERGY_SECTION_RC!

:RESTAURER_ECONOMIES_ENERGIE
set "PROFIL_POWER=1"
call :INIT_PROFILS
call :SCREEN_HEADER " APPLICATION DU MODE %EM%CO"
echo %COLOR_WHITE%  Applique le plan %EM%quilibr%EA% et les %EA%conomies d'%EA%nergie Windows.%COLOR_RESET%
echo %COLOR_WHITE%  Les surcharges du mode Performance max sont supprim%EA%es.%COLOR_RESET%
echo.

REM  7.0 - Activer Equilibre sans effacer les plans OEM/personnalises.
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Les plans personnalis%EA%s sont conserv%EA%s.%COLOR_RESET%
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation du plan %EM%quilibr%EA% Windows...%COLOR_RESET%
set "POWER_PLAN_ALREADY_ACTIVE=0"
if "!AIO_MODE!"=="1" if "!AIO_POWER_PRESELECTED!"=="1" set "POWER_PLAN_ALREADY_ACTIVE=1"
if "!POWER_PLAN_ALREADY_ACTIVE!"=="1" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Plan %EM%quilibre d%EA%j%AG% actif pour Tout optimiser.%COLOR_RESET%
) else (
    call :SELECT_TARGET_POWER_SCHEME 1
    if !errorlevel! NEQ 0 (
        echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Impossible d'activer le plan %EM%quilibr%EA%.%COLOR_RESET%
        set "POWER_PLAN_ALREADY_ACTIVE="
        exit /b 1
    )
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Plan %EM%quilibre activ%EA% et v%EA%rifi%EA%.%COLOR_RESET%
)
set "POWER_PLAN_ALREADY_ACTIVE="
set "POWER_MODE_ERROR=0"
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Retour au mode d'alimentation %EM%quilibr%EA%...%COLOR_RESET%
call :PS_CALL ECO_POWER_OVERLAY
set "WINOPT_OVR_RC=!errorlevel!"
if not "!WINOPT_OVR_RC!"=="0" (
    set "POWER_MODE_ERROR=1"
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Mode d'alimentation %EM%quilibr%EA% non confirm%EA%.%COLOR_RESET%
) else (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Mode d'alimentation %EM%quilibr%EA% demand%EA%.%COLOR_RESET%
)


REM  7.3 - USB Selective Suspend
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%R%EA%activation de la mise en veille s%EA%lective USB...%COLOR_RESET%
set "STEP_ERRORS=0"
call :SET_USB_POWER 1
if !errorlevel! NEQ 0 set /a "STEP_ERRORS+=1"
call :STEP_RESULT "Restauration de la gestion d'energie USB demandee" "" "Restauration de la gestion d'energie USB partiellement effectuee"

REM  7.4 - Timer Coalescing
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Suppression des surcharges Timer Coalescing...%COLOR_RESET%
call :REG_BLOCK RBLK_18 && goto :REG_DONE_RBLK_18
REM WINOPT_REG_START RBLK_18
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel" /v GlobalTimerResolutionRequests /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Windows" /v TimerCoalescing /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power" /v EnergyEstimationEnabled /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
REM WINOPT_REG_END RBLK_18
:REG_DONE_RBLK_18
call :RESET_BCD_TIMER_OVERRIDES
bcdedit /deletevalue disabledynamictick >nul 2>&1
call :PS_CALL ECO_HPET
call :STEP_RESULT "Timer Coalescing, BCD des timers et HPET rendus a Windows"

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
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Windows peut a nouveau r%EA%gler la r%EA%partition des t%AX%ches.%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\93b8b6dc-0698-4d1c-9ee4-0644e900c85d" /v Attributes /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
if not "!PROFIL_USAGE!"=="0" (
    powercfg /setacvalueindex SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 93b8b6dc-0698-4d1c-9ee4-0644e900c85d 5 >nul 2>&1 || set "STEP_ERRORS=1"
    powercfg /setdcvalueindex SCHEME_CURRENT 54533251-82be-4824-96c1-47b60b740d00 93b8b6dc-0698-4d1c-9ee4-0644e900c85d 5 >nul 2>&1 || set "STEP_ERRORS=1"
)
call :STEP_RESULT "R%EA%glage de la r%EA%partition des t%AX%ches demand%EA%"

REM  7.7 - Restaurer Core Parking (powercfg + visibilite panneau)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Les coeurs peuvent de nouveau se mettre en veille.%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318584" /v Attributes /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
call :STEP_RESULT "Mise en veille des coeurs rendue au plan %EM%quilibr%EA%"

REM  7.8 - Power Throttling
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Windows peut de nouveau limiter le processeur si n%EA%cessaire.%COLOR_RESET%
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" /v PowerThrottlingOff /f >nul 2>&1
reg query "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" /v PowerThrottlingOff >nul 2>&1 && set "STEP_ERRORS=1"
call :STEP_RESULT "Limitation automatique rendue a Windows"

REM  7.9 - Seuils d'economie d'energie (20 %% dans le plan Equilibre, pas de restauration necessaire)

REM  7.10 - ULPS (AMD) et PowerMizer (Auto)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration de la gestion d'%EA%nergie des GPU AMD et NVIDIA...%COLOR_RESET%
for /f "tokens=*" %%K in ('%WINOPT_QUERY_GPU_CLASS%') do (
  reg delete "%%K" /v EnableUlps /f >nul 2>&1
  reg delete "%%K" /v EnableUlps_NA /f >nul 2>&1
  reg delete "%%K" /v DisableDynamicPstate /f >nul 2>&1
  reg delete "%%K" /v RmDisableRegistryCaching /f >nul 2>&1
)

REM  7.11 - Economies d'energie reseau (NIC)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration des %EA%conomies d'%EA%nergie de la carte r%EA%seau...%COLOR_RESET%
set "NIC_ECO_PROFILE_ERROR=0"
powercfg /setacvalueindex SCHEME_CURRENT 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 0 >nul 2>&1
if errorlevel 1 set "NIC_ECO_PROFILE_ERROR=1"
powercfg /setdcvalueindex SCHEME_CURRENT 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 2 >nul 2>&1
if errorlevel 1 set "NIC_ECO_PROFILE_ERROR=1"
powercfg /setactive SCHEME_CURRENT >nul 2>&1
if errorlevel 1 set "NIC_ECO_PROFILE_ERROR=1"
if not "!AIO_MODE!"=="1" (
    netsh int tcp set global rsc=enabled >nul 2>&1 || set "NIC_ECO_PROFILE_ERROR=1"
    call :APPLIQUER_PACING_TCP
    call :SET_TCP_PROFILE RESTORE
    if !errorlevel! NEQ 0 set "NIC_ECO_PROFILE_ERROR=1"
    call :GAME_PREFS "ENERGIE CARTE" 1
    if not "!STEP_ERRORS!"=="0" call :STEP_RESULT "" "" "R%EA%glages de r%EA%activit%EA% r%EA%tablis en partie"
    call :SET_NIC_PROFILE 1 !PROFIL_USAGE!
    if !errorlevel! NEQ 0 set "NIC_ECO_PROFILE_ERROR=1"
    if "!NIC_CONVERGENCE!"=="1" set "NIC_ECO_PROFILE_ERROR=1"
)
if "!NIC_ECO_PROFILE_ERROR!"=="1" (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Restauration r%EA%seau appliqu%EA%e partiellement.%COLOR_RESET%
) else (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%R%EA%glages d'%EA%conomie de la carte r%EA%seau demandes%COLOR_RESET%
)

REM  7.12 - Visibilite des parametres processeur dans le panneau
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration de la visibilit%EA% des param%EG%tres processeur...%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\0cc5b647-c1df-4637-891a-dec35c318583" /v Attributes /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
call :STEP_RESULT "Visibilit%EA% des param%EG%tres restaur%EA%e"

REM  7.13 - ASPM (PCI Express)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration de la gestion d'%EA%nergie PCI Express...%COLOR_RESET%
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Gestion PCI Express rendue a Windows et au pilote.%COLOR_RESET%

REM  7.14 - Mise en veille des disques et stockage
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration des param%EG%tres de stockage...%COLOR_RESET%
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Storage" /v StorageD3InModernStandby /f >nul 2>&1
reg query "HKLM\SYSTEM\CurrentControlSet\Control\Storage" /v StorageD3InModernStandby >nul 2>&1 && set "STEP_ERRORS=1"
call :FOR_STORAGE_CLASS
call :STEP_RESULT "Param%EG%tres de stockage restaures"

REM  7.15 - Limites de latence I/O : IoLatencyCap, retire ci-dessus
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Limites de latence I/O restaur%EA%es%COLOR_RESET%

REM  7.16 - Gestion d'energie GPU

REM  7.17 - Gestion d'energie PCI
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Suppression des surcharges d'%EA%nergie PCI...%COLOR_RESET%
for /f "tokens=*" %%K in ('%WINOPT_QUERY_PCIE_CLASS%') do (
  reg delete "%%K" /v D3ColdSupported /f >nul 2>&1
)
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Gestion d'%EA%nergie PCI rendue aux pilotes.%COLOR_RESET%

REM  7.18 - Systeme d'alimentation
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration du syst%EG%me d'alimentation...%COLOR_RESET%
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WcmSvc\GroupPolicy" /v fDisablePowerManagement /f >nul 2>&1
reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows\WcmSvc\GroupPolicy" /v fDisablePowerManagement >nul 2>&1 && set "STEP_ERRORS=1"
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Power" /v SleepStudyDisabled /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" /v SleepStudyDisabled /f >nul 2>&1
reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" /v SleepStudyDisabled >nul 2>&1 && set "STEP_ERRORS=1"
call :STEP_RESULT "Syst%EG%me d'alimentation restaure"

REM  7.19 - Peripheriques ACPI/HID/PCI/USB
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration de l'%EA%conomie des p%EA%riph%EA%riques...%COLOR_RESET%
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Param%EG%tres d'%EA%conomie des p%EA%riph%EA%riques restaures%COLOR_RESET%

REM  7.20 - Gestion d'energie PCIe (visibilite panneau)
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration de la visibilit%EA% PCIe...%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\501a4d13-42af-4429-9fd1-a8218c268e20\ee12f906-d277-404b-b6da-e5fa1a576df5" /v Attributes /t REG_DWORD /d 2 /f >nul 2>&1 || set "STEP_ERRORS=1"
call :STEP_RESULT "Visibilit%EA% PCIe restaur%EA%e"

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
call :APPLIQUER_SECURITE_GAMING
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
call :SCREEN_HEADER " APPLICATION DU MODE DE S%EM%CURIT%EM% GAMING"
call :CAPTURE_SECURITY_BASELINE
if !errorlevel! NEQ 0 (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Base de s%EA%curit%EA% non sauvegard%EA%e ; aucune modification appliqu%EA%e.%COLOR_RESET%
    exit /b 1
)

call :REG_BLOCK RBLK_28 && goto :REG_DONE_RBLK_28
REM WINOPT_REG_START RBLK_28
for %%V in (MoveImages EnableGdsMitigation PerformMmioMitigation RestrictIndirectBranchPrediction EnableKvashadow KvaOpt DisableStibp EnableRetpoline DisableBranchPrediction) do reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v "%%V" /f >nul 2>&1
for %%V in (KernelSEHOPEnabled DisableExceptionChainValidation) do reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel" /v "%%V" /f >nul 2>&1
REM WINOPT_REG_END RBLK_28
:REG_DONE_RBLK_28
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%R%EA%glage des protections du processeur...%COLOR_RESET%
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v FeatureSettings /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v FeatureSettingsOverride /t REG_DWORD /d 33554435 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v FeatureSettingsOverrideMask /t REG_DWORD /d 3 /f >nul 2>&1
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
call :PROTECTIONS_LUES 1
if !errorlevel! NEQ 0 (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Windows a refus%EA% une partie du mode de s%EA%curit%EA% Gaming.%COLOR_RESET%
    exit /b 1
)
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Mode de s%EA%curit%EA% Gaming demand%EA%.%COLOR_RESET%
exit /b 0

:APPLIQUER_SECURITE_PERF_MAX
call :SCREEN_HEADER " APPLICATION DU MODE DE S%EM%CURIT%EM% PERFORMANCE MAX"
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Protections m%EA%moire et processeur r%EA%duites.%COLOR_RESET%
call :CAPTURE_SECURITY_BASELINE
if !errorlevel! NEQ 0 (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Base de s%EA%curit%EA% non sauvegard%EA%e ; aucune modification appliqu%EA%e.%COLOR_RESET%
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
call :PROTECTIONS_LUES 0
if !errorlevel! NEQ 0 (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Windows a refus%EA% une partie du mode de s%EA%curit%EA% Performance max.%COLOR_RESET%
    exit /b 1
)
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Mode de s%EA%curit%EA% Performance max demand%EA%.%COLOR_RESET%
exit /b 0

:RESTAURER_PROTECTIONS_SECURITE
call :SCREEN_HEADER " APPLICATION DU MODE D%EM%FAUT WINDOWS"
set "RUNAS_RESTORE_RC=0"
if not "!AIO_MODE!"=="1" (
    call :RESTORE_RUNAS_VERB
    set "RUNAS_RESTORE_RC=!errorlevel!"
)
if "!RUNAS_RESTORE_RC!"=="1" echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Verbe runas : restauration incompl%EG%te, capture conserv%EA%e.%COLOR_RESET%
set "RUNAS_RESTORE_RC="
call :RESTORE_SECURITY_BASELINE
set "SECURITY_RESTORE_RC=!errorlevel!"
if "!SECURITY_RESTORE_RC!"=="0" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%%EM%tat de s%EA%curit%EA% pr%EA%c%EA%dent restaur%EA% sans %EA%craser les autres r%EA%glages.%COLOR_RESET%
    set "SECURITY_RESTORE_RC="
    exit /b 0
)
if "!SECURITY_RESTORE_RC!"=="1" (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Restauration s%EA%curit%EA% en %EA%chec ; capture conserv%EA%e, %EA%tat %AG% v%EA%rifier.%COLOR_RESET%
    set "SECURITY_RESTORE_RC="
    exit /b 1
)

call :REG_BLOCK RBLK_31 && goto :REG_DONE_RBLK_31
REM WINOPT_REG_START RBLK_31
for %%V in (MoveImages EnableGdsMitigation PerformMmioMitigation RestrictIndirectBranchPrediction EnableKvashadow KvaOpt DisableStibp EnableRetpoline DisableBranchPrediction FeatureSettingsOverride FeatureSettingsOverrideMask) do reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v "%%V" /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v FeatureSettings /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
for %%V in (KernelSEHOPEnabled DisableExceptionChainValidation MitigationOptions MitigationAuditOptions) do reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Kernel" /v "%%V" /f >nul 2>&1
for %%V in (EnableVirtualizationBasedSecurity RequirePlatformSecurityFeatures Locked) do reg delete "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard" /v "%%V" /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" /v Locked /f >nul 2>&1
for %%V in (EnableVirtualizationBasedSecurity RequirePlatformSecurityFeatures HypervisorEnforcedCodeIntegrity LsaCfgFlags) do reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeviceGuard" /v "%%V" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v RunAsPPL /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v LsaCfgFlags /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v RunAsPPL /t REG_DWORD /d 2 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" /v RunAsPPLBoot /f >nul 2>&1
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\CI\Policy" /v WHQLSettings /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\CI\Config" /v VulnerableDriverBlocklistEnable /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
REM WINOPT_REG_END RBLK_31
:REG_DONE_RBLK_31
call :STEP_RESULT "Base de s%EA%curit%EA% stock Windows 25H2 appliqu%EA%e"
set "SECURITY_RESTORE_RC="
exit /b 0

:PROTECTIONS_LUES
call :REG_VAUT "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" FeatureSettingsOverride 0x2000003 || exit /b 1
call :REG_VAUT "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" FeatureSettingsOverrideMask 0x3 || exit /b 1
call :REG_VAUT "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard" EnableVirtualizationBasedSecurity 0x%~1 || exit /b 1
call :REG_VAUT "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" Enabled 0x%~1 || exit /b 1
call :REG_VAUT "HKLM\SYSTEM\CurrentControlSet\Control\CI\Config" VulnerableDriverBlocklistEnable 0x0 || exit /b 1
call :REG_VAUT "HKLM\SYSTEM\CurrentControlSet\Control\Lsa" RunAsPPL 0x2
exit /b !errorlevel!

:REG_VAUT
reg query "%~1" /v "%~2" 2>nul | findstr /r /i /c:"REG_DWORD  *%~3$" >nul
exit /b !errorlevel!

:SET_CFG_SEHOP_NOTSET
call :PS_CALL MITIGATION_RESET
exit /b %errorlevel%

:TOGGLE_PROTECTIONS_NOYAU
call :SCREEN_HEADER " PROTECTIONS DU PROCESSEUR"
echo   %COLOR_WHITE%Windows se prot%EG%ge des failles du processeur, au prix d'un peu de vitesse.%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[A]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%Normales%COLOR_RESET%   %COLOR_GREEN%^<-- conseill%EA%%COLOR_RESET%
echo       %STYLE_GRIS%Remet l'%EA%tat d'avant, ou celui d'un Windows neuf.%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[B]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%R%EA%duites pour jouer%COLOR_RESET%
echo       %STYLE_GRIS%Garde ce que demandent les anti-triche r%EA%cents.%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[C]%COLOR_RESET% %STYLE_BOLD%%COLOR_RED%Presque toutes coup%EA%es%COLOR_RESET%
echo       %STYLE_GRIS%PC bien moins prot%EA%g%EA%. Des jeux en ligne peuvent refuser de d%EA%marrer.%COLOR_RESET%
call :SUBMENU_CHOICE "Protections [A/B/C/M] : " ABCM
set "PROTECTION=!errorlevel!"
if !PROTECTION! GEQ 4 goto :MENU_REGLAGES
if !PROTECTION! EQU 1 (
    call :OUTIL_DEBUT "PROTECTIONS DU PROCESSEUR" "Protections normales"
    set "OUTIL_RC=0"
    call :RESTAURER_PROTECTIONS_SECURITE >"!AIO_LOG!" 2>&1 || set "OUTIL_RC=1"
    call :RESTORE_DEFENDER_PERF_SECTION >"!AIO_LOG!.defender" 2>&1 || set "OUTIL_RC=1"
    call :OUTIL_FIN !OUTIL_RC! "Complet apr%EG%s un red%EA%marrage." "Windows a refus%EA% une partie du changement."
    goto :TOGGLE_PROTECTIONS_NOYAU
)
echo.
call :ASK_CONFIRM "R%EA%duire la protection de ce PC ? [O/N] : "
if !errorlevel! NEQ 0 goto :TOGGLE_PROTECTIONS_NOYAU
call :OUTIL_DEBUT "PROTECTIONS DU PROCESSEUR" "Protections r%EA%duites"
if !PROTECTION! EQU 2 (
    set "PROFIL_USAGE_TMP=!PROFIL_USAGE!"
    set "PROFIL_USAGE=0"
    call :APPLIQUER_PROFIL_SECURITE >"!AIO_LOG!" 2>&1
    set "OUTIL_RC=!errorlevel!"
    set "PROFIL_USAGE=!PROFIL_USAGE_TMP!"
    set "PROFIL_USAGE_TMP="
) else (
    call :APPLIQUER_SECURITE_PERF_MAX >"!AIO_LOG!" 2>&1
    set "OUTIL_RC=!errorlevel!"
)
call :INIT_PROFILS
call :OUTIL_FIN !OUTIL_RC! "Complet apr%EG%s un red%EA%marrage. [A] les remet." "Windows a refus%EA% une partie du changement."
goto :TOGGLE_PROTECTIONS_NOYAU

:DESACTIVER_DEFENDER_SECTION
call :SCREEN_HEADER " D%EM%SACTIVATION DE WINDOWS DEFENDER"
echo %COLOR_WHITE%  D%EA%sactive Windows Defender, SmartScreen et les t%AX%ches planifi%EA%es associ%EA%es.%COLOR_RESET%
echo.
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%V%EA%rification de la protection contre les modifications...%COLOR_RESET%
call :PS_CALL DEFENDER_TAMPER
if !errorlevel! NEQ 0 (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%La protection contre les modifications est encore activ%EA%e.%COLOR_RESET%
    exit /b 2
)

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation des pr%EA%f%EA%rences Defender...%COLOR_RESET%
call :PS_CALL DEFENDER_OFF
if !errorlevel! NEQ 0 (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Pr%EA%f%EA%rences Defender non confirm%EA%es ; services laisses actifs.%COLOR_RESET%
    echo %COLOR_WHITE%Defender se met peut-%EX%tre %AG% jour : relancez cette option dans quelques minutes.%COLOR_RESET%
    exit /b 1
)

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation des services Windows Defender...%COLOR_RESET%
for %%S in (WinDefend WdNisSvc Sense SecurityHealthService) do sc stop %%S >nul 2>&1
for %%S in (WinDefend WdNisSvc Sense WdBoot WdFilter WdNisDrv SecurityHealthService) do sc config %%S start= disabled >nul 2>&1
for %%S in (Sense WdBoot WdFilter WdNisDrv WdNisSvc WinDefend SecurityHealthService) do reg query "HKLM\SYSTEM\CurrentControlSet\Services\%%S" >nul 2>&1 && reg add "HKLM\SYSTEM\CurrentControlSet\Services\%%S" /v "Start" /t REG_DWORD /d 4 /f >nul 2>&1

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation de la protection en temps r%EA%el...%COLOR_RESET%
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

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation des politiques Windows Defender...%COLOR_RESET%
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

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation des t%AX%ches planifi%EA%es de Defender et ExploitGuard...%COLOR_RESET%
call :SET_TASK_ENABLED "Microsoft\Windows\Windows Defender\Windows Defender Cleanup;Microsoft\Windows\Windows Defender\Windows Defender Scheduled Scan;Microsoft\Windows\Windows Defender\Windows Defender Update;Microsoft\Windows\Windows Defender\Windows Defender Cache Maintenance;Microsoft\Windows\Windows Defender\Windows Defender Verification;Microsoft\Windows\ExploitGuard\ExploitGuard MDM policy Refresh" false >nul

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation de SmartScreen...%COLOR_RESET%
call :APPLY_SMARTSCREEN_DISABLE_EXTRA
call :PS_CALL DEFENDER_STATE
if !errorlevel! EQU 3 (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Pr%EA%f%EA%rences Defender et SmartScreen d%EA%sactiv%EA%s.%COLOR_RESET%
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation de Defender demand%EA%e. Protection r%EA%duite selon Windows.%COLOR_RESET%
    exit /b 0
)
echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Defender toujours actif : Windows refuse la d%EA%sactivation.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Une strat%EA%gie de groupe, la protection contre les falsifications ou un%COLOR_RESET%
echo %COLOR_WHITE%        autre antivirus peut la bloquer. V%EA%rifiez l'%EA%tat dans S%EA%curit%EA% Windows.%COLOR_RESET%
exit /b 1

:APPLY_SMARTSCREEN_DISABLE_EXTRA
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%La protection peut %EX%tre restaur%EA%e depuis le profil Defender.%COLOR_RESET%
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation de SmartScreen sur Windows, AppHost et Edge...%COLOR_RESET%
call :REG_BLOCK RBLK_32 && goto :REG_DONE_RBLK_32
REM WINOPT_REG_START RBLK_32
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v "EnableSmartScreen" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\System" /v "ShellSmartScreenLevel" /t REG_SZ /d "Off" /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "SmartScreenEnabled" /t REG_SZ /d "Off" /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\AppHost" /v "EnableWebContentEvaluation" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\AppHost" /v "EnableWebContentEvaluation" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "SmartScreenEnabled" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "SmartScreenPuaEnabled" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "TyposquattingCheckerEnabled" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
REM WINOPT_REG_END RBLK_32
:REG_DONE_RBLK_32
call :STEP_RESULT "SmartScreen d%EA%sactiv%EA% sur les principales surfaces Windows"
exit /b

:RESTORE_SMARTSCREEN_DEFAULT_EXTRA
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Restauration SmartScreen par d%EA%faut...%COLOR_RESET%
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
call :SCREEN_HEADER " ANTIVIRUS DEFENDER"
echo   %COLOR_WHITE%Defender surveille vos fichiers et vos programmes. %EM%tat : !ETAT_DEFENDER!
echo.
echo   %STYLE_TOUCHE%[A]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%Protection compl%EG%te%COLOR_RESET%   %COLOR_GREEN%^<-- conseill%EA%%COLOR_RESET%
echo       %STYLE_GRIS%Remet Defender, SmartScreen et les analyses normales.%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[B]%COLOR_RESET% %STYLE_BOLD%%COLOR_WHITE%All%EA%ger les analyses%COLOR_RESET%
echo       %STYLE_GRIS%Reste prot%EA%g%EA%. L'analyse planifi%EA%e ralentit moins le PC.%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[C]%COLOR_RESET% %STYLE_BOLD%%COLOR_RED%Couper Defender%COLOR_RESET%
echo       %STYLE_GRIS%Seulement si un autre antivirus prot%EG%ge d%EA%j%AG% ce PC.%COLOR_RESET%
call :SUBMENU_CHOICE "Defender [A/B/C/M] : " ABCM
set "DEFENDER_CHOIX=!errorlevel!"
if !DEFENDER_CHOIX! GEQ 4 goto :MENU_REGLAGES
if !DEFENDER_CHOIX! EQU 1 (
    call :OUTIL_DEBUT "ANTIVIRUS DEFENDER" "Protection compl%EG%te"
    call :ACTIVER_DEFENDER_SECTION >"!AIO_LOG!" 2>&1
    call :OUTIL_FIN !errorlevel! "Complet apr%EG%s un red%EA%marrage." "Windows a refus%EA% une partie du changement."
)
if !DEFENDER_CHOIX! EQU 2 (
    call :OUTIL_DEBUT "ANTIVIRUS DEFENDER" "Analyses all%EA%g%EA%es"
    call :ALLEGER_DEFENDER_SECTION >"!AIO_LOG!" 2>&1
    call :OUTIL_FIN !errorlevel! "Defender reste actif." "Windows a refus%EA% une partie du changement."
)
if !DEFENDER_CHOIX! EQU 3 call :COUPER_DEFENDER
call :LIRE_ETATS
goto :TOGGLE_DEFENDER

:COUPER_DEFENDER
call :SCREEN_HEADER " COUPER DEFENDER"
if defined HW_AV_TIERS (
    echo   %COLOR_GREEN%Antivirus tiers actif d%EA%tect%EA% : !HW_AV_TIERS!.%COLOR_RESET%
) else (
    echo   %COLOR_RED%[ATTENTION] Aucun autre antivirus actif n'a %EA%t%EA% d%EA%tect%EA% sur ce PC.%COLOR_RESET%
    echo   %COLOR_YELLOW%Couper Defender laisse ce PC sans protection antivirus en temps r%EA%el.%COLOR_RESET%
)
echo   %COLOR_WHITE%Vous pourrez le remettre ici, avec [A].%COLOR_RESET%
echo.
call :ASK_CONFIRM "Couper Defender ? [O/N] : "
if !errorlevel! NEQ 0 exit /b 0
call :OUTIL_DEBUT "ANTIVIRUS DEFENDER" "Defender coup%EA%"
call :DESACTIVER_DEFENDER_SECTION >"!AIO_LOG!" 2>&1
set "OUTIL_RC=!errorlevel!"
if "!OUTIL_RC!"=="2" (
    call :OUTIL_FIN 1 "" "Rien n'a chang%EA% : Windows prot%EG%ge Defender. Une touche ouvre la bonne page." "Coupez-y la protection contre les falsifications, puis recommencez ici."
    start "" windowsdefender://threatsettings
    exit /b 0
)
call :OUTIL_FIN !OUTIL_RC! "Complet apr%EG%s un red%EA%marrage." "Defender reste actif : Windows ou un autre antivirus refuse."
exit /b 0

:ACTIVER_DEFENDER_SECTION
call :SCREEN_HEADER " ACTIVATION DE WINDOWS DEFENDER"
echo %COLOR_WHITE%  R%EA%active Defender sans %EA%craser les r%EG%gles ASR ni CFA.%COLOR_RESET%
echo.
set "DEFENDER_ACTION_ERROR=0"
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%R%EA%activation des services Windows Defender...%COLOR_RESET%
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

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Suppression des politiques de d%EA%sactivation ajout%EA%es par l'outil...%COLOR_RESET%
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

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%R%EA%activation des protections principales...%COLOR_RESET%
call :RESTORE_DEFENDER_PERF_SECTION
if !errorlevel! NEQ 0 set "DEFENDER_ACTION_ERROR=1"
call :PS_CALL DEFENDER_ON
if !errorlevel! NEQ 0 set "DEFENDER_ACTION_ERROR=1"

for %%T in ("Microsoft\Windows\Windows Defender\Windows Defender Cleanup" "Microsoft\Windows\Windows Defender\Windows Defender Scheduled Scan" "Microsoft\Windows\Windows Defender\Windows Defender Update" "Microsoft\Windows\Windows Defender\Windows Defender Cache Maintenance" "Microsoft\Windows\Windows Defender\Windows Defender Verification" "Microsoft\Windows\ExploitGuard\ExploitGuard MDM policy Refresh") do schtasks /Change /TN "%%~T" /Enable >nul 2>&1
call :PS_CALL DEFENDER_STATE
if !errorlevel! NEQ 0 set "DEFENDER_ACTION_ERROR=1"
if "!DEFENDER_ACTION_ERROR!"=="0" (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Defender r%EA%activ%EA% ; ASR et CFA existants conserv%EA%s.%COLOR_RESET%
) else (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Defender reste partiel ou g%EA%r%EA% par une politique externe.%COLOR_RESET%
)
exit /b !DEFENDER_ACTION_ERROR!

:SET_TASK_ENABLED
setlocal
set "WINOPT_TASK_NAME=%~1"
set "WINOPT_TASK_ENABLED=%~2"
call :PS_CALL TASKS SHOW
set "WINOPT_TASK_RC=!errorlevel!"
endlocal & set "WINOPT_PS_PIPE=%WINOPT_PS_PIPE%" & exit /b %WINOPT_TASK_RC%

:ALLEGER_DEFENDER_SECTION
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Defender reste actif : all%EA%gement de ses analyses...%COLOR_RESET%
call :PS_CALL DEFENDER_LIGHT
if !errorlevel! NEQ 0 (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%All%EA%gement Defender partiel ou refus%EA% par Windows.%COLOR_RESET%
    exit /b 1
)
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Analyses Defender all%EA%g%EA%es et relues.%COLOR_RESET%
exit /b 0

:RESTORE_DEFENDER_PERF_SECTION
call :PS_CALL DEFENDER_UNLIGHT
if !errorlevel! EQU 2 exit /b 0
if !errorlevel! NEQ 0 (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Restauration Defender incompl%EG%te ou refus%EA%e. Capture conserv%EA%e.%COLOR_RESET%
    exit /b 1
)
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Valeurs Defender pr%EA%c%EA%dentes restaur%EA%es et relues.%COLOR_RESET%
exit /b 0

:ACTIVER_UAC_SECTION
call :SCREEN_HEADER " ACTIVATION DE L'UAC"
echo %COLOR_WHITE%  R%EA%active le Contr%OX%le de compte utilisateur.%COLOR_RESET%
echo %COLOR_WHITE%  Les confirmations administrateur seront de nouveau affich%EA%es.%COLOR_RESET%
echo.
echo.
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Les demandes de confirmation administrateur seront de nouveau affich%EA%es.%COLOR_RESET%
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation de l'UAC...%COLOR_RESET%
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v EnableLUA /t REG_DWORD /d 1 /f >nul 2>&1 || exit /b 1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v ConsentPromptBehaviorAdmin /t REG_DWORD /d 5 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v PromptOnSecureDesktop /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
call :STEP_RESULT "Activation de l'UAC demand%EA%e"
exit /b 0

:DESACTIVER_UAC_SECTION
call :SCREEN_HEADER " D%EM%SACTIVATION DE L'UAC"
echo %COLOR_WHITE%  D%EA%sactive uniquement le Contr%OX%le de compte utilisateur.%COLOR_RESET%
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Les applications pourront obtenir des droits %EA%lev%EA%s%COLOR_RESET%
echo %COLOR_WHITE%sans demander de confirmation.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Effectif apr%EG%s red%EA%marrage et r%EA%versible depuis ce menu.%COLOR_RESET%
echo.
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation de l'UAC...%COLOR_RESET%
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v EnableLUA /t REG_DWORD /d 0 /f >nul 2>&1 || exit /b 1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation de l'UAC demand%EA%e.%COLOR_RESET%
exit /b 0

:ACTIVER_ANIMATIONS_SECTION
call :SCREEN_HEADER " ACTIVATION DES ANIMATIONS WINDOWS"
echo %COLOR_WHITE%  R%EA%active les animations, la transparence et les effets visuels Windows.%COLOR_RESET%
echo.
echo.
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation des animations et effets visuels...%COLOR_RESET%

call :REG_BLOCK RBLK_37 && goto :REG_DONE_RBLK_37
REM WINOPT_REG_START RBLK_37
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /f >nul 2>&1
reg add "HKCU\Control Panel\Desktop\WindowMetrics" /v MinAnimate /t REG_SZ /d "1" /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarAnimations /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Accessibility\AnimationEffects" /v Enabled /f >nul 2>&1
reg add "HKCU\Control Panel\Desktop" /v MenuShowDelay /t REG_SZ /d "400" /f >nul 2>&1 || set "STEP_ERRORS=1"
for %%V in (MenuAnimation TooltipAnimation SelectionFade MenuFade) do reg delete "HKCU\Control Panel\Desktop" /v "%%V" /f >nul 2>&1
for %%V in (AnimateWindow ComboboxAnimation ListBoxSmoothScrolling) do reg delete "HKCU\Control Panel\Desktop" /v "%%V" /f >nul 2>&1
reg delete "HKCU\Control Panel\Desktop" /v UserUIEffects /f >nul 2>&1
REM WINOPT_REG_END RBLK_37
:REG_DONE_RBLK_37
call :SET_UI_ANIMATIONS 1
set "UI_ANIMATIONS_RC=!errorlevel!"
call :REG_BLOCK RBLK_38 && goto :REG_DONE_RBLK_38
REM WINOPT_REG_START RBLK_38
reg add "HKCU\Software\Microsoft\Windows\DWM" /v EnableAeroPeek /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v EnableTransparency /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"

reg add "HKCU\Control Panel\Desktop" /v DragFullWindows /t REG_SZ /d "1" /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ListviewAlphaSelect /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Control Panel\Desktop" /v FontSmoothing /t REG_SZ /d "2" /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Control Panel\Desktop" /v FontSmoothingType /t REG_DWORD /d 2 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ListviewShadow /t REG_DWORD /d 1 /f >nul 2>&1 || set "STEP_ERRORS=1"
REM WINOPT_REG_END RBLK_38
:REG_DONE_RBLK_38

if "!UI_ANIMATIONS_RC!"=="0" (
    call :STEP_RESULT "Animations activ%EA%es"
) else (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Animations non modifi%EA%es ; autres r%EA%glages appliqu%EA%s.%COLOR_RESET%
)
exit /b !UI_ANIMATIONS_RC!

:DESACTIVER_ANIMATIONS_SECTION
call :SCREEN_HEADER " D%EM%SACTIVATION DES ANIMATIONS WINDOWS"
echo %COLOR_WHITE%  D%EA%sactive les animations et effets visuels pour r%EA%duire la charge graphique.%COLOR_RESET%
echo %COLOR_RED%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Interface moins anim%EA%e et transparence d%EA%sactiv%EA%e.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%R%EA%versible depuis ce menu ; reconnexion parfois n%EA%cessaire.%COLOR_RESET%
echo.
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%sactivation des animations et effets visuels...%COLOR_RESET%

reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /t REG_DWORD /d 3 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Control Panel\Desktop\WindowMetrics" /v MinAnimate /t REG_SZ /d "0" /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarAnimations /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Control Panel\Desktop" /v MenuShowDelay /t REG_SZ /d "0" /f >nul 2>&1 || set "STEP_ERRORS=1"
call :SET_UI_ANIMATIONS 0
set "UI_ANIMATIONS_RC=!errorlevel!"
call :REG_BLOCK RBLK_39 && goto :REG_DONE_RBLK_39
REM WINOPT_REG_START RBLK_39
reg add "HKCU\Software\Microsoft\Windows\DWM" /v EnableAeroPeek /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v EnableTransparency /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"

reg add "HKCU\Control Panel\Desktop" /v DragFullWindows /t REG_SZ /d "1" /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ListviewAlphaSelect /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Control Panel\Desktop" /v FontSmoothing /t REG_SZ /d "2" /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Control Panel\Desktop" /v FontSmoothingType /t REG_DWORD /d 2 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ListviewShadow /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
REM WINOPT_REG_END RBLK_39
:REG_DONE_RBLK_39

if "!UI_ANIMATIONS_RC!"=="0" (
    call :STEP_RESULT "Animations d%EA%sactiv%EA%es"
) else (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Animations non modifi%EA%es ; autres r%EA%glages appliqu%EA%s.%COLOR_RESET%
)
exit /b !UI_ANIMATIONS_RC!

:SCREEN_HEADER
cls
setlocal
set "SH_TITRE=%~1                                                                               "
echo.
echo  %STYLE_TITRE% !SH_TITRE:~0,75! %COLOR_RESET%
echo.
endlocal
exit /b 0

:BASCULE_IA_NAV
if "!ETAT_IANAV:COUP%EM%=!"=="!ETAT_IANAV!" (
    call :OUTIL_DEBUT "IA D'EDGE ET DE CHROME" "IA d'Edge et de Chrome coup%EA%e"
    call :CORE_DESACTIVER_IA_NAVIGATEURS >"!AIO_LOG!" 2>&1
) else (
    call :OUTIL_DEBUT "IA D'EDGE ET DE CHROME" "IA d'Edge et de Chrome remise"
    call :CORE_ACTIVER_IA_NAVIGATEURS >"!AIO_LOG!" 2>&1
)
call :OUTIL_FIN !errorlevel! "Fermez puis rouvrez vos navigateurs. La m%EX%me touche fait l'inverse." "Windows a refus%EA% une partie du changement."
goto :MENU_IA

:BASCULE_WIDGETS
if "!ETAT_WIDGETS:COUP%EM%=!"=="!ETAT_WIDGETS!" (
    call :OUTIL_DEBUT "WIDGETS" "Widgets coupes"
    call :CORE_DESACTIVER_WIDGETS >"!AIO_LOG!" 2>&1
) else (
    call :OUTIL_DEBUT "WIDGETS" "Widgets remis"
    call :CORE_ACTIVER_WIDGETS >"!AIO_LOG!" 2>&1
)
call :OUTIL_FIN !errorlevel! "Visible apr%EG%s un red%EA%marrage. La m%EX%me touche fait l'inverse." "Windows a refus%EA% une partie du changement."
goto :MENU_IA

:BASCULE_COPILOT
if "!ETAT_COPILOT:COUP%EM%=!"=="!ETAT_COPILOT!" (
    call :OUTIL_DEBUT "COPILOT" "Copilot coup%EA%, appli retir%EA%e"
    set "WINOPT_PS_ARG1=B"
    call :PS_CALL RETIRER_APPLIS SHOW >"!AIO_LOG!.appli" 2>&1
    call :CORE_DESACTIVER_COPILOT >"!AIO_LOG!" 2>&1
) else (
    call :OUTIL_DEBUT "COPILOT" "Copilot remis"
    call :CORE_ACTIVER_COPILOT >"!AIO_LOG!" 2>&1
)
call :OUTIL_FIN !errorlevel! "Visible apr%EG%s un red%EA%marrage. L'appli se reprend dans le Microsoft Store." "Windows a refus%EA% une partie du changement."
goto :MENU_IA

:BASCULE_RECALL
if not "!ETAT_RECALL:COUP%EM%=!"=="!ETAT_RECALL!" goto :RECALL_ACTIVER
call :SCREEN_HEADER " RECALL"
echo   %COLOR_WHITE%Recall prend r%EA%guli%EG%rement des captures de votre %EA%cran.%COLOR_RESET%
echo   %COLOR_YELLOW%Les captures d%EA%j%AG% prises seront effac%EA%es, sans retour possible.%COLOR_RESET%
echo.
call :ASK_CONFIRM "Couper Recall ? [O/N] : "
if !errorlevel! NEQ 0 goto :MENU_IA
call :OUTIL_DEBUT "RECALL" "Recall coup%EA%"
call :CORE_DESACTIVER_RECALL >"!AIO_LOG!" 2>&1
call :OUTIL_FIN !errorlevel! "Recall ne prend plus de captures." "Windows a refus%EA% une partie du changement."
goto :MENU_IA

:RECALL_ACTIVER
call :OUTIL_DEBUT "RECALL" "Recall remis"
call :CORE_ACTIVER_RECALL >"!AIO_LOG!" 2>&1
set "OUTIL_RC=!errorlevel!"
if "!OUTIL_RC!"=="2" (
    call :OUTIL_FIN 0 "Recall n'existe pas sur ce PC : rien %AG% remettre."
) else (
    call :OUTIL_FIN !OUTIL_RC! "Red%EA%marrez, puis activez Recall dans les Param%EG%tres." "Windows a refus%EA% une partie du changement."
)
goto :MENU_IA

:BASCULE_TOUT_IA
if !IA_COUPES! EQU 4 (
    call :OUTIL_DEBUT "IA, EDGE ET WIDGETS" "Copilot, IA navigateurs, Recall et Widgets remis"
    set "OUTIL_RC=0"
    call :CORE_ACTIVER_COPILOT >"!AIO_LOG!" 2>&1 || set "OUTIL_RC=1"
    call :CORE_ACTIVER_IA_NAVIGATEURS >>"!AIO_LOG!" 2>&1 || set "OUTIL_RC=1"
    call :CORE_ACTIVER_WIDGETS >>"!AIO_LOG!" 2>&1 || set "OUTIL_RC=1"
    call :CORE_ACTIVER_RECALL >>"!AIO_LOG!" 2>&1
    set "RECALL_RC=!errorlevel!"
    if not "!RECALL_RC!"=="0" if not "!RECALL_RC!"=="2" set "OUTIL_RC=1"
    call :OUTIL_FIN !OUTIL_RC! "Complet apr%EG%s un red%EA%marrage. L'appli Copilot se reprend dans le Store." "Windows a refus%EA% une partie du changement."
    goto :MENU_IA
)
call :SCREEN_HEADER " IA, EDGE ET WIDGETS"
echo   %COLOR_WHITE%Coupe Copilot, l'IA d'Edge et de Chrome, Recall et les Widgets.%COLOR_RESET%
echo   %COLOR_YELLOW%Les captures de Recall d%EA%j%AG% prises seront effac%EA%es, sans retour possible.%COLOR_RESET%
echo.
call :ASK_CONFIRM "Tout couper ? [O/N] : "
if !errorlevel! NEQ 0 goto :MENU_IA
call :OUTIL_DEBUT "IA, EDGE ET WIDGETS" "Copilot, IA navigateurs, Recall et Widgets coup%EA%s"
set "OUTIL_RC=0"
set "WINOPT_PS_ARG1=B"
call :PS_CALL RETIRER_APPLIS SHOW >"!AIO_LOG!.appli" 2>&1
call :CORE_DESACTIVER_COPILOT >"!AIO_LOG!" 2>&1 || set "OUTIL_RC=1"
call :CORE_DESACTIVER_IA_NAVIGATEURS >>"!AIO_LOG!" 2>&1 || set "OUTIL_RC=1"
call :CORE_DESACTIVER_WIDGETS >>"!AIO_LOG!" 2>&1 || set "OUTIL_RC=1"
call :CORE_DESACTIVER_RECALL >>"!AIO_LOG!" 2>&1 || set "OUTIL_RC=1"
call :OUTIL_FIN !OUTIL_RC! "Complet apr%EG%s un red%EA%marrage. La m%EX%me touche remet tout." "Windows a refus%EA% une partie du changement."
goto :MENU_IA

:CORE_ACTIVER_COPILOT
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation de Copilot, int%EA%grations Edge et IA du Bloc-notes...%COLOR_RESET%
call :DELETE_REG_VALUE_IF_PRESENT "HKCU\Software\Policies\Microsoft\Windows\WindowsCopilot" "TurnOffWindowsCopilot"
call :DELETE_REG_VALUE_IF_PRESENT "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" "TurnOffWindowsCopilot"
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ShowCopilotButton /t REG_DWORD /d 1 /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Microsoft\Windows\Shell\Copilot" /v IsCopilotAvailable /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Microsoft\Windows\Shell\Copilot" /v CopilotDisabledReason /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Microsoft\Windows\Shell\Copilot\BingChat" /v IsUserEligible /f >nul 2>&1
for %%V in (HubsSidebarEnabled CopilotPageContext) do (
    call :DELETE_REG_VALUE_IF_PRESENT "HKCU\Software\Policies\Microsoft\Edge" "%%V"
)
for %%V in (HubsSidebarEnabled StandaloneHubsSidebarEnabled CopilotPageContext EdgeEntraCopilotPageContext Microsoft365CopilotChatIconEnabled) do (
    call :DELETE_REG_VALUE_IF_PRESENT "HKLM\SOFTWARE\Policies\Microsoft\Edge" "%%V"
)
call :DELETE_REG_VALUE_IF_PRESENT "HKLM\SOFTWARE\Policies\WindowsNotepad" "DisableAIFeatures"
set "HOSTS=%SystemRoot%\System32\drivers\etc\hosts"
call :PS_CALL HOSTS_COPILOT
set "COPILOT_HOSTS_RC=!errorlevel!"
set "HOSTS="
if not "!AIO_MODE!"=="1" ipconfig /flushdns >nul 2>&1
if "!COPILOT_HOSTS_RC!"=="3" exit /b 0
exit /b !COPILOT_HOSTS_RC!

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
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "HubsSidebarEnabled" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "StandaloneHubsSidebarEnabled" /t REG_DWORD /d 0 /f >nul 2>&1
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
    echo [AVERTISSEMENT] Application Copilot moderne pr%EA%sente. Retrait explicite : Autres outils [A], D%EA%sinstaller des applis [A], Copilot.
    exit /b 1
)
if !errorlevel! NEQ 0 exit /b 1
if not "!AIO_MODE!"=="1" ipconfig /flushdns >nul 2>&1
exit /b 0

:CORE_DESACTIVER_IA_NAVIGATEURS
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Coupure de l'IA d'Edge et de Chrome...%COLOR_RESET%
call :REG_BLOCK RBLK_41 && goto :REG_DONE_RBLK_41
REM WINOPT_REG_START RBLK_41
for %%V in (EdgeHistoryAISearchEnabled ComposeInlineEnabled NewTabPageBingChatEnabled BuiltInAIAPIsEnabled AIGenThemesEnabled ShareBrowsingHistoryWithCopilotSearchAllowed TabServicesEnabled VisualSearchEnabled TextPredictionEnabled) do reg add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v %%V /t REG_DWORD /d 0 /f >nul 2>&1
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
for %%V in (EdgeHistoryAISearchEnabled ComposeInlineEnabled NewTabPageBingChatEnabled BuiltInAIAPIsEnabled AIGenThemesEnabled ShareBrowsingHistoryWithCopilotSearchAllowed TabServicesEnabled VisualSearchEnabled TextPredictionEnabled GenAILocalFoundationalModelSettings) do (
    call :DELETE_REG_VALUE_IF_PRESENT "HKLM\SOFTWARE\Policies\Microsoft\Edge" "%%V"
)
for %%V in (GeminiSettings AIModeSettings SearchContentSharingSettings SmartTabSharingSettings ThirdPartyAiChatSettings GenAILocalFoundationalModelSettings HelpMeWriteSettings TabCompareSettings CreateThemesSettings DevToolsGenAiSettings) do (
    call :DELETE_REG_VALUE_IF_PRESENT "HKLM\SOFTWARE\Policies\Google\Chrome" "%%V"
)
reg query "HKLM\SOFTWARE\Policies\Google\Chrome" /v GeminiSettings >nul 2>&1
if not errorlevel 1 exit /b 1
reg query "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v GenAILocalFoundationalModelSettings >nul 2>&1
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
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarDa 2>nul | findstr /R /C:"REG_DWORD[ ]*0x0[ ]*$" >nul
if !errorlevel! EQU 0 (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Bouton Widgets masqu%EA% : Param%EG%tres, Personnalisation, Barre des t%AX%ches.
    set "WIDGETS_ENABLE_RC=1"
)
if "!WIDGETS_ENABLE_RC!"=="1" echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Widgets activ%EA%s en partie : strat%EA%gie ou bouton non confirm%EA%.
exit /b !WIDGETS_ENABLE_RC!

:CORE_DESACTIVER_WIDGETS
setlocal EnableDelayedExpansion
set "WIDGETS_BUILD="
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Application des restrictions pour les Widgets...%COLOR_RESET%
for /f "tokens=3" %%B in ('reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v CurrentBuildNumber 2^>nul ^| findstr /i "CurrentBuildNumber"') do set "WIDGETS_BUILD=%%B"
echo !WIDGETS_BUILD!| findstr /R /X "[0-9][0-9]*" >nul
if errorlevel 1 (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Version de Windows illisible ; restrictions Widgets non appliqu%EA%es.%COLOR_RESET%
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
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Strat%EA%gie Widgets non confirm%EA%e : !WIDGETS_POLICY! / !WIDGETS_VALUE! doit %EX%tre REG_DWORD 0.%COLOR_RESET%
    endlocal & exit /b 1
)
if !WIDGETS_BUILD! GEQ 22000 (
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarDa /t REG_DWORD /d 0 /f >nul 2>&1
    reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarDa 2>nul | findstr /R /C:"REG_DWORD[ ]*0x0[ ]*$" >nul
    if errorlevel 1 echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Strat%EA%gie Widgets enregistr%EA%e ; bouton a v%EA%rifier dans les Param%EG%tres.%COLOR_RESET%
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
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Activation de Recall et de ses fonctions associ%EA%es...%COLOR_RESET%
call :DELETE_REG_VALUE_IF_PRESENT "HKCU\Software\Policies\Microsoft\Windows\WindowsAI" "DisableAIDataAnalysis"
for %%V in (DisableAIDataAnalysis AllowRecallEnablement DisableAgentWorkspaces DisableAgentConnectors DisableRemoteAgentConnectors DisableClickToDo) do (
    call :DELETE_REG_VALUE_IF_PRESENT "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" "%%V"
)
for %%V in (DisableImageCreator DisableCocreator DisableGenerativeFill DisableGenerativeErase) do (
    call :DELETE_REG_VALUE_IF_PRESENT "HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\Paint" "%%V"
)
call :CORE_REGLAGES_RECALL_COMMUNS
echo %COLOR_WHITE%Windows ret%EA%l%EA%charge le composant : comptez 15 minutes ou plus. Laissez la fen%EX%tre ouverte.%COLOR_RESET%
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
reg add "HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\Paint" /v "DisableGenerativeErase" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Policies\Microsoft\Windows\WindowsAI" /v "DisableAIDataAnalysis" /t REG_DWORD /d 1 /f >nul 2>&1
REM WINOPT_REG_END RBLK_43
:REG_DONE_RBLK_43
call :CORE_REGLAGES_RECALL_COMMUNS
if "!AIO_RECALL_ASYNC!"=="1" (call :PS_AWAIT RECALL RECALL_OFF) else call :PS_CALL RECALL_OFF
if !errorlevel! NEQ 0 echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Strat%EA%gies actives ; composant Recall conserve.%COLOR_RESET%
reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" /v "DisableAIDataAnalysis" 2>nul | findstr /R /C:"0x1[ ]*$" >nul
if !errorlevel! NEQ 0 exit /b 1
exit /b 0

:DESINSTALLER_ONEDRIVE
call :SCREEN_HEADER " D%EM%SINSTALLER ONEDRIVE"
echo   %COLOR_WHITE%Vos fichiers en ligne restent sur onedrive.com.%COLOR_RESET%
echo   %COLOR_YELLOW%Le dossier OneDrive de ce PC est supprim%EA%. Un fichier pas encore%COLOR_RESET%
echo   %COLOR_YELLOW%envoy%EA% en ligne serait perdu.%COLOR_RESET%
echo   %STYLE_GRIS%Gard%EA% si Bureau, Documents ou Images y sont rang%EA%s.%COLOR_RESET%
echo.
call :ASK_CONFIRM "D%EA%sinstaller OneDrive ? [O/N] : "
if !errorlevel! NEQ 0 goto :MENU_OUTILS
call :OUTIL_DEBUT "D%EM%SINSTALLER ONEDRIVE" "OneDrive d%EA%sinstall%EA%"
call :RETIRER_ONEDRIVE >"!AIO_LOG!" 2>&1
call :OUTIL_FIN !errorlevel! "Complet apr%EG%s un red%EA%marrage." "Il en reste une partie : red%EA%marrez le PC, puis recommencez."
goto :MENU_OUTILS

:RETIRER_ONEDRIVE
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%%EM%tape 1 sur 7 : arr%EX%t des processus OneDrive et sync Office...%COLOR_RESET%
set "WINOPT_PS_ARG1=OneDrive;OneDriveSetup;FileCoAuth;FileSyncHelper;OneDriveStandaloneUpdater;explorer"
call :PS_CALL STOP_PROCESS
call :RELANCER_EXPLORATEUR
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Processus OneDrive arretes.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%%EM%tape 2 sur 7 : d%EA%connexion des comptes OneDrive...%COLOR_RESET%
reg delete "HKCU\SOFTWARE\Microsoft\OneDrive\Accounts" /f >nul 2>&1
reg query "HKCU\SOFTWARE\Microsoft\OneDrive\Accounts" >nul 2>&1 && set "STEP_ERRORS=1"
call :STEP_RESULT "Comptes OneDrive d%EA%connect%EA%s"

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%%EM%tape 3 sur 7 : ex%EA%cution du d%EA%sinstalleur OneDrive...%COLOR_RESET%
set "ONEDRIVE_UNINSTALLER="
if exist "%SYSTEMROOT%\SysWOW64\OneDriveSetup.exe" (
    set "ONEDRIVE_UNINSTALLER=%SYSTEMROOT%\SysWOW64\OneDriveSetup.exe"
) else if exist "%SYSTEMROOT%\System32\OneDriveSetup.exe" (
    set "ONEDRIVE_UNINSTALLER=%SYSTEMROOT%\System32\OneDriveSetup.exe"
)
if defined ONEDRIVE_UNINSTALLER (
    "!ONEDRIVE_UNINSTALLER!" /uninstall >nul 2>&1
    if !errorlevel! EQU 0 (
        echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%D%EA%sinstalleur OneDrive ex%EA%cut%EA%.%COLOR_RESET%
    ) else (
        echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Le d%EA%sinstalleur OneDrive a retourne une erreur ; le nettoyage continue.%COLOR_RESET%
    )
) else (
    echo %COLOR_CYAN%[IGNORE]%COLOR_RESET% %COLOR_WHITE%D%EA%sinstalleur OneDrive absent ; le nettoyage continue.%COLOR_RESET%
)
set "ONEDRIVE_UNINSTALLER="

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%%EM%tape 4 sur 7 : nettoyage des r%EA%glages OneDrive...%COLOR_RESET%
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
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Cl%EA%s OneDrive nettoy%EA%es.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%%EM%tape 5 sur 7 : suppression des t%AX%ches planifi%EA%es OneDrive...%COLOR_RESET%
call :PS_CALL ONEDRIVE_TASKS
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%T%AX%ches planifi%EA%es OneDrive supprim%EA%es.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%%EM%tape 6 sur 7 : nettoyage des dossiers OneDrive restants...%COLOR_RESET%
if exist "%AppData%\Microsoft\OneDrive" rd "%AppData%\Microsoft\OneDrive" /q /s >nul 2>&1
if exist "%SystemDrive%\OneDriveTemp" rd "%SystemDrive%\OneDriveTemp" /q /s >nul 2>&1
for /d %%C in ("%Temp%\OneDrive*") do rd "%%C" /q /s >nul 2>&1
set "ONEDRIVE_KFM_PROTECTED=0"
reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders" 2>nul | findstr /i "OneDrive" >nul 2>&1 && set "ONEDRIVE_KFM_PROTECTED=1"
if "%ONEDRIVE_KFM_PROTECTED%"=="1" (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Un dossier utilisateur ^(Bureau, Documents, Images...^) est DANS le dossier OneDrive.%COLOR_RESET%
    echo %COLOR_WHITE%   Ce dossier n'est donc PAS supprim%EA% : vos fichiers y sont encore.%COLOR_RESET%
    echo %COLOR_WHITE%   D%EA%sactivez d'abord 'Sauvegarde des dossiers Bureau, Documents et Images'%COLOR_RESET%
    echo %COLOR_WHITE%   Param%EG%tres ^> Comptes ^> Sauvegarde et synchronisation, puis relancez.%COLOR_RESET%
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
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Dossiers OneDrive restants nettoy%EA%s.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%%EM%tape 7 sur 7 : suppression des raccourcis OneDrive...%COLOR_RESET%
del "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Microsoft OneDrive.lnk" /f /q >nul 2>&1
del "%APPDATA%\Microsoft\Windows\Start Menu\Programs\OneDrive.lnk" /f /q >nul 2>&1
del "%UserProfile%\Links\OneDrive.lnk" /f /q >nul 2>&1
del "%UserProfile%\Desktop\OneDrive.lnk" /f /q >nul 2>&1
del "%ALLUSERSPROFILE%\Microsoft\Windows\Start Menu\Programs\OneDrive.lnk" /f /q >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Raccourcis OneDrive supprim%EA%s.%COLOR_RESET%

set "ONEDRIVE_REMOVE_OK=1"
if exist "%LOCALAPPDATA%\Microsoft\OneDrive\OneDrive.exe" set "ONEDRIVE_REMOVE_OK=0"
if exist "%ProgramFiles%\Microsoft OneDrive\OneDrive.exe" set "ONEDRIVE_REMOVE_OK=0"
if defined ProgramFiles(x86) if exist "%ProgramFiles(x86)%\Microsoft OneDrive\OneDrive.exe" set "ONEDRIVE_REMOVE_OK=0"
if exist "%USERPROFILE%\OneDrive" set "ONEDRIVE_REMOVE_OK=0"
if "!ONEDRIVE_REMOVE_OK!"=="1" (
    echo [OK] OneDrive et son dossier utilisateur ne sont plus pr%EA%sents.
    exit /b 0
)
echo [ERREUR] OneDrive est encore partiellement pr%EA%sent.
exit /b 1

:DESINSTALLER_EDGE
call :SCREEN_HEADER " D%EM%SINSTALLER EDGE"
echo   %COLOR_WHITE%Installez d'abord un autre navigateur. Certaines fonctions de Windows%COLOR_RESET%
echo   %COLOR_WHITE%utilisent Edge, et une mise %AG% jour peut le remettre.%COLOR_RESET%
echo.
call :ASK_CONFIRM "D%EA%sinstaller Edge ? [O/N] : "
if !errorlevel! NEQ 0 goto :MENU_OUTILS
echo.
echo   %COLOR_WHITE%Effacer aussi vos favoris, mots de passe et historique d'Edge ?%COLOR_RESET%
echo   %COLOR_YELLOW%Oui : ils sont perdus.%COLOR_RESET% %STYLE_GRIS%Non : ils reviennent si vous remettez Edge.%COLOR_RESET%
echo.
set "SUPPR_DATA=0"
call :ASK_CONFIRM "Effacer ces donn%EA%es ? [O/N] : "
if !errorlevel! EQU 0 set "SUPPR_DATA=1"
call :OUTIL_DEBUT "D%EM%SINSTALLER EDGE" "Edge d%EA%sinstall%EA%"
call :RETIRER_EDGE >"!AIO_LOG!" 2>&1
call :OUTIL_FIN !errorlevel! "Complet apr%EG%s un red%EA%marrage." "Il en reste une partie : red%EA%marrez le PC, puis recommencez."
goto :MENU_OUTILS

:RETIRER_EDGE
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%%EM%tape 1 sur 12 : arr%EX%t des processus Edge...%COLOR_RESET%
taskkill /f /im msedge.exe >nul 2>&1
taskkill /f /im MicrosoftEdgeUpdate.exe >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Processus Edge arretes.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%%EM%tape 2 sur 12 : suppression de l'ic%OX%ne Edge...%COLOR_RESET%
del "%APPDATA%\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar\Microsoft Edge.lnk" /f /q >nul 2>&1
if not exist "%APPDATA%\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar" goto :EDGE_SKIP_TASKBAR_LINKS
call :REMOVE_EDGE_TASKBAR_LINKS
:EDGE_SKIP_TASKBAR_LINKS
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Raccourci Edge de la barre des t%AX%ches supprime.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%%EM%tape 3 sur 12 : ex%EA%cution du d%EA%sinstalleur Edge...%COLOR_RESET%
set "EDGE_UNINSTALLER_FOUND=0"
if exist "%ProgramFiles%\Microsoft\Edge\Application" call :RUN_EDGE_UNINSTALLER "%ProgramFiles%\Microsoft\Edge\Application"
if defined ProgramFiles(x86) if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application" call :RUN_EDGE_UNINSTALLER "%ProgramFiles(x86)%\Microsoft\Edge\Application"
if "!EDGE_UNINSTALLER_FOUND!"=="1" (
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%D%EA%sinstalleur Edge officiel lance ; suppression en cours.%COLOR_RESET%
) else (
    echo %COLOR_CYAN%[IGNORE]%COLOR_RESET% %COLOR_WHITE%Pas de d%EA%sinstalleur Edge officiel ; nettoyage forc%EA%.%COLOR_RESET%
)
set "EDGE_UNINSTALLER_FOUND="

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%%EM%tape 4 sur 12 : nettoyage des dossiers programme Edge...%COLOR_RESET%
rd "%ProgramFiles%\Microsoft\Edge" /s /q >nul 2>&1
if defined ProgramFiles(x86) rd "%ProgramFiles(x86)%\Microsoft\Edge" /s /q >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Dossiers programme Edge supprim%EA%s.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%%EM%tape 5 sur 12 : nettoyage des r%EA%glages Edge...%COLOR_RESET%
reg delete "HKLM\SOFTWARE\Microsoft\Edge" /f >nul 2>&1
reg query "HKLM\SOFTWARE\Microsoft\Edge" >nul 2>&1 && set "STEP_ERRORS=1"
reg delete "HKLM\SOFTWARE\Wow6432Node\Microsoft\Edge" /f >nul 2>&1
reg query "HKLM\SOFTWARE\Wow6432Node\Microsoft\Edge" >nul 2>&1 && set "STEP_ERRORS=1"
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Microsoft Edge" /f >nul 2>&1
reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Microsoft Edge" >nul 2>&1 && set "STEP_ERRORS=1"
reg delete "HKLM\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Microsoft Edge" /f >nul 2>&1
reg query "HKLM\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Microsoft Edge" >nul 2>&1 && set "STEP_ERRORS=1"
call :STEP_RESULT "Cl%EA%s de registre Edge nettoy%EA%es"

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%%EM%tape 6 sur 12 : traitement des donn%EA%es utilisateur...%COLOR_RESET%
if "%SUPPR_DATA%"=="1" (
    if exist "%LOCALAPPDATA%\Microsoft\Edge" rd "%LOCALAPPDATA%\Microsoft\Edge" /s /q >nul 2>&1
    if exist "%APPDATA%\Microsoft\Edge" rd "%APPDATA%\Microsoft\Edge" /s /q >nul 2>&1
    if exist "%LOCALAPPDATA%\Microsoft\Edge" set "STEP_ERRORS=1"
    if exist "%APPDATA%\Microsoft\Edge" set "STEP_ERRORS=1"
    reg delete "HKEY_CURRENT_USER\Software\Microsoft\Edge" /f >nul 2>&1
    reg query "HKEY_CURRENT_USER\Software\Microsoft\Edge" >nul 2>&1 && set "STEP_ERRORS=1"
    call :STEP_RESULT "Donn%EA%es utilisateur Edge supprim%EA%es"
) else (
    reg delete "HKEY_CURRENT_USER\Software\Microsoft\Edge\BrowserSwitcher" /f >nul 2>&1
    reg delete "HKEY_CURRENT_USER\Software\Microsoft\Edge\PreferenceMACs" /f >nul 2>&1
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Donn%EA%es utilisateur Edge conserv%EA%es.%COLOR_RESET%
)

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%%EM%tape 7 sur 12 : nettoyage des donn%EA%es syst%EG%me partag%EA%es...%COLOR_RESET%
rd "%PROGRAMDATA%\Microsoft\Edge" /s /q >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Donn%EA%es syst%EG%me communes nettoy%EA%es%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%%EM%tape 8 sur 12 : suppression des raccourcis Edge...%COLOR_RESET%
del "%USERPROFILE%\Desktop\Microsoft Edge.lnk" /f /q >nul 2>&1
del "%ALLUSERSPROFILE%\Desktop\Microsoft Edge.lnk" /f /q >nul 2>&1
del "%PUBLIC%\Desktop\Microsoft Edge.lnk" /f /q >nul 2>&1
del "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Microsoft Edge.lnk" /f /q >nul 2>&1
del "%ALLUSERSPROFILE%\Microsoft\Windows\Start Menu\Programs\Microsoft Edge.lnk" /f /q >nul 2>&1
del "%ProgramData%\Microsoft\Windows\Start Menu\Programs\Microsoft Edge.lnk" /f /q >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Raccourcis Edge supprim%EA%s.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%%EM%tape 9 sur 12 : suppression des associations Edge...%COLOR_RESET%
reg delete "HKLM\SOFTWARE\Classes\MSEdgeHTM" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Classes\MSEdgePDF" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Classes\Applications\msedge.exe" /f >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Associations de fichiers Edge supprim%EA%es.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%%EM%tape 10 sur 12 : nettoyage de l'index de recherche...%COLOR_RESET%
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe" /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ApplicationAssociationToasts" /v "MSEdgeHTM_http" /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\ApplicationAssociationToasts" /v "MSEdgeHTM_https" /f >nul 2>&1
rd "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Microsoft Edge" /s /q >nul 2>&1
rd "%ProgramData%\Microsoft\Windows\Start Menu\Programs\Microsoft Edge" /s /q >nul 2>&1
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Index de recherche et menu d%EA%marrer nettoy%EA%s.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%%EM%tape 11 sur 12 : nettoyage des caches Edge...%COLOR_RESET%
set "WINOPT_PS_ARG1=explorer"
call :PS_CALL STOP_PROCESS
del "%LOCALAPPDATA%\IconCache.db" /f /q >nul 2>&1
del "%LOCALAPPDATA%\Microsoft\Windows\Explorer\iconcache*.db" /f /q >nul 2>&1
if defined ProgramFiles(x86) reg delete "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\MuiCache" /v "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe.FriendlyAppName" /f >nul 2>&1
reg delete "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\MuiCache" /v "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe.FriendlyAppName" /f >nul 2>&1
call :RELANCER_EXPLORATEUR
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Caches d'ic%OX%nes nettoy%EA%s, Explorer relance.%COLOR_RESET%

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%%EM%tape 12 sur 12 : blocage des r%EA%installations automatiques...%COLOR_RESET%
reg add "HKLM\SOFTWARE\Policies\Microsoft\EdgeUpdate" /v "InstallDefault" /t REG_DWORD /d 2 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg add "HKLM\SOFTWARE\Policies\Microsoft\EdgeUpdate" /v "Install{56EB18F8-B008-4CBD-B6D2-8C97FE7E9062}" /t REG_DWORD /d 0 /f >nul 2>&1 || set "STEP_ERRORS=1"
reg delete "HKLM\SOFTWARE\Microsoft\EdgeUpdate" /v "DoNotUpdateToEdgeWithChromium" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\MicrosoftEdge\Main" /v "PreventFirstRunPage" /f >nul 2>&1
call :STEP_RESULT "Strat%EA%gie anti-r%EA%installation Edge appliqu%EA%e si prise en charge"
call :PS_CALL EDGE_PACKAGE
if !errorlevel! EQU 0 (
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Paquet syst%EG%me Edge retire.%COLOR_RESET%
) else (
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Windows garde le paquet syst%EG%me Edge ; il pourra ramener Edge.%COLOR_RESET%
)

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%V%EA%rification finale de la d%EA%sinstallation...%COLOR_RESET%
set "EDGE_REMOVE_OK=1"
if exist "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe" set "EDGE_REMOVE_OK=0"
if defined ProgramFiles(x86) if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" set "EDGE_REMOVE_OK=0"

echo.
set "SUPPR_DATA="
if "!EDGE_REMOVE_OK!"=="1" (
    echo [OK] Microsoft Edge n'est plus install%EA%.
    exit /b 0
)
echo [ERREUR] D%EA%sinstallation d'Edge incompl%EG%te.
exit /b 1

:OUTIL_ACTIVATION
call :SCREEN_HEADER " ACTIVER WINDOWS OU OFFICE  -  MAS"
echo   %COLOR_WHITE%Programme externe, t%EA%l%EA%charg%EA% maintenant. Suivez sa propre fen%EX%tre.%COLOR_RESET%
echo.
call :RUN_REMOTE_PS "https://get.activated.win"
if !errorlevel! NEQ 0 echo   %COLOR_YELLOW%MAS n'a pas pu %EX%tre lanc%EA%. V%EA%rifiez Internet.%COLOR_RESET%
echo.
call :ATTENDRE
goto :MENU_OUTILS

:OUTIL_CHRIS_TITUS
call :SCREEN_HEADER " WINUTIL DE CHRIS TITUS"
echo   %COLOR_WHITE%Programme externe, t%EA%l%EA%charg%EA% maintenant. Suivez sa propre fen%EX%tre.%COLOR_RESET%
echo.
call :RUN_REMOTE_PS "https://github.com/ChrisTitusTech/winutil/releases/latest/download/winutil.ps1"
if !errorlevel! NEQ 0 echo   %COLOR_YELLOW%WinUtil n'a pas pu %EX%tre lanc%EA%. V%EA%rifiez Internet.%COLOR_RESET%
echo.
call :ATTENDRE
goto :MENU_OUTILS

:CREER_POINT_RESTAURATION
call :SCREEN_HEADER " CR%EM%ER UN POINT DE RESTAURATION"
echo   %COLOR_WHITE%Windows enregistre son %EA%tat actuel. Une minute au plus.%COLOR_RESET%
echo.
call :PS_CALL RESTORE_POINT
if !errorlevel! EQU 4 (
    echo   %COLOR_YELLOW%Point Windows cr%EA%%EA%, mais vos r%EA%glages personnels ne sont pas sauvegard%EA%s.%COLOR_RESET%
) else if !errorlevel! EQU 0 (
    echo   %COLOR_GREEN%C'est fait.%COLOR_RESET% %COLOR_WHITE%Pour y revenir : menu principal, [V] puis [A].%COLOR_RESET%
) else (
    echo   %COLOR_YELLOW%Windows a refus%EA%. V%EA%rifiez la place libre et la Protection du syst%EG%me.%COLOR_RESET%
)
echo.
call :ATTENDRE
goto :MENU_OUTILS

:NETTOYAGE_AVANCE_WINDOWS
call :SCREEN_HEADER " NETTOYER EN PROFONDEUR"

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

echo   %COLOR_WHITE%Efface temporaires, caches (ic%OX%nes, polices, npm), corbeille, DISM/cleanmgr.%COLOR_RESET%
echo   %STYLE_GRIS%L'Explorateur Windows red%EA%marre bri%EG%vement pendant l'op%EA%ration.%COLOR_RESET%
echo   %COLOR_WHITE%Vos documents, photos et vid%EA%os ne changent pas.%COLOR_RESET%
echo   %STYLE_GRIS%Plusieurs minutes.%COLOR_RESET%
echo.
call :ASK_CONFIRM "Lancer le nettoyage ? [O/N] : "
if !errorlevel! NEQ 0 goto :MENU_OUTILS
set "CLEAN_OLD=0"
if exist "%SystemDrive%\Windows.old" (
    echo.
    echo   %COLOR_WHITE%L'ancienne version de Windows occupe beaucoup de place.%COLOR_RESET%
    echo   %COLOR_YELLOW%Sans elle, impossible de revenir %AG% cette ancienne version.%COLOR_RESET%
    echo.
    call :ASK_CONFIRM "L'effacer aussi ? [O/N] : "
    if !errorlevel! EQU 0 set "CLEAN_OLD=1"
)

call :SCREEN_HEADER " NETTOYER EN PROFONDEUR"
set /a "CLEAN_TOTAL=26"
set /a "CLEAN_STEP=0"
set /a "CLEAN_WARNINGS=0"

call :PS_ASYNC SERVICES CLEAN_STOP

call :CLEAN_PROGRESS "Fichiers temporaires utilisateur"
call :CLEAN_TEMP "%TEMP%"

call :CLEAN_PROGRESS "Fichiers temporaires Windows"
if /i not "%TEMP%"=="%SystemRoot%\Temp" call :CLEAN_TEMP "%SystemRoot%\Temp"
if exist "%SystemRoot%\Servicing\LC\*.tmp" del /s /q /f "%SystemRoot%\Servicing\LC\*.tmp" >nul 2>&1

call :CLEAN_PROGRESS "Logs syst%EG%me"
del /s /q /f "%SystemRoot%\Logs\*.log" >nul 2>&1
del /s /q /f "%SystemRoot%\System32\LogFiles\*.log" >nul 2>&1
del /s /q /f "%SystemRoot%\Panther\*.log" >nul 2>&1

call :CLEAN_PROGRESS "Fichiers de crash et dumps"
call :PS_CALL CLEAN_DUMPS

call :CLEAN_PROGRESS "Rapports d'erreurs et T%EA%l%EA%m%EA%trie"
call :PS_CALL CLEAN_WER

call :CLEAN_PROGRESS "Cache Windows Update et Delivery Optimization"
call :PS_AWAIT SERVICES CLEAN_STOP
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
if "!CLEAN_OLD!"=="1" (
    call :TAKEOWN_RECURSIF "%SystemDrive%\Windows.old"
    rd /s /q "%SystemDrive%\Windows.old" >nul 2>&1
)
set "CLEAN_OLD="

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

call :CLEAN_PROGRESS "TRIM du disque syst%EG%me"
defrag %SystemDrive% /L /H >nul 2>&1

call :CLEAN_PROGRESS "Profil syst%EG%me et caches Internet"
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

call :CLEAN_PROGRESS "Cache Bureau %AG% distance RDP"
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
if not "!CLEANMGR_RC!"=="0" if not "!CLEANMGR_RC!"=="3" set /a "CLEAN_WARNINGS+=1"
set "CLEANMGR_RC="

call :CLEAN_PROGRESS "Cache d'ic%OX%nes"
set "CLEAN_EXPLORER_WAS_RUNNING=0"
tasklist /fi "imagename eq explorer.exe" 2>nul | find /i "explorer.exe" >nul
if !errorlevel! EQU 0 set "CLEAN_EXPLORER_WAS_RUNNING=1"
set "WINOPT_PS_ARG1=explorer"
if "!CLEAN_EXPLORER_WAS_RUNNING!"=="1" call :PS_CALL STOP_PROCESS
del /q /f "%LOCALAPPDATA%\Microsoft\Windows\Explorer\iconcache_*" >nul 2>&1
del /q /f "%LOCALAPPDATA%\Microsoft\Windows\Explorer\thumbcache_*" >nul 2>&1
if "!CLEAN_EXPLORER_WAS_RUNNING!"=="1" call :RELANCER_EXPLORATEUR
set "CLEAN_EXPLORER_WAS_RUNNING="

call :CLEAN_PROGRESS "Composants syst%EG%me - plusieurs minutes"
dism /online /Cleanup-Image /StartComponentCleanup /Quiet >nul 2>&1
set "CLEAN_DISM_RC=!errorlevel!"
echo.
if not "!CLEAN_DISM_RC!"=="0" if not "!CLEAN_DISM_RC!"=="3010" set /a "CLEAN_WARNINGS+=1"
set "CLEAN_DISM_RC="

call :PS_AWAIT SERVICES CLEAN_START

if "%SPACE_MEASURE_OK%"=="1" (
    set "WINOPT_PS_ARG1=!SPACE_BEFORE_MB!"
    call :PS_CALL FREE_SPACE
    if !errorlevel! EQU 0 if exist "%WINOPT_PS_DIR%\out.txt" (
        for /f "usebackq tokens=1-3" %%a in ("%WINOPT_PS_DIR%\out.txt") do (
            set "SPACE_AFTER_GB=%%b"
            set "SPACE_FREED_GB=%%c"
        )
    )
    set "WINOPT_PS_ARG1="
)
if not defined SPACE_FREED_GB (
    set "SPACE_AFTER_GB=?"
    set "SPACE_FREED_GB=0"
)

set "CLEAN_STEP="
set "CLEAN_TOTAL="

echo.
echo   %STYLE_BOLD%%COLOR_GREEN%C'est propre.%COLOR_RESET% %COLOR_WHITE%Place gagn%EA%e : %SPACE_FREED_GB% Go. Libre : %SPACE_AFTER_GB% Go.%COLOR_RESET%
if not "%CLEAN_WARNINGS%"=="0" echo   %COLOR_YELLOW%Windows a refus%EA% %CLEAN_WARNINGS% %EA%tape. Red%EA%marrez, puis recommencez.%COLOR_RESET%
echo.
call :ATTENDRE
set "SPACE_BEFORE_MB="
set "SPACE_AFTER_GB="
set "SPACE_FREED_GB="
set "SPACE_MEASURE_OK="
set "CLEAN_WARNINGS="
goto :MENU_OUTILS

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
        echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Visual C++ et DirectX d%EA%j%AG% pr%EA%sents.%COLOR_RESET%
        exit /b 0
    )
)
set "AIO_RUNTIME_JOB=%TEMP%\WinOpt_Runtimes_%RANDOM%_%RANDOM%"
set "AIO_RUNTIME_SCRIPT=!WINOPT_SELF_BACKUP_SOURCE!"
mkdir "%AIO_RUNTIME_JOB%" >nul 2>&1
if not exist "%AIO_RUNTIME_JOB%\" goto :AIO_RUNTIME_FOREGROUND
for /f "delims=" %%P in ('powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{$q=[char]34;$a='/d /e:on /v:off /s /c '+$q+$q+$env:AIO_RUNTIME_SCRIPT+$q+' --runtime-worker > '+$q+$env:AIO_RUNTIME_JOB+'\runtime.log'+$q+' 2>&1'+$q;$p=Start-Process -FilePath $env:ComSpec -ArgumentList $a -WindowStyle Hidden -PassThru;[Console]::WriteLine($p.Id)}catch{exit 1}" 2^>nul') do set "AIO_RUNTIME_PID=%%P"
if not defined AIO_RUNTIME_PID goto :AIO_RUNTIME_FOREGROUND
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Visual C++ et DirectX en arri%EG%re-plan pendant les optimisations.%COLOR_RESET%
exit /b 0

:AIO_RUNTIME_FOREGROUND
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Arri%EG%re-plan indisponible : installation des runtimes au premier plan.%COLOR_RESET%
call :INSTALLER_VISUAL_REDIST
set "AIO_RUNTIME_FALLBACK_RC=!errorlevel!"
exit /b 0

:WAIT_AIO_RUNTIMES
if not defined AIO_RUNTIME_PID goto :AIO_RUNTIME_FALLBACK_DONE
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Fin des runtimes et du TRIM avant les r%EA%glages r%EA%seau...%COLOR_RESET%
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
echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Visual C++ et DirectX v%EA%rifi%EA%s en arri%EG%re-plan.%COLOR_RESET%
rd /s /q "%AIO_RUNTIME_JOB%" >nul 2>&1
set "AIO_RUNTIME_JOB="
set "AIO_RUNTIME_SCRIPT="
set "AIO_RUNTIME_PID="
set "AIO_RUNTIME_RESULT="
exit /b 0

:AIO_RUNTIME_BACKGROUND_FAILED
set "AIO_RUNTIME_LOG=!AIO_RUNTIME_JOB!\runtime.log"
echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%Installation des runtimes non valid%EA%e. Journal : !AIO_RUNTIME_JOB!\runtime.log%COLOR_RESET%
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
for %%V in (COLOR_GREEN COLOR_YELLOW COLOR_RED COLOR_CYAN COLOR_WHITE COLOR_BLUE COLOR_MAGENTA COLOR_RESET STYLE_BOLD STYLE_GRIS STYLE_TITRE STYLE_TOUCHE) do set "%%V="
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

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%D%EA%tection du runtime Visual C++ v14 actuel...%COLOR_RESET%

call :DETECT_VC14_RUNTIME

set /a "VCINSTALLED_COUNT=%VC2015X86%+%VC2015X64%" 2>nul

echo.
echo %COLOR_WHITE%Versions d%EA%tect%EA%es V14 :%COLOR_RESET% %COLOR_GREEN%%VCINSTALLED_COUNT%/2%COLOR_RESET%

if "%VCINSTALLED_COUNT%"=="2" (
    echo.
    echo %COLOR_GREEN%[OK]%COLOR_RESET% %COLOR_WHITE%V%EA%rification : toutes les versions V14 sont d%EA%j%AG% install%EA%es.%COLOR_RESET%
    set "VC2015X86="
    set "VC2015X64="
    set "VCINSTALLED_COUNT="
    goto :INSTALLER_DIRECTX_SECTION
)

echo.
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Installation des versions manquantes...%COLOR_RESET%
set /a "VC_TO_INSTALL=2-VCINSTALLED_COUNT"
echo %COLOR_WHITE%Packages %AG% installer:%COLOR_RESET% %COLOR_YELLOW%%VC_TO_INSTALL%%COLOR_RESET%
echo.

set /a "VC_TOTAL=2"
set /a "VC_STEP=0"

set "VCREDIST_DIR=%TEMP%\VCRedistInstall_%RANDOM%_%RANDOM%"
if not exist "%VCREDIST_DIR%" mkdir "%VCREDIST_DIR%" >nul 2>&1

call :DOWNLOAD_VC14_REDISTS
if !errorlevel! NEQ 0 (
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%T%EA%l%EA%chargement Visual C++ incomplet.%COLOR_RESET%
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
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%V%EA%rification des installations...%COLOR_RESET%

call :DETECT_VC14_RUNTIME
set /a "VCINSTALL=VC2015X86+VC2015X64" 2>nul

echo.
if "%VCINSTALL%:%VC_SECTION_RESULT%"=="2:0" (
    echo %COLOR_GREEN%[OK]%COLOR_RESET% %COLOR_WHITE%V%EA%rification r%EA%elle : %COLOR_GREEN%%VCINSTALL%/2%COLOR_RESET% %COLOR_WHITE%versions pr%EA%sentes.%COLOR_RESET%
) else (
    set "VC_SECTION_RESULT=1"
    echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% %COLOR_WHITE%V%EA%rification : %VCINSTALL%/2 pr%EA%sentes ; installation non valid%EA%e.%COLOR_RESET%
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

:INSTALLER_DIRECTX_SECTION
echo.
echo   %STYLE_BOLD%%COLOR_CYAN%INSTALLATION DE DIRECTX RUNTIME JUNE 2010%COLOR_RESET%
call :INSTALLER_DIRECTX
set "DX_SECTION_RESULT=!errorlevel!"
set "RUNTIME_SECTION_RESULT=!DX_SECTION_RESULT!"
if "!VC_SECTION_RESULT!"=="1" set "RUNTIME_SECTION_RESULT=1"

set "VC_SECTION_RESULT="
set "DX_SECTION_RESULT="
if "!RUNTIME_SECTION_RESULT!"=="0" (
    set "RUNTIME_SECTION_RESULT="
    exit /b 0
)
set "RUNTIME_SECTION_RESULT="
exit /b 1

:INSTALLER_DIRECTX
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%V%EA%rification de l'installation de DirectX...%COLOR_RESET%

call :DETECT_DIRECTX_JUNE2010

if "%DX_INSTALLED%"=="1" (
    echo %COLOR_GREEN%[OK]%COLOR_RESET% %COLOR_WHITE%V%EA%rification : DirectX June 2010 est d%EA%j%AG% install%EA%.%COLOR_RESET%
    set "DX_INSTALLED="
    set "DX_TEMP="
    exit /b 0
)

set "DX_TEMP=%TEMP%\DirectXInstall_%RANDOM%_%RANDOM%"
mkdir "%DX_TEMP%" >nul 2>&1

echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%T%EA%l%EA%chargement DirectX June 2010 optimise (~95 Mo)...%COLOR_RESET%
set "DX_OFFLINE=%DX_TEMP%\directx_redist.exe"
call :DOWNLOAD_MICROSOFT_SIGNED_EXE "https://download.microsoft.com/download/8/4/A/84A35BF1-DAFE-4AE8-82AF-AD2AE20B6B14/directx_Jun2010_redist.exe" "%DX_OFFLINE%" 80000000
if !errorlevel! NEQ 0 (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%%EM%chec du t%EA%l%EA%chargement de DirectX.%COLOR_RESET%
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
        echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%DXSETUP.exe est introuvable apr%EG%s extraction.%COLOR_RESET%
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
echo %COLOR_GREEN%[OK]%COLOR_RESET% %COLOR_WHITE%V%EA%rification : DirectX June 2010 est install%EA%.%COLOR_RESET%
if defined DX_REBOOT echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Un red%EA%marrage est requis par l'installateur DirectX.%COLOR_RESET%
set "DX_REBOOT="
exit /b 0

:SUPPRIMER_BLOATWARES
call :SCREEN_HEADER " D%EM%SINSTALLER DES APPLIS"
echo   %COLOR_WHITE%Une appli %AG% la fois, pour le compte !USERNAME!. Fermez-la avant.%COLOR_RESET%
echo   %STYLE_GRIS%Elle se r%EA%installe depuis le Microsoft Store, sans ses donn%EA%es locales.%COLOR_RESET%
echo.
echo   %STYLE_TOUCHE%[A]%COLOR_RESET% Copilot              %STYLE_TOUCHE%[D]%COLOR_RESET% Nouvel Outlook
echo   %STYLE_TOUCHE%[B]%COLOR_RESET% Clipchamp            %STYLE_TOUCHE%[E]%COLOR_RESET% Solitaire
echo   %STYLE_TOUCHE%[C]%COLOR_RESET% Microsoft Teams      %STYLE_TOUCHE%[F]%COLOR_RESET% Actualit%EA%s
echo.
echo   %STYLE_TOUCHE%[T]%COLOR_RESET% %COLOR_WHITE%Toutes les applis peu utiles, pour tous les comptes%COLOR_RESET%
call :SUBMENU_CHOICE "Applis [A-F, T, M] : " ABCDEFTM
set "APP_CHOICE=!errorlevel!"
if !APP_CHOICE! GEQ 8 goto :MENU_OUTILS
if !APP_CHOICE! EQU 7 goto :SUPPRIMER_BLOATWARES_AVANCE
if !APP_CHOICE! EQU 1 set "WINOPT_OPTIONAL_APP=Microsoft.Copilot;Microsoft.Windows.Ai.Copilot.Provider" & set "APP_NOM=Copilot"
if !APP_CHOICE! EQU 2 set "WINOPT_OPTIONAL_APP=Clipchamp.Clipchamp" & set "APP_NOM=Clipchamp"
if !APP_CHOICE! EQU 3 set "WINOPT_OPTIONAL_APP=MSTeams" & set "APP_NOM=Microsoft Teams"
if !APP_CHOICE! EQU 4 set "WINOPT_OPTIONAL_APP=Microsoft.OutlookForWindows" & set "APP_NOM=Nouvel Outlook"
if !APP_CHOICE! EQU 5 set "WINOPT_OPTIONAL_APP=Microsoft.MicrosoftSolitaireCollection" & set "APP_NOM=Solitaire"
if !APP_CHOICE! EQU 6 set "WINOPT_OPTIONAL_APP=Microsoft.BingNews" & set "APP_NOM=Actualites"
echo.
call :ASK_CONFIRM "D%EA%sinstaller !APP_NOM! ? [O/N] : "
if !errorlevel! NEQ 0 goto :SUPPRIMER_BLOATWARES
call :OUTIL_DEBUT "D%EM%SINSTALLER DES APPLIS" "!APP_NOM!"
powershell -NoProfile -Command "$ErrorActionPreference='Stop';try{$ns=@($env:WINOPT_OPTIONAL_APP.Split(';',[StringSplitOptions]::RemoveEmptyEntries));$a=@(foreach($n in $ns){Get-AppxPackage -Name $n -EA Stop});if(-not$a.Count){exit 2};foreach($p in $a){Remove-AppxPackage -Package $p.PackageFullName -EA Stop};if(@(foreach($n in $ns){Get-AppxPackage -Name $n -EA Stop}).Count){throw 'Application encore presente'};Write-Host ('[OK] Application absente pour cet utilisateur : '+($ns -join ', '));exit 0}catch{Write-Host ('[ERREUR] '+$_.Exception.Message);exit 1}" >"!AIO_LOG!" 2>&1
set "OUTIL_RC=!errorlevel!"
if "!OUTIL_RC!"=="2" (
    call :OUTIL_FIN 0 "Cette appli n'est pas install%EA%e : rien %AG% faire."
) else (
    call :OUTIL_FIN !OUTIL_RC! "D%EA%sinstall%EA%e. Elle reste disponible dans le Microsoft Store." "Windows a refus%EA% une partie du changement."
)
set "WINOPT_OPTIONAL_APP="
set "APP_NOM="
goto :SUPPRIMER_BLOATWARES

:SUPPRIMER_BLOATWARES_AVANCE
call :SCREEN_HEADER " D%EM%SINSTALLER DES APPLIS  -  TOUS LES COMPTES"
echo   %STYLE_BOLD%%COLOR_WHITE%D%EA%sinstall%EA%es%COLOR_RESET%
echo   %COLOR_WHITE%Actualit%EA%s, Solitaire, Skype, Contacts, Famille, Candy Crush, Cartes,%COLOR_RESET%
echo   %COLOR_WHITE%Obtenir de l'aide, Assistance rapide, Astuces, Office Hub,%COLOR_RESET%
echo   %COLOR_WHITE%R%EA%alit%EA% mixte, Hub de commentaires, Forfaits mobiles.%COLOR_RESET%
echo.
echo   %STYLE_BOLD%%COLOR_WHITE%Gard%EA%es%COLOR_RESET%
echo   %COLOR_WHITE%Courrier, M%EA%t%EA%o, Musique, Films, Calculatrice, Store, Photos, Notes.%COLOR_RESET%
echo.
call :ASK_CONFIRM "D%EA%sinstaller cette liste ? [O/N] : "
if !errorlevel! NEQ 0 goto :SUPPRIMER_BLOATWARES
call :OUTIL_DEBUT "D%EM%SINSTALLER DES APPLIS" "Applis peu utiles"
call :RETIRER_LISTE_APPLIS >"!AIO_LOG!" 2>&1
call :OUTIL_FIN !errorlevel! "D%EA%sinstall%EA%es pour tous les comptes." "Certaines applis n'ont pas pu %EX%tre retir%EA%es."
goto :SUPPRIMER_BLOATWARES

:RETIRER_LISTE_APPLIS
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
if "!APPX_RESULT_OK!"=="0" set "APPX_RC=1"
echo Supprim%EA%es : !APPX_REMOVED! ; d%EA%j%AG% absentes : !APPX_MISSING! ; refus%EA%es : !APPX_FAILED!.
for %%V in (APPX_RESULT_FILE APPX_REMOVED APPX_MISSING APPX_FAILED APPX_RESULT_OK) do set "%%V="
exit /b !APPX_RC!

:END_SCRIPT
call :PS_STOP
cls
echo.
echo   %COLOR_WHITE%Merci, et bonne journ%EA%e. Vous pouvez fermer cette fen%EX%tre.%COLOR_RESET%
echo.
exit /b 0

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
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%Synchronisation de la m%EA%moire avec le profil d'%EA%nergie...%COLOR_RESET%
set "STEP_ERRORS=0"
if !RAM_GB! LEQ 0 (
    echo RAM inconnue, param%EG%tres m%EA%moire conserv%EA%s.
    exit /b 1
)
set "PAGING_EXECUTIVE=0"
if !RAM_GB! GTR 8 set "PAGING_EXECUTIVE=1"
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
if "!STEP_TAG!"=="AVERTISSEMENT" set "ETAPE_REFUSEE=1"
if "%~3"=="" goto :STEP_RESULT_WARN
echo %COLOR_YELLOW%[!STEP_TAG!]%COLOR_RESET% %COLOR_WHITE%%~3.%COLOR_RESET%
if not "%~5"=="" echo %COLOR_WHITE%%~5%COLOR_RESET%
goto :STEP_RESULT_END

:STEP_RESULT_WARN
echo %COLOR_YELLOW%[!STEP_TAG!]%COLOR_RESET% %COLOR_WHITE%%~1 : Windows en a refus%EA% une partie.%COLOR_RESET%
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

:DELETE_REG_VALUE_IF_PRESENT
reg delete "%~1" /v "%~2" /f >nul 2>&1
exit /b 0

:TAKEOWN_RECURSIF
takeown /f "%~1" /r /d o >nul 2>&1
if errorlevel 1 takeown /f "%~1" /r /d y >nul 2>&1
icacls "%~1" /grant *S-1-5-32-544:F /t >nul 2>&1
exit /b 0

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
        echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% %COLOR_WHITE%T%EA%l%EA%chargement parall%EG%le Visual C++ x86 + x64...%COLOR_RESET%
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
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Visual C++ v14 !VC_ARCH! installe - red%EA%marrage requis.%COLOR_RESET%
) else if "!VC_EXIT!"=="1641" (
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Visual C++ v14 !VC_ARCH! installe - red%EA%marrage initie/requis.%COLOR_RESET%
) else if "!VC_EXIT!"=="1638" (
    echo %COLOR_CYAN%[IGNORE]%COLOR_RESET% %COLOR_WHITE%Visual C++ v14 !VC_ARCH! : une version compatible est d%EA%j%AG% pr%EA%sente.%COLOR_RESET%
) else (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Visual C++ v14 !VC_ARCH! : code installateur !VC_EXIT!.%COLOR_RESET%
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Journal : !VC_LOG!%COLOR_RESET%
    echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Si un ancien MSI manque : r%EA%parer avec le paquet de cette version.%COLOR_RESET%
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
echo %COLOR_RED%[ERREUR]%COLOR_RESET% SetTimerResolution : %EA%chec avec curl, BITS et PowerShell.
set "STR_TMP="
set "STR_DOWNLOAD_URL="
exit /b 1

:INSTALL_STR_COMMIT
move /Y "%STR_TMP%" "%STR_EXE%" >nul 2>&1 || goto :INSTALL_STR_FAILURE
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
    echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%Raccourci SetTimerResolution configur%EA% au d%EA%marrage.%COLOR_RESET%
) else if not "!STR_LNK_ERR!"=="0" (
    set "STR_TIMER_ERROR=1"
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Raccourci de d%EA%marrage non cr%EA%e.%COLOR_RESET%
)
if "!STR_RUN_ERR!"=="0" (
    if "!STR_CAL_DELTA!"=="ERROR" (
        echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Mesure indisponible. Derni%EG%re mesure valide r%EA%utilis%EA%e.%COLOR_RESET%
    ) else (
        echo %COLOR_GREEN%[FAIT]%COLOR_RESET% %COLOR_WHITE%R%EA%solution mesur%EA%e demand%EA%e : !STR_RES!.%COLOR_RESET%
    )
    if not "!STR_ALIVE_ERR!"=="0" (
        set "STR_TIMER_ERROR=1"
        echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%SetTimerResolution ne tourne pas apr%EG%s le lancement.%COLOR_RESET%
    )
) else (
    set "STR_TIMER_ERROR=1"
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%SetTimerResolution n'a pas pu %EX%tre lanc%EA%.%COLOR_RESET%
)
set "STR_START_RC="
set "STR_LNK_ERR="
set "STR_RUN_ERR="
set "STR_ALIVE_ERR="
set "STR_DEFER_TIMER="
set "STR_RES="
set "STR_CAL_DELTA="
set "STR_CAL_STDEV="
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Cette r%EA%solution peut augmenter les r%EA%veils du processeur.%COLOR_RESET%
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Le mode %EM%co permet de la d%EA%sactiver.%COLOR_RESET%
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
echo %COLOR_RED%[ERREUR]%COLOR_RESET% D%EA%marrage du service %~1 non confirme : Start attendu %~2.
exit /b 1

:SET_DEVICE_MSI_PROFILE
set "WINOPT_PS_ARG1=%~1"
set "WINOPT_PS_ARG2=%~2"
call :PS_CALL MSI_PROFILE
exit /b !errorlevel!

:SET_IRQ_AFFINITY_PROFILE
set "WINOPT_PS_ARG1=%~1"
call :PS_CALL IRQ_AFFINITY
exit /b !errorlevel!

:SET_TCP_PROFILE
setlocal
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

:GAME_PREFS
set "WINOPT_PS_ARG1=%~1"
set "WINOPT_PS_ARG2=%~2"
call :PS_CALL GAME_PREFS
if !errorlevel! NEQ 0 set "STEP_ERRORS=1"
set "WINOPT_PS_ARG1="
set "WINOPT_PS_ARG2="
exit /b !STEP_ERRORS!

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
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%Source distante non autoris%EA%e ou non identifi%EA%e.%COLOR_RESET%
    exit /b 1
)
echo %COLOR_YELLOW%[INFO]%COLOR_RESET% %COLOR_WHITE%Source distante autoris%EA%e : !REMOTE_PS_PROVIDER!.%COLOR_RESET%
set "REMOTE_PS_DIR=%ProgramData%\WindowsOptimizer\Remote\%RANDOM%%RANDOM%"
if not exist "%REMOTE_PS_DIR%" mkdir "%REMOTE_PS_DIR%" >nul 2>&1
if not exist "%REMOTE_PS_DIR%" (
    echo %COLOR_RED%[ERREUR]%COLOR_RESET% %COLOR_WHITE%R%EA%pertoire temporaire de t%EA%l%EA%chargement indisponible.%COLOR_RESET%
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
echo %COLOR_YELLOW%[EN COURS]%COLOR_RESET% Valorant : profil sur tous les comptes, r%EA%solution conserv%EA%e.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try{$lines=[IO.File]::ReadAllLines($env:WINOPT_VAL_SOURCE); $code=@($lines | Where-Object { $_.StartsWith('::VALPS ') } | ForEach-Object { $_.Substring(8) }); if($code.Count -lt 50){throw 'Helper Valorant incomplet'}; & ([scriptblock]::Create($code -join [Environment]::NewLine))}catch{Write-Host ('[ERREUR] '+$_.Exception.Message); exit 1}"
set "WINOPT_VAL_RC=!errorlevel!"
if not "!WINOPT_VAL_RC!"=="0" echo %COLOR_YELLOW%[AVERTISSEMENT]%COLOR_RESET% Valorant : profil incomplet. Fermez le jeu puis r%EA%essayez.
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
for /l %%W in (1,1,80) do (
    if exist "%WINOPT_PS_DIR%\ready" goto :PS_START_READY
    ping -n 1 127.0.0.1 >nul
)
for /l %%W in (1,1,10) do (
    if exist "%WINOPT_PS_DIR%\ready" goto :PS_START_READY
    ping -n 2 127.0.0.1 >nul
)
exit /b 1

:PS_START_READY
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
    echo AIO_PREFS=!AIO_PREFS!
    echo DESACTIVER_ANIMATIONS=!DESACTIVER_ANIMATIONS!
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
::HISTPS function Write-Host($Object,$ForegroundColor,[switch]$NoNewline){
::HISTPS     $t=[string]$Object
::HISTPS     foreach($m in @(@('{ea}',233),@('{eg}',232),@('{ex}',234),@('{ag}',224),@('{ax}',226),@('{cc}',231),@('{ix}',238),@('{ox}',244),@('{ux}',251),@('{EA}',201),@('{EG}',200),@('{AG}',192))){$t=$t.Replace($m[0],[string][char]$m[1])}
::HISTPS     $p=@{Object=$t;NoNewline=$NoNewline}
::HISTPS     if($ForegroundColor){$p.ForegroundColor=$ForegroundColor}
::HISTPS     Microsoft.PowerShell.Utility\Write-Host @p
::HISTPS }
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
::HISTPS 'R|HKCU\Software\Policies\Microsoft\Edge|DnsOverHttpsMode|automatic,allow|absent'
::HISTPS 'R|HKCU\Software\Policies\Google\Chrome|DnsOverHttpsMode|automatic,allow|absent'
::HISTPS 'R|HKCU\Software\Policies\Google\Chrome|MetricsReportingEnabled|0|absent'
::HISTPS 'R|HKCU\Software\Policies\Microsoft\Edge|HubsSidebarEnabled|0|absent'
::HISTPS 'R|HKCU\Software\Policies\Microsoft\Edge|CopilotPageContext|0|absent'
::HISTPS 'R|HKCU\Software\Policies\Microsoft\Edge|SmartScreenEnabled|0|absent'
::HISTPS 'R|HKCU\Software\Policies\Microsoft\Edge|SmartScreenPuaEnabled|0|absent'
::HISTPS 'R|HKCU\Software\Policies\Microsoft\Edge|NetworkPredictionOptions|0,2|absent'
::HISTPS 'R|HKCU\Software\Policies\Google\Chrome|NetworkPredictionOptions|0|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Edge|EdgeShoppingAssistantEnabled|0|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Edge|ShowMicrosoftRewards|0|absent'
::HISTPS 'P|HKLM\SOFTWARE\Policies\Microsoft\Edge|NewTabPageContentEnabled|0|absent'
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
::HISTPS 'R|TASK\Microsoft\Windows\DiskFootprint|Diagnostics|Desactivee|Activee'
::HISTPS 'R|TASK\Microsoft\Windows\NetTrace|GatherNetworkInfo|Desactivee|Activee'
::HISTPS 'R|TASK\Microsoft\Windows\SettingSync|BackgroundUploadTask|Desactivee|Activee'
::HISTPS 'R|TASK\Microsoft\Windows\SettingSync|NetworkStateChangeTask|Desactivee|Activee'
::HISTPS 'R|TASK\Microsoft\Windows\SkyDrive|Idle Sync Maintenance Task|Desactivee|Activee'
::HISTPS 'R|TASK\Microsoft\Windows\Subscription|EnableLicenseAcquisition|Desactivee|Activee'
::HISTPS 'R|TASK\|MicrosoftEdgeUpdateTaskMachineCore|Desactivee|Activee'
::HISTPS 'R|TASK\|MicrosoftEdgeUpdateTaskMachineUA|Desactivee|Activee'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\camsvc|Start|4|2'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\kbdclass\Parameters|ThreadPriority|31,15|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\kbdhid\Parameters|KeyboardDataQueueSize|32|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\kbdhid\Parameters|ThreadPriority|31|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\mouhid\Parameters|MouseDataQueueSize|32|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\mouhid\Parameters|ThreadPriority|31,15|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\stornvme\Parameters|MaxOutstandingIORequests|256|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Services\storport\Parameters|IoRingEnabled|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Policies\Microsoft\FeatureManagement\Overrides|1176759950|1|absent'
::HISTPS 'R|HKCU\Software\Google\Chrome\Prerender|Enabled|1|absent'
::HISTPS 'D|HKCU\Software\Microsoft\Windows\CurrentVersion\GameConfigStore|GameDVR_DXGIHonorFSEWindowsCompatible|0|absent'
::HISTPS 'D|HKCU\Software\Microsoft\Windows\CurrentVersion\GameConfigStore|GameDVR_EFSEFeatureFlags|0|absent'
::HISTPS 'R|HKCU\Software\Microsoft\Windows\CurrentVersion\GameConfigStore|GameDVR_Enabled|0|absent'
::HISTPS 'D|HKCU\Software\Microsoft\Windows\CurrentVersion\GameConfigStore|GameDVR_FSEBehaviorMode|0|absent'
::HISTPS 'D|HKCU\Software\Microsoft\Windows\CurrentVersion\GameConfigStore|GameDVR_FSEBehavior|2|absent'
::HISTPS 'D|HKCU\Software\Microsoft\Windows\CurrentVersion\GameConfigStore|GameDVR_HonorUserFSEBehaviorMode|0|absent'
::HISTPS 'D|HKCU\System\GameConfigStore|GameDVR_FSEBehavior|0,2|absent'
::HISTPS 'D|HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Device Installer|DisableCoInstallers|1|absent'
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
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\ModernSleep|CoalescingTimerInterval|0|absent'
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
::HISTPS 'D|HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\MsMpEng.exe\PerfOptions|CpuPriorityClass|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*|LOWLATENCY|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*|Node3DLowLatency|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*|D3PCLatency|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*|F1TransitionLatency|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*|RmDisableRegistryCaching|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Power|CoalescingTimerInterval|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Power|SleepStudyDisabled|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*|PerfLevelSrc|8738,2222|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*|PowerMizerEnable|0,1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*|PowerMizerLevel|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*|PowerMizerLevelAC|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control|CoalescingTimerInterval|0|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Power\ModernSleep|CoalescingTimerInterval|0|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager|CoalescingTimerInterval|0|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Executive|CoalescingTimerInterval|0|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel|CoalescingTimerInterval|0|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management|CoalescingTimerInterval|0|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power|CoalescingTimerInterval|0|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel|DisableExceptionChainValidation|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel|DisableTsx|1|absent'
::HISTPS 'R|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel|KernelSEHOPEnabled|0|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel|MinimumDpcRate|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\AFD\Parameters|FastSendDatagramThreshold|1500,65536|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\mouclass\Parameters|MouseDataQueueSize|20,32,64|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\pci\Parameters|ASPMOptOut|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters|Tcp1323Opts|1,3|absent'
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
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\*|TcpAckFrequency|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\*|TcpDelAckTicks|0|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters\Interfaces\*|TcpAckFrequency|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters\Interfaces\*|TcpDelAckTicks|0|absent'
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
::HISTPS 'D|HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\DriverSearching|SearchOrderConfig|0|1'
::HISTPS 'P|HKLM\SOFTWARE\Microsoft\Windows\Windows Error Reporting|Disabled|1|absent'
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
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\mouclass\Parameters|ThreadPriority|31,15|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters|TcpAckFrequency|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters|TcpDelAckTicks|0|absent'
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
::HISTPS 'D|HKCU\Control Panel\Mouse|RawMouseThrottleEnabled|0|absent'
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
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\hidparse\Parameters|EnableBufferedInput|0|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\hidparse\Parameters|EnableInputDelayOptimization|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\mouclass\Parameters|MouseTransmitTimeout|0|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\*|TCPNoDelay|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters|SackOpts|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters|TCPNoDelay|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters|TcpAckFrequency|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters|TcpDelAckTicks|0|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters\Interfaces\*|TCPNoDelay|1|absent'
::HISTPS 'D|HKLM\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters|TCPNoDelay|1|absent'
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
::HISTPS $annulables=$rows+@('D|HKCU\System\GameConfigStore|GameDVR_FSEBehaviorMode|0|absent','D|HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\csrss.exe\PerfOptions|CpuPriorityClass|3|absent','D|HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\csrss.exe\PerfOptions|IoPriority|3|absent','D|HKLM\SYSTEM\CurrentControlSet\Control\FileSystem|NtfsDisableCompression|1|0','P|HKLM\SOFTWARE\Policies\Microsoft\Edge|ShowRecommendationsEnabled|0|absent','P|HKLM\SOFTWARE\Policies\Microsoft\Edge|SpotlightExperiencesAndRecommendationsEnabled|0|absent','P|HKLM\SOFTWARE\Policies\Microsoft\Edge|ShowAcrobatSubscriptionButton|0|absent','R|HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a558fe8|Attributes|2,0|absent','R|HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\de830923-a562-41af-a086-e3a2c6bad2da\ee12f906-d277-404b-b6da-e5fa1a576df5|Attributes|0|absent','R|HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\SUB_ENERGYSAVER\ee12f906-d277-404b-b6da-e5fa1a576df5|Attributes|0|absent','P|HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore|RPSessionInterval|1|0','D|HKCU\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy|04|1|absent','D|HKCU\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy|08|1|absent','D|HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Privacy|TailoredExperiencesWithDiagnosticDataEnabled|0|absent','D|HKLM\SOFTWARE\Microsoft\Internet Explorer\MAIN\FeatureControl\FEATURE_MAXCONNECTIONSPER1_0SERVER|explorer.exe|4|absent','D|HKLM\SOFTWARE\Microsoft\Internet Explorer\MAIN\FeatureControl\FEATURE_MAXCONNECTIONSPERSERVER|explorer.exe|2|absent','D|HKCU\System\GameConfigStore|GameDVR_DXGIHonorFSEWindowsCompatible|0|absent','D|HKCU\System\GameConfigStore|GameDVR_EFSEFeatureFlags|0|absent','D|HKCU\System\GameConfigStore|GameDVR_HonorUserFSEBehaviorMode|0|absent')
::HISTPS $mode=if($amorce){$amorce}elseif($env:WINOPT_HISTORY_MODE){$env:WINOPT_HISTORY_MODE}else{'audit'}
::HISTPS $backup='SOFTWARE\WindowsOptimizer\Recuperation\'+[Security.Principal.WindowsIdentity]::GetCurrent().User.Value
::HISTPS $labels=@{R='Technique';S='Protection';P='Pr{ea}f{ea}rence';D='Hors script'}
::HISTPS $profil='SOFTWARE\WindowsOptimizer\Profil\'+[Security.Principal.WindowsIdentity]::GetCurrent().User.Value
::HISTPS $bilan=@{Code=0;Ok=0}
::HISTPS if($mode -in 'bilan','one','restore'){$WarningPreference='SilentlyContinue'}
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
::HISTPS     if($path -match '^ENUM\\(USB|HID)\\'){return $now -join '/'}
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
::HISTPS function Show-Line($t){
::HISTPS     $m=[regex]::Match($t,'^\[(OK|INFO|A VERIFIER)\] ')
::HISTPS     $t=$t.Substring($m.Length)
::HISTPS     if($m.Groups[1].Value -eq 'OK'){Write-Host ('  [ OK ] '+$t) -ForegroundColor Green}
::HISTPS     elseif($m.Groups[1].Value -eq 'INFO'){Write-Host ('  [INFO] '+$t) -ForegroundColor Cyan}
::HISTPS     elseif($m.Success){Write-Host ('  [VOIR] '+$t) -ForegroundColor Yellow}
::HISTPS     else{Write-Host ('  '+$t)}
::HISTPS }
::HISTPS function Get-Plans{
::HISTPS     $active=Get-Scheme
::HISTPS     $plans=powercfg /list
::HISTPS     if(!$active -or $LASTEXITCODE){throw 'Lecture des plans impossible'}
::HISTPS     foreach($l in $plans){
::HISTPS         if($l -notmatch "($guid)\s+\((.+)\)"){continue}
::HISTPS         $g=$Matches[1].ToLowerInvariant();$name=$Matches[3]
::HISTPS         if($g -ne $active -and $builtin -notcontains $g -and $name -match '^(high performance|haute performance|performances .lev.es)$'){
::HISTPS             Show-Line "[A VERIFIER] Plan inactif $g ($name) : doublon possible, conserve."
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
::HISTPS     if($name -in 'ConsentPromptBehaviorAdmin','PromptOnSecureDesktop'){return (Get-State 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' 'EnableLUA') -eq '0'}
::HISTPS     if($name -like 'ScanAvg*'){return (Get-State 'HKLM\SOFTWARE\WindowsOptimizer\DefenderPerf' 'Captured') -eq '1'}
::HISTPS     if($name -in 'DoNotUpdateToEdgeWithChromium','PreventFirstRunPage','MicrosoftEdgeUpdateTaskMachineCore','MicrosoftEdgeUpdateTaskMachineUA'){return -not ([IO.File]::Exists((Join-Path ${env:ProgramFiles(x86)} 'Microsoft\Edge\Application\msedge.exe')) -or [IO.File]::Exists((Join-Path $env:ProgramFiles 'Microsoft\Edge\Application\msedge.exe')))}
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
::HISTPS             if(($moi -or $i.Chemin -notlike 'HKCU\*') -and ($i.Etat -in 'applique','restaure' -or $i.Essai)){$done[$i.Chemin+'|'+$i.Nom]=$true}
::HISTPS         }}}catch{}}}finally{$k.Dispose()}
::HISTPS     }
::HISTPS     $done
::HISTPS }
::HISTPS function Test-Policy($path,$name){
::HISTPS     if($path -notmatch '^HK(LM|CU)\\SOFTWARE\\(Policies|Microsoft\\Windows\\CurrentVersion\\Policies)\\'){return $false}
::HISTPS     if($null -eq $cache.Gere){
::HISTPS         $cache.Gere=[bool](Get-CimInstance Win32_ComputerSystem -Property PartOfDomain).PartOfDomain
::HISTPS         foreach($p in (Get-Children 'SOFTWARE\Microsoft\Enrollments')){
::HISTPS             $e='HKLM\SOFTWARE\Microsoft\Enrollments\'+$p
::HISTPS             if((Get-State $e 'EnrollmentState') -eq '1' -and (Get-State $e 'DiscoveryServiceFullURL') -ne 'absent'){$cache.Gere=$true}
::HISTPS         }
::HISTPS         foreach($z in 'Machine','User'){
::HISTPS             $f=Join-Path $env:SystemRoot ('System32\GroupPolicy\'+$z+'\Registry.pol')
::HISTPS             $cache['Pol'+$z]=if([IO.File]::Exists($f)){[Text.Encoding]::Unicode.GetString([IO.File]::ReadAllBytes($f))}else{''}
::HISTPS         }
::HISTPS     }
::HISTPS     if($cache.Gere){return $true}
::HISTPS     $cache[$(if($path -like 'HKLM\*'){'PolMachine'}else{'PolUser'})].IndexOf('['+$path.Substring(5)+"`0;"+$name+"`0;",[StringComparison]::OrdinalIgnoreCase) -ge 0
::HISTPS }
::HISTPS function Find-Old{
::HISTPS     $done=Get-Done
::HISTPS     foreach($row in $rows){
::HISTPS         $class,$path,$name,$old,$target=$row.Split('|')
::HISTPS         if($path -like 'NV\*' -and (!$env:WINOPT_HISTORY_NV -or $cache.NvFailed)){continue}
::HISTPS         try{$paths=@(Get-Paths $path)}catch{$bilan.Flou=$true;Write-Warning "$path : $_";continue}
::HISTPS         foreach($p in $paths){
::HISTPS             try{
::HISTPS                 $now=Get-State $p $name
::HISTPS                 if($now -eq 'absent' -or ($old -ne '*' -and $old.Split(',') -cnotcontains $now)){continue}
::HISTPS                 if($name -eq 'GameDVR_FSEBehavior' -and $now -eq '0'){continue}
::HISTPS                 $goal=Get-Target $p $name $target
::HISTPS                 if($now -ceq $goal -or (Test-Own $p $name) -or (Test-Policy $p $name)){continue}
::HISTPS                 $kind=Get-Kind $p $name
::HISTPS                 $id=Get-Identity $p
::HISTPS                 $group=$class;$choix=$path -match '^HK'
::HISTPS                 if($class -eq 'R' -and $p -match '^HK' -and $done.ContainsKey($p+'|'+$name)){$group='D'}
::HISTPS                 if(!$goal -or $kind -ne (Expected-Kind $p $name $target) -or ($p -match '\\Class\\' -and !$id)){$group='D';$choix=$false}
::HISTPS                 elseif($name -eq 'CacheIsPowerProtected' -and (Get-State $p 'UserWriteCacheSetting') -ne 'absent'){$group='D'}
::HISTPS                 [pscustomobject]@{Classe=$group;Chemin=$p;Nom=$name;Type=$kind;Actuel=$now;Cible=$goal;Ligne=$row;Carte=$id;Etat='prevu';Essai=$false;Choix=$choix;Deja=$done.ContainsKey($p+'|'+$name)}
::HISTPS             }catch{
::HISTPS                 if($path -like 'NV\*'){$cache.NvFailed=$true}
::HISTPS                 $bilan.Flou=$true;Write-Warning "$p : $name : $_"
::HISTPS             }
::HISTPS         }
::HISTPS     }
::HISTPS }
::HISTPS function Get-Label($r,$from,$to){
::HISTPS     $what=$r.Chemin+' : '+$r.Nom
::HISTPS     if($r.Chemin -like 'ENUM\*'){return '{EA}nergie de l''appareil '+$r.Chemin.Substring(5)+' : '+$(if($to -eq $r.Actuel){'ancien r{ea}glage'}else{'r{ea}glage du pilote'})}
::HISTPS     $what+' = '+$from+' -> '+$to
::HISTPS }
::HISTPS $themes=@(
::HISTPS     @('LogPixels|Win8DpiScaling','Taille d''affichage','La taille du texte et des fen{ex}tres est forc{ea}e.','N si vous l''avez choisie'),
::HISTPS     @('GameDVR_','Jeux en plein {ea}cran','Windows affiche les jeux en plein {ea}cran d''une fa{cc}on inhabituelle.','N en cas de doute'),
::HISTPS     @('DirectXUserGlobalSettings','Options graphiques de Windows','HDR automatique, fr{ea}quence variable et jeux en fen{ex}tre.','N si vous les avez r{ea}gl{ea}es'),
::HISTPS     @('PowerMizer|PerfLevelSrc','Puissance de la carte graphique','Un outil comme MSI Afterburner peut l''avoir r{ea}gl{ea}e.','N si vous utilisez un tel outil'),
::HISTPS     @('InitialKeyboardIndicators','Pav{ea} num{ea}rique','Il est activ{ea} ou coup{ea} d{eg}s le d{ea}marrage.','N si cela vous convient'),
::HISTPS     @('RawMouseThrottle|mouclass|mouhid|kbdclass|kbdhid|hidparse','Souris et clavier','Windows traite leurs signaux d''une fa{cc}on inhabituelle.','N en cas de doute'),
::HISTPS     @('Tcpip|\\AFD\\|PnPCapabilities','Connexion Internet','Des r{ea}glages avanc{ea}s du r{ea}seau ont {ea}t{ea} chang{ea}s.','N en cas de doute'),
::HISTPS     @('HiberbootEnabled','D{ea}marrage rapide','Il est coup{ea} : l''arr{ex}t est plus complet, le d{ea}marrage un peu plus long.','N si vous avez aussi Linux'),
::HISTPS     @('DisableCoInstallers|SearchOrderConfig','Installation des pilotes','Windows ne t{ea}l{ea}charge ou n''installe plus tout automatiquement.','N si vous g{ea}rez vos pilotes'),
::HISTPS     @('CacheIsPowerProtected','S{ea}curit{ea} du disque','Une coupure de courant peut faire perdre des donn{ea}es.','O, sauf avec un onduleur'),
::HISTPS     @('NtfsDisableCompression|ShippedWithReserves','Espace disque','La compression ou la place r{ea}serv{ea}e aux mises {ag} jour est coup{ea}e.','N en cas de doute'),
::HISTPS     @('ASPMOptOut|PlatformAoAcOverride|CoalescingTimer','Veille et {ea}conomies d''{ea}nergie','Une partie des {ea}conomies d''{ea}nergie est coup{ea}e.','N en cas de doute'),
::HISTPS     @('Policies\\(Google|Microsoft\\Edge)','Edge et Chrome','Une partie de leurs r{ea}glages est impos{ea}e par d''anciennes valeurs.','N en cas de doute'),
::HISTPS     @('MsMpEng','Antivirus Defender','Windows lui donne moins de puissance que d''habitude.','N en cas de doute'),
::HISTPS     @('','Fonctionnement interne de Windows','Des priorit{ea}s internes ne sont pas celles de Windows.','N en cas de doute')
::HISTPS )
::HISTPS function Get-Theme($r){
::HISTPS     if($r.Classe -eq 'P'){return -1}
::HISTPS     for($i=0;$i -lt $themes.Count;$i++){if(($r.Chemin+'|'+$r.Nom) -match $themes[$i][0]){return $i}}
::HISTPS }
::HISTPS function Get-Count($c,$mot){[string]$c+' '+$mot+$(if($c -gt 1){'s'})}
::HISTPS function Write-Tech($t){if($mode -eq 'pre'){Write-Host $t}}
::HISTPS function Ask-Origine{
::HISTPS     if($null -eq $cache.Origine){
::HISTPS         Write-Host ''
::HISTPS         Write-Host '  Le script a aussi gard{ea} l''{ea}tat de Windows d''avant l''optimisation :'
::HISTPS         Write-Host '  {ea}nergie, jeux, services, pilotes, souris et clavier.'
::HISTPS         Write-Host '  Le remettre annule une partie de Tout optimiser.' -ForegroundColor Yellow
::HISTPS         $cache.Origine=Ask '  Remettre aussi cet {ea}tat d''origine ? [O/N]'
::HISTPS     }
::HISTPS     $cache.Origine
::HISTPS }
::HISTPS function Show-Item($r){
::HISTPS     $effet=if($r.Classe -eq 'D'){'inchang{ea} (Windows : '+$r.Cible+')'}elseif($r.Cible -eq 'absent'){'supprimer'}else{'remettre {ag} '+$r.Cible}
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
::HISTPS             if(!$key){Write-Host '  Aucune correction {ag} annuler.';return}
::HISTPS             $lot=$key.GetValueNames() | Where-Object {$_ -match "^\d{8}-\d{6}-\d{7}-$guid$"} | Sort-Object | Select-Object -Last 1
::HISTPS             if(!$lot){Write-Host '  Aucune correction {ag} annuler.';return}
::HISTPS             $items=@($key.GetValue($lot) | ConvertFrom-Json | ForEach-Object {$_})
::HISTPS             if(!$items.Count){throw 'Sauvegarde vide'}
::HISTPS             $a=0
::HISTPS             foreach($r in $items){
::HISTPS                 if($r.Etat -notin 'prevu','enCours','applique','restaure'){throw 'Sauvegarde incompatible'}
::HISTPS                 if($r.Etat -in 'prevu','restaure'){continue}
::HISTPS                 $a++
::HISTPS             }
::HISTPS             Write-Host ('  Correction du '+$lot.Substring(6,2)+'/'+$lot.Substring(4,2)+'/'+$lot.Substring(0,4)+' {ag} '+$lot.Substring(9,2)+':'+$lot.Substring(11,2)+' : '+(Get-Count $a 'r{ea}glage')+'.')
::HISTPS             if((Ask '  Annuler cette correction ? [O/N]') -ne 'O'){return}
::HISTPS             $from='Cible';$to='Actuel'
::HISTPS         }else{
::HISTPS             $null=[IO.Directory]::CreateDirectory($env:WINOPT_BACKUP_DIR)
::HISTPS             $key=$lm.CreateSubKey($backup)
::HISTPS             $lot=(Get-Date -Format 'yyyyMMdd-HHmmss-fffffff')+'-'+[guid]::NewGuid()
::HISTPS             Save-Batch
::HISTPS             Write-Tech "Sauvegarde : HKLM\$backup : $lot"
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
::HISTPS                         if($restore -and $r.Etat -eq 'enCours' -and (Ask '  Un r{ea}glage a pu {ex}tre chang{ea} {ag} moiti{ea}. Le remettre ? [O/N]') -ne 'O'){throw 'Action non confirmee'}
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
::HISTPS                     $ko++;Write-Tech ('[AVERTISSEMENT] '+$r.Chemin+' : '+$r.Nom+' : '+$_.Exception.Message)
::HISTPS                 }
::HISTPS             }
::HISTPS             Save-Batch
::HISTPS         }
::HISTPS         if(!($items | Where-Object Etat -in 'applique','enCours')){
::HISTPS             if($restore -or ($items | Where-Object {$_.Classe -eq 'P' -and $_.Essai})){$key.SetValue($lot+'.termine',$key.GetValue($lot));@($key.GetValueNames() | Where-Object {$_ -like '*.termine'} | Sort-Object -Descending | Select-Object -Skip 5) | ForEach-Object {$key.DeleteValue($_,$false)}}
::HISTPS             $key.DeleteValue($lot)
::HISTPS         }elseif($restore){
::HISTPS             Write-Host '  Vous pourrez r{ea}essayer apr{eg}s un red{ea}marrage.'
::HISTPS             if(!$ok -and (Ask '  Cette correction ne peut pas {ex}tre annul{ea}e. Passer {ag} la pr{ea}c{ea}dente la prochaine fois ? [O/N]') -eq 'O'){
::HISTPS                 $key.SetValue($lot+'.termine',$key.GetValue($lot))
::HISTPS                 $key.DeleteValue($lot)
::HISTPS             }
::HISTPS         }
::HISTPS         $bilan.Ok=$ok
::HISTPS         Write-Tech ("Valeurs conformes apr{eg}s relecture : $ok. {EA}checs ou conflits : $ko.")
::HISTPS         if($mode -ne 'pre'){
::HISTPS             if($ok){Write-Host ('  [ OK ] '+(Get-Count $ok 'r{ea}glage')+' remis. Red{ea}marrez le PC quand vous pourrez.') -ForegroundColor Green}
::HISTPS             if($ko){Write-Host ('  [VOIR] '+(Get-Count $ko 'r{ea}glage')+' non modifi{ea}'+$(if($ko -gt 1){'s'})+' : Windows a refus{ea}, ou la valeur a chang{ea} depuis.') -ForegroundColor Yellow}
::HISTPS         }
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
::HISTPS     Show-Line ('Plan actif : '+$(if($perf){'Performances maximales de WindowsOptimizer'}else{'autre plan'}))
::HISTPS     $notes=@()
::HISTPS     $shortcut=$null
::HISTPS     if($hasLnk){
::HISTPS         try{
::HISTPS             $shortcut=(New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
::HISTPS             if(![IO.File]::Exists($shortcut.TargetPath)){$notes+='Cible du raccourci du timer introuvable.'}
::HISTPS         }catch{$notes+='Raccourci du timer illisible.'}
::HISTPS     }
::HISTPS     if($perf -and !$hasLnk){$notes+='Performance Max sans raccourci du timer : relancez Tout optimiser.'}
::HISTPS     if(!$perf -and $hasLnk){$notes+='Raccourci du timer hors Performance Max : relancez Tout optimiser.'}
::HISTPS     if($perf -and $shortcut -and $shortcut.Arguments -like '*timer_startup.ps1*'){$notes+='Nouvelle mesure du timer prevue a la prochaine connexion.'}
::HISTPS     elseif($perf -and $hasLnk -and !(Get-Process SetTimerResolution -ErrorAction SilentlyContinue)){$notes+='SetTimerResolution ne tourne pas : verifiez le raccourci de demarrage.'}
::HISTPS     $net=Get-Item -LiteralPath 'HKLM:\SOFTWARE\WindowsOptimizer\NetworkState' -ErrorAction SilentlyContinue
::HISTPS     if($net -and $net.ValueCount -and !$perf){$notes+='Sauvegarde reseau en attente hors Performance Max : relancez Eco pour restaurer TCP et RSS.'}
::HISTPS     if(Test-Path -LiteralPath 'HKLM:\SOFTWARE\WindowsOptimizer\DefenderPerf'){$notes+='Anciens allegements Defender sauvegardes : menu [R], [D] puis [A] pour les annuler.'}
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
::HISTPS     if($okOvr){try{if($okOvr.GetValue('Captured') -eq 1){$notes+='Votre ancien mode d''alimentation est sauvegarde. [V], [D], [A] le remet.'}}finally{$okOvr.Dispose()}}
::HISTPS     $okCi=$lm.OpenSubKey('SOFTWARE\WindowsOptimizer\DeviceInstaller',$false)
::HISTPS     if($okCi){try{if($okCi.GetValue('Captured') -eq 1){$notes+='Votre ancien reglage DisableCoInstallers est sauvegarde. [V], [D], [A] le remet.'}}finally{$okCi.Dispose()}}
::HISTPS     $okSvc=$lm.OpenSubKey('SOFTWARE\WindowsOptimizer\Services',$false)
::HISTPS     if($okSvc){try{if($okSvc.ValueCount -gt 0){$notes+=('L''etat d''origine de '+$okSvc.ValueCount+' services est sauvegarde. [V], [D], [A] le remet.')}}finally{$okSvc.Dispose()}}
::HISTPS     $okIrq=$lm.OpenSubKey('SOFTWARE\WindowsOptimizer\IrqAffinity',$false)
::HISTPS     if($okIrq){try{if($okIrq.SubKeyCount -gt 0){$notes+=('Affinit{ea} IRQ d''origine de '+$okIrq.SubKeyCount+' p{ea}riph{ea}rique(s) sauvegard{ea}e. [V], [D], [A] la remet.')}}finally{$okIrq.Dispose()}}
::HISTPS     $okHid=$lm.OpenSubKey('SOFTWARE\WindowsOptimizer\HidUsbPower',$false)
::HISTPS     if($okHid){try{if($okHid.SubKeyCount -gt 0){$notes+=('Veille USB/HID d''origine de '+$okHid.SubKeyCount+' p{ea}riph{ea}rique(s) sauvegard{ea}e. [V], [D], [A] la remet.')}}finally{$okHid.Dispose()}}
::HISTPS     $avant=Get-State 'HKLM\SOFTWARE\WindowsOptimizer\NvidiaBase' 'Pilote'
::HISTPS     $pilote=@(Get-Paths 'HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\*' | Where-Object {(Get-State $_ 'MatchingDeviceId') -match 'ven_10de'} | ForEach-Object {Get-State $_ 'DriverVersion'})
::HISTPS     if($avant -ne 'absent' -and $pilote.Count -and $pilote -notcontains $avant){$notes+=('Pilote NVIDIA chang{ea} depuis le profil ('+$avant+' -> '+$pilote[0]+') : relancez Tout optimiser pour contr{ox}ler ses r{ea}glages.')}
::HISTPS     $prefs=@(Get-GamePrefs).Count
::HISTPS     if($prefs){$notes+=('L''{ea}tat d''origine de '+$prefs+' r{ea}glages de jeu est sauvegard{ea}. [V], [D], [A] le remet.')}
::HISTPS     foreach($v in 'useplatformclock','useplatformtick','tscsyncpolicy'){if($bcd -match ('(?im)^'+$v+'\s')){$legacy+=('BCD '+$v)}}
::HISTPS     if($legacy.Count){$notes+=('Anciens elements du timer : '+($legacy -join ', ')+'. Tout optimiser les retire.')}
::HISTPS     $nk=$lm.OpenSubKey('SOFTWARE\WindowsOptimizer\NvidiaBase',$false)
::HISTPS     if($nk){try{if($null -ne $cache.Nvc){
::HISTPS         $ids=@($nk.GetValueNames() | Where-Object {$_ -match '^\d+$'})
::HISTPS         $ok=@($ids | Where-Object {$cache.Nvc[$_] -ceq [string]$nk.GetValue($_)}).Count
::HISTPS         $perdus=@($ids | Where-Object {!$cache.Nvc.ContainsKey($_)}).Count
::HISTPS         if($ids.Count){Show-Line ('[INFO] Profil NVIDIA : '+$ok+' r{ea}glages conformes, '+($ids.Count-$ok-$perdus)+' modifi{ea}s ensuite, '+$perdus+' revenus au choix du pilote.')}
::HISTPS     }}finally{$nk.Dispose()}}
::HISTPS     if($env:WINOPT_HISTORY_NV -and $null -eq $cache.Nvc){$notes+='Profil NVIDIA non lu : verifiez le pilote et Profile Inspector.'}
::HISTPS     try{$o=Get-CimInstance Win32_Process -Filter "Name='explorer.exe'" | Select-Object -First 1 | Invoke-CimMethod -MethodName GetOwner;if($o.User -and $o.User -ne $env:USERNAME){$notes+=('Reglages utilisateur lus pour '+$env:USERNAME+', session ouverte par '+$o.User+' : lancez le script depuis cette session.')}}catch{}
::HISTPS     foreach($n in $notes){Show-Line $(if($n -match 'sauvegard|prevue'){'[INFO] '+$n}else{'[A VERIFIER] '+$n})}
::HISTPS }
::HISTPS function Write-Ntfs{
::HISTPS     $gaming=@();$stock=@();$now=@()
::HISTPS     foreach($row in 'NtfsDisableLastAccessUpdate|2147483649|absent,2147483650,2147483651','NtfsDisable8dot3NameCreation|1|absent,2','NtfsMemoryUsage|2|absent,0,1','NtfsMftZoneReservation|2|absent,0,1'){
::HISTPS         $name,$fast,$base=$row.Split('|')
::HISTPS         $v=Get-State 'HKLM\SYSTEM\CurrentControlSet\Control\FileSystem' $name
::HISTPS         $now+="$name=$v";$gaming+=$fast.Split(',') -contains $v;$stock+=$base.Split(',') -contains $v
::HISTPS     }
::HISTPS     if($gaming -notcontains $false){Show-Line '[OK] NTFS : r{ea}glages du profil Jouer en place.'}
::HISTPS     elseif($stock -notcontains $false){Show-Line '[INFO] NTFS : valeurs de Windows, comme hors du profil Jouer. Le profil Jouer les accelere.'}
::HISTPS     else{Show-Line ('[A VERIFIER] NTFS : ni profil Jouer ni Windows ('+($now -join ', ')+'). Relancez Tout optimiser.')}
::HISTPS }
::HISTPS function Write-GamingHealth{
::HISTPS     $lm=[Microsoft.Win32.Registry]::LocalMachine
::HISTPS     $cu=[Microsoft.Win32.Registry]::CurrentUser
::HISTPS     $hints=@()
::HISTPS     $biosModel=''
::HISTPS     $bk=$lm.OpenSubKey('HARDWARE\DESCRIPTION\System\BIOS',$false)
::HISTPS     if($bk){try{$biosModel=([string]$bk.GetValue('SystemProductName')+' '+[string]$bk.GetValue('SystemManufacturer'))}finally{$bk.Dispose()}}
::HISTPS     $isVm=$biosModel -match 'Virtual|VMware|VirtualBox|KVM|QEMU|Xen|Parallels|Bochs|Hyper-V'
::HISTPS     $isLaptop=$false
::HISTPS     $ak=$lm.OpenSubKey('SYSTEM\CurrentControlSet\Enum\ACPI\PNP0C0A',$false)
::HISTPS     if($ak){$isLaptop=$true;$ak.Dispose()}
::HISTPS     if(!$isVm){
::HISTPS         try{
::HISTPS             $hdaIntx=$false;$gpuOn0=$false;$nicOn0=$false
::HISTPS             foreach($pk in @(Get-ChildItem -Path 'HKLM:\SYSTEM\CurrentControlSet\Enum\PCI\*\*' -ErrorAction SilentlyContinue)){
::HISTPS                 try{
::HISTPS                     $svc=[string]$pk.GetValue('Service');$cls=[string]$pk.GetValue('ClassGUID')
::HISTPS                     if($svc -ieq 'HDAudBus' -or $cls -ieq '{4d36e96c-e325-11ce-bfc1-08002be10318}'){
::HISTPS                         $mp=$pk.OpenSubKey('Device Parameters\Interrupt Management\MessageSignaledInterruptProperties',$false)
::HISTPS                         if($mp){try{if($mp.GetValue('MSISupported',$null) -ne 1){$hdaIntx=$true}}finally{$mp.Dispose()}}
::HISTPS                     }elseif($cls -ieq '{4d36e968-e325-11ce-bfc1-08002be10318}'){
::HISTPS                         $ap=$pk.OpenSubKey('Device Parameters\Interrupt Management\Affinity Policy',$false)
::HISTPS                         $pol=if($ap){try{$ap.GetValue('DevicePolicy',$null)}finally{$ap.Dispose()}}else{$null}
::HISTPS                         if($pol -ne 4){$gpuOn0=$true}
::HISTPS                     }
::HISTPS                 }catch{}
::HISTPS             }
::HISTPS             $savedUsage='';$pkProf=$lm.OpenSubKey($profil,$false);if($pkProf){try{$savedUsage=[string]$pkProf.GetValue('Usage','')}finally{$pkProf.Dispose()}}
::HISTPS             $isGamingProf=($savedUsage -ne '1')
::HISTPS             if($hdaIntx -and $isGamingProf){$hints+='[A VERIFIER] Audio HD PCI sans mode MSI (INTx) ; profil Jeu active MSI.'}
::HISTPS             if(!$isLaptop -and [Environment]::ProcessorCount -ge 4){
::HISTPS                 $mouseOn0=$false;$seenHidPci=@{}
::HISTPS                 foreach($m in @(Get-PnpDevice -Class Mouse,Keyboard -Status OK -ErrorAction SilentlyContinue | Where-Object {$_.InstanceId -like 'HID\*'})){
::HISTPS                     $cur=$m.InstanceId
::HISTPS                     for($hop=0;$hop -lt 8 -and $cur -and $cur -notlike 'PCI\*';$hop++){
::HISTPS                         $cur=[string](Get-PnpDeviceProperty -InstanceId $cur -KeyName 'DEVPKEY_Device_Parent' -ErrorAction SilentlyContinue).Data
::HISTPS                     }
::HISTPS                     if($cur -like 'PCI\*'){
::HISTPS                         $ap=$lm.OpenSubKey('SYSTEM\CurrentControlSet\Enum\'+$cur+'\Device Parameters\Interrupt Management\Affinity Policy',$false)
::HISTPS                         $pol=$null;[byte[]]$maskBytes=$null
::HISTPS                         if($ap){try{$pol=$ap.GetValue('DevicePolicy',$null);$rawMask=$ap.GetValue('AssignmentSetOverride',$null);if($rawMask -is [byte[]]){$maskBytes=$rawMask}}finally{$ap.Dispose()}}
::HISTPS                         if($pol -ne 4){$mouseOn0=$true}
::HISTPS                         if($mode -eq 'audit' -and -not $seenHidPci.ContainsKey($cur)){
::HISTPS                             $seenHidPci[$cur]=$true
::HISTPS                             $route='automatique ou inconnue'
::HISTPS                             if($pol -eq 4 -and $null -ne $maskBytes -and $maskBytes.Length -gt 0){
::HISTPS                                 [uint64]$bits=0;for($bi=0;$bi -lt [math]::Min($maskBytes.Length,8);$bi++){$bits=$bits -bor ([uint64]$maskBytes[$bi] -shl (8*$bi))}
::HISTPS                                 $lps=@(for($b=0;$b -lt 64;$b++){if($bits -band ([uint64]1 -shl $b)){'LP'+$b}})
::HISTPS                                 $route=(($lps -join ',')+' ('+[BitConverter]::ToString($maskBytes)+')')
::HISTPS                             }
::HISTPS                             Write-Host ('  [INFO] HID ('+$m.FriendlyName+') -> '+$cur+' | masque : '+$route)
::HISTPS                         }
::HISTPS                     }
::HISTPS                 }
::HISTPS                 foreach($na in @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object {$_.Status -eq 'Up' -and $_.PnPDeviceID -like 'PCI\*'})){
::HISTPS                     if($mode -eq 'audit'){
::HISTPS                         $rss=Get-NetAdapterRss -Name ([WildcardPattern]::Escape($na.Name)) -ErrorAction SilentlyContinue
::HISTPS                         if($rss){Write-Host ('RSS '+$na.Name+' : actif='+$rss.Enabled+' groupe='+$rss.BaseProcessorGroup+' base='+$rss.BaseProcessorNumber+' files='+$rss.NumberOfReceiveQueues+' profil='+$rss.Profile)}
::HISTPS                     }
::HISTPS                     $ap=$lm.OpenSubKey('SYSTEM\CurrentControlSet\Enum\'+$na.PnPDeviceID+'\Device Parameters\Interrupt Management\Affinity Policy',$false)
::HISTPS                     $pol=if($ap){try{$ap.GetValue('DevicePolicy',$null)}finally{$ap.Dispose()}}else{$null}
::HISTPS                     if($pol -ne 4){$nicOn0=$true}
::HISTPS                 }
::HISTPS                 if($isGamingProf -and $mouseOn0 -and ($gpuOn0 -or $nicOn0)){$hints+='[A VERIFIER] P{ea}riph{ea}rique HID et GPU/r{ea}seau sans affinit{ea} explicite. Placement effectif inconnu.'}
::HISTPS             }
::HISTPS         }catch{}
::HISTPS     }
::HISTPS     try{
::HISTPS         $giProxy=@(Get-Process -Name 'GameInputRawInputProxy' -ErrorAction SilentlyContinue)
::HISTPS         if($giProxy.Count){
::HISTPS             $xboxSvc=@(Get-Process -Name 'XboxService' -ErrorAction SilentlyContinue)
::HISTPS             $dbl=(Get-Service -Name 'GameInputRedistService' -ErrorAction SilentlyContinue | Where-Object Status -eq 'Running') -and (Get-Service -Name 'GameInputSvc' -ErrorAction SilentlyContinue | Where-Object Status -eq 'Running')
::HISTPS             if($dbl){
::HISTPS                 $hints+=if($xboxSvc.Count){'[A VERIFIER] Double service GameInput + GameInputRawInputProxy.exe actif (XboxService.exe).'}else{'[A VERIFIER] Double service GameInput actif (proxy Raw Input).'}
::HISTPS             }else{
::HISTPS                 $hints+=if($xboxSvc.Count){'[INFO] GameInputRawInputProxy.exe actif (parent XboxService.exe) : {ea}coute Raw Input en arri{eg}re-plan.'}else{'[INFO] GameInputRawInputProxy.exe actif : {ea}coute Raw Input en arri{eg}re-plan.'}
::HISTPS             }
::HISTPS         }
::HISTPS     }catch{}
::HISTPS     try{
::HISTPS         $bytes=(Get-CimInstance Win32_PhysicalMemory -Property Capacity -ErrorAction SilentlyContinue | Measure-Object Capacity -Sum).Sum
::HISTPS         if(!$bytes){$bytes=(Get-CimInstance Win32_ComputerSystem -Property TotalPhysicalMemory -ErrorAction SilentlyContinue).TotalPhysicalMemory}
::HISTPS         if($bytes -gt 0 -and $bytes -le 8GB){
::HISTPS             $mm=Get-MMAgent -ErrorAction SilentlyContinue
::HISTPS             if($mm -and (!$mm.MemoryCompression -or !$mm.PageCombining)){
::HISTPS                 $mk=$lm.OpenSubKey('SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management',$false)
::HISTPS                 $pf=if($mk){try{@($mk.GetValue('PagingFiles',$null))}finally{$mk.Dispose()}}else{@()}
::HISTPS                 if(@($pf | Where-Object {$_ -match '(\?\:\\pagefile\.sys|\s0\s+0\s*$)'}).Count){
::HISTPS                     $hints+='[A VERIFIER] RAM <= 8 Gio sans compression ou fusion de pages et pagefile dynamique.'
::HISTPS                 }
::HISTPS             }
::HISTPS         }
::HISTPS     }catch{}
::HISTPS     try{
::HISTPS         $evts=@(Get-WinEvent -FilterHashtable @{LogName='System';StartTime=(Get-Date).AddDays(-7);ProviderName=@('Display','nvlddmkm','Microsoft-Windows-WHEA-Logger','Microsoft-Windows-Kernel-Power')} -MaxEvents 200 -ErrorAction SilentlyContinue)
::HISTPS         $tdr=@($evts | Where-Object {$_.ProviderName -eq 'Display' -and $_.Id -eq 4101}).Count
::HISTPS         $nv=@($evts | Where-Object {$_.ProviderName -eq 'nvlddmkm' -and $_.Level -in 1,2}).Count
::HISTPS         $whea=@($evts | Where-Object {$_.ProviderName -eq 'Microsoft-Windows-WHEA-Logger' -and $_.Level -in 1,2,3}).Count
::HISTPS         $kp41=@($evts | Where-Object {$_.ProviderName -eq 'Microsoft-Windows-Kernel-Power' -and $_.Id -eq 41}).Count
::HISTPS         $st=@()
::HISTPS         if($tdr){$st+="TDR=$tdr"};if($nv){$st+="nvlddmkm=$nv"};if($whea){$st+="WHEA=$whea"};if($kp41){$st+="KP41=$kp41"}
::HISTPS         if($st.Count){$hints+=('[A VERIFIER] Stabilit{ea} 7j - '+($st -join ', ')+'.')}
::HISTPS     }catch{}
::HISTPS     try{
::HISTPS         $appEvts=@(Get-WinEvent -FilterHashtable @{LogName='Application';ProviderName='Application Error';Id=1000;StartTime=(Get-Date).AddDays(-7)} -MaxEvents 200 -ErrorAction SilentlyContinue)
::HISTPS         if($appEvts.Count -ge 10){
::HISTPS             $top=$appEvts | ForEach-Object {if($_.Properties.Count -gt 0){[string]$_.Properties[0].Value}} | Where-Object {$_} | Group-Object | Sort-Object Count -Descending | Select-Object -First 1
::HISTPS             if($top -and $top.Count -ge 10){$hints+=('[A VERIFIER] Crashs r{ea}currents 7j (ID 1000) : '+$top.Name+' ('+$top.Count+'x).')}
::HISTPS         }
::HISTPS     }catch{}
::HISTPS     if(!$isVm){
::HISTPS         try{
::HISTPS             $hi=@()
::HISTPS             foreach($pr in @(Get-Process -Name 'Discord','msedge','chrome' -ErrorAction SilentlyContinue)){
::HISTPS                 try{if($pr.PriorityClass -eq 'AboveNormal' -and $hi -notcontains $pr.ProcessName){$hi+=$pr.ProcessName}}catch{}
::HISTPS             }
::HISTPS             if($hi.Count){$hints+=('[INFO] Priorit{ea} haute en arri{eg}re-plan ('+($hi -join ', ')+').')}
::HISTPS         }catch{}
::HISTPS     }
::HISTPS     foreach($h in $hints){Show-Line $h}
::HISTPS }
::HISTPS function Get-GamePrefs{
::HISTPS     foreach($s in 'PC',[Security.Principal.WindowsIdentity]::GetCurrent().User.Value){
::HISTPS         $root='SOFTWARE\WindowsOptimizer\GamePrefs\'+$s
::HISTPS         foreach($n in (Get-Children $root)){
::HISTPS             $k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($root+'\'+$n,$false)
::HISTPS             try{if($k.GetValue('Complet') -eq 1){[pscustomobject]@{Path=[string]$k.GetValue('Path');Name=[string]$k.GetValue('Name')}}}finally{$k.Dispose()}
::HISTPS         }
::HISTPS     }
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
::HISTPS     $physIds=@(Get-Cards | ForEach-Object {[string]$_.InterfaceGuid})
::HISTPS     foreach($p in (Get-Paths ('HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}\*'))){
::HISTPS         $k=(Get-Hive $p).OpenSubKey((Get-Sub $p),$false)
::HISTPS         if($k){try{$cid=[string]$k.GetValue('NetCfgInstanceId');$names=if(!$physIds.Count -or $physIds -contains $cid){@($k.GetValueNames() | Where-Object {$_ -like '[*]*' -and $k.GetValueKind($_) -eq 'String'})}else{@()}}finally{$k.Dispose()};foreach($n in $names){& $add $p $n}}
::HISTPS     }
::HISTPS     foreach($c in Get-GamePrefs){& $add $c.Path $c.Name}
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
::HISTPS     $eff=@($lignes[$a..$b] | ForEach-Object {$_.Trim()} | Where-Object {$_ -and $_ -notmatch '^(?i)(@?rem\b|::|echo\b|echo\.)'})
::HISTPS     $sha=[Security.Cryptography.SHA256]::Create()
::HISTPS     try{return [BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::ASCII.GetBytes(($eff -join "`n")))).Replace('-','')}finally{$sha.Dispose()}
::HISTPS }
::HISTPS function Save-Profile($nouveau){
::HISTPS     $lm=[Microsoft.Win32.Registry]::LocalMachine
::HISTPS     if(!$nouveau){
::HISTPS         $k=$lm.OpenSubKey($profil,$false)
::HISTPS         if(!$k){return}
::HISTPS         $k.Dispose()
::HISTPS     }
::HISTPS     $values=@(foreach($e in Get-Follow){try{$e+'|'+(Read-Follow $e)}catch{}})
::HISTPS     $bilan.Suivis=$values.Count
::HISTPS     $k=$lm.CreateSubKey($profil)
::HISTPS     try{
::HISTPS         if($nouveau){$k.SetValue('Usage',$env:PROFIL_USAGE);$k.SetValue('Date',(Get-Date -Format 'dd/MM/yyyy HH:mm'));$k.SetValue('Script',(Get-ZoneHash));if($env:AIO_PREFS){$k.SetValue('Choix',$env:AIO_PREFS)}}
::HISTPS         $k.SetValue('Energie',$(if((Get-Scheme) -eq '99999999-9999-9999-9999-999999999999'){'0'}else{'1'}))
::HISTPS         $k.SetValue('Valeurs',[string[]]$values,[Microsoft.Win32.RegistryValueKind]::MultiString)
::HISTPS     }finally{$k.Dispose()}
::HISTPS }
::HISTPS function Test-Profile{
::HISTPS     $k=[Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($profil,$false)
::HISTPS     if(!$k){
::HISTPS         $bilan.Code+=16;$bilan.Jamais=$true
::HISTPS         Write-Host '  Ce PC n''a pas encore {ea}t{ea} optimis{ea} par ce script.'
::HISTPS         return
::HISTPS     }
::HISTPS     try{$usage=[string]$k.GetValue('Usage');$power=[string]$k.GetValue('Energie');$date=$k.GetValue('Date');$zone=$k.GetValue('Script');$saved=@($k.GetValue('Valeurs'))}finally{$k.Dispose()}
::HISTPS     if($usage -notin '0','1' -or $power -notin '0','1' -or !$saved.Count){throw 'Profil enregistre illisible'}
::HISTPS     $bilan.Code+=4*[int]$usage+8*[int]$power
::HISTPS     if(!$date){$date='date inconnue'}
::HISTPS     Write-Host ('  Optimis{ea} le '+$date+' pour : '+@('Jeux / Performance','Jeux / {EA}quilibre','Montage vid{ea}o et cr{ea}ation 3D','Internet, films et bureautique')[2*[int]$usage+[int]$power])
::HISTPS     $now=@{};foreach($e in Get-Follow){$now[$e]=$true}
::HISTPS     $total=0;$illisibles=0;$diff=@()
::HISTPS     foreach($v in $saved){
::HISTPS         $p,$n,$avant=$v.Split('|',3)
::HISTPS         if(!$now.ContainsKey($p+'|'+$n)){
::HISTPS             if($p -notmatch '\\Class\\'){continue}
::HISTPS         }
::HISTPS         try{$apres=Read-Follow ($p+'|'+$n)}catch{$illisibles++;continue}
::HISTPS         $total++
::HISTPS         if($apres -cne $avant){$diff+=[pscustomobject]@{Nom=$n;Avant=$avant;Apres=$apres;Chemin=$p}}
::HISTPS     }
::HISTPS     $bilan.Total=$total;$bilan.Ecarts=$diff.Count
::HISTPS     if($diff.Count){
::HISTPS         $bilan.Code+=2
::HISTPS         if($mode -eq 'audit'){
::HISTPS             Write-Host ('  [VOIR] '+$diff.Count+' r{ea}glages sur '+$total+' ont chang{ea} depuis.')
::HISTPS             foreach($d in $diff){Write-Host ('   '+$d.Nom+' : '+$d.Avant+' -> '+$d.Apres+'  ('+$(if($d.Chemin -match '\\Services\\'){'service '}else{''})+($d.Chemin -split '\\')[-1]+')')}
::HISTPS         }
::HISTPS     }
::HISTPS     if(!$total -or $illisibles){
::HISTPS         $bilan.Code+=32;$bilan.Flou=$true
::HISTPS         if($mode -eq 'audit'){Write-Host ('  [VOIR] R{ea}glages compar{ea}s : '+$total+', illisibles : '+$illisibles+'.')}
::HISTPS     }
::HISTPS     if($zone -cne (Get-ZoneHash)){$bilan.Code+=64;$bilan.Neuf=$true}
::HISTPS }
::HISTPS if($mode -match '^amorce(\d+)$'){
::HISTPS     $from=[int]$Matches[1]
::HISTPS     if($from -lt $rows.Count){$rows=@($rows[$from..($from+39)]);$null=@(Find-Old 3>$null)}
::HISTPS     else{$lignes=[IO.File]::ReadAllLines($env:WINOPT_SELF_BACKUP_SOURCE);$null=Get-ZoneHash;$null=@(foreach($e in Get-Follow){try{Read-Follow $e}catch{}});$bilan.Code=1}
::HISTPS     exit $bilan.Code
::HISTPS }
::HISTPS if($mode -in 'bilan','save','suivi','audit'){$lignes=[IO.File]::ReadAllLines($env:WINOPT_SELF_BACKUP_SOURCE)}
::HISTPS if($mode -eq 'suivi'){Save-Profile $false;exit $bilan.Code}
::HISTPS if($mode -eq 'save'){Save-Profile $true;$bilan.Code=1000+$bilan.Suivis;exit $bilan.Code}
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
::HISTPS                             if((Ask-Origine) -eq 'O'){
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
::HISTPS                                     Write-Host '  [ OK ] Mode d''alimentation pr{ea}c{ea}dent r{ea}tabli.' -ForegroundColor Green
::HISTPS                                 }else{Write-Host '  [VOIR] Mode d''alimentation remis en partie. R{ea}essayez apr{eg}s un red{ea}marrage.' -ForegroundColor Yellow}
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
::HISTPS                             if((Ask-Origine) -eq 'O'){
::HISTPS                                 if($pr -eq 1){$rk=[Microsoft.Win32.RegistryValueKind]::Parse([Microsoft.Win32.RegistryValueKind],$kd);$dk.SetValue('DisableCoInstallers',$vl,$rk)}else{$dk.DeleteValue('DisableCoInstallers',$false)}
::HISTPS                                 $chkP=$dk.GetValueNames() -contains 'DisableCoInstallers'
::HISTPS                                 $chkV=if($chkP){$dk.GetValue('DisableCoInstallers')}else{$null}
::HISTPS                                 if(($pr -eq 0 -and -not $chkP) -or ($pr -eq 1 -and $chkP -and [string]$chkV -ceq [string]$vl)){
::HISTPS                                     $lm.DeleteSubKeyTree('SOFTWARE\WindowsOptimizer\DeviceInstaller',$false)
::HISTPS                                     Write-Host '  [ OK ] Installation des pilotes remise comme avant.' -ForegroundColor Green
::HISTPS                                 }else{Write-Host '  [VOIR] Installation des pilotes : Windows a refus{ea} le changement.' -ForegroundColor Yellow}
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
::HISTPS                         foreach($sn in $missing){$skw.DeleteValue($sn,$false)}
::HISTPS                         $remain=$skw.ValueCount
::HISTPS                     }finally{$skw.Dispose()}
::HISTPS                     if($remain -eq 0){
::HISTPS                         $lm.DeleteSubKeyTree('SOFTWARE\WindowsOptimizer\Services',$false)
::HISTPS                         Write-Host '  [ OK ] Services Windows d{ea}j{ag} {ag} leur {ea}tat d''origine.' -ForegroundColor Green
::HISTPS                     }
::HISTPS                 }
::HISTPS             }else{
::HISTPS                 Write-Host ('  [VOIR] '+$bad.Count+' service(s) Windows impossibles {ag} remettre : copie illisible.') -ForegroundColor Yellow
::HISTPS             }
::HISTPS         }elseif((Ask-Origine) -eq 'O'){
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
::HISTPS                         }catch{$svcKo++;}
::HISTPS                     }
::HISTPS                     foreach($sn in $same){$skw.DeleteValue($sn,$false)}
::HISTPS                     foreach($sn in $missing){$skw.DeleteValue($sn,$false)}
::HISTPS                     $remain=$skw.ValueCount
::HISTPS                 }finally{$skw.Dispose()}
::HISTPS                 if($svcKo -eq 0 -and $remain -eq 0){
::HISTPS                     $lm.DeleteSubKeyTree('SOFTWARE\WindowsOptimizer\Services',$false)
::HISTPS                     Write-Host ('  [ OK ] '+$svcOk+' service(s) r{ea}tabli(s) {ag} leur {ea}tat initial.') -ForegroundColor Green
::HISTPS                 }else{
::HISTPS                     Write-Host ('  [VOIR] '+$svcOk+' service(s) r{ea}tabli(s), '+$svcKo+' {ea}chec(s). R{ea}essayez apr{eg}s un red{ea}marrage.') -ForegroundColor Yellow
::HISTPS                 }
::HISTPS                 if($svcOk -gt 0){Write-Host '  Red{ea}marrez le PC pour terminer.'}
::HISTPS             }
::HISTPS         }
::HISTPS     }
::HISTPS     $qk=$lm.OpenSubKey('SOFTWARE\WindowsOptimizer\IrqAffinity',$false)
::HISTPS     if($qk){
::HISTPS         $subs=@()
::HISTPS         try{$subs=@($qk.GetSubKeyNames() | Sort-Object)}finally{$qk.Dispose()}
::HISTPS         if($subs.Count -eq 0){$lm.DeleteSubKeyTree('SOFTWARE\WindowsOptimizer\IrqAffinity',$false)}
::HISTPS         elseif((Ask-Origine) -eq 'O'){
::HISTPS             $irqOk=0;$irqKo=0
::HISTPS             foreach($sn in $subs){
::HISTPS                 try{
::HISTPS                     $ek=$lm.OpenSubKey('SOFTWARE\WindowsOptimizer\IrqAffinity\'+$sn,$false)
::HISTPS                     if(-not $ek){continue}
::HISTPS                     try{
::HISTPS                         $inst=[string]$ek.GetValue('InstanceId','')
::HISTPS                         $kEx=[int]$ek.GetValue('KeyExisted',0)
::HISTPS                         $appliedCpu = $ek.GetValue('AppliedCpu',$null)
::HISTPS                     }finally{$ek.Dispose()}
::HISTPS                     if(-not $inst){$lm.DeleteSubKeyTree('SOFTWARE\WindowsOptimizer\IrqAffinity\'+$sn,$false);continue}
::HISTPS                     $apSub='SYSTEM\CurrentControlSet\Enum\'+$inst+'\Device Parameters\Interrupt Management\Affinity Policy'
::HISTPS                     $ak = $lm.OpenSubKey($apSub,$true)
::HISTPS                     if (!$ak -or $null -eq $appliedCpu) { if ($ak) { $ak.Dispose() }; throw 'Affinite non verifiable' }
::HISTPS                     try {
::HISTPS                         $mask = $ak.GetValue('AssignmentSetOverride')
::HISTPS                         if ($ak.GetValue('DevicePolicy') -ne 4 -or $mask -isnot [byte[]] -or $mask.Length -ne 8 -or [BitConverter]::ToUInt64($mask,0) -ne ([uint64]1 -shl $appliedCpu)) { throw 'Affinite modifiee' }
::HISTPS                         $ak.DeleteValue('AssignmentSetOverride')
::HISTPS                         $ak.DeleteValue('DevicePolicy')
::HISTPS                         if ($null -ne $ak.GetValue('DevicePolicy') -or $null -ne $ak.GetValue('AssignmentSetOverride')) { throw 'Relecture IRQ incorrecte' }
::HISTPS                         $empty = !$ak.ValueCount -and !$ak.SubKeyCount
::HISTPS                     } finally { $ak.Dispose() }
::HISTPS                     if (!$kEx -and $empty) { $lm.DeleteSubKey($apSub,$false) }
::HISTPS                     $lm.DeleteSubKeyTree('SOFTWARE\WindowsOptimizer\IrqAffinity\'+$sn,$false)
::HISTPS                     $irqOk++
::HISTPS                 }catch{$irqKo++}
::HISTPS             }
::HISTPS             $qchk=$lm.OpenSubKey('SOFTWARE\WindowsOptimizer\IrqAffinity',$false)
::HISTPS             $rem=if($qchk){try{$qchk.SubKeyCount}finally{$qchk.Dispose()}}else{0}
::HISTPS             if($irqKo -eq 0 -and $rem -eq 0){
::HISTPS                 $lm.DeleteSubKeyTree('SOFTWARE\WindowsOptimizer\IrqAffinity',$false)
::HISTPS                 Write-Host ('  [ OK ] Gestion de la souris et du r{ea}seau remise pour '+$irqOk+' p{ea}riph{ea}rique(s).') -ForegroundColor Green
::HISTPS             }else{
::HISTPS                 Write-Host ('  [VOIR] Gestion de la souris et du r{ea}seau remise en partie ('+$irqOk+' ok, '+$irqKo+' {ea}chec).') -ForegroundColor Yellow
::HISTPS             }
::HISTPS             if($irqOk -gt 0){Write-Host '  Red{ea}marrez le PC pour terminer.'}
::HISTPS         }
::HISTPS     }
::HISTPS     $hk=$lm.OpenSubKey('SOFTWARE\WindowsOptimizer\HidUsbPower',$false)
::HISTPS     if($hk){
::HISTPS         $hSubs=@()
::HISTPS         try{$hSubs=@($hk.GetSubKeyNames() | Sort-Object)}finally{$hk.Dispose()}
::HISTPS         if($hSubs.Count -eq 0){$lm.DeleteSubKeyTree('SOFTWARE\WindowsOptimizer\HidUsbPower',$false)}
::HISTPS         elseif((Ask-Origine) -eq 'O'){
::HISTPS             $hidVals=@('EnhancedPowerManagementEnabled','AllowIdleIrpInD3','DeviceSelectiveSuspended')
::HISTPS             $hidOk=0;$hidKo=0
::HISTPS             foreach($sn in $hSubs){
::HISTPS                 try{
::HISTPS                     $ek=$lm.OpenSubKey('SOFTWARE\WindowsOptimizer\HidUsbPower\'+$sn,$false)
::HISTPS                     if(-not $ek){continue}
::HISTPS                     $inst='';$saved=@{}
::HISTPS                     try{
::HISTPS                         $inst=[string]$ek.GetValue('InstanceId','')
::HISTPS                         foreach($vn in $hidVals){
::HISTPS                             $saved[$vn]=@{Present=[int]$ek.GetValue($vn+'_Present',-1);Kind=[string]$ek.GetValue($vn+'_Kind','');Value=$ek.GetValue($vn+'_Value',$null)}
::HISTPS                         }
::HISTPS                     }finally{$ek.Dispose()}
::HISTPS                     if(-not $inst){$lm.DeleteSubKeyTree('SOFTWARE\WindowsOptimizer\HidUsbPower\'+$sn,$false);continue}
::HISTPS                     $dp=$lm.OpenSubKey('SYSTEM\CurrentControlSet\Enum\'+$inst+'\Device Parameters',$true)
::HISTPS                     if (!$dp) { throw 'Peripherique absent' }
::HISTPS                     try {
::HISTPS                         foreach ($vn in $hidVals) {
::HISTPS                             $st = $saved[$vn]
::HISTPS                             $value = $dp.GetValue($vn,$null)
::HISTPS                             if ($st.Present -notin 0,1 -or (!$st.Present -and $null -ne $st.Value) -or ($st.Present -and ($st.Kind -ne 'DWord' -or $null -eq $st.Value))) { throw 'Capture HID incomplete' }
::HISTPS                             if ($null -ne $value -and $dp.GetValueKind($vn) -ne 'DWord') { throw 'Type HID modifie' }
::HISTPS                             if ($value -ne 0 -and $value -ne $st.Value) { throw 'Parametre HID modifie' }
::HISTPS                         }
::HISTPS                         foreach ($vn in $hidVals) {
::HISTPS                             $st = $saved[$vn]
::HISTPS                             if ($st.Present) { $dp.SetValue($vn,$st.Value,[Microsoft.Win32.RegistryValueKind]::DWord) }
::HISTPS                             else { $dp.DeleteValue($vn,$false) }
::HISTPS                             if ($dp.GetValue($vn,$null) -ne $st.Value -or ($st.Present -and $dp.GetValueKind($vn) -ne 'DWord')) { throw 'Relecture HID incorrecte' }
::HISTPS                         }
::HISTPS                     } finally { $dp.Dispose() }
::HISTPS                     $lm.DeleteSubKeyTree('SOFTWARE\WindowsOptimizer\HidUsbPower\'+$sn,$false)
::HISTPS                     $hidOk++
::HISTPS                 }catch{$hidKo++}
::HISTPS             }
::HISTPS             $hchk=$lm.OpenSubKey('SOFTWARE\WindowsOptimizer\HidUsbPower',$false)
::HISTPS             $hrem=if($hchk){try{$hchk.SubKeyCount}finally{$hchk.Dispose()}}else{0}
::HISTPS             if($hidKo -eq 0 -and $hrem -eq 0){
::HISTPS                 $lm.DeleteSubKeyTree('SOFTWARE\WindowsOptimizer\HidUsbPower',$false)
::HISTPS                 Write-Host ('  [ OK ] Veille de la souris et du clavier remise pour '+$hidOk+' p{ea}riph{ea}rique(s).') -ForegroundColor Green
::HISTPS             }else{
::HISTPS                 Write-Host ('  [VOIR] Veille de la souris et du clavier remise en partie ('+$hidOk+' ok, '+$hidKo+' {ea}chec).') -ForegroundColor Yellow
::HISTPS             }
::HISTPS             if($hidOk -gt 0){Write-Host '  Red{ea}marrez le PC pour terminer.'}
::HISTPS         }
::HISTPS     }
::HISTPS }
::HISTPS function Restore-GamePrefs{
::HISTPS     if(!@(Get-GamePrefs).Count -or (Ask-Origine) -ne 'O'){return}
::HISTPS     $code=@([IO.File]::ReadAllLines($env:WINOPT_SELF_BACKUP_SOURCE) | Where-Object {$_.StartsWith('::PREFPS ')} | ForEach-Object {$_.Substring(9)}) -join "`n"
::HISTPS     $env:WINOPT_PREFS='ORIGINE'
::HISTPS     try{$ko=& ([scriptblock]::Create($code))}catch{$ko=1}finally{$env:WINOPT_PREFS=$null}
::HISTPS     if($ko){Write-Host '  [VOIR] R{ea}glages de jeu remis en partie. R{ea}essayez apr{eg}s un red{ea}marrage.' -ForegroundColor Yellow}
::HISTPS     else{Write-Host '  [ OK ] R{ea}glages de jeu d''origine remis. Red{ea}marrez le PC pour terminer.' -ForegroundColor Green}
::HISTPS }
::HISTPS if($mode -eq 'restore'){Invoke-Batch $true;Restore-SavedOverrides;Restore-GamePrefs;exit $bilan.Code}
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
::HISTPS     if($n.R+$n.S+$pNew){$bilan.Code=1}
::HISTPS     Test-Profile
::HISTPS     Write-Host ''
::HISTPS     $revoir=$n.R+$pNew+$bilan.Ecarts
::HISTPS     if($n.S){Write-Host ('  [VOIR] '+(Get-Count $n.S 'protection')+' de Windows {ag} remettre en place.') -ForegroundColor Yellow}
::HISTPS     if($revoir){
::HISTPS         Write-Host ('  [VOIR] '+(Get-Count $revoir 'r{ea}glage')+' {ag} remettre en ordre.') -ForegroundColor Yellow
::HISTPS         Write-Host '         Souvent apr{eg}s une mise {ag} jour de Windows, d''un pilote ou de ce script.' -ForegroundColor DarkGray
::HISTPS     }
::HISTPS     if($bilan.Flou){Write-Host '  [VOIR] Une partie du PC n''a pas pu {ex}tre v{ea}rifi{ea}e. Red{ea}marrez, puis r{ea}essayez.' -ForegroundColor Yellow}
::HISTPS     elseif(!$n.S -and !$revoir -and !$bilan.Jamais){Write-Host ('  [ OK ] '+(Get-Count $bilan.Total 'r{ea}glage')+' v{ea}rifi{ea}s. Rien {ag} corriger.') -ForegroundColor Green}
::HISTPS     if($bilan.Neuf){Write-Host '  [INFO] Le script a {ea}t{ea} am{ea}lior{ea} depuis : relancez Tout optimiser.' -ForegroundColor Cyan}
::HISTPS     $bilan.Code+=100
::HISTPS }
::HISTPS if($mode -eq 'audit'){
::HISTPS     $sure=@($list | Where-Object Classe -ne 'D');$autres=@($list | Where-Object Classe -eq 'D')
::HISTPS     if($sure.Count){foreach($r in $sure){Show-Item $r}}else{Show-Line '[OK] Aucun reste d''une ancienne version a corriger.'}
::HISTPS     if($autres.Count){
::HISTPS         Write-Host ''
::HISTPS         Show-Line 'Valeurs inhabituelles, laiss{ea}es en place. Le script ne sait pas qui les a {ea}crites. Pour les revoir : [V], [D], [B].'
::HISTPS         foreach($r in $autres){Show-Item $r}
::HISTPS         Write-Host ''
::HISTPS     }
::HISTPS     try{Get-Plans}catch{Write-Warning $_}
::HISTPS     Write-Checks
::HISTPS     Write-Ntfs
::HISTPS     Write-GamingHealth
::HISTPS     Write-Host ''
::HISTPS     Test-Profile
::HISTPS }
::HISTPS if($mode -eq 'one'){
::HISTPS     $pool=@($list | Where-Object {($_.Classe -eq 'D' -and $_.Choix) -or ($_.Classe -eq 'P' -and $_.Deja)} | Group-Object {Get-Theme $_} | Sort-Object {[int]$_.Name})
::HISTPS     if(!$pool.Count){Write-Host '  [ OK ] Aucun r{ea}glage inhabituel sur ce PC.' -ForegroundColor Green}
::HISTPS     else{
::HISTPS         Write-Host '  Un autre outil, une ancienne version de ce script ou vous-m{ex}me avez pu'
::HISTPS         Write-Host '  changer ces r{ea}glages. Les remettre comme Windows ne promet pas de gain.'
::HISTPS         Write-Host ''
::HISTPS         $idx=0
::HISTPS         $items=@(foreach($g in $pool){
::HISTPS             $idx++
::HISTPS             $t=if([int]$g.Name -lt 0){@('','Anciennes pr{ea}f{ea}rences','Une ancienne version les avait chang{ea}es, et elles sont revenues.','N si cela vous convient')}else{$themes[[int]$g.Name]}
::HISTPS             Write-Host ('  '+$idx+' / '+$pool.Count+'  '+$t[1]) -ForegroundColor Cyan
::HISTPS             Write-Host ('         '+$t[2])
::HISTPS             Write-Host ('         Conseil : '+$t[3]+'.') -ForegroundColor DarkGray
::HISTPS             if((Ask '         Remettre comme Windows ? [O/N]') -eq 'O'){$g.Group}
::HISTPS             Write-Host ''
::HISTPS         })
::HISTPS         if($items.Count){
::HISTPS             Invoke-Batch $false
::HISTPS             if($bilan.Ok){Write-Host '  Pour revenir en arri{eg}re : Annuler la derni{eg}re correction.'}
::HISTPS         }else{Write-Host '  Rien n''a {ea}t{ea} modifi{ea}.'}
::HISTPS     }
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
::SAFEPS 'privacy|HKCU|Software\Policies\Google\Chrome\Recommended|MetricsReportingEnabled|0'
::SAFEPS 'legacyPrivacy|HKCU|Software\Policies\Google\Chrome|MetricsReportingEnabled|0'
::SAFEPS 'privacy|HKLM|SOFTWARE\Policies\Microsoft\Windows\Explorer|HideRecommendedPersonalizedSites|1'
::SAFEPS 'privacy|HKLM|SOFTWARE\Policies\Microsoft\Edge|ShowRecommendationsEnabled|0'
::SAFEPS 'legacyEdge|HKLM|SOFTWARE\Policies\Microsoft\Edge|EdgeShoppingAssistantEnabled|0'
::SAFEPS 'legacyEdge|HKLM|SOFTWARE\Policies\Microsoft\Edge|ShowMicrosoftRewards|0'
::SAFEPS 'privacy|HKLM|SOFTWARE\Policies\Microsoft\Edge|SpotlightExperiencesAndRecommendationsEnabled|0'
::SAFEPS 'privacy|HKLM|SOFTWARE\Policies\Microsoft\Edge|DefaultBrowserSettingsCampaignEnabled|0'
::SAFEPS 'legacyEdge|HKLM|SOFTWARE\Policies\Microsoft\Edge|NewTabPageContentEnabled|0'
::SAFEPS 'privacy|HKLM|SOFTWARE\Policies\Microsoft\Edge|ShowAcrobatSubscriptionButton|0'
::SAFEPS 'privacy|HKLM|SOFTWARE\Policies\Microsoft\Edge|MicrosoftEdgeInsiderPromotionEnabled|0'
::SAFEPS 'background|HKCU|Software\Policies\Microsoft\Edge\Recommended|StartupBoostEnabled|0'
::SAFEPS 'background|HKCU|Software\Policies\Microsoft\Edge\Recommended|BackgroundModeEnabled|0'
::SAFEPS 'background|HKCU|Software\Policies\Microsoft\Edge\Recommended|NetworkPredictionOptions|2'
::SAFEPS 'background|HKCU|Software\Policies\Microsoft\Edge\Recommended|NewTabPagePrerenderEnabled|0'
::SAFEPS 'background|HKCU|Software\Policies\Google\Chrome\Recommended|BackgroundModeEnabled|0'
::SAFEPS 'background|HKCU|Software\Policies\Google\Chrome\Recommended|NetworkPredictionOptions|2'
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
::SAFEPS if($action-notin @('apply','capture','restore','edge')){throw 'Action invalide'}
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
::SAFEPS     } elseif($action-notin @('apply','capture')){throw 'Aucune sauvegarde du parcours recommande pour cet utilisateur'}
::SAFEPS     $bases=@{HKLM=[Microsoft.Win32.RegistryKey]::OpenBaseKey('LocalMachine','Registry64');HKCU=[Microsoft.Win32.RegistryKey]::OpenBaseKey('CurrentUser','Registry64')}
::SAFEPS     function Read-Value($d){
::SAFEPS         $k=$bases[$d.Hive].OpenSubKey($d.Path,$false)
::SAFEPS         try {
::SAFEPS             if($null-eq$k-or$k.GetValueNames()-notcontains$d.Name){return @{Present=$false;Value=$null}}
::SAFEPS             if($k.GetValueKind($d.Name)-ne[Microsoft.Win32.RegistryValueKind]::DWord){throw ('Type non DWORD, valeur preservee : '+$d.Name)}
::SAFEPS             return @{Present=$true;Value=[int]$k.GetValue($d.Name)}
::SAFEPS         } finally {if($k){$k.Dispose()}}
::SAFEPS     }
::SAFEPS     if($action-in @('apply','capture')){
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
::SAFEPS         if($action-eq'capture'){exit 0}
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
::SAFEPS     if($lock){$lock.Dispose();Remove-Item -LiteralPath ($file+'.lock') -Force -EA SilentlyContinue}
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
::NPIPS $powerId=[uint32]274197361
::NPIPS if($targets[$powerId]-ne 1){throw 'Profil NVIDIA incomplet. Utilisez le fichier .nip de la meme version.'}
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
::NPIPS $driver=[string](Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0*' -ErrorAction SilentlyContinue | Where-Object {$_.MatchingDeviceId -match 'ven_10de'} | Select-Object -First 1).DriverVersion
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
::NPIPS         $restoreIds=@($targets.Keys)
::NPIPS         foreach($id in $restoreIds){
::NPIPS             $saved=$receipt.GetValue([string]$id)
::NPIPS             if($null-eq$saved){continue}
::NPIPS             if($custom.ContainsKey($id)-and[string]$custom[$id]-eq$saved){$pending[$id]=$saved}
::NPIPS             else{$receipt.DeleteValue([string]$id,$false)}
::NPIPS         }
::NPIPS         return
::NPIPS     }
::NPIPS     $applied=0
::NPIPS     $unsupported=0
::NPIPS     foreach($id in ($targets.Keys|Sort-Object)){
::NPIPS         if($custom.ContainsKey($id)){continue}
::NPIPS         try{
::NPIPS             $null=$store.Invoke($svc,@($h,$profile,$id,$targets[$id]))
::NPIPS             $pending[$id]=[string]$targets[$id]
::NPIPS             $applied++
::NPIPS         } catch {
::NPIPS             if($id -eq $powerId -or $_.Exception.GetBaseException().Status-ne'NVAPI_SETTING_NOT_FOUND'){throw}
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
::NPIPS     if($env:NPI_MODE-eq'restore'){$receipt.DeleteValue('Pilote',$false)}
::NPIPS     if($env:NPI_MODE-eq'apply'){
::NPIPS         if($driver){$receipt.SetValue('Pilote',$driver,'String')}
::NPIPS         if($actual.ContainsKey($powerId) -and $actual[$powerId] -eq $targets[$powerId]){Write-Host '[OK] Gestion alimentation NVIDIA (Performances maximales) verifiee dans le profil global.'}
::NPIPS     }
::NPIPS }finally{$receipt.Dispose()}

::PREFPS $ErrorActionPreference='Stop'
::PREFPS $lm=[Microsoft.Win32.Registry]::LocalMachine
::PREFPS $sid=[Security.Principal.WindowsIdentity]::GetCurrent().User.Value
::PREFPS $root='SOFTWARE\WindowsOptimizer\GamePrefs'
::PREFPS $zone=@($env:WINOPT_PREFS -split ' ')
::PREFPS $jeu=$env:PROFIL_USAGE -eq '0'
::PREFPS $perf=$jeu -and $env:PROFIL_POWER -eq '0'
::PREFPS $script:ko=0
::PREFPS $want=[ordered]@{}
::PREFPS function Get-Base($path){if($path -like 'HKCU\*'){[Microsoft.Win32.Registry]::CurrentUser}else{$lm}}
::PREFPS function Get-Value($path,$name){
::PREFPS     $k=(Get-Base $path).OpenSubKey($path.Substring(5),$false)
::PREFPS     if(!$k){return}
::PREFPS     try{if($k.GetValueNames() -contains $name){[pscustomobject]@{Kind=[string]$k.GetValueKind($name);Value=$k.GetValue($name,$null,'DoNotExpandEnvironmentNames')}}}finally{$k.Dispose()}
::PREFPS }
::PREFPS function Get-Store($path){$root+'\'+$(if($path -like 'HKCU\*'){$sid}else{'PC'})}
::PREFPS function Get-Id($path,$name){($path -replace '\\','/')+'|'+$name}
::PREFPS function Read-Capture($store,$id){
::PREFPS     $k=$lm.OpenSubKey($store+'\'+$id,$false)
::PREFPS     if(!$k){return}
::PREFPS     try{if($k.GetValue('Complet') -eq 1){[pscustomobject]@{Store=$store;Id=$id;Path=$k.GetValue('Path');Name=$k.GetValue('Name');Zone=$k.GetValue('Zone');Target=$k.GetValue('Target');TargetKind=$k.GetValue('TargetKind');Present=$k.GetValue('Present');Kind=$k.GetValue('Kind');Value=$k.GetValue('Value',$null,'DoNotExpandEnvironmentNames');Parent=$k.GetValue('Parent');Carte=$k.GetValue('Carte')}}}finally{$k.Dispose()}
::PREFPS }
::PREFPS function Get-Captures{
::PREFPS     foreach($s in ($root+'\PC'),($root+'\'+$sid)){
::PREFPS         $k=$lm.OpenSubKey($s,$false)
::PREFPS         if(!$k){continue}
::PREFPS         try{$ids=@($k.GetSubKeyNames())}finally{$k.Dispose()}
::PREFPS         foreach($i in $ids){Read-Capture $s $i}
::PREFPS     }
::PREFPS }
::PREFPS function Add-Want($z,$path,$name,$kind,$value,$carte){$want[(Get-Id $path $name)]=[pscustomobject]@{Zone=$z;Path=$path;Name=$name;Kind=$kind;Value=$value;Carte=$carte}}
::PREFPS function Test-Same($now,$kind,$value){$now -and $now.Kind -eq $kind -and [string]$now.Value -ceq [string]$value}
::PREFPS function Set-Value($path,$name,$kind,$value){
::PREFPS     $k=(Get-Base $path).CreateSubKey($path.Substring(5))
::PREFPS     try{$k.SetValue($name,$value,[Microsoft.Win32.RegistryValueKind]$kind)}finally{$k.Dispose()}
::PREFPS     if(!(Test-Same (Get-Value $path $name) $kind $value)){throw 'Relecture incorrecte'}
::PREFPS }
::PREFPS function Get-Parent($path){
::PREFPS     $sub=$path.Substring(5)
::PREFPS     while($sub){
::PREFPS         $k=(Get-Base $path).OpenSubKey($sub,$false)
::PREFPS         if($k){$k.Dispose();return $sub}
::PREFPS         $sub=Split-Path $sub
::PREFPS     }
::PREFPS }
::PREFPS function Enter-Pref($r){
::PREFPS     $store=Get-Store $r.Path;$id=Get-Id $r.Path $r.Name
::PREFPS     $now=Get-Value $r.Path $r.Name
::PREFPS     if(Test-Same $now $r.Kind $r.Value){return}
::PREFPS     if(!(Read-Capture $store $id)){
::PREFPS         $k=$lm.CreateSubKey($store+'\'+$id)
::PREFPS         try{
::PREFPS             foreach($n in 'Path','Name','Zone'){$k.SetValue($n,$r.$n)}
::PREFPS             $k.SetValue('Target',$r.Value,[Microsoft.Win32.RegistryValueKind]$r.Kind);$k.SetValue('TargetKind',$r.Kind)
::PREFPS             $k.SetValue('Parent',[string](Get-Parent $r.Path))
::PREFPS             if($r.Carte){$k.SetValue('Carte',$r.Carte)}
::PREFPS             $k.SetValue('Present',[int][bool]$now)
::PREFPS             if($now){$k.SetValue('Kind',$now.Kind);$k.SetValue('Value',$now.Value,[Microsoft.Win32.RegistryValueKind]$now.Kind)}
::PREFPS             $k.SetValue('Complet',1);$k.Flush()
::PREFPS         }finally{$k.Dispose()}
::PREFPS         if(!(Read-Capture $store $id)){throw 'Sauvegarde illisible'}
::PREFPS     }
::PREFPS     Set-Value $r.Path $r.Name $r.Kind $r.Value
::PREFPS }
::PREFPS function Exit-Pref($c){
::PREFPS     $base=Get-Base $c.Path;$sub=$c.Path.Substring(5)
::PREFPS     $carte=if($c.Carte){(Get-Value $c.Path 'NetCfgInstanceId').Value}
::PREFPS     if((!$c.Carte -or $carte -eq $c.Carte) -and (Test-Same (Get-Value $c.Path $c.Name) $c.TargetKind $c.Target)){
::PREFPS         if($c.Present){Set-Value $c.Path $c.Name $c.Kind $c.Value}
::PREFPS         else{
::PREFPS             $k=$base.OpenSubKey($sub,$true)
::PREFPS             try{$k.DeleteValue($c.Name,$false)}finally{$k.Dispose()}
::PREFPS             if(Get-Value $c.Path $c.Name){throw 'Suppression incorrecte'}
::PREFPS             while($sub -and $sub.Length -gt ([string]$c.Parent).Length){
::PREFPS                 $k=$base.OpenSubKey($sub,$false)
::PREFPS                 if($k){try{$used=$k.ValueCount+$k.SubKeyCount}finally{$k.Dispose()};if($used){break};$base.DeleteSubKey($sub,$false)}
::PREFPS                 $sub=Split-Path $sub
::PREFPS             }
::PREFPS         }
::PREFPS     }
::PREFPS     $lm.DeleteSubKeyTree($c.Store+'\'+$c.Id,$false)
::PREFPS }
::PREFPS function Test-Managed{
::PREFPS     if((Get-CimInstance Win32_ComputerSystem -Property PartOfDomain).PartOfDomain){return $true}
::PREFPS     $k=$lm.OpenSubKey('SOFTWARE\Microsoft\Enrollments',$false)
::PREFPS     if(!$k){return $false}
::PREFPS     try{foreach($n in $k.GetSubKeyNames()){$e=$k.OpenSubKey($n,$false);if($e){try{if($e.GetValue('EnrollmentState') -eq 1 -and $e.GetValue('DiscoveryServiceFullURL')){return $true}}finally{$e.Dispose()}}}}finally{$k.Dispose()}
::PREFPS     return $false
::PREFPS }
::PREFPS function Test-Compact{
::PREFPS     if((Get-Value 'HKLM\SYSTEM\Setup' 'Compact').Value -eq 1){return $true}
::PREFPS     return ([IO.DriveInfo]::new($env:SystemDrive)).TotalSize -lt 137438953472
::PREFPS }
::PREFPS function Add-Qos($captures){
::PREFPS     $exe='FortniteClient-Win64-Shipping.exe'
::PREFPS     $policies='HKLM\SOFTWARE\Policies\Microsoft\Windows\QoS'
::PREFPS     $path=$policies+'\Fortnite'
::PREFPS     if(!($captures | Where-Object {$_.Path -eq $path})){
::PREFPS         $k=$lm.OpenSubKey($policies.Substring(5),$false)
::PREFPS         if($k){try{foreach($n in $k.GetSubKeyNames()){$p=$k.OpenSubKey($n,$false);try{if($n -eq 'Fortnite' -or $p.GetValue('AppName') -eq $exe -or ($p.GetValue('Application Name') -eq $exe -and $null -ne $p.GetValue('Throttle Rate'))){return}}finally{$p.Dispose()}}}finally{$k.Dispose()}}
::PREFPS     }
::PREFPS     if(Test-Managed){return}
::PREFPS     foreach($v in @('Version','String','2.0'),@('NetProfile','DWord',7),@('Precedence','DWord',127),@('AppName','String',$exe),@('Protocol','DWord',3),@('DSCP','DWord',46)){Add-Want 'RESEAU' $path $v[0] $v[1] $v[2]}
::PREFPS }
::PREFPS function Add-Realtek{
::PREFPS     $class='SYSTEM\CurrentControlSet\Control\Class\{4D36E972-E325-11CE-BFC1-08002bE10318}'
::PREFPS     $names=$lm.OpenSubKey($class,$false)
::PREFPS     try{$list=@($names.GetSubKeyNames() | Where-Object {$_ -match '^\d{4}$'})}finally{$names.Dispose()}
::PREFPS     foreach($n in $list){
::PREFPS         $k=$lm.OpenSubKey($class+'\'+$n,$false)
::PREFPS         try{$match=[string]$k.GetValue('MatchingDeviceId');$type=$k.GetValue('*IfType');$device=[string]$k.GetValue('DeviceInstanceID');$carte=[string]$k.GetValue('NetCfgInstanceId')}finally{$k.Dispose()}
::PREFPS         if($match -notmatch '(?i)^pci\\ven_10ec' -or $type -ne 6 -or !$device -or !$carte){continue}
::PREFPS         $service=(Get-Value ('HKLM\SYSTEM\CurrentControlSet\Enum\'+$device) 'Service').Value
::PREFPS         if(!$service){continue}
::PREFPS         $image=[string](Get-Value ('HKLM\SYSTEM\CurrentControlSet\Services\'+$service) 'ImagePath').Value
::PREFPS         $file=$image -replace '^\\\?\?\\' -replace '(?i)^\\?(%SystemRoot%|SystemRoot)\\',($env:SystemRoot+'\')
::PREFPS         if($file -notmatch '^[A-Za-z]:\\'){$file=Join-Path $env:SystemRoot $file}
::PREFPS         if(![IO.File]::Exists($file)){continue}
::PREFPS         $latin=[Text.Encoding]::GetEncoding(28591)
::PREFPS         if($latin.GetString([IO.File]::ReadAllBytes($file)).IndexOf($latin.GetString([Text.Encoding]::Unicode.GetBytes('InterruptModerationLevel')),[StringComparison]::Ordinal) -lt 0){continue}
::PREFPS         Add-Want 'CARTE' ('HKLM\'+$class+'\'+$n) 'InterruptModerationLevel' 'String' '1' $carte
::PREFPS     }
::PREFPS }
::PREFPS $captures=@(Get-Captures | Sort-Object {([string]$_.Parent).Length} -Descending)
::PREFPS if($zone -notcontains 'ORIGINE'){
::PREFPS     if($jeu){
::PREFPS         foreach($n in 'GameDVR_DXGIHonorFSEWindowsCompatible','GameDVR_EFSEFeatureFlags','GameDVR_FSEBehavior','GameDVR_FSEBehaviorMode','GameDVR_HonorUserFSEBehaviorMode'){Add-Want 'JEU' 'HKCU\System\GameConfigStore' $n 'DWord' 0}
::PREFPS         Add-Want 'CLAVIER' 'HKCU\Control Panel\Accessibility\FilterKeys' 'Flags' 'String' '0'
::PREFPS         Add-Want 'CHEMINS' 'HKLM\SYSTEM\CurrentControlSet\Control\FileSystem' 'LongPathsEnabled' 'DWord' 1
::PREFPS         if($zone -contains 'DISQUE' -and !(Test-Compact)){Add-Want 'DISQUE' 'HKLM\SYSTEM\CurrentControlSet\Control\FileSystem' 'NtfsDisableCompression' 'DWord' 1}
::PREFPS         if($zone -contains 'RESEAU'){try{Add-Qos $captures}catch{$script:ko++}}
::PREFPS     }
::PREFPS     if($perf){
::PREFPS         foreach($n in 'CpuPriorityClass','IoPriority'){Add-Want 'ENERGIE' 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\csrss.exe\PerfOptions' $n 'DWord' 3}
::PREFPS         if($zone -contains 'CARTE'){try{Add-Realtek}catch{$script:ko++}}
::PREFPS     }
::PREFPS }
::PREFPS if(!$script:ko){
::PREFPS     foreach($c in $captures){
::PREFPS         if($zone -contains 'ORIGINE' -or ($zone -contains $c.Zone -and !$want.Contains($c.Id))){try{Exit-Pref $c}catch{$script:ko++}}
::PREFPS     }
::PREFPS     foreach($r in $want.Values){if($zone -contains $r.Zone){try{Enter-Pref $r}catch{$script:ko++}}}
::PREFPS }
::PREFPS if($zone -contains 'CLAVIER' -and !$jeu -and !($captures | Where-Object {$_.Zone -eq 'CLAVIER'}) -and (Get-Value 'HKCU\Control Panel\Accessibility\FilterKeys' 'Flags').Value -eq '0'){
::PREFPS     $k=[Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Control Panel\Accessibility\FilterKeys',$true)
::PREFPS     try{$k.DeleteValue('Flags',$false)}finally{$k.Dispose()}
::PREFPS }
::PREFPS $script:ko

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

::NICPS param([string]$freeCoreSource)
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
::NICPS     $number = if ($eco) { $target.Number } elseif ($null -ne $rssBase -and $group -eq 0 -and $rss.BaseProcessorNumber -eq 0) { $rssBase } else { $rss.BaseProcessorNumber }
::NICPS     $reposition = $rss.BaseProcessorGroup -ne $group -or $rss.BaseProcessorNumber -ne $number
::NICPS     $toggle = $rss.Enabled -ne $target.Enabled
::NICPS     if ($eco -and ($reposition -or $toggle) -and ($null -eq $target.AppliedNumber -or $rss.BaseProcessorGroup -ne $group -or $rss.BaseProcessorNumber -notin $target.Number,$target.AppliedNumber -or (!$rss.Enabled -and $target.Enabled))) { throw 'Placement RSS modifie, sauvegarde conservee.' }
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
::NICPS             $current = Get-RssBaseCpu
::NICPS             if ($current -ne $value -and ($null -eq $state.AppliedBase -or $current -ne $state.AppliedBase)) { throw 'Base RSS modifiee, sauvegarde conservee.' }
::NICPS             Set-RssBaseCpu $value
::NICPS         } else {
::NICPS             $existing = Get-RssBaseCpu
::NICPS             if ($null -eq $state -and $null -eq $existing -and $freeCoreSource) {
::NICPS                 $available = @(& ([scriptblock]::Create($freeCoreSource)))
::NICPS                 if ($available.Count -gt 1) { $rssBase = $available[-1].Lp }
::NICPS             }
::NICPS             $supported = @(Get-NetAdapterRss -Name '*' -ErrorAction Stop)
::NICPS             if ($supported | Where-Object { $_.BaseProcessorGroup -ne 0 -or $_.BaseProcessorNumber -ne 0 }) { $rssBase = $null }
::NICPS             $dirty = $null -eq $state
::NICPS             foreach ($adapter in $adapters) {
::NICPS                 $rss = $supported | Where-Object Name -eq $adapter.Name
::NICPS                 if (-not $rss) { continue }
::NICPS                 $id = ([guid]$adapter.InterfaceGuid).ToString()
::NICPS                 if (-not $saved.ContainsKey($id)) {
::NICPS                     $row = [pscustomobject]@{ Id = $id; AppliedNumber = $(if ($null -ne $rssBase -and $rss.BaseProcessorGroup -eq 0 -and $rss.BaseProcessorNumber -eq 0) { $rssBase } else { $rss.BaseProcessorNumber }); Enabled = $rss.Enabled; Group = $rss.BaseProcessorGroup; Number = $rss.BaseProcessorNumber }
::NICPS                     Assert-AdapterRss $row
::NICPS                     $saved[$id] = $row
::NICPS                     $dirty = $true
::NICPS                 }
::NICPS                 $rssTargets[$id] = [pscustomobject]@{ Enabled = $true }
::NICPS             }
::NICPS             if ($rssTargets.Count -gt 0) {
::NICPS                 if ($dirty) {
::NICPS                     $baseline = if ($null -ne $state) { $state.RssBase } else { Get-RssBaseCpu }
::NICPS                     $state = [pscustomobject]@{ Version = 1; AppliedBase = $(if ($null -ne $state) { $state.AppliedBase } else { $rssBase }); RssBasePresent = $null -ne $baseline; RssBase = $baseline; Adapters = @($saved.Values) }
::NICPS                     Save-NetState 'NicRss' $state
::NICPS                 }
::NICPS                 if ($null -ne $rssBase -and $null -eq (Get-RssBaseCpu)) { Set-RssBaseCpu $rssBase }
::NICPS             }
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
::NICPS         $pmt = if ($key) { (Get-ItemProperty -LiteralPath $key -Name '*PhysicalMediaType' -ErrorAction SilentlyContinue).'*PhysicalMediaType' } else { $null }
::NICPS         $isWifi = ($pmt -in 1,9) -or ([string]$adapter.PhysicalMediaType -match '802\.11') -or ($adapter.InterfaceDescription -match 'Wireless|Wi-Fi|802\.11|WLAN')
::NICPS         if ($isWifi) {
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
::PSHOST $extras = [ordered]@{ 'Microsoft.BingNews' = 'Actualit' + [char]233 + 's'; 'Microsoft.MicrosoftSolitaireCollection' = 'Solitaire'; 'Microsoft.WindowsFeedbackHub' = 'Hub de commentaires'; 'Microsoft.Getstarted' = 'Astuces'; 'Microsoft.SkypeApp' = 'Skype'; 'Microsoft.OneConnect' = 'Forfaits mobiles'; 'Microsoft.MixedReality.Portal' = 'R' + [char]233 + 'alit' + [char]233 + ' mixte'; 'Microsoft.People' = 'Contacts'; 'king.com.' = 'jeux King'; 'Microsoft.Copilot' = 'Copilot' }
::PSHOST $nvmeKey = 'HKLM:\SYSTEM\CurrentControlSet\Policies\Microsoft\FeatureManagement\Overrides'
::PSHOST function Test-OsBitLockerActive {
::PSHOST     $drv = if ($env:SystemDrive) { $env:SystemDrive } else { 'C:' }
::PSHOST     try {
::PSHOST         if (Get-Command Get-BitLockerVolume -EA SilentlyContinue) {
::PSHOST             $bl = Get-BitLockerVolume -MountPoint $drv -EA Stop
::PSHOST             if ($bl -and ([string]$bl.ProtectionStatus -eq 'On' -or [string]$bl.VolumeStatus -match 'Encrypted|InProgress')) { return $true }
::PSHOST             return $false
::PSHOST         }
::PSHOST     } catch {}
::PSHOST     try {
::PSHOST         $mb = (& manage-bde.exe -status $drv 2>$null) -join "`n"
::PSHOST         if ($LASTEXITCODE -eq 0 -and $mb -match '(?im)(Protection\s+Status|protection)\s*:\s*(Protection\s+On|Protection\s+activ|On\b)|(Conversion\s+Status|conversion)\s*:\s*.*(Encrypted|In\s+Progress|Chiffr|En\s+cours)') { return $true }
::PSHOST     } catch {}
::PSHOST     return $false
::PSHOST }
::PSHOST function Get-NvmeState {
::PSHOST     $sys = 'HKLM:\SYSTEM\CurrentControlSet\'
::PSHOST     if ([Environment]::OSVersion.Version.Build -lt 26100) { return '' }
::PSHOST     if ((Get-ItemProperty ($sys + 'Services\nvmedisk\Enum') -EA SilentlyContinue).Count -gt 0) { return 'natif' }
::PSHOST     if (-not (Test-Path ($env:SystemRoot + '\System32\drivers\nvmedisk.sys'))) { return '' }
::PSHOST     foreach ($mode in 'Minimal', 'Network') { if (-not (Test-Path -LiteralPath ($sys + 'Control\SafeBoot\' + $mode + '\{75416E63-5912-4DFA-AE8F-3EFACCAFFB14}'))) { return '' } }
::PSHOST     if (-not ((Get-ItemProperty ($sys + 'Services\stornvme\Enum') -EA SilentlyContinue).Count -gt 0)) { return '' }
::PSHOST     $disks = Get-ItemProperty ($sys + 'Services\disk\Enum') -EA SilentlyContinue
::PSHOST     if ($disks -and @($disks.PSObject.Properties | Where-Object { $_.Name -match '^\d+$' -and $_.Value -match '^SCSI\\Disk&Ven_NVMe' }).Count) {
::PSHOST         if (Test-OsBitLockerActive) { return 'bitlocker' }
::PSHOST         return 'standard'
::PSHOST     }
::PSHOST     return ''
::PSHOST }
::PSHOST function Invoke-DetectHardware([string]$targetPath) {
::PSHOST     $ErrorActionPreference = 'SilentlyContinue'
::PSHOST     $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -EA SilentlyContinue
::PSHOST     $build = [string]$cv.CurrentBuildNumber; if (-not $build) { $build = [string]$cv.CurrentBuild }
::PSHOST     $ver = [Environment]::OSVersion.Version
::PSHOST     $verStr = if ($build) { '10.0.' + $build } else { $ver.ToString() }
::PSHOST     $cap = [string]$cv.ProductName
::PSHOST     if ($build -and [int]$build -ge 22000 -and $cap -match 'Windows 10') { $cap = $cap -replace 'Windows 10', 'Windows 11' }
::PSHOST     if (-not $cap) { $cap = 'Windows' }
::PSHOST     $gpus = @()
::PSHOST     Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}' -EA SilentlyContinue | Where-Object { $_.PSChildName -match '^[0-9]{4}$' } | ForEach-Object {
::PSHOST         $d = (Get-ItemProperty $_.PSPath -Name DriverDesc -EA SilentlyContinue).DriverDesc
::PSHOST         if ($d) { $gpus += $d.Trim() }
::PSHOST     }
::PSHOST     $ramGb = 0; $b = 0
::PSHOST     try {
::PSHOST         $m = Get-CimInstance Win32_PhysicalMemory -Property Capacity -EA SilentlyContinue
::PSHOST         if ($m -and $m.Capacity) { $ramGb = [math]::Ceiling((($m | Measure-Object Capacity -Sum).Sum) / 1GB) }
::PSHOST         else {
::PSHOST             $cs = Get-CimInstance Win32_ComputerSystem -Property TotalPhysicalMemory -EA SilentlyContinue
::PSHOST             if ($cs -and $cs.TotalPhysicalMemory) { $ramGb = [math]::Ceiling($cs.TotalPhysicalMemory / 1GB) }
::PSHOST         }
::PSHOST         $lc = 8,9,10,11,14,30,31,32
::PSHOST         $enc = Get-CimInstance Win32_SystemEnclosure -Property ChassisTypes -EA SilentlyContinue
::PSHOST         if ($enc -and $enc.ChassisTypes) { foreach ($t in $enc.ChassisTypes) { if ($lc -contains $t) { $b = 1; break } } }
::PSHOST         if (-not $b -and (Get-CimInstance Win32_Battery -Property DeviceID -EA SilentlyContinue)) { $b = 1 }
::PSHOST         if (-not $b -and (Test-Path 'HKLM:\SYSTEM\CurrentControlSet\Enum\ACPI\PNP0C0A')) { $b = 1 }
::PSHOST     } catch {}
::PSHOST     $res = @('ACCENTS:' + ([char[]](233, 232, 234, 224, 226, 231, 238, 244, 251, 201, 200, 192) -join ' '))
::PSHOST     $res += @('OS:' + ((@($cap, $cv.DisplayVersion) | Where-Object { $_ }) -join ' ') + ' (' + ($verStr -replace '^10\.0\.', '') + ')')
::PSHOST     $cpu = [string](Get-ItemProperty 'HKLM:\HARDWARE\DESCRIPTION\System\CentralProcessor\0' -Name ProcessorNameString -EA SilentlyContinue).ProcessorNameString
::PSHOST     $cpu = ($cpu -replace '\((R|TM)\)|CPU|\d+-Core Processor|Processor|@.*$', ' ' -replace '[^\w .+-]', ' ' -replace '\s+', ' ').Trim()
::PSHOST     if ($cpu) { $res += 'CPU:' + $cpu }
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
::PSHOST             if ([string]$savedProfile.Date -match '^\d\d/\d\d/\d{4}') { $res += 'DATE:' + $Matches[0] }
::PSHOST         }
::PSHOST     } catch {}
::PSHOST     $nv = 0
::PSHOST     if (@($gpus | Where-Object { $_ -match 'NVIDIA' -and $_ -notmatch 'Virtual|Parsec|Remote|Indirect|Mirror|Microsoft Basic' }).Count -gt 0) {
::PSHOST         $model = [string](Get-ItemProperty 'HKLM:\HARDWARE\DESCRIPTION\System\BIOS' -Name SystemProductName -EA SilentlyContinue).SystemProductName
::PSHOST         if ($model -notmatch 'Virtual|VMware|VirtualBox|KVM|QEMU|Xen|Parallels') { $nv = 1 }
::PSHOST     }
::PSHOST     $res += 'NVIDIA:' + $nv
::PSHOST     $nvme = Get-NvmeState; if ($nvme) { $res += 'NVME:' + $nvme }
::PSHOST     $hit = @(); $pf = $env:ProgramFiles; $x86 = 'HKLM:\SOFTWARE\WOW6432Node\'
::PSHOST     foreach ($g in @(
::PSHOST         @('Steam', 'HKCU:\Software\Valve\Steam\Apps'), @('Epic Games', ($x86 + 'Epic Games\EpicGamesLauncher')),
::PSHOST         @('Riot Games', ($env:ProgramData + '\Riot Games\RiotClientInstalls.json')), @('Battle.net', ($x86 + 'Blizzard Entertainment\Battle.net')),
::PSHOST         @('EA', ($x86 + 'Electronic Arts\EA Desktop')), @('Ubisoft', ($x86 + 'Ubisoft\Launcher')), @('GOG', ($x86 + 'GOG.com')), @('Roblox', 'HKCU:\Software\ROBLOX Corporation')
::PSHOST     )) { if (Test-Path -LiteralPath $g[1]) { $hit += $g[0] } }
::PSHOST     $art = @()
::PSHOST     foreach ($a in @(@('Premiere', 'Adobe\Adobe Premiere Pro*'), @('After Effects', 'Adobe\Adobe After Effects*'), @('DaVinci Resolve', 'Blackmagic Design\DaVinci Resolve'), @('Blender', 'Blender Foundation'), @('3ds Max', 'Autodesk\3ds Max*'))) { if (Test-Path (Join-Path $pf $a[1])) { $art += $a[0] } }
::PSHOST     $gamer = @($gpus | Where-Object { $_ -match 'GeForce (RTX|GTX)|Radeon RX|Intel.*Arc.*[AB]\d{3}' }).Count -gt 0
::PSHOST     $kind = if ($b) { 'PC portable' } else { 'PC fixe' }
::PSHOST     if ($hit.Count) { $advice = if ($b) { 'B' } else { 'A' }; $why = $kind + ', ' + (@($hit | Select-Object -First 3) -join ', ') + ' pr' + [char]233 + 'sent' }
::PSHOST     elseif ($art.Count) { $advice = if ($b) { 'C' } else { 'D' }; $why = $kind + ', ' + (@($art | Select-Object -First 2) -join ', ') + ' pr' + [char]233 + 'sent' }
::PSHOST     elseif ($gamer) { $advice = if ($b) { 'B' } else { 'A' }; $why = $kind + ', carte graphique de jeu' }
::PSHOST     else { $advice = 'C'; $why = $kind + ', aucun jeu trouv' + [char]233 }
::PSHOST     $res += 'CONSEIL:' + $advice
::PSHOST     $res += 'RAISON:' + ($why -replace '[^\w ,.-]', '')
::PSHOST     if (Test-Path -LiteralPath ($env:LOCALAPPDATA + '\VALORANT\Saved\Config')) { $res += 'VALORANT:1' }
::PSHOST     try {
::PSHOST         $av = @(Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntiVirusProduct -EA SilentlyContinue | Where-Object { $_.instanceGuid -ne '{D68DDC3A-831F-4fae-9E44-DA132C1ACF46}' -and $_.displayName -and $_.displayName -notmatch 'Windows Defender|Microsoft Defender' -and (([int]$_.productState -band 0x1000) -ne 0) } | ForEach-Object { ($_.displayName -replace '[^\w ,.-]', '').Trim() } | Where-Object { $_ } | Select-Object -Unique)
::PSHOST         if ($av.Count) { $res += 'AVTIERS:' + ($av -join ', ') }
::PSHOST     } catch {}
::PSHOST     $names = @(foreach ($k in $extras.Keys) { if ($k -ne 'Microsoft.Copilot') { $extras[$k] } })
::PSHOST     for ($i = 0; $i -lt $names.Count; $i += 3) {
::PSHOST         $res += @('APPLIS:', 'APPLIS2:', 'APPLIS3:')[$i / 3] + ($names[$i..($i+2)] -join ', ')
::PSHOST     }
::PSHOST     if ([string]$savedProfile.Choix -cmatch '^[ABC][AB][AB][ABC][ABN]?$') {
::PSHOST         $choice = [string]$savedProfile.Choix
::PSHOST         $noCopilot = (Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot' -EA SilentlyContinue).TurnOffWindowsCopilot
::PSHOST         $noIaNav = ((Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Google\Chrome' -EA SilentlyContinue).GeminiSettings -eq 1) -or ((Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Edge' -EA SilentlyContinue).GenAILocalFoundationalModelSettings -eq 1)
::PSHOST         $noWidgets = (Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh' -EA SilentlyContinue).AllowNewsAndInterests
::PSHOST         if ($noWidgets -ne 0) { $noWidgets = (Get-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Feeds' -EA SilentlyContinue).EnableFeeds }
::PSHOST         if ($choice[0] -eq 'A' -and $noWidgets -ne 0) { $choice = 'B' + $choice.Substring(1) }
::PSHOST         if ($choice[0] -ne 'C' -and $noCopilot -ne 1 -and -not $noIaNav) { $choice = 'C' + $choice.Substring(1) }
::PSHOST         $motion = (Get-ItemProperty 'HKCU:\Control Panel\Desktop\WindowMetrics' -EA SilentlyContinue).MinAnimate
::PSHOST         $secu = [string]$choice[3]
::PSHOST         if ($secu -ne 'A' -and (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management' -EA SilentlyContinue).FeatureSettingsOverride -ne 33554435) { $secu = 'A' }
::PSHOST         if ($secu -eq 'C' -and (Get-Service WinDefend -EA SilentlyContinue).Status -eq 'Running') { $secu = 'B' }
::PSHOST         $pilote = if ($choice.Length -gt 4) { [string]$choice[4] } else { 'N' }
::PSHOST         if ((Get-ItemProperty $nvmeKey -EA SilentlyContinue).'3244671118' -eq 1) { $pilote = 'A' } elseif ($pilote -eq 'A') { $pilote = 'B' }
::PSHOST         $choice = $choice[0] + $(if ($motion -eq '0') { 'B' } else { 'A' }) + $choice[2] + $secu + $pilote
::PSHOST         $res += 'PREFS:' + $choice
::PSHOST     }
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
::PSHOST         $root = Split-Path $d
::PSHOST         foreach ($p in $root, $d) {
::PSHOST             $it = Get-Item -LiteralPath $p -Force -EA SilentlyContinue
::PSHOST             if ($it -and ($it.Attributes -band [IO.FileAttributes]::ReparsePoint)) { return 1 }
::PSHOST         }
::PSHOST         New-Item -ItemType Directory -Path $d -Force | Out-Null
::PSHOST         if (-not (Get-Acl -LiteralPath $root).AreAccessRulesProtected) {
::PSHOST             $admins = New-Object Security.Principal.SecurityIdentifier 'S-1-5-32-544'
::PSHOST             $sure = 'S-1-5-18', 'S-1-5-32-544', [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
::PSHOST             $acl = New-Object Security.AccessControl.DirectorySecurity
::PSHOST             $acl.SetSecurityDescriptorSddlForm('O:BAG:BAD:P(A;OICI;FA;;;SY)(A;OICI;FA;;;BA)(A;OICI;0x1200a9;;;BU)')
::PSHOST             $todo = New-Object Collections.Generic.Queue[string]; $todo.Enqueue($root)
::PSHOST             Set-Acl -LiteralPath $root -AclObject $acl
::PSHOST             while ($todo.Count) {
::PSHOST                 foreach ($it in Get-ChildItem -LiteralPath $todo.Dequeue() -Force) {
::PSHOST                     if ($it.Attributes -band [IO.FileAttributes]::ReparsePoint) { return 1 }
::PSHOST                     $who = (Get-Acl -LiteralPath $it.FullName).GetOwner([Security.Principal.SecurityIdentifier]).Value
::PSHOST                     $a = if ($it.PSIsContainer) { New-Object Security.AccessControl.DirectorySecurity } else { New-Object Security.AccessControl.FileSecurity }
::PSHOST                     $a.SetOwner($admins); $a.SetAccessRuleProtection($false, $false)
::PSHOST                     Set-Acl -LiteralPath $it.FullName -AclObject $a
::PSHOST                     if ($it.PSIsContainer) { $todo.Enqueue($it.FullName) }
::PSHOST                     elseif ($who -notin $sure) { Move-Item -LiteralPath $it.FullName -Destination ($it.FullName + '.non-verifie') -Force }
::PSHOST                 }
::PSHOST             }
::PSHOST         }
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
::PSHOST     param($h, $backupDir, [bool]$unblock = $false, $tag = 'Telemetry')
::PSHOST     $ErrorActionPreference = 'Stop'
::PSHOST     $item = $null; $attrs = $null
::PSHOST     $tmp = [IO.Path]::Combine([IO.Path]::GetDirectoryName($h), ([IO.Path]::GetFileName($h) + '.' + [guid]::NewGuid().ToString('N') + '.tmp'))
::PSHOST     $enc = [Text.Encoding]::GetEncoding(28591)
::PSHOST     $crlf = [char]13 + [char]10
::PSHOST     $s = "# $tag Block Start"; $e = "# $tag Block End"
::PSHOST     $exists = Test-Path -LiteralPath $h
::PSHOST     if ($unblock -and -not $exists) { return 3 }
::PSHOST     try {
::PSHOST         $raw = if ($exists) { $enc.GetString([IO.File]::ReadAllBytes($h)) } else { '' }
::PSHOST         $open = ''
::PSHOST         foreach ($marker in [regex]::Matches($raw, '(?m)^[ \t]*# (Telemetry|Copilot) Block (Start|End)[ \t]*\r?$')) {
::PSHOST             $kind = $marker.Groups[1].Value
::PSHOST             if ($marker.Groups[2].Value -eq 'Start') {
::PSHOST                 if ($open) { return 1 }
::PSHOST                 $open = $kind
::PSHOST             } else {
::PSHOST                 if ($open -ne $kind) { return 1 }
::PSHOST                 $open = ''
::PSHOST             }
::PSHOST         }
::PSHOST         if ($open) { return 1 }
::PSHOST         $pat = '(?ms)^[ \t]*' + [regex]::Escape($s) + '[ \t]*\r?\n.*?^[ \t]*' + [regex]::Escape($e) + '[ \t]*(?:\r?\n|$)'
::PSHOST         $cur = $raw -creplace $pat, ''
::PSHOST         if ($unblock -and $cur -ceq $raw) { return 3 }
::PSHOST     } catch { return 1 }
::PSHOST     try {
::PSHOST         if ($exists) {
::PSHOST             $bd = Join-Path $backupDir 'Hosts'
::PSHOST             New-Item -ItemType Directory -Path $bd -Force | Out-Null
::PSHOST             $dst = Join-Path $bd ('hosts_' + [guid]::NewGuid().ToString('N') + '.bak')
::PSHOST             [IO.File]::WriteAllBytes($dst, $enc.GetBytes($raw))
::PSHOST             if (-not [string]::Equals($enc.GetString([IO.File]::ReadAllBytes($dst)), $raw, [StringComparison]::Ordinal)) { return 2 }
::PSHOST         }
::PSHOST     } catch { return 2 }
::PSHOST     try {
::PSHOST         if (-not $unblock) {
::PSHOST             $domains = 'vortex.data.microsoft.com','vortex-win.data.microsoft.com','v10.vortex-win.data.microsoft.com','v10.events.data.microsoft.com','telecommand.telemetry.microsoft.com','oca.telemetry.microsoft.com','watson.telemetry.microsoft.com','watsonc.microsoft.com','settings.data.microsoft.com','settings-win.data.microsoft.com','mobile.events.data.microsoft.com','browser.events.data.microsoft.com','self.events.data.microsoft.com','v20.events.data.microsoft.com','telemetry.microsoft.com','telemetrycollector.microsoft.com','pipe.aria.microsoft.com','diagnostics.office.com','activity.windows.com','modern.watson.data.microsoft.com','applicationinsights.microsoft.com','azurewatson.microsoft.com'
::PSHOST             if ($cur.Length -and -not $cur.EndsWith([string][char]10)) { $cur += $crlf }
::PSHOST             $cur += $s + $crlf
::PSHOST             foreach ($d in $domains) { $cur += '0.0.0.0 ' + $d + $crlf }
::PSHOST             $cur += $e + $crlf
::PSHOST         }
::PSHOST         [IO.File]::WriteAllText($tmp, $cur, $enc)
::PSHOST         if ($exists) {
::PSHOST             $item = Get-Item -LiteralPath $h -Force
::PSHOST             $attrs = $item.Attributes
::PSHOST             if (-not [string]::Equals($enc.GetString([IO.File]::ReadAllBytes($h)), $raw, [StringComparison]::Ordinal)) { return 1 }
::PSHOST             $item.IsReadOnly = $false
::PSHOST             $prior = Join-Path $bd ('hosts_' + [guid]::NewGuid().ToString('N') + '.bak')
::PSHOST             [IO.File]::Replace($tmp, $h, $prior)
::PSHOST             try { Get-ChildItem -LiteralPath $bd -Filter 'hosts_*.bak' -Force | Sort-Object CreationTime | Get-FileHash -Algorithm SHA256 | Group-Object Hash | ForEach-Object { $_.Group | Select-Object -Skip 1 | Remove-Item -Force } } catch {}
::PSHOST         } else { [IO.File]::Move($tmp, $h) }
::PSHOST     } catch {
::PSHOST         return 1
::PSHOST     } finally {
::PSHOST         Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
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
::PSHOST     if ($ram -le 0) { return 1 }
::PSHOST     try {
::PSHOST         $on = $ram -le 8
::PSHOST         if ($on) { Enable-MMAgent -MemoryCompression -PageCombining -ErrorAction Stop }
::PSHOST         else { Disable-MMAgent -MemoryCompression -PageCombining -ErrorAction Stop }
::PSHOST         $mm = Get-MMAgent -ErrorAction Stop
::PSHOST         if ($mm.MemoryCompression -ne $on -or $mm.PageCombining -ne $on) { return 1 }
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
::PSHOST         $devices = if ($class -eq 'Audio') {
::PSHOST             @(Get-PnpDevice -ErrorAction Stop | Where-Object { $_.InstanceId -like 'PCI\*' -and ($_.Service -ieq 'HDAudBus' -or $_.Class -ieq 'MEDIA') })
::PSHOST         } else {
::PSHOST             @(Get-PnpDevice -Class $class -ErrorAction Stop)
::PSHOST         }
::PSHOST         if ($gaming) {
::PSHOST             New-Item -ItemType Directory -Path $pdir -Force | Out-Null
::PSHOST             $items = @(if (Test-Path -LiteralPath $file) { Import-Clixml -LiteralPath $file })
::PSHOST             $known = @{}; foreach ($item in $items) { $known[[string]$item.Path] = $true }
::PSHOST             foreach ($d in $devices) {
::PSHOST                 $p = 'HKLM:\SYSTEM\CurrentControlSet\Enum\' + $d.InstanceId + '\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties'
::PSHOST                 if (-not (Test-Path -LiteralPath $p) -or $known.ContainsKey($p)) { continue }
::PSHOST                 $k = Get-Item -LiteralPath $p; $present = $k.GetValueNames() -contains 'MSISupported'
::PSHOST                 $items += [pscustomobject]@{Path=$p;Present=$present;Kind=if($present){[string]$k.GetValueKind('MSISupported')}else{$null};Value=if($present){$k.GetValue('MSISupported',$null,[Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)}else{$null}}
::PSHOST                 $known[$p] = $true
::PSHOST             }
::PSHOST             if ($items.Count) {
::PSHOST                 $final = $file; $file = $final + '.tmp'
::PSHOST                 $items | Export-Clixml -LiteralPath $file -Force
::PSHOST                 if (@(Import-Clixml -LiteralPath $file).Count -ne $items.Count) { throw 'Sauvegarde MSI illisible' }
::PSHOST                 Move-Item -LiteralPath $file -Destination $final -Force
::PSHOST             }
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
::PSHOST $sbFreeIrqCores = {
::PSHOST     $ErrorActionPreference = 'Stop'
::PSHOST     try {
::PSHOST         $cpu = @(Get-CimInstance Win32_Processor -Property NumberOfCores,NumberOfLogicalProcessors -ErrorAction Stop)
::PSHOST         $cores = ($cpu | Measure-Object NumberOfCores -Sum).Sum
::PSHOST         $logical = ($cpu | Measure-Object NumberOfLogicalProcessors -Sum).Sum
::PSHOST         if ($logical -lt 4 -or $logical -gt 64 -or $cpu.Count -ne 1 -or $logical -lt $cores -or $logical -gt ($cores * 2)) { return }
::PSHOST         $cap = [math]::Min([int]$logical, 64)
::PSHOST         if (-not ('WinOptCpuSets' -as [type])) {
::PSHOST             Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; public static class WinOptCpuSets { [DllImport("kernel32.dll", SetLastError=true)] public static extern bool GetSystemCpuSetInformation([Out] byte[] data, uint length, out uint used, IntPtr process, uint flags); }' -ErrorAction Stop
::PSHOST         }
::PSHOST         [uint32]$size = 0
::PSHOST         $null = [WinOptCpuSets]::GetSystemCpuSetInformation($null,0,[ref]$size,[IntPtr]::Zero,0)
::PSHOST         if ($size -lt 32 -or $size -gt 1048576) { return }
::PSHOST         $buf = New-Object byte[] $size
::PSHOST         if (-not [WinOptCpuSets]::GetSystemCpuSetInformation($buf,$size,[ref]$size,[IntPtr]::Zero,0)) { return }
::PSHOST         $byCore = @{}
::PSHOST         $seenLp = @{}
::PSHOST         $maxEff = 0
::PSHOST         for ($offset = 0; $offset -lt $size; $offset += $stride) {
::PSHOST             if ($size - $offset -lt 32) { return }
::PSHOST             $stride = [BitConverter]::ToUInt32($buf,$offset)
::PSHOST             if ($stride -lt 32 -or $stride -gt ($size - $offset) -or [BitConverter]::ToUInt32($buf,$offset+4) -ne 0) { return }
::PSHOST             if ([BitConverter]::ToUInt16($buf,$offset+12) -ne 0) { return }
::PSHOST             $lp = [int]$buf[$offset+14]
::PSHOST             $core = [int]$buf[$offset+15]
::PSHOST             $eff = [int]$buf[$offset+18]
::PSHOST             if ($lp -ge $cap -or $seenLp.ContainsKey($lp)) { return }
::PSHOST             $seenLp[$lp] = $true
::PSHOST             if ($eff -gt $maxEff) { $maxEff = $eff }
::PSHOST             if (-not $byCore.ContainsKey($core)) { $byCore[$core] = @() }
::PSHOST             $byCore[$core] += [pscustomobject]@{ Lp=$lp; Eff=$eff; Llc=[int]$buf[$offset+16]; Busy=($buf[$offset+19] -band 11); Rank=[int]$buf[$offset+20] }
::PSHOST         }
::PSHOST         if ($seenLp.Count -ne $cap -or $byCore.Count -ne $cores) { return }
::PSHOST         $pinned = @()
::PSHOST         foreach ($pKey in @(Get-ChildItem -Path 'HKLM:\SYSTEM\CurrentControlSet\Enum\PCI\*\*' -ErrorAction Stop)) {
::PSHOST             try {
::PSHOST                 $ap = $pKey.OpenSubKey('Device Parameters\Interrupt Management\Affinity Policy', $false)
::PSHOST                 if (-not $ap) { continue }
::PSHOST                 try {
::PSHOST                     if ($ap.GetValue('DevicePolicy') -ne 4) { continue }
::PSHOST                     $raw = $ap.GetValue('AssignmentSetOverride')
::PSHOST                     [uint64]$mask = 0
::PSHOST                     if ($raw -is [byte[]]) { if ($raw.Length -gt 8) { return }; for ($i = 0; $i -lt [math]::Min($raw.Length, 8); $i++) { $mask = $mask -bor ([uint64]$raw[$i] -shl (8 * $i)) } }
::PSHOST                     elseif ($null -ne $raw) { $mask = [uint64]$raw }
::PSHOST                     if (-not $mask -or ($cap -lt 64 -and ($mask -shr $cap))) { return }
::PSHOST                     for ($b = 0; $b -lt $cap; $b++) { if ($mask -band ([uint64]1 -shl $b)) { $pinned += $b } }
::PSHOST                 } finally { $ap.Dispose() }
::PSHOST             } catch { return }
::PSHOST         }
::PSHOST         $pCores = @(foreach ($siblings in $byCore.Values) {
::PSHOST             if ($siblings.Count -notin 1,2 -or @($siblings | Select-Object -ExpandProperty Rank | Sort-Object -Unique).Count -ne 1 -or @($siblings | Select-Object -ExpandProperty Eff | Sort-Object -Unique).Count -ne 1) { return }
::PSHOST             if ($siblings[0].Eff -eq $maxEff) { ,$siblings }
::PSHOST         })
::PSHOST         $llc0 = ($byCore.Values | ForEach-Object { $_ } | Where-Object { $_.Lp -eq 0 }).Llc
::PSHOST         $free = @(foreach ($siblings in $pCores) {
::PSHOST             if (@($siblings | Where-Object { $_.Busy -or $_.Lp -eq 0 -or $pinned -contains $_.Lp }).Count) { continue }
::PSHOST             $siblings | Sort-Object Lp | Select-Object -First 1
::PSHOST         })
::PSHOST         $near = @($free | Where-Object { $_.Llc -eq $llc0 })
::PSHOST         if ($near.Count -ge 2) {
::PSHOST             $free = $near
::PSHOST             $pCores = @($pCores | Where-Object { $_[0].Llc -eq $llc0 } | ForEach-Object { ,$_ })
::PSHOST         }
::PSHOST         $peak = ($pCores | ForEach-Object { $_ } | Measure-Object Rank -Maximum).Maximum
::PSHOST         $other = @($free | Where-Object { $_.Rank -lt $peak })
::PSHOST         if ($other.Count -ge 2) {
::PSHOST             $mouse = $other | Sort-Object @{Expression='Rank';Descending=$true},Lp | Select-Object -First 1
::PSHOST             $mouse
::PSHOST             $other | Where-Object { $_.Lp -ne $mouse.Lp } | Sort-Object Lp
::PSHOST         } else { $free | Sort-Object Lp }
::PSHOST     } catch { return }
::PSHOST }
::PSHOST $sbIrqAffinity = {
::PSHOST     param($usage)
::PSHOST     $ErrorActionPreference = 'Stop'
::PSHOST     $lm = [Microsoft.Win32.Registry]::LocalMachine
::PSHOST     $bRoot = 'SOFTWARE\WindowsOptimizer\IrqAffinity'
::PSHOST     try {
::PSHOST         if ($usage -ne '0') {
::PSHOST             $rk = $lm.OpenSubKey($bRoot, $false)
::PSHOST             if (-not $rk) { return 0 }
::PSHOST             $subs = @(); try { $subs = @($rk.GetSubKeyNames()) } finally { $rk.Dispose() }
::PSHOST             $ko = 0
::PSHOST             foreach ($sn in $subs) {
::PSHOST                 try {
::PSHOST                     $ek = $lm.OpenSubKey($bRoot + '\' + $sn, $false)
::PSHOST                     if (-not $ek) { continue }
::PSHOST                     try {
::PSHOST                         $inst = [string]$ek.GetValue('InstanceId', '')
::PSHOST                         $kEx = [int]$ek.GetValue('KeyExisted', 0)
::PSHOST                         $appliedCpu = $ek.GetValue('AppliedCpu',$null)
::PSHOST                     } finally { $ek.Dispose() }
::PSHOST                     if (-not $inst) { $lm.DeleteSubKeyTree($bRoot + '\' + $sn, $false); continue }
::PSHOST                     $apSub = 'SYSTEM\CurrentControlSet\Enum\' + $inst + '\Device Parameters\Interrupt Management\Affinity Policy'
::PSHOST                     $ak = $lm.OpenSubKey($apSub,$true)
::PSHOST                     if (!$ak -or $null -eq $appliedCpu) { if ($ak) { $ak.Dispose() }; throw 'Affinite non verifiable' }
::PSHOST                     try {
::PSHOST                         $mask = $ak.GetValue('AssignmentSetOverride')
::PSHOST                         if ($ak.GetValue('DevicePolicy') -ne 4 -or $mask -isnot [byte[]] -or $mask.Length -ne 8 -or [BitConverter]::ToUInt64($mask,0) -ne ([uint64]1 -shl $appliedCpu)) { throw 'Affinite modifiee' }
::PSHOST                         $ak.DeleteValue('AssignmentSetOverride')
::PSHOST                         $ak.DeleteValue('DevicePolicy')
::PSHOST                         if ($null -ne $ak.GetValue('DevicePolicy') -or $null -ne $ak.GetValue('AssignmentSetOverride')) { throw 'Relecture IRQ incorrecte' }
::PSHOST                         $empty = !$ak.ValueCount -and !$ak.SubKeyCount
::PSHOST                     } finally { $ak.Dispose() }
::PSHOST                     if (!$kEx -and $empty) { $lm.DeleteSubKey($apSub,$false) }
::PSHOST                     $lm.DeleteSubKeyTree($bRoot + '\' + $sn, $false)
::PSHOST                 } catch { $ko++ }
::PSHOST             }
::PSHOST             $rchk = $lm.OpenSubKey($bRoot, $false)
::PSHOST             $rem = if ($rchk) { try { $rchk.SubKeyCount } finally { $rchk.Dispose() } } else { 0 }
::PSHOST             if ($ko -eq 0 -and $rem -eq 0) { $lm.DeleteSubKeyTree($bRoot, $false) }
::PSHOST             if ($ko -gt 0) { return 1 }; return 0
::PSHOST         }
::PSHOST         $biosModel = ''
::PSHOST         $bk = $lm.OpenSubKey('HARDWARE\DESCRIPTION\System\BIOS', $false)
::PSHOST         if ($bk) { try { $biosModel = ([string]$bk.GetValue('SystemProductName') + ' ' + [string]$bk.GetValue('SystemManufacturer')) } finally { $bk.Dispose() } }
::PSHOST         if ($biosModel -match 'Virtual|VMware|VirtualBox|KVM|QEMU|Xen|Parallels|Bochs|Hyper-V') { return 0 }
::PSHOST         $isLap = $false
::PSHOST         $akLap = $lm.OpenSubKey('SYSTEM\CurrentControlSet\Enum\ACPI\PNP0C0A', $false)
::PSHOST         if ($akLap) { $isLap = $true; $akLap.Dispose() }
::PSHOST         if (-not $isLap) {
::PSHOST             $enc = Get-CimInstance Win32_SystemEnclosure -Property ChassisTypes -ErrorAction SilentlyContinue
::PSHOST             if ($enc -and $enc.ChassisTypes) { foreach ($t in $enc.ChassisTypes) { if (@(8,9,10,11,14,30,31,32) -contains $t) { $isLap = $true; break } } }
::PSHOST         }
::PSHOST         if ($isLap) { return 0 }
::PSHOST         $free = @(& $sbFreeIrqCores)
::PSHOST         $owned = @{}
::PSHOST         $rk = $lm.OpenSubKey($bRoot, $false)
::PSHOST         if ($rk) {
::PSHOST             try {
::PSHOST                 foreach ($sn in $rk.GetSubKeyNames()) {
::PSHOST                     $ek = $rk.OpenSubKey($sn, $false)
::PSHOST                     if ($ek) { try { $id = [string]$ek.GetValue('InstanceId', ''); if ($id) { $owned[$id.ToUpperInvariant()] = $sn } } finally { $ek.Dispose() } }
::PSHOST                 }
::PSHOST             } finally { $rk.Dispose() }
::PSHOST         }
::PSHOST         if (-not $free.Count) { return 0 }
::PSHOST         $mouseCpu = $free[0].Lp
::PSHOST         $nicCpu = $null
::PSHOST         if ($free.Count -gt 1) { $nicCpu = $free[-1].Lp }
::PSHOST         $targets = @()
::PSHOST         $seenInst = @{}
::PSHOST         foreach ($m in @(Get-PnpDevice -Class Mouse -Status OK -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -like 'HID\*' })) {
::PSHOST             $cur = $m.InstanceId
::PSHOST             for ($hop = 0; $hop -lt 8 -and $cur -and $cur -notlike 'PCI\*'; $hop++) {
::PSHOST                 $cur = [string](Get-PnpDeviceProperty -InstanceId $cur -KeyName 'DEVPKEY_Device_Parent' -ErrorAction SilentlyContinue).Data
::PSHOST             }
::PSHOST             if ($cur -like 'PCI\*' -and -not $seenInst.ContainsKey($cur.ToUpperInvariant())) {
::PSHOST                 $pk = $lm.OpenSubKey('SYSTEM\CurrentControlSet\Enum\' + $cur, $false)
::PSHOST                 $isUsb = $false
::PSHOST                 if ($pk) { try { $isUsb = ([string]$pk.GetValue('Service') -match '^(USBXHCI|USBEHCI|USBOHCI|USBUHCI)$') -or ([string]$pk.GetValue('ClassGUID') -ieq '{36fc9e60-c465-11cf-8056-444553540000}') } finally { $pk.Dispose() } }
::PSHOST                 if ($isUsb) { $seenInst[$cur.ToUpperInvariant()] = $true; $targets += [pscustomobject]@{ Id = $cur; Cpu = $mouseCpu } }
::PSHOST             }
::PSHOST         }
::PSHOST         $rssMap = @{}; foreach ($r in @(Get-NetAdapterRss -Name '*' -ErrorAction SilentlyContinue)) { $rssMap[$r.Name] = $r }
::PSHOST         foreach ($na in @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Up' -and $_.PnPDeviceID -like 'PCI\*' })) {
::PSHOST             $r = $rssMap[$na.Name]
::PSHOST             $knownSingle = ($null -ne $r -and ($r.Enabled -eq $false -or ($r.Enabled -eq $true -and $r.NumberOfReceiveQueues -eq 1)))
::PSHOST             if ($null -ne $nicCpu -and $knownSingle -and -not $seenInst.ContainsKey($na.PnPDeviceID.ToUpperInvariant())) {
::PSHOST                 $seenInst[$na.PnPDeviceID.ToUpperInvariant()] = $true
::PSHOST                 $targets += [pscustomobject]@{ Id = $na.PnPDeviceID; Cpu = $nicCpu }
::PSHOST             }
::PSHOST         }
::PSHOST         foreach ($t in $targets) {
::PSHOST             $imSub = 'SYSTEM\CurrentControlSet\Enum\' + $t.Id + '\Device Parameters\Interrupt Management'
::PSHOST             $imk = $lm.OpenSubKey($imSub, $false)
::PSHOST             if (-not $imk) { continue }
::PSHOST             $imk.Dispose()
::PSHOST             $apSub = $imSub + '\Affinity Policy'
::PSHOST             $idUp = $t.Id.ToUpperInvariant()
::PSHOST             if ($owned.ContainsKey($idUp)) { continue }
::PSHOST             $ap = $lm.OpenSubKey($apSub,$false)
::PSHOST             $kEx = [int]($null -ne $ap)
::PSHOST             if ($ap) {
::PSHOST                 try {
::PSHOST                     $names = $ap.GetValueNames()
::PSHOST                     if ($names -contains 'DevicePolicy' -or $names -contains 'AssignmentSetOverride') { continue }
::PSHOST                 } finally { $ap.Dispose() }
::PSHOST             }
::PSHOST             $sn = ($t.Id -replace '[^A-Za-z0-9_-]', '_')
::PSHOST             $prev = $lm.OpenSubKey($bRoot + '\' + $sn,$false)
::PSHOST             if ($prev) { $whole = $prev.GetValue('InstanceId'); $prev.Dispose(); if ($whole) { continue }; $lm.DeleteSubKeyTree($bRoot + '\' + $sn, $false) }
::PSHOST             $ek = $lm.CreateSubKey($bRoot + '\' + $sn)
::PSHOST             try {
::PSHOST                 $ek.SetValue('KeyExisted',$kEx,[Microsoft.Win32.RegistryValueKind]::DWord)
::PSHOST                 $ek.SetValue('AppliedCpu',[int]$t.Cpu,[Microsoft.Win32.RegistryValueKind]::DWord)
::PSHOST                 $ek.SetValue('InstanceId',$t.Id,[Microsoft.Win32.RegistryValueKind]::String)
::PSHOST                 $ek.Flush()
::PSHOST             } finally { $ek.Dispose() }
::PSHOST             $owned[$idUp] = $sn
::PSHOST             $ak = $lm.CreateSubKey($apSub)
::PSHOST             try {
::PSHOST                 $ak.SetValue('AssignmentSetOverride', [BitConverter]::GetBytes(([uint64]1 -shl [int]$t.Cpu)), [Microsoft.Win32.RegistryValueKind]::Binary)
::PSHOST                 $ak.SetValue('DevicePolicy', 4, [Microsoft.Win32.RegistryValueKind]::DWord)
::PSHOST                 if ($ak.GetValue('DevicePolicy') -ne 4 -or [BitConverter]::ToUInt64($ak.GetValue('AssignmentSetOverride'),0) -ne ([uint64]1 -shl [int]$t.Cpu)) { throw 'Relecture IRQ incorrecte' }
::PSHOST             } finally { $ak.Dispose() }
::PSHOST         }
::PSHOST         return 0
::PSHOST     } catch { return 1 }
::PSHOST }
::PSHOST $sbUsbPower = {
::PSHOST     param($arg1, $usage)
::PSHOST     $ErrorActionPreference = 'SilentlyContinue'
::PSHOST     $want = ($arg1 -eq '1')
::PSHOST     $lm = [Microsoft.Win32.Registry]::LocalMachine
::PSHOST     $bRoot = 'SOFTWARE\WindowsOptimizer\HidUsbPower'
::PSHOST     $hidVals = @('EnhancedPowerManagementEnabled','AllowIdleIrpInD3','DeviceSelectiveSuspended')
::PSHOST     $biosModel = ''
::PSHOST     $bk = $lm.OpenSubKey('HARDWARE\DESCRIPTION\System\BIOS', $false)
::PSHOST     if ($bk) { try { $biosModel = ([string]$bk.GetValue('SystemProductName') + ' ' + [string]$bk.GetValue('SystemManufacturer')) } finally { $bk.Dispose() } }
::PSHOST     $isVm = ($biosModel -match 'Virtual|VMware|VirtualBox|KVM|QEMU|Xen|Parallels|Bochs|Hyper-V')
::PSHOST     $isLap = $false
::PSHOST     $akLap = $lm.OpenSubKey('SYSTEM\CurrentControlSet\Enum\ACPI\PNP0C0A', $false)
::PSHOST     if ($akLap) { $isLap = $true; $akLap.Dispose() }
::PSHOST     if (-not $isLap) {
::PSHOST         $enc = Get-CimInstance Win32_SystemEnclosure -Property ChassisTypes -ErrorAction SilentlyContinue
::PSHOST         if ($enc -and $enc.ChassisTypes) { foreach ($t in $enc.ChassisTypes) { if (@(8,9,10,11,14,30,31,32) -contains $t) { $isLap = $true; break } } }
::PSHOST     }
::PSHOST     $desktopGaming = ($usage -eq '0') -and (-not $isVm) -and (-not $isLap)
::PSHOST     $ko = 0
::PSHOST     $hidUsb = @(Get-PnpDevice -Class HIDClass,Mouse,Keyboard -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -like 'USB\VID_*' -or $_.InstanceId -like 'HID\VID_*' } | ForEach-Object { $_.InstanceId } | Sort-Object -Unique)
::PSHOST     $usb = @((Get-PnpDevice -Class USB -ErrorAction SilentlyContinue).InstanceId | Where-Object { $_ -notin $hidUsb })
::PSHOST     $filter = if ($want) { 'Enable=false' } else { 'Enable=true' }
::PSHOST     Get-CimInstance -ClassName MSPower_DeviceEnable -Namespace root\wmi -Filter $filter -ErrorAction SilentlyContinue | Where-Object { ($_.InstanceName -replace '_\d+$', '') -in $usb } | Set-CimInstance -Property @{Enable = $want} -ErrorAction SilentlyContinue
::PSHOST     if ((-not $want) -and $desktopGaming) {
::PSHOST         foreach ($inst in $hidUsb) {
::PSHOST             $dpSub = 'SYSTEM\CurrentControlSet\Enum\' + $inst + '\Device Parameters'
::PSHOST             $dp = $lm.OpenSubKey($dpSub, $true)
::PSHOST             if (-not $dp) { continue }
::PSHOST             try {
::PSHOST                 $vNames = @($dp.GetValueNames())
::PSHOST                 $hasAny = $false
::PSHOST                 foreach ($vn in $hidVals) { if ($vNames -contains $vn) { $hasAny = $true; break } }
::PSHOST                 if (-not $hasAny) { continue }
::PSHOST                 $sn = ($inst -replace '[^A-Za-z0-9_-]', '_')
::PSHOST                 $ekR = $lm.OpenSubKey($bRoot + '\' + $sn, $false)
::PSHOST                 if ($ekR -and -not $ekR.GetValue('InstanceId')) { $ekR.Dispose(); $ekR = $null; $lm.DeleteSubKeyTree($bRoot + '\' + $sn, $false) }
::PSHOST                 if ($ekR) { $complete = $ekR.GetValue('InstanceId') -eq $inst; $ekR.Dispose(); if (!$complete) { $ko++ }; continue } else {
::PSHOST                     $ekW = $lm.CreateSubKey($bRoot + '\' + $sn)
::PSHOST                     if (!$ekW) { throw 'Capture HID impossible' } else {
::PSHOST                         try {
::PSHOST                             foreach ($vn in $hidVals) {
::PSHOST                                 $pr = $vNames -contains $vn
::PSHOST                                 $ekW.SetValue($vn + '_Present', $(if ($pr) { 1 } else { 0 }), [Microsoft.Win32.RegistryValueKind]::DWord)
::PSHOST                                 if ($pr -and $dp.GetValueKind($vn) -ne "DWord") { throw "Type HID inattendu" }
::PSHOST                                 if ($pr) {
::PSHOST                                     $kd = $dp.GetValueKind($vn)
::PSHOST                                     $vl = $dp.GetValue($vn, $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
::PSHOST                                     $ekW.SetValue($vn + '_Kind', [string]$kd, [Microsoft.Win32.RegistryValueKind]::String)
::PSHOST                                     $ekW.SetValue($vn + '_Value', $vl, $kd)
::PSHOST                                 }
::PSHOST                             }
::PSHOST                             $ekW.SetValue('InstanceId', $inst, [Microsoft.Win32.RegistryValueKind]::String)
::PSHOST                             $ekW.Flush()
::PSHOST                         } finally { $ekW.Dispose() }
::PSHOST                     }
::PSHOST                 }
::PSHOST                 foreach ($vn in $hidVals) {
::PSHOST                     $dp.SetValue($vn, 0, [Microsoft.Win32.RegistryValueKind]::DWord)
::PSHOST                     if ($dp.GetValue($vn) -ne 0 -or $dp.GetValueKind($vn) -ne 'DWord') { throw 'Relecture HID incorrecte' }
::PSHOST                 }
::PSHOST             } catch { $ko++ } finally { $dp.Dispose() }
::PSHOST         }
::PSHOST     } else {
::PSHOST         $rk = $lm.OpenSubKey($bRoot, $false)
::PSHOST         if ($rk) {
::PSHOST             $subs = @(); try { $subs = @($rk.GetSubKeyNames()) } finally { $rk.Dispose() }
::PSHOST             $ko = 0
::PSHOST             foreach ($sn in $subs) {
::PSHOST                 try {
::PSHOST                     $ek = $lm.OpenSubKey($bRoot + '\' + $sn, $false)
::PSHOST                     if (-not $ek) { continue }
::PSHOST                     $inst = ''; $saved = @{}
::PSHOST                     try {
::PSHOST                         $inst = [string]$ek.GetValue('InstanceId', '')
::PSHOST                         foreach ($vn in $hidVals) {
::PSHOST                             $saved[$vn] = @{ Present = [int]$ek.GetValue($vn + '_Present', -1); Kind = [string]$ek.GetValue($vn + '_Kind', ''); Value = $ek.GetValue($vn + '_Value', $null) }
::PSHOST                         }
::PSHOST                     } finally { $ek.Dispose() }
::PSHOST                     if (-not $inst) { $lm.DeleteSubKeyTree($bRoot + '\' + $sn, $false); continue }
::PSHOST                     $dp = $lm.OpenSubKey('SYSTEM\CurrentControlSet\Enum\' + $inst + '\Device Parameters', $true)
::PSHOST                     if (!$dp) { throw 'Peripherique absent' }
::PSHOST                     try {
::PSHOST                         foreach ($vn in $hidVals) {
::PSHOST                             $st = $saved[$vn]
::PSHOST                             $value = $dp.GetValue($vn,$null)
::PSHOST                             if ($st.Present -notin 0,1 -or (!$st.Present -and $null -ne $st.Value) -or ($st.Present -and ($st.Kind -ne 'DWord' -or $null -eq $st.Value))) { throw 'Capture HID incomplete' }
::PSHOST                             if ($null -ne $value -and $dp.GetValueKind($vn) -ne 'DWord') { throw 'Type HID modifie' }
::PSHOST                             if ($value -ne 0 -and $value -ne $st.Value) { throw 'Parametre HID modifie' }
::PSHOST                         }
::PSHOST                         foreach ($vn in $hidVals) {
::PSHOST                             $st = $saved[$vn]
::PSHOST                             if ($st.Present) { $dp.SetValue($vn,$st.Value,[Microsoft.Win32.RegistryValueKind]::DWord) }
::PSHOST                             else { $dp.DeleteValue($vn,$false) }
::PSHOST                             if ($dp.GetValue($vn,$null) -ne $st.Value -or ($st.Present -and $dp.GetValueKind($vn) -ne 'DWord')) { throw 'Relecture HID incorrecte' }
::PSHOST                         }
::PSHOST                     } finally { $dp.Dispose() }
::PSHOST                     $lm.DeleteSubKeyTree($bRoot + '\' + $sn, $false)
::PSHOST                 } catch { $ko++ }
::PSHOST             }
::PSHOST             $rchk = $lm.OpenSubKey($bRoot, $false)
::PSHOST             $rem = if ($rchk) { try { $rchk.SubKeyCount } finally { $rchk.Dispose() } } else { 0 }
::PSHOST             if ($ko -eq 0 -and $rem -eq 0) { $lm.DeleteSubKeyTree($bRoot, $false) }
::PSHOST         }
::PSHOST     }
::PSHOST     return [int]($ko -gt 0)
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
::PSHOST $sbCompte = {
::PSHOST     param($old)
::PSHOST     $hkcu = [Microsoft.Win32.Registry]::CurrentUser; $bcdNames = 'disabledynamictick','useplatformclock','useplatformtick','tscsyncpolicy','hypervisorlaunchtype'
::PSHOST     $whole = 'Software\Microsoft\OneDrive','Software\Microsoft\OneDrive\Accounts','Software\Microsoft\SkyDrive','Software\Classes\OneDrive'
::PSHOST     $now = @{ Sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value; Valeurs = @{}; Entieres = @{}; Demarrage = @{} }
::PSHOST     $text = [IO.File]::ReadAllText($env:WINOPT_SELF_BACKUP_SOURCE); $ids = @{}
::PSHOST     foreach ($n in 'WindowsOptimizer\DirectX|DirectXUserGlobalSettings','Policies\Google\Chrome\Recommended|NetworkPredictionOptions') { $ids["Software\$n"] = 1 }
::PSHOST     foreach ($m in [regex]::Matches($text, '(?i)HKCU(?::?\\|\|)([a-z][^"''|\r\n]*?)(?:" /v (?:"(?<n>[^"\r\n]+)"|(?<n>[^\s"]+))|" /ve\b|["''] ["''](?<n>[^"''\r\n]+)["'']|\|(?<n>[^|''\r\n]+)\|)')) {
::PSHOST         $id = $m.Groups[1].Value.TrimEnd('\') + '|' + $m.Groups['n'].Value
::PSHOST         if ($id -notmatch '%') { $ids[$id] = 1; continue }
::PSHOST         if ($id -notmatch '%%~?([A-Z])') { continue }
::PSHOST         $token = $Matches[0]; $open = 'for %%' + $Matches[1] + ' in ('; $from = $text.LastIndexOf($open, $m.Index, [StringComparison]::OrdinalIgnoreCase)
::PSHOST         if ($from -lt 0) { continue }
::PSHOST         $from += $open.Length
::PSHOST         foreach ($v in [regex]::Matches($text.Substring($from, $text.IndexOf(')', $from) - $from), '"[^"]+"|\S+')) { $ids[$id.Replace($token, $v.Value.Trim('"'))] = 1 }
::PSHOST     }
::PSHOST     if ($old) {
::PSHOST         if ($old.Sid -ne $now.Sid) { return }
::PSHOST         foreach ($t in 'Valeurs','Entieres','Demarrage') { $h = @{}; foreach ($k in $old.$t.Keys) { $h[$k] = $old.$t[$k] }; $old.$t = $h }
::PSHOST         $ids = $old.Valeurs
::PSHOST     }
::PSHOST     $read = { param($key, $n) if ($key -and $key.GetValueNames() -contains $n) { ,@([string]$key.GetValueKind($n), $key.GetValue($n, $null, 'DoNotExpandEnvironmentNames')) } }
::PSHOST     foreach ($id in @($ids.Keys)) {
::PSHOST         $path, $n = $id.Split([char[]]'|', 2)
::PSHOST         try { $key = $hkcu.OpenSubKey($path); $v = & $read $key $n; $now.Valeurs[$id] = if ($v) { $v } else { 'absente' }; if ($key) { $key.Dispose() } } catch {}
::PSHOST     }
::PSHOST     foreach ($path in $whole) {
::PSHOST         $key = $hkcu.OpenSubKey($path); if (-not $key) { continue }
::PSHOST         foreach ($n in $key.GetValueNames()) { $now.Entieres["$path|$n"] = & $read $key $n }
::PSHOST         $now.Entieres[$path] = 1; $key.Dispose()
::PSHOST     }
::PSHOST     $bcd = (& bcdedit.exe /enum '{current}' 2>$null) -join "`n"
::PSHOST     $now.BcdRead = ($LASTEXITCODE -eq 0 -and -not [string]::IsNullOrWhiteSpace($bcd))
::PSHOST     foreach ($n in $bcdNames) { if ($bcd -match "(?m)^$n\s+(\S+)") { $now.Demarrage[$n] = $Matches[1] } }
::PSHOST     if (-not $old) { return $now }
::PSHOST     if ($now.BcdRead -and $old.BcdRead -eq $true) {
::PSHOST         foreach ($n in $bcdNames) {
::PSHOST             if ($old.Demarrage[$n] -eq $now.Demarrage[$n]) { continue }
::PSHOST             if ($old.Demarrage[$n]) { & bcdedit.exe /set '{current}' $n $old.Demarrage[$n] *> $null } else { & bcdedit.exe /deletevalue '{current}' $n *> $null }
::PSHOST         }
::PSHOST     }
::PSHOST     $back = @{}; foreach ($id in $old.Valeurs.Keys) { if ($now.Valeurs.ContainsKey($id)) { $back[$id] = $old.Valeurs[$id] } }
::PSHOST     foreach ($id in $old.Entieres.Keys) { $path = $id.Split('|')[0]; if ($id -ne $path -and -not $now.Entieres[$path]) { $back[$id] = $old.Entieres[$id] } }
::PSHOST     foreach ($id in $back.Keys) {
::PSHOST         $a, $b = foreach ($v in $back[$id], $now.Valeurs[$id]) { if ($v -and $v -isnot [string]) { ,$v } else { ,$null } }; $path, $n = $id.Split([char[]]'|', 2)
::PSHOST         if ((-not $a -and -not $b) -or ($a -and $b -and $a[0] -eq $b[0] -and (@($a[1]) -join "`n") -ceq (@($b[1]) -join "`n"))) { continue }
::PSHOST         try {
::PSHOST             if ($a) {
::PSHOST                 $data = $a[1]; if ($a[0] -eq 'MultiString') { $data = [string[]]@($data) } elseif ($a[0] -in 'Binary','None') { $data = [byte[]]@($data) }
::PSHOST                 $key = $hkcu.CreateSubKey($path); $key.SetValue($n, $data, [Microsoft.Win32.RegistryValueKind]$a[0])
::PSHOST             } else { $key = $hkcu.OpenSubKey($path, $true); if ($key) { $key.DeleteValue($n, $false) } }
::PSHOST             if ($key) { $key.Dispose() }
::PSHOST         } catch {}
::PSHOST     }
::PSHOST }
::PSHOST 
::PSHOST function Read-AccountSnapshot($point) {
::PSHOST     try {
::PSHOST         $file = Join-Path $env:WINOPT_BACKUP_DIR "Retour-$($point.SequenceNumber).xml"
::PSHOST         $data = Import-Clixml -LiteralPath $file -ErrorAction Stop
::PSHOST         if ($data -isnot [hashtable] -or $data.Sid -ne [Security.Principal.WindowsIdentity]::GetCurrent().User.Value) { return }
::PSHOST         if ($data.ContainsKey('PointTime') -and $data.PointTime -ne [string]$point.CreationTime) { return }
::PSHOST         foreach ($key in 'Valeurs','Entieres','Demarrage') { if ($data[$key] -isnot [hashtable]) { return } }
::PSHOST         if ($data.Valeurs.Count) { return $data }
::PSHOST     } catch {}
::PSHOST }
::PSHOST $sbPoint = {
::PSHOST     param($drive, $reuse, $compte)
::PSHOST     $ProgressPreference = 'SilentlyContinue'; $ErrorActionPreference = 'Stop'
::PSHOST     $key = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore'; $name = 'SystemRestorePointCreationFrequency'
::PSHOST     try {
::PSHOST         Enable-ComputerRestore -Drive ($drive + '\')
::PSHOST         if ($reuse -and @(Get-ComputerRestorePoint | Where-Object { $_.Description -match '^(WindowsOptimizer|Optimizations)_' -and [Management.ManagementDateTimeConverter]::ToDateTime($_.CreationTime) -gt (Get-Date).AddDays(-1) }).Count) { return 3 }
::PSHOST         $avant = try { & ([scriptblock]::Create($compte)) } catch { $null }
::PSHOST         $old = (Get-ItemProperty -LiteralPath $key).$name
::PSHOST         New-ItemProperty -LiteralPath $key -Name $name -PropertyType DWord -Value 0 -Force | Out-Null
::PSHOST         try {
::PSHOST             $last = [int]@(Get-ComputerRestorePoint | Sort-Object SequenceNumber)[-1].SequenceNumber
::PSHOST             $label = 'WindowsOptimizer_' + (Get-Date -Format 'yyyy-MM-dd_HH-mm-ss')
::PSHOST             Checkpoint-Computer -Description $label -RestorePointType MODIFY_SETTINGS -WarningAction SilentlyContinue
::PSHOST             $point = Get-ComputerRestorePoint -ErrorAction Stop | Where-Object { $_.Description -eq $label -and $_.SequenceNumber -gt $last } | Sort-Object SequenceNumber | Select-Object -Last 1
::PSHOST             if (-not $point) { return 1 }
::PSHOST             if (-not $avant) { return 4 }
::PSHOST             try {
::PSHOST                 [void][IO.Directory]::CreateDirectory($env:WINOPT_BACKUP_DIR)
::PSHOST                 $avant.PointTime = [string]$point.CreationTime
::PSHOST                 $file = Join-Path $env:WINOPT_BACKUP_DIR "Retour-$($point.SequenceNumber).xml"
::PSHOST                 $tmp = Join-Path $env:WINOPT_BACKUP_DIR ([IO.Path]::GetRandomFileName())
::PSHOST                 try {
::PSHOST                     Export-Clixml -InputObject $avant -LiteralPath $tmp -Depth 4 -ErrorAction Stop
::PSHOST                     $copy = Import-Clixml -LiteralPath $tmp -ErrorAction Stop
::PSHOST                     if (-not $copy.Sid -or $copy.Sid -ne $avant.Sid -or $copy.PointTime -ne $avant.PointTime) { return 4 }
::PSHOST                     [IO.File]::Move($tmp, $file)
::PSHOST                 } finally { if ([IO.File]::Exists($tmp)) { [IO.File]::Delete($tmp) } }
::PSHOST             } catch { return 4 }
::PSHOST         } finally { if ($null -ne $old) { Set-ItemProperty -LiteralPath $key -Name $name -Value $old } else { Remove-ItemProperty -LiteralPath $key -Name $name } }
::PSHOST         return 0
::PSHOST     } catch { return 1 }
::PSHOST }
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
::PSHOST function Test-PeFile([string]$path) {
::PSHOST     $b = [IO.File]::ReadAllBytes($path)
::PSHOST     if ($b.Length -lt 10000 -or $b[0] -ne 77 -or $b[1] -ne 90) { return 1 }
::PSHOST     $o = [BitConverter]::ToInt32($b, 60)
::PSHOST     if ($o -lt 64 -or $o + 24 -gt $b.Length -or [BitConverter]::ToUInt32($b, $o) -ne 17744) { return 1 }
::PSHOST     $s = $o + 24 + [BitConverter]::ToUInt16($b, $o + 20)
::PSHOST     $count = [BitConverter]::ToUInt16($b, $o + 6)
::PSHOST     if (-not $count -or $s + 40 * $count -gt $b.Length) { return 1 }
::PSHOST     for ($i = $count; $i -gt 0; $i--) {
::PSHOST         if ([long][BitConverter]::ToUInt32($b, $s + 16) + [BitConverter]::ToUInt32($b, $s + 20) -gt $b.Length) { return 1 }
::PSHOST         $s += 40
::PSHOST     }
::PSHOST     return 0
::PSHOST }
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
::PSHOST $sbCleanAio = {
::PSHOST     param($workDir, $selfSrc)
::PSHOST     $ErrorActionPreference = 'SilentlyContinue'
::PSHOST     try {
::PSHOST         $boot = (Get-CimInstance Win32_OperatingSystem -Property LastBootUpTime -ErrorAction Stop).LastBootUpTime
::PSHOST     } catch { $boot = (Get-Date).AddDays(-1) }
::PSHOST     $now = Get-Date
::PSHOST     $limit = $now.AddDays(-1); if ($boot -lt $limit) { $limit = $boot }
::PSHOST     $week = $now.AddDays(-7)
::PSHOST     $month = $now.AddDays(-30)
::PSHOST     $st = @{ Freed = [long]0 }
::PSHOST     $keep = @($selfSrc, $workDir) | Where-Object { $_ } | ForEach-Object { [IO.Path]::GetFullPath($_) }
::PSHOST     $sweep = {
::PSHOST         param($folder, $before, $mask, $rmEmpty)
::PSHOST         if (-not $folder -or -not [IO.Directory]::Exists($folder)) { return }
::PSHOST         try { $items = (New-Object IO.DirectoryInfo $folder).GetFileSystemInfos() } catch { return }
::PSHOST         foreach ($item in $items) {
::PSHOST             $p = $item.FullName
::PSHOST             if ($item.Name -like 'WinOpt_Runtimes_*' -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) { continue }
::PSHOST             $protected = $false
::PSHOST             foreach ($k in $keep) { if ($k -eq $p -or $k.StartsWith($p + '\', [StringComparison]::OrdinalIgnoreCase)) { $protected = $true; break } }
::PSHOST             if ($protected) { continue }
::PSHOST             if ($item -is [IO.DirectoryInfo]) {
::PSHOST                 & $sweep $p $before $mask $rmEmpty
::PSHOST                 if ($rmEmpty) { try { if ($item.CreationTime -lt $before -and -not $item.GetFileSystemInfos().Count) { $item.Delete() } } catch {} }
::PSHOST             } elseif ($item.CreationTime -lt $before -and $item.LastWriteTime -lt $before) {
::PSHOST                 if ($mask -and ($item.Name -notlike $mask)) { continue }
::PSHOST                 $sz = $item.Length
::PSHOST                 try { $item.Delete(); $st.Freed += $sz } catch {}
::PSHOST             }
::PSHOST         }
::PSHOST     }
::PSHOST     $win = $env:SystemRoot; $la = $env:LOCALAPPDATA; $pd = $env:ProgramData
::PSHOST     foreach ($d in @($env:TEMP, ($win + '\Temp'), ($pd + '\WindowsOptimizer\tmp') | Select-Object -Unique)) { & $sweep $d $limit $null $true }
::PSHOST     & $sweep ($win + '\Servicing\LC') $limit '*.tmp' $false
::PSHOST     foreach ($d in ($win + '\Minidump'), ($win + '\LiveKernelReports'), ($win + '\System32\Sysdata'), ($la + '\CrashDumps')) { & $sweep $d $month $null $false }
::PSHOST     try { foreach ($f in (New-Object IO.DirectoryInfo $win).GetFiles('*.dmp')) { if ($f.CreationTime -lt $month -and $f.LastWriteTime -lt $month) { $sz = $f.Length; try { $f.Delete(); $st.Freed += $sz } catch {} } } } catch {}
::PSHOST     foreach ($r in ($pd + '\Microsoft\Windows\WER'), ($la + '\Microsoft\Windows\WER')) {
::PSHOST         foreach ($sub in 'ReportArchive','ReportQueue') { & $sweep (Join-Path $r $sub) $month $null $true }
::PSHOST         & $sweep (Join-Path $r 'Temp') $limit $null $true
::PSHOST     }
::PSHOST     foreach ($d in ($win + '\Logs\CBS'), ($win + '\Logs\DISM')) { & $sweep $d $limit '*.cab' $false; & $sweep $d $limit '*.log' $false }
::PSHOST     foreach ($d in ($win + '\Logs'), ($win + '\System32\LogFiles'), ($win + '\Panther')) { & $sweep $d $limit '*.log' $false }
::PSHOST     & $sweep ($win + '\System32\winevt\Logs') $limit 'Archive-*.evtx' $false
::PSHOST     & $sweep ($win + '\System32\config\systemprofile\AppData\Local') $limit '*.tmp' $false
::PSHOST     & $sweep ($win + '\System32\config\systemprofile\AppData\Local\Microsoft\Windows\INetCache') $limit $null $true
::PSHOST     & $sweep ($win + '\System32\config\systemprofile\AppData\LocalLow') $limit '*.tmp' $false
::PSHOST     foreach ($d in @(Get-ChildItem -LiteralPath (Join-Path $la 'Packages') -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -notmatch 'Edge|WebView|Microsoft\.Windows' })) {
::PSHOST         foreach ($sub in 'AC\INetCache','AC\Temp','LocalState\Cache') { & $sweep (Join-Path $d.FullName $sub) $limit $null $true }
::PSHOST     }
::PSHOST     foreach ($pat in 'MicrosoftWindows.Client.CBS_*','MicrosoftWindows.Client.WebExperience_*','Microsoft.Windows.Copilot_*') {
::PSHOST         foreach ($d in @(Get-ChildItem -Path (Join-Path $la ('Packages\' + $pat)) -Directory -ErrorAction SilentlyContinue)) {
::PSHOST             foreach ($sub in 'AC\INetCache','LocalCache') { & $sweep (Join-Path $d.FullName $sub) $limit $null $true }
::PSHOST         }
::PSHOST     }
::PSHOST     foreach ($d in @(Get-ChildItem -Path (Join-Path $la 'Packages\Microsoft.Windows.AI.Explorer_*') -Directory -ErrorAction SilentlyContinue)) { & $sweep (Join-Path $d.FullName 'AC\Temp') $limit $null $true }
::PSHOST     & $sweep ($la + '\Microsoft\Windows\Notifications') $limit '*.log' $false
::PSHOST     & $sweep ($la + '\Microsoft\OneDrive\logs') $limit $null $true
::PSHOST     & $sweep ($la + '\Microsoft\OneDrive\setup\logs') $limit $null $true
::PSHOST     & $sweep ($la + '\Microsoft\OneDrive') $limit '*.tmp' $false
::PSHOST     & $sweep ($pd + '\Microsoft\Windows Defender\Support') $limit '*.log' $false
::PSHOST     & $sweep ($pd + '\Microsoft\Windows Defender\Support') $limit '*.cab' $false
::PSHOST     & $sweep ($pd + '\Microsoft\Windows Defender\Support') $limit '*.tmp' $false
::PSHOST     & $sweep ($pd + '\Microsoft\Windows Defender\Scans') $limit '*.tmp' $false
::PSHOST     & $sweep ($la + '\Microsoft\TerminalServerClient\Cache') $limit $null $false
::PSHOST     & $sweep ($la + '\Microsoft\Office') $limit '*.tmp' $false
::PSHOST     if (-not (Test-Path -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired')) {
::PSHOST         & $sweep ($win + '\SoftwareDistribution\Download') $week $null $true
::PSHOST     }
::PSHOST     try { $st.Freed += [long](Get-DeliveryOptimizationPerfSnap -ErrorAction Stop).CacheSizeBytes; Delete-DeliveryOptimizationCache -Force -ErrorAction Stop } catch {}
::PSHOST     $mb = [int]($st.Freed / 1MB)
::PSHOST     $txt = if ($mb -ge 1024) { ('{0:N1} Go' -f ($st.Freed / 1GB)) } elseif ($mb -gt 1) { [string]$mb + ' Mo' } else { '-' }
::PSHOST     $winOld = if ([IO.Directory]::Exists($env:SystemDrive + '\Windows.old')) { '1' } else { '0' }
::PSHOST     [IO.File]::WriteAllText((Join-Path $workDir 'clean.txt'), ([string]$mb + '|' + $txt + '|' + $winOld), [Text.Encoding]::ASCII)
::PSHOST     return 0
::PSHOST }
::PSHOST $sbCleanMgr = {
::PSHOST     $root = 'SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches'
::PSHOST     $names = 'Active Setup Temp Folders','BranchCache','Content Indexer Cleaner','Delivery Optimization Files','Device Driver Packages','Diagnostic Data Viewer database files','Downloaded Program Files','GameNewsFiles','GameStatisticsFiles','GameUpdateFiles','Language Pack','Offline Pages Files','Old ChkDsk Files','RetailDemo Offline Content','Service Pack Cleanup','Setup Log Files','Temporary Files','Temporary Setup Files','Temporary Sync Files','Thumbnail Cache','Upgrade Discarded Files','Windows Defender','Windows Upgrade Log Files'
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
::PSHOST         'HOSTS_COPILOT' {
::PSHOST             if ($jobs.ContainsKey('HOSTS_BLOCK') -and -not $shared.HostsEvent.Wait(60000)) { return 1 }
::PSHOST             return (& $sbHosts $v['HOSTS'] $env:WINOPT_BACKUP_DIR $true 'Copilot')
::PSHOST         }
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
::PSHOST         'IRQ_AFFINITY' { return (& $sbIrqAffinity $v['ARG1']) }
::PSHOST         'SELF_BACKUP' { return (& $sbBackup $env:WINOPT_BACKUP_DIR $env:WINOPT_SELF_BACKUP_SOURCE) }
::PSHOST         'WAIT_PID' {
::PSHOST             try {
::PSHOST                 $p = Get-Process -Id ([int]$v['AIO_RUNTIME_PID']) -ErrorAction SilentlyContinue
::PSHOST                 if ($p) { $p.WaitForExit() }
::PSHOST                 return 0
::PSHOST             } catch { return 1 }
::PSHOST         }
::PSHOST         'NIC_PROFILE' {
::PSHOST             $env:WINOPT_NIC_POWER = $v['WINOPT_NIC_POWER']
::PSHOST             $env:WINOPT_NIC_USAGE = $v['WINOPT_NIC_USAGE']
::PSHOST             $rc = & (Get-Block 'NICPS' 'exit 0') ($sbFreeIrqCores.ToString())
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
::PSHOST         'USB_POWER' { return (& $sbUsbPower $v['ARG1'] $v['PROFIL_USAGE']) }
::PSHOST         'STR_COPY_VERIFY' {
::PSHOST             try {
::PSHOST                 $src = Join-Path $env:WINOPT_SOURCE_DIR 'Tools\Timer & Interrupt\SetTimerResolution.exe'
::PSHOST                 $dst = $v['STR_TMP']
::PSHOST                 if (-not [IO.File]::Exists($src)) { return 1 }
::PSHOST                 Copy-Item -LiteralPath $src -Destination $dst -Force
::PSHOST                 return (Test-PeFile $dst)
::PSHOST             } catch { return 1 }
::PSHOST         }
::PSHOST         'STR_VALIDATE' {
::PSHOST             try {
::PSHOST                 return (Test-PeFile $v['STR_TMP'])
::PSHOST             } catch { return 1 }
::PSHOST         }
::PSHOST         'NPI_VALIDATE' {
::PSHOST             try {
::PSHOST                 $p = $v['ARG1']
::PSHOST                 if (-not $p -or -not [IO.File]::Exists($p)) { return 1 }
::PSHOST                 if ((Test-PeFile $p) -ne 0) { return 1 }
::PSHOST                 if ((Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash -ine '8B9F830BD8D68EDE4D54E5959DA33CACFD8A2A475ED348F21A0A2E319E3AC806') { return 1 }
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
::PSHOST             $prev = $env:WINOPT_HISTORY_MODE, $env:PROFIL_USAGE, $env:AIO_PREFS, $env:DESACTIVER_ANIMATIONS
::PSHOST             $env:WINOPT_HISTORY_MODE = $v['ARG1']; $env:PROFIL_USAGE = $v['PROFIL_USAGE']; $env:AIO_PREFS = $v['AIO_PREFS']; $env:DESACTIVER_ANIMATIONS = $v['DESACTIVER_ANIMATIONS']
::PSHOST             try { return (Invoke-History) }
::PSHOST             catch { return 1 } finally { $env:WINOPT_HISTORY_MODE, $env:PROFIL_USAGE, $env:AIO_PREFS, $env:DESACTIVER_ANIMATIONS = $prev }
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
::PSHOST         'GAME_PREFS' {
::PSHOST             $prev = $env:PROFIL_USAGE, $env:PROFIL_POWER
::PSHOST             $env:WINOPT_PREFS = $v['ARG1']; $env:PROFIL_USAGE = $v['PROFIL_USAGE']; $env:PROFIL_POWER = $v['ARG2']
::PSHOST             try { return [int][bool](& ([scriptblock]::Create((Get-Payload 'PREFPS')))) } catch { return 1 } finally { $env:WINOPT_PREFS = $null; $env:PROFIL_USAGE, $env:PROFIL_POWER = $prev }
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
::PSHOST         'AIO_POINT' { return (& $sbPoint $env:SystemDrive $true $sbCompte.ToString()) }
::PSHOST         'RESTORE_POINT' { return (& $sbPoint $env:SystemDrive $false $sbCompte.ToString()) }
::PSHOST         'NVME_NATIF' {
::PSHOST             $ids = '735209102', '1853569164', '156965516', '3244671118'
::PSHOST             if ($v['ARG1'] -eq 'on') {
::PSHOST                 $nvSt = Get-NvmeState
::PSHOST                 if ($nvSt -eq 'bitlocker') { return 4 }
::PSHOST                 if (-not $nvSt) { return 3 }
::PSHOST                 if (-not (Test-Path -LiteralPath $nvmeKey)) { New-Item -Path $nvmeKey -Force -ErrorAction Stop | Out-Null }
::PSHOST                 foreach ($id in $ids) { New-ItemProperty -LiteralPath $nvmeKey -Name $id -Value 1 -PropertyType DWord -Force -ErrorAction Stop | Out-Null }
::PSHOST                 $now = Get-ItemProperty -LiteralPath $nvmeKey
::PSHOST                 foreach ($id in $ids) { if ($now.$id -ne 1) { return 1 } }
::PSHOST                 return 0
::PSHOST             }
::PSHOST             if (-not (Test-Path -LiteralPath $nvmeKey)) { return 0 }
::PSHOST             $now = Get-Item -LiteralPath $nvmeKey
::PSHOST             foreach ($id in $ids + '1176759950') { if ($now.GetValueNames() -contains $id) { Remove-ItemProperty -LiteralPath $nvmeKey -Name $id -Force -ErrorAction Stop } }
::PSHOST             return 0
::PSHOST         }
::PSHOST         'DISQUE_WINDOWS' {
::PSHOST             $ProgressPreference = 'SilentlyContinue'
::PSHOST             try {
::PSHOST                 $disk = @(Get-Partition -DriveLetter $env:SystemDrive[0] -ErrorAction Stop | Get-Disk -ErrorAction Stop)
::PSHOST                 if ($disk.Count -ne 1 -or !$disk[0].BusType) { return 1 }
::PSHOST                 $bus = [string]$disk[0].BusType
::PSHOST                 $line = 'Disque Windows : ' + $bus
::PSHOST                 if ($bus -eq 'NVMe') {
::PSHOST                     $path = [string]$disk[0].Path
::PSHOST                     if ($path -notmatch '^\\\\\?\\(.+)#\{[0-9a-f-]+\}$') { return 1 }
::PSHOST                     $instance = $Matches[1].Replace('#','\')
::PSHOST                     $device = @(Get-PnpDevice -PresentOnly -InstanceId $instance -ErrorAction Stop)
::PSHOST                     if ($device.Count -ne 1 -or $device[0].Status -ne 'OK' -or !$device[0].Service) { return 1 }
::PSHOST                     $line += if ($device[0].Service -eq 'nvmedisk') { ' natif actif (nvmedisk.sys)' }
::PSHOST                              elseif ($device[0].Service -eq 'disk') { ' standard (disk.sys)' + $(if ((Get-ItemProperty $nvmeKey -EA SilentlyContinue).'3244671118' -eq 1) { ', natif actif apr' + [char]232 + 's le red' + [char]233 + 'marrage' }) }
::PSHOST                              else { ' - autre pilote : ' + $device[0].Service }
::PSHOST                 }
::PSHOST                 [IO.File]::WriteAllText($outFile, '  ' + $line + [Environment]::NewLine, [Console]::OutputEncoding)
::PSHOST                 return 0
::PSHOST             } catch { return 1 }
::PSHOST         }
::PSHOST         'POINT_DATE' {
::PSHOST             $p = @(Get-ComputerRestorePoint -ErrorAction Stop | Where-Object { $_.Description -match '^(WindowsOptimizer|Optimizations)_' } | Sort-Object SequenceNumber)
::PSHOST             if (-not $p.Count) { return 1 }
::PSHOST             $seq = [uint32]$p[-1].SequenceNumber
::PSHOST             $dt = [Management.ManagementDateTimeConverter]::ToDateTime($p[-1].CreationTime).ToString('dd/MM/yyyy HH:mm')
::PSHOST             $has = if (Read-AccountSnapshot $p[-1]) { '1' } else { '0' }
::PSHOST             [IO.File]::WriteAllText($outFile, "$dt|$has|$seq-$has-$($p[-1].CreationTime)", [Text.Encoding]::ASCII)
::PSHOST             return 0
::PSHOST         }
::PSHOST         'POINT_RESTAURER' {
::PSHOST             $p = @(Get-ComputerRestorePoint -ErrorAction Stop | Where-Object { $_.Description -match '^(WindowsOptimizer|Optimizations)_' } | Sort-Object SequenceNumber)
::PSHOST             if (-not $p.Count) { return 1 }
::PSHOST             $n = [uint32]$p[-1].SequenceNumber
::PSHOST             $account = Read-AccountSnapshot $p[-1]
::PSHOST             $has = [int][bool]$account
::PSHOST             if ($v['ARG1'] -ne "$n-$has-$($p[-1].CreationTime)") { return 4 }
::PSHOST             if ((Invoke-CimMethod -Namespace root/default -ClassName SystemRestore -MethodName Restore -Arguments @{ SequenceNumber = $n } -ErrorAction Stop).ReturnValue -ne 0) { return 1 }
::PSHOST             if ($account) { & $sbCompte $account }
::PSHOST             Restart-Computer -Force -ErrorAction Stop
::PSHOST             return 0
::PSHOST         }
::PSHOST         'JOURNAL' {
::PSHOST             $files = @(Get-ChildItem -LiteralPath $v['ARG1'] -File -ErrorAction SilentlyContinue | Sort-Object { [int]($_.Name -replace '\D.*$') }, Name | ForEach-Object { $_.FullName })
::PSHOST             $suite = $v['ARG2'] -like '+*'
::PSHOST             $rapport = $v['ARG2'] -eq '=RAPPORT'
::PSHOST             if ($v['ARG2'] -and !$suite -and !$rapport) { $files += $v['ARG2'] }
::PSHOST             if ($rapport -and !$files.Count) { return 1 }
::PSHOST             $text = New-Object Text.StringBuilder; $brut = [Text.Encoding]::GetEncoding(28591); $u8 = New-Object Text.UTF8Encoding($false, $true)
::PSHOST             if ($rapport) { [void]$text.AppendLine('WindowsOptimizer - rapport technique du ' + (Get-Date -Format 'dd/MM/yyyy HH:mm') + [Environment]::NewLine) }
::PSHOST             if ($suite) { [void]$text.AppendLine('==== ' + (Get-Date -Format 'dd/MM/yyyy HH:mm') + ' - ' + $v['ARG2'].Substring(1)) }
::PSHOST             foreach ($f in $files) {
::PSHOST                 try {
::PSHOST                     $in = New-Object IO.StreamReader([IO.File]::Open($f, 'Open', 'Read', 'ReadWrite'), $brut)
::PSHOST                     try { foreach ($l in $in.ReadToEnd() -split "`r?`n") { $o = $brut.GetBytes($l); [void]$text.AppendLine($(try { $u8.GetString($o) } catch { [Console]::OutputEncoding.GetString($o) })) } } finally { $in.Dispose() }
::PSHOST                 } catch {}
::PSHOST             }
::PSHOST             $path = Join-Path (Split-Path $env:WINOPT_BACKUP_DIR) $(if ($rapport) { 'Rapport.txt' } else { 'Journal.txt' }); $body = $text.ToString() -replace '\x1b\[[0-9;]*[A-Za-z]|\f', ''; $utf = New-Object Text.UTF8Encoding($true)
::PSHOST             if ($suite) { [IO.File]::AppendAllText($path, $body, $utf) } else { [IO.File]::WriteAllText($path, $body, $utf) }
::PSHOST             return 0
::PSHOST         }
::PSHOST         'RETIRER_APPLIS' {
::PSHOST             $ProgressPreference = 'SilentlyContinue'; $bad = 0; $lines = @()
::PSHOST             $targets = if ($v['ARG1'] -eq 'A') { @($extras.Keys) + 'Microsoft.Windows.Ai.Copilot.Provider' } else { @('Microsoft.Copilot', 'Microsoft.Windows.Ai.Copilot.Provider') }
::PSHOST             foreach ($n in $targets) {
::PSHOST                 $label = if ($extras.Contains($n)) { $extras[$n] } else { 'Copilot' }
::PSHOST                 try {
::PSHOST                     $mask = if ($n.EndsWith('.')) { $n + '*' } else { $n }
::PSHOST                     foreach ($p in @(Get-AppxPackage -Name $mask -ErrorAction Stop)) { Remove-AppxPackage -Package $p.PackageFullName -ErrorAction Stop; $lines += '[FAIT] ' + $label + ' desinstalle.' }
::PSHOST                 } catch { $bad = 1; $lines += '[AVERTISSEMENT] ' + $label + ' : ' + $_.Exception.Message }
::PSHOST             }
::PSHOST             if ($lines.Count) { [IO.File]::WriteAllLines($outFile, [string[]]$lines, [Console]::OutputEncoding) }
::PSHOST             return $bad
::PSHOST         }
::PSHOST         'CLEAN_AIO' { return (& $sbCleanAio $dir $env:WINOPT_SELF_BACKUP_SOURCE) }
::PSHOST         'CLEAN_DUMPS' {
::PSHOST             $ErrorActionPreference = 'SilentlyContinue'
::PSHOST             $month = (Get-Date).AddDays(-30)
::PSHOST             $sweepD = {
::PSHOST                 param($folder, $mask)
::PSHOST                 if (-not [IO.Directory]::Exists($folder)) { return }
::PSHOST                 try { $items = (New-Object IO.DirectoryInfo $folder).GetFileSystemInfos() } catch { return }
::PSHOST                 foreach ($it in $items) {
::PSHOST                     if ($it.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
::PSHOST                     if ($it -is [IO.DirectoryInfo]) { & $sweepD $it.FullName $mask }
::PSHOST                     elseif ($it.CreationTime -lt $month -and $it.LastWriteTime -lt $month -and (-not $mask -or $it.Name -like $mask)) { try { $it.Delete() } catch {} }
::PSHOST                 }
::PSHOST             }
::PSHOST             foreach ($d in ($env:SystemRoot + '\Minidump'), ($env:SystemRoot + '\LiveKernelReports'), ($env:SystemRoot + '\System32\Sysdata')) { & $sweepD $d '*.dmp' }
::PSHOST             & $sweepD ($env:LOCALAPPDATA + '\CrashDumps') $null
::PSHOST             try { foreach ($f in (New-Object IO.DirectoryInfo $env:SystemRoot).GetFiles('*.dmp')) { if ($f.CreationTime -lt $month -and $f.LastWriteTime -lt $month) { try { $f.Delete() } catch {} } } } catch {}
::PSHOST             return 0
::PSHOST         }
::PSHOST         'CLEAN_WER' {
::PSHOST             $ErrorActionPreference = 'SilentlyContinue'
::PSHOST             $month = (Get-Date).AddDays(-30); $day = (Get-Date).AddDays(-1)
::PSHOST             $sweepW = {
::PSHOST                 param($folder, $before)
::PSHOST                 if (-not [IO.Directory]::Exists($folder)) { return }
::PSHOST                 try { $items = (New-Object IO.DirectoryInfo $folder).GetFileSystemInfos() } catch { return }
::PSHOST                 foreach ($it in $items) {
::PSHOST                     if ($it.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
::PSHOST                     if ($it -is [IO.DirectoryInfo]) {
::PSHOST                         & $sweepW $it.FullName $before
::PSHOST                         try { if ($it.CreationTime -lt $before -and -not $it.GetFileSystemInfos().Count) { $it.Delete() } } catch {}
::PSHOST                     } elseif ($it.CreationTime -lt $before -and $it.LastWriteTime -lt $before) { try { $it.Delete() } catch {} }
::PSHOST                 }
::PSHOST             }
::PSHOST             foreach ($r in ($env:ProgramData + '\Microsoft\Windows\WER'), ($env:LOCALAPPDATA + '\Microsoft\Windows\WER')) {
::PSHOST                 foreach ($sub in 'ReportArchive','ReportQueue') { & $sweepW (Join-Path $r $sub) $month }
::PSHOST                 & $sweepW (Join-Path $r 'Temp') $day
::PSHOST             }
::PSHOST             return 0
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
::PSHOST         'AIO_POINT' { [void]$ps.AddScript($sbPoint.ToString()).AddArgument($env:SystemDrive).AddArgument($true).AddArgument($sbCompte.ToString()) }
::PSHOST         'RESV_STORAGE' { [void]$ps.AddScript($sbResvStorage.ToString()).AddArgument($shared) }
::PSHOST         'AIO_NIC_CHAIN' {
::PSHOST             [void]$ps.AddScript({
::PSHOST                 param($srcPath, $power, $usage, $sh, $freeCoreSource)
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
::PSHOST                         $r = & ([scriptblock]::Create($src)) $freeCoreSource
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
::PSHOST             }, $true).AddArgument($env:WINOPT_SELF_BACKUP_SOURCE).AddArgument($v['PROFIL_POWER']).AddArgument($v['PROFIL_USAGE']).AddArgument($shared).AddArgument($sbFreeIrqCores.ToString())
::PSHOST         }
::PSHOST         'AIO_STR_FILE' {
::PSHOST             $shared.StrDlEvent.Reset()
::PSHOST             [void]$ps.AddScript({
::PSHOST                 param($srcDir, $baseUrl, $sdir, $exe, $sh, $verify)
::PSHOST                 $ErrorActionPreference = 'Stop'
::PSHOST                 try {
::PSHOST                     if (-not (Test-Path -LiteralPath $sdir)) { New-Item -ItemType Directory -Path $sdir -Force | Out-Null }
::PSHOST                     $oldDir = Join-Path $env:ProgramFiles 'OptimizerAllInOne'
::PSHOST                     if (-not (Test-Path -LiteralPath $exe) -and (Test-Path -LiteralPath (Join-Path $oldDir 'SetTimerResolution.exe'))) {
::PSHOST                         Move-Item -LiteralPath (Join-Path $oldDir 'SetTimerResolution.exe') -Destination $exe -Force -EA SilentlyContinue
::PSHOST                     }
::PSHOST                     if ((Test-Path -LiteralPath $exe) -and (& ([scriptblock]::Create($verify)) $exe) -ne 0) { Remove-Item -LiteralPath $exe -Force -EA SilentlyContinue }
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
::PSHOST                         if ((& ([scriptblock]::Create($verify)) $tmp) -ne 0) { Remove-Item -LiteralPath $tmp -Force -EA SilentlyContinue; return 1 }
::PSHOST                         Move-Item -LiteralPath $tmp -Destination $exe -Force
::PSHOST                     }
::PSHOST                     return 0
::PSHOST                 } catch { return 1 } finally { $sh.StrDlEvent.Set() }
::PSHOST             }).AddArgument($env:WINOPT_SOURCE_DIR).AddArgument($env:WINOPT_RELEASE_BASE_URL).AddArgument($v['STR_DIR']).AddArgument($v['STR_EXE']).AddArgument($shared).AddArgument(${function:Test-PeFile}.ToString())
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
::PSHOST         'CLEAN_AIO' { [void]$ps.AddScript($sbCleanAio.ToString()).AddArgument($dir).AddArgument($env:WINOPT_SELF_BACKUP_SOURCE) }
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
::PSHOST                 if ($jn -eq 'POINT' -and -not $j.Handle.AsyncWaitHandle.WaitOne(300000)) { [void]$j.PS.BeginStop($null, $null) }
::PSHOST                 else { try { $res = @($j.PS.EndInvoke($j.Handle)) } finally { $j.PS.Dispose() } }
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

