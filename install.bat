@echo off
setlocal EnableExtensions

set "SCRIPT_DIR=%~dp0"
set "DEFAULT_INSTALL_PREFIX=%USERPROFILE%\.cwgen"

set "ARG_INSTALL_PREFIX=%DEFAULT_INSTALL_PREFIX%"
set "ARG_CLEAN=0"
set "ARG_FORCE_CONFIG=0"
set "ARG_INSTALL_GIT_BASH=0"
set "ARG_GIT_BASH_INSTALLER="
set "ARG_GIT_BASH_INSTALLER_URL="
set "ARG_GIT_BASH_INSTALLER_SHA256="
set "ARG_UPDATE_PATH=1"
set "ARG_SKIP_CHECKS=0"
set "ARG_CHECK_ONLY=0"
set "ARG_SETUP_ENVIRONMENT=0"
set "ARG_SETUP_PACKAGE_MANAGER="
set "ARG_SETUP_GIT_USER_NAME="
set "ARG_SETUP_GIT_USER_EMAIL="
set "ARG_SETUP_SSH_PRIVATE_KEY="
set "ARG_SETUP_SSH_PUBLIC_KEY="
set "ARG_SETUP_SSH_PASSPHRASE="
set "ARG_SETUP_SSH_NO_PASSPHRASE=0"
set "ARG_NON_INTERACTIVE=0"

set "INSTALL_PREFIX="
set "INSTALL_BIN_DIR="
set "INSTALL_CONFIG_DIR="
set "GIT_BASH="
set "GIT_ROOT="
set "GIT_EXE="
set "SSH_KEYGEN_EXE="
set "GIT_BASH_INSTALLER="

if "%~1"=="" goto after_parse

:parse_loop
if "%~1"=="" goto after_parse
if /I "%~1"=="--help" goto usage
if /I "%~1"=="/?" goto usage
if /I "%~1"=="-h" goto usage
if /I "%~1"=="--prefix" (
  if "%~2"=="" goto missing_value
  set "ARG_INSTALL_PREFIX=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="/prefix" (
  if "%~2"=="" goto missing_value
  set "ARG_INSTALL_PREFIX=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="--clean" (
  set "ARG_CLEAN=1"
  shift
  goto parse_loop
)
if /I "%~1"=="/clean" (
  set "ARG_CLEAN=1"
  shift
  goto parse_loop
)
if /I "%~1"=="--force-config" (
  set "ARG_FORCE_CONFIG=1"
  shift
  goto parse_loop
)
if /I "%~1"=="/force-config" (
  set "ARG_FORCE_CONFIG=1"
  shift
  goto parse_loop
)
if /I "%~1"=="--install-git-bash" (
  set "ARG_INSTALL_GIT_BASH=1"
  shift
  goto parse_loop
)
if /I "%~1"=="--install-gitbash" (
  set "ARG_INSTALL_GIT_BASH=1"
  shift
  goto parse_loop
)
if /I "%~1"=="/install-git-bash" (
  set "ARG_INSTALL_GIT_BASH=1"
  shift
  goto parse_loop
)
if /I "%~1"=="--git-bash-installer" (
  if "%~2"=="" goto missing_value
  set "ARG_GIT_BASH_INSTALLER=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="/git-bash-installer" (
  if "%~2"=="" goto missing_value
  set "ARG_GIT_BASH_INSTALLER=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="--git-bash-installer-url" (
  if "%~2"=="" goto missing_value
  set "ARG_GIT_BASH_INSTALLER_URL=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="/git-bash-installer-url" (
  if "%~2"=="" goto missing_value
  set "ARG_GIT_BASH_INSTALLER_URL=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="--git-bash-installer-sha256" (
  if "%~2"=="" goto missing_value
  set "ARG_GIT_BASH_INSTALLER_SHA256=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="/git-bash-installer-sha256" (
  if "%~2"=="" goto missing_value
  set "ARG_GIT_BASH_INSTALLER_SHA256=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="--setup-environment" (
  set "ARG_SETUP_ENVIRONMENT=1"
  shift
  goto parse_loop
)
if /I "%~1"=="/setup-environment" (
  set "ARG_SETUP_ENVIRONMENT=1"
  shift
  goto parse_loop
)
if /I "%~1"=="--setup-package-manager" (
  if "%~2"=="" goto missing_value
  set "ARG_SETUP_PACKAGE_MANAGER=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="/setup-package-manager" (
  if "%~2"=="" goto missing_value
  set "ARG_SETUP_PACKAGE_MANAGER=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="--setup-git-user-name" (
  if "%~2"=="" goto missing_value
  set "ARG_SETUP_GIT_USER_NAME=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="/setup-git-user-name" (
  if "%~2"=="" goto missing_value
  set "ARG_SETUP_GIT_USER_NAME=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="--setup-git-user-email" (
  if "%~2"=="" goto missing_value
  set "ARG_SETUP_GIT_USER_EMAIL=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="/setup-git-user-email" (
  if "%~2"=="" goto missing_value
  set "ARG_SETUP_GIT_USER_EMAIL=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="--setup-ssh-private-key" (
  if "%~2"=="" goto missing_value
  set "ARG_SETUP_SSH_PRIVATE_KEY=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="/setup-ssh-private-key" (
  if "%~2"=="" goto missing_value
  set "ARG_SETUP_SSH_PRIVATE_KEY=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="--setup-ssh-public-key" (
  if "%~2"=="" goto missing_value
  set "ARG_SETUP_SSH_PUBLIC_KEY=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="/setup-ssh-public-key" (
  if "%~2"=="" goto missing_value
  set "ARG_SETUP_SSH_PUBLIC_KEY=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="--setup-ssh-passphrase" (
  if "%~2"=="" goto missing_value
  set "ARG_SETUP_SSH_PASSPHRASE=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="/setup-ssh-passphrase" (
  if "%~2"=="" goto missing_value
  set "ARG_SETUP_SSH_PASSPHRASE=%~2"
  shift
  shift
  goto parse_loop
)
if /I "%~1"=="--setup-ssh-no-passphrase" (
  set "ARG_SETUP_SSH_NO_PASSPHRASE=1"
  shift
  goto parse_loop
)
if /I "%~1"=="/setup-ssh-no-passphrase" (
  set "ARG_SETUP_SSH_NO_PASSPHRASE=1"
  shift
  goto parse_loop
)
if /I "%~1"=="--non-interactive" (
  set "ARG_NON_INTERACTIVE=1"
  shift
  goto parse_loop
)
if /I "%~1"=="-n" (
  set "ARG_NON_INTERACTIVE=1"
  shift
  goto parse_loop
)
if /I "%~1"=="/non-interactive" (
  set "ARG_NON_INTERACTIVE=1"
  shift
  goto parse_loop
)
if /I "%~1"=="--check-only" (
  set "ARG_CHECK_ONLY=1"
  shift
  goto parse_loop
)
if /I "%~1"=="/check-only" (
  set "ARG_CHECK_ONLY=1"
  shift
  goto parse_loop
)
if /I "%~1"=="--no-update-path" (
  set "ARG_UPDATE_PATH=0"
  shift
  goto parse_loop
)
if /I "%~1"=="/no-update-path" (
  set "ARG_UPDATE_PATH=0"
  shift
  goto parse_loop
)
if /I "%~1"=="--skip-checks" (
  set "ARG_SKIP_CHECKS=1"
  shift
  goto parse_loop
)
if /I "%~1"=="/skip-checks" (
  set "ARG_SKIP_CHECKS=1"
  shift
  goto parse_loop
)
echo [ERROR] Invalid parameter: %~1
exit /b 1

:after_parse
for %%I in ("%ARG_INSTALL_PREFIX%") do set "INSTALL_PREFIX=%%~fI"
set "INSTALL_BIN_DIR=%INSTALL_PREFIX%\bin"
set "INSTALL_CONFIG_DIR=%INSTALL_PREFIX%\config"

call :validate_options || exit /b 1
call :validate_source_tree || exit /b 1

if "%ARG_SETUP_ENVIRONMENT%"=="1" (
  call :setup_environment || exit /b 1
) else (
  call :ensure_git_bash_runtime || exit /b 1
)

if "%ARG_SKIP_CHECKS%"=="0" call :preflight_checks || exit /b 1
if "%ARG_CHECK_ONLY%"=="1" goto checks_completed

call :prepare_install_prefix || exit /b 1
call :install_files || exit /b 1
if "%ARG_UPDATE_PATH%"=="1" call :add_user_path || exit /b 1
call :print_next_steps
exit /b 0

:usage
echo Install CWGen for Windows using Git Bash as the runtime.
echo.
echo Usage:
echo   install.bat [options]
echo.
echo Options:
echo   --prefix ^<dir^>          Install prefix. Default: %%USERPROFILE%%\.cwgen
echo   --clean                 Remove the install prefix before installing.
echo   --force-config          Overwrite existing configuration files.
echo   --check-only            Run environment checks and exit without installing CWGen.
echo   --setup-environment     Install missing required software and configure Git/SSH.
echo   --setup-package-manager ^<name^>
echo                          Windows setup source: auto, winget, installer, or none.
echo   --setup-git-user-name ^<name^>
echo                          Git user.name to configure.
echo   --setup-git-user-email ^<email^>
echo                          Git user.email to configure.
echo   --setup-ssh-private-key ^<path^>
echo                          Existing private SSH key to copy into %%USERPROFILE%%\.ssh.
echo   --setup-ssh-public-key ^<path^>
echo                          Existing public SSH key to copy into %%USERPROFILE%%\.ssh.
echo   --setup-ssh-passphrase ^<value^>
echo                          Passphrase to use when generating a new SSH key.
echo   --setup-ssh-no-passphrase
echo                          Generate a new SSH key with an empty passphrase.
echo   --install-git-bash      Install Git for Windows when Git Bash is missing.
echo   --git-bash-installer ^<path^>
echo                          Git for Windows installer executable to use.
echo   --git-bash-installer-url ^<url^>
echo                          Direct Git for Windows installer URL to download.
echo   --git-bash-installer-sha256 ^<hash^>
echo                          Expected SHA-256 for installer path or URL.
echo   --no-update-path        Do not add the CWGen bin folder to the user PATH.
echo   --skip-checks           Skip Git Bash runtime preflight checks.
echo   -n, --non-interactive   Do not prompt for setup values.
echo   --help                  Show this help.
echo.
echo Installed command:
echo   cwrgen
exit /b 0

:missing_value
echo [ERROR] Option %~1 requires a value.
exit /b 1

:validate_options
if "%ARG_SETUP_SSH_NO_PASSPHRASE%"=="1" (
  if defined ARG_SETUP_SSH_PASSPHRASE (
    echo [ERROR] Use either --setup-ssh-passphrase or --setup-ssh-no-passphrase, not both.
    exit /b 1
  )
)
if defined ARG_SETUP_PACKAGE_MANAGER (
  if /I "%ARG_SETUP_PACKAGE_MANAGER%"=="auto" exit /b 0
  if /I "%ARG_SETUP_PACKAGE_MANAGER%"=="winget" exit /b 0
  if /I "%ARG_SETUP_PACKAGE_MANAGER%"=="installer" exit /b 0
  if /I "%ARG_SETUP_PACKAGE_MANAGER%"=="none" exit /b 0
  echo [ERROR] Unsupported Windows setup package manager: %ARG_SETUP_PACKAGE_MANAGER%
  exit /b 1
)
exit /b 0

:validate_source_tree
if not exist "%SCRIPT_DIR%bin\cwrgen" (
  echo [ERROR] Missing source file: %SCRIPT_DIR%bin\cwrgen
  exit /b 1
)
if not exist "%SCRIPT_DIR%bin\cwrgen.cmd" (
  echo [ERROR] Missing source file: %SCRIPT_DIR%bin\cwrgen.cmd
  exit /b 1
)
if not exist "%SCRIPT_DIR%bin\cw.sh" (
  echo [ERROR] Missing source file: %SCRIPT_DIR%bin\cw.sh
  exit /b 1
)
if not exist "%SCRIPT_DIR%bin\cwFinish.sh" (
  echo [ERROR] Missing source file: %SCRIPT_DIR%bin\cwFinish.sh
  exit /b 1
)
if not exist "%SCRIPT_DIR%config\cwgen.properties" (
  echo [ERROR] Missing source file: %SCRIPT_DIR%config\cwgen.properties
  exit /b 1
)
if not exist "%SCRIPT_DIR%config\repos.properties" (
  echo [ERROR] Missing source file: %SCRIPT_DIR%config\repos.properties
  exit /b 1
)
exit /b 0

:ensure_git_bash_runtime
call :find_git_bash
if not defined GIT_BASH (
  if "%ARG_INSTALL_GIT_BASH%"=="1" (
    call :install_git_bash || exit /b 1
    call :find_git_bash
  )
)
if not defined GIT_BASH (
  call :print_missing_git_bash
  exit /b 1
)
exit /b 0

:print_missing_git_bash
echo [ERROR] Git Bash was not found.
echo.
echo Install Git for Windows, then rerun this installer:
echo   https://git-scm.com/download/win
echo.
echo Or let this installer install Git for Windows:
echo   install.bat --install-git-bash
exit /b 0

:find_git_bash
set "GIT_BASH="
set "GIT_ROOT="
set "GIT_EXE="
set "SSH_KEYGEN_EXE="
if defined CWGEN_GIT_BASH (
  if exist "%CWGEN_GIT_BASH%" set "GIT_BASH=%CWGEN_GIT_BASH%"
)
if not defined GIT_BASH (
  if exist "%ProgramFiles%\Git\bin\bash.exe" set "GIT_BASH=%ProgramFiles%\Git\bin\bash.exe"
)
if not defined GIT_BASH (
  if exist "%ProgramFiles%\Git\usr\bin\bash.exe" set "GIT_BASH=%ProgramFiles%\Git\usr\bin\bash.exe"
)
if not defined GIT_BASH (
  if exist "%ProgramFiles(x86)%\Git\bin\bash.exe" set "GIT_BASH=%ProgramFiles(x86)%\Git\bin\bash.exe"
)
if not defined GIT_BASH (
  if exist "%LocalAppData%\Programs\Git\bin\bash.exe" set "GIT_BASH=%LocalAppData%\Programs\Git\bin\bash.exe"
)
if defined GIT_BASH call :set_git_paths
exit /b 0

:set_git_paths
set "GIT_BASH_DIR="
for %%I in ("%GIT_BASH%") do set "GIT_BASH_DIR=%%~dpI"
if exist "%GIT_BASH_DIR%..\cmd\git.exe" (
  for %%I in ("%GIT_BASH_DIR%..") do set "GIT_ROOT=%%~fI"
)
if not defined GIT_ROOT (
  if exist "%GIT_BASH_DIR%..\..\cmd\git.exe" (
    for %%I in ("%GIT_BASH_DIR%..\..") do set "GIT_ROOT=%%~fI"
  )
)
if defined GIT_ROOT (
  if exist "%GIT_ROOT%\cmd\git.exe" set "GIT_EXE=%GIT_ROOT%\cmd\git.exe"
  if exist "%GIT_ROOT%\usr\bin\ssh-keygen.exe" set "SSH_KEYGEN_EXE=%GIT_ROOT%\usr\bin\ssh-keygen.exe"
)
exit /b 0

:setup_environment
echo [INFO] Preparing required software and Git/SSH settings
call :setup_required_software || exit /b 1
call :setup_git_identity || exit /b 1
call :setup_ssh_keys || exit /b 1
exit /b 0

:setup_required_software
echo [INFO] Checking required software
call :find_git_bash
if defined GIT_BASH (
  echo [OK] Found Git Bash: %GIT_BASH%
  exit /b 0
)

echo [WARN] Missing required software: Git for Windows / Git Bash
if /I "%ARG_SETUP_PACKAGE_MANAGER%"=="none" (
  echo [ERROR] Git Bash is missing and package installation was disabled with --setup-package-manager none.
  exit /b 1
)

call :install_git_bash || exit /b 1
call :find_git_bash
if not defined GIT_BASH (
  echo [ERROR] Git Bash is still missing after setup.
  exit /b 1
)
echo [OK] Found Git Bash: %GIT_BASH%
exit /b 0

:install_git_bash
set "WINDOWS_SETUP_PACKAGE_MANAGER=%ARG_SETUP_PACKAGE_MANAGER%"
if not defined WINDOWS_SETUP_PACKAGE_MANAGER set "WINDOWS_SETUP_PACKAGE_MANAGER=auto"

if /I "%WINDOWS_SETUP_PACKAGE_MANAGER%"=="none" (
  echo [ERROR] Git Bash installation is disabled with --setup-package-manager none.
  exit /b 1
)

if /I "%WINDOWS_SETUP_PACKAGE_MANAGER%"=="winget" (
  call :install_git_bash_with_winget || exit /b 1
  exit /b 0
)

if /I "%WINDOWS_SETUP_PACKAGE_MANAGER%"=="installer" (
  call :install_git_bash_from_source || exit /b 1
  exit /b 0
)

if defined ARG_GIT_BASH_INSTALLER (
  call :install_git_bash_from_source || exit /b 1
  exit /b 0
)
if defined ARG_GIT_BASH_INSTALLER_URL (
  call :install_git_bash_from_source || exit /b 1
  exit /b 0
)

where winget.exe >nul 2>nul
if not errorlevel 1 (
  call :install_git_bash_with_winget || exit /b 1
  exit /b 0
)

call :prompt_git_bash_installer_source || exit /b 1
call :install_git_bash_from_source || exit /b 1
exit /b 0

:install_git_bash_with_winget
where winget.exe >nul 2>nul
if errorlevel 1 (
  echo [ERROR] winget was not found.
  exit /b 1
)
echo [INFO] Installing Git for Windows with winget...
winget install --id Git.Git -e --source winget --accept-source-agreements --accept-package-agreements
if errorlevel 1 (
  echo [ERROR] Git for Windows installation failed.
  exit /b 1
)
exit /b 0

:prompt_git_bash_installer_source
if "%ARG_NON_INTERACTIVE%"=="1" (
  echo [ERROR] Missing required setup value: Git for Windows installer path or URL.
  echo Provide --git-bash-installer or --git-bash-installer-url.
  exit /b 1
)
set "PROMPT_VALUE="
set /P "PROMPT_VALUE=Git for Windows installer path or URL: "
if not defined PROMPT_VALUE (
  echo [ERROR] Git for Windows installer path or URL is required.
  exit /b 1
)
if /I "%PROMPT_VALUE:~0,4%"=="http" (
  set "ARG_GIT_BASH_INSTALLER_URL=%PROMPT_VALUE%"
) else (
  set "ARG_GIT_BASH_INSTALLER=%PROMPT_VALUE%"
)
exit /b 0

:install_git_bash_from_source
if defined ARG_GIT_BASH_INSTALLER (
  for %%I in ("%ARG_GIT_BASH_INSTALLER%") do set "GIT_BASH_INSTALLER=%%~fI"
)
if defined ARG_GIT_BASH_INSTALLER_URL (
  call :download_git_bash_installer || exit /b 1
)
if not defined GIT_BASH_INSTALLER (
  echo [ERROR] No Git for Windows installer source was provided.
  echo Provide --git-bash-installer or --git-bash-installer-url.
  exit /b 1
)
if not exist "%GIT_BASH_INSTALLER%" (
  echo [ERROR] Git for Windows installer was not found: %GIT_BASH_INSTALLER%
  exit /b 1
)
call :verify_git_bash_installer || exit /b 1
echo [INFO] Installing Git for Windows from installer: %GIT_BASH_INSTALLER%
start /wait "" "%GIT_BASH_INSTALLER%" /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /NOCANCEL /SP- /CLOSEAPPLICATIONS /RESTARTAPPLICATIONS /COMPONENTS="icons,ext\reg\shellhere,assoc,assoc_sh"
if errorlevel 1 (
  echo [ERROR] Git for Windows installer failed.
  exit /b 1
)
exit /b 0

:download_git_bash_installer
set "GIT_BASH_INSTALLER=%TEMP%\cwgen-git-for-windows-installer.exe"
set "CWGEN_GIT_BASH_INSTALLER_URL=%ARG_GIT_BASH_INSTALLER_URL%"
set "CWGEN_GIT_BASH_INSTALLER=%GIT_BASH_INSTALLER%"
echo [INFO] Downloading Git for Windows installer...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; Invoke-WebRequest -Uri $env:CWGEN_GIT_BASH_INSTALLER_URL -OutFile $env:CWGEN_GIT_BASH_INSTALLER -UseBasicParsing"
if errorlevel 1 (
  echo [ERROR] Could not download Git for Windows installer.
  exit /b 1
)
exit /b 0

:verify_git_bash_installer
if not defined ARG_GIT_BASH_INSTALLER_SHA256 exit /b 0
set "CWGEN_GIT_BASH_INSTALLER=%GIT_BASH_INSTALLER%"
set "CWGEN_GIT_BASH_INSTALLER_SHA256=%ARG_GIT_BASH_INSTALLER_SHA256%"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$actual=(Get-FileHash -Algorithm SHA256 -LiteralPath $env:CWGEN_GIT_BASH_INSTALLER).Hash; if ($actual -ine $env:CWGEN_GIT_BASH_INSTALLER_SHA256) { Write-Error \"SHA-256 mismatch. Expected $env:CWGEN_GIT_BASH_INSTALLER_SHA256 but got $actual\"; exit 1 }"
if errorlevel 1 (
  echo [ERROR] Git for Windows installer checksum verification failed.
  exit /b 1
)
exit /b 0

:get_git_config
set "GIT_CONFIG_VALUE="
set "CWGEN_GIT_CONFIG_KEY=%~1"
set "GIT_CONFIG_TMP=%TEMP%\cwgen-git-config-%RANDOM%.txt"
"%GIT_EXE%" config --global "%CWGEN_GIT_CONFIG_KEY%" > "%GIT_CONFIG_TMP%" 2>nul
set /P "GIT_CONFIG_VALUE="<"%GIT_CONFIG_TMP%" 2>nul
del "%GIT_CONFIG_TMP%" >nul 2>nul
set "%~2=%GIT_CONFIG_VALUE%"
exit /b 0

:setup_git_identity
if not defined GIT_EXE (
  echo [ERROR] Git executable was not found after Git Bash setup.
  exit /b 1
)

set "SETUP_GIT_NAME=%ARG_SETUP_GIT_USER_NAME%"
set "SETUP_GIT_EMAIL=%ARG_SETUP_GIT_USER_EMAIL%"

call :get_git_config user.name EXISTING_GIT_NAME
call :get_git_config user.email EXISTING_GIT_EMAIL

if not defined SETUP_GIT_NAME (
  if defined EXISTING_GIT_NAME (
    call :confirm_default_yes "Keep existing Git user.name?"
    if not errorlevel 1 set "SETUP_GIT_NAME=%EXISTING_GIT_NAME%"
  )
)
if not defined SETUP_GIT_EMAIL (
  if defined EXISTING_GIT_EMAIL (
    call :confirm_default_yes "Keep existing Git user.email?"
    if not errorlevel 1 set "SETUP_GIT_EMAIL=%EXISTING_GIT_EMAIL%"
  )
)

if not defined SETUP_GIT_NAME call :prompt_required_text "Git user.name" "%EXISTING_GIT_NAME%" SETUP_GIT_NAME || exit /b 1
if not defined SETUP_GIT_EMAIL call :prompt_required_text "Git user.email" "%EXISTING_GIT_EMAIL%" SETUP_GIT_EMAIL || exit /b 1

"%GIT_EXE%" config --global user.name "%SETUP_GIT_NAME%"
if errorlevel 1 (
  echo [ERROR] Could not configure Git user.name.
  exit /b 1
)
"%GIT_EXE%" config --global user.email "%SETUP_GIT_EMAIL%"
if errorlevel 1 (
  echo [ERROR] Could not configure Git user.email.
  exit /b 1
)
echo [OK] Git identity configured
exit /b 0

:setup_ssh_keys
if "%ARG_SETUP_SSH_NO_PASSPHRASE%"=="1" (
  if defined ARG_SETUP_SSH_PASSPHRASE (
    echo [ERROR] Use either --setup-ssh-passphrase or --setup-ssh-no-passphrase, not both.
    exit /b 1
  )
)

if not exist "%USERPROFILE%\.ssh" mkdir "%USERPROFILE%\.ssh"
if errorlevel 1 (
  echo [ERROR] Could not create SSH directory: %USERPROFILE%\.ssh
  exit /b 1
)

if defined ARG_SETUP_SSH_PRIVATE_KEY (
  call :copy_ssh_key_pair "%ARG_SETUP_SSH_PRIVATE_KEY%" "%ARG_SETUP_SSH_PUBLIC_KEY%" || exit /b 1
  exit /b 0
)

call :has_private_ssh_key
if not errorlevel 1 (
  call :confirm_default_yes "Keep existing SSH private key in %USERPROFILE%\.ssh?"
  if not errorlevel 1 (
    echo [OK] Existing SSH key preserved
    exit /b 0
  )
)

call :prompt_optional_text "Existing SSH private key path to copy, leave empty to generate a new key" "" SETUP_PRIVATE_KEY_SOURCE || exit /b 1
if defined SETUP_PRIVATE_KEY_SOURCE (
  set "SETUP_PUBLIC_KEY_SOURCE=%ARG_SETUP_SSH_PUBLIC_KEY%"
  if not defined SETUP_PUBLIC_KEY_SOURCE call :prompt_optional_text "Existing SSH public key path to copy, leave empty to infer <private>.pub" "" SETUP_PUBLIC_KEY_SOURCE || exit /b 1
  call :copy_ssh_key_pair "%SETUP_PRIVATE_KEY_SOURCE%" "%SETUP_PUBLIC_KEY_SOURCE%" || exit /b 1
  exit /b 0
)

call :generate_ssh_key_pair || exit /b 1
exit /b 0

:has_private_ssh_key
set "FOUND_PRIVATE_SSH_KEY="
for %%I in ("%USERPROFILE%\.ssh\id_ed25519" "%USERPROFILE%\.ssh\id_rsa" "%USERPROFILE%\.ssh\id_ecdsa" "%USERPROFILE%\.ssh\id_dsa") do (
  if exist "%%~fI" set "FOUND_PRIVATE_SSH_KEY=%%~fI"
)
if defined FOUND_PRIVATE_SSH_KEY exit /b 0
exit /b 1

:copy_ssh_key_pair
set "PRIVATE_KEY_SOURCE=%~1"
set "PUBLIC_KEY_SOURCE=%~2"
for %%I in ("%PRIVATE_KEY_SOURCE%") do (
  set "PRIVATE_KEY_SOURCE=%%~fI"
  set "PRIVATE_KEY_BASENAME=%%~nxI"
)
if not exist "%PRIVATE_KEY_SOURCE%" (
  echo [ERROR] SSH private key does not exist: %PRIVATE_KEY_SOURCE%
  exit /b 1
)
set "PRIVATE_KEY_TARGET=%USERPROFILE%\.ssh\%PRIVATE_KEY_BASENAME%"
set "PUBLIC_KEY_TARGET=%PRIVATE_KEY_TARGET%.pub"

if /I not "%PRIVATE_KEY_SOURCE%"=="%PRIVATE_KEY_TARGET%" (
  copy /Y "%PRIVATE_KEY_SOURCE%" "%PRIVATE_KEY_TARGET%" >nul
  if errorlevel 1 (
    echo [ERROR] Could not copy SSH private key to %PRIVATE_KEY_TARGET%
    exit /b 1
  )
)

if defined PUBLIC_KEY_SOURCE (
  for %%I in ("%PUBLIC_KEY_SOURCE%") do set "PUBLIC_KEY_SOURCE=%%~fI"
) else (
  if exist "%PRIVATE_KEY_SOURCE%.pub" set "PUBLIC_KEY_SOURCE=%PRIVATE_KEY_SOURCE%.pub"
)

if defined PUBLIC_KEY_SOURCE (
  if not exist "%PUBLIC_KEY_SOURCE%" (
    echo [ERROR] SSH public key does not exist: %PUBLIC_KEY_SOURCE%
    exit /b 1
  )
  if /I not "%PUBLIC_KEY_SOURCE%"=="%PUBLIC_KEY_TARGET%" (
    copy /Y "%PUBLIC_KEY_SOURCE%" "%PUBLIC_KEY_TARGET%" >nul
    if errorlevel 1 (
      echo [ERROR] Could not copy SSH public key to %PUBLIC_KEY_TARGET%
      exit /b 1
    )
  )
) else (
  if not exist "%PUBLIC_KEY_TARGET%" echo [WARN] No matching public key was copied. Add %PUBLIC_KEY_TARGET% before using SSH clone URLs.
)

echo [OK] SSH private key configured at %PRIVATE_KEY_TARGET%
exit /b 0

:generate_ssh_key_pair
if not defined SSH_KEYGEN_EXE (
  echo [ERROR] ssh-keygen was not found after Git Bash setup.
  exit /b 1
)

call :prompt_optional_text "SSH private key path to create" "%USERPROFILE%\.ssh\id_ed25519" TARGET_PRIVATE_KEY || exit /b 1
for %%I in ("%TARGET_PRIVATE_KEY%") do set "TARGET_PRIVATE_KEY=%%~fI"
if exist "%TARGET_PRIVATE_KEY%" (
  echo [ERROR] Refusing to overwrite existing SSH key: %TARGET_PRIVATE_KEY%
  exit /b 1
)

set "SSH_PASSPHRASE=%ARG_SETUP_SSH_PASSPHRASE%"
if "%ARG_SETUP_SSH_NO_PASSPHRASE%"=="1" set "SSH_PASSPHRASE="
if not defined ARG_SETUP_SSH_PASSPHRASE (
  if not "%ARG_SETUP_SSH_NO_PASSPHRASE%"=="1" (
    if "%ARG_NON_INTERACTIVE%"=="1" (
      echo [ERROR] SSH key passphrase choice is required. Use --setup-ssh-passphrase or --setup-ssh-no-passphrase.
      exit /b 1
    )
    call :prompt_optional_text "SSH key passphrase, leave empty for none" "" SSH_PASSPHRASE || exit /b 1
  )
)

call :get_git_config user.email SETUP_KEY_EMAIL
if not defined SETUP_KEY_EMAIL set "SETUP_KEY_EMAIL=cwgen"

"%SSH_KEYGEN_EXE%" -t ed25519 -C "%SETUP_KEY_EMAIL%" -f "%TARGET_PRIVATE_KEY%" -N "%SSH_PASSPHRASE%"
if errorlevel 1 (
  echo [ERROR] Could not generate SSH key pair.
  exit /b 1
)
echo [OK] SSH key generated at %TARGET_PRIVATE_KEY%
echo [WARN] Add this public key to your Git server account: %TARGET_PRIVATE_KEY%.pub
exit /b 0

:prompt_required_text
if "%ARG_NON_INTERACTIVE%"=="1" (
  echo [ERROR] Missing required setup value: %~1
  exit /b 1
)
set "PROMPT_VALUE="
if "%~2"=="" (
  set /P "PROMPT_VALUE=%~1: "
) else (
  set /P "PROMPT_VALUE=%~1 [%~2]: "
)
if not defined PROMPT_VALUE set "PROMPT_VALUE=%~2"
if not defined PROMPT_VALUE (
  echo [ERROR] Missing required setup value: %~1
  exit /b 1
)
set "%~3=%PROMPT_VALUE%"
exit /b 0

:prompt_optional_text
if "%ARG_NON_INTERACTIVE%"=="1" (
  set "%~3=%~2"
  exit /b 0
)
set "PROMPT_VALUE="
if "%~2"=="" (
  set /P "PROMPT_VALUE=%~1: "
) else (
  set /P "PROMPT_VALUE=%~1 [%~2]: "
)
if not defined PROMPT_VALUE set "PROMPT_VALUE=%~2"
set "%~3=%PROMPT_VALUE%"
exit /b 0

:confirm_default_yes
if "%ARG_NON_INTERACTIVE%"=="1" exit /b 0
set "CONFIRM_ANSWER="
set /P "CONFIRM_ANSWER=%~1 [Y/n] "
if /I "%CONFIRM_ANSWER%"=="n" exit /b 1
if /I "%CONFIRM_ANSWER%"=="no" exit /b 1
exit /b 0

:preflight_checks
echo [INFO] Using Git Bash: %GIT_BASH%
call :check_git_bash_command bash || exit /b 1
call :check_git_bash_command git || exit /b 1
call :check_git_bash_command tar || exit /b 1
call :check_git_bash_command awk || exit /b 1
call :check_git_bash_command find || exit /b 1
call :check_git_bash_command ssh || exit /b 1
call :check_git_identity
call :check_ssh_keys
exit /b 0

:check_git_bash_command
"%GIT_BASH%" -lc "command -v %~1 >/dev/null 2>&1"
if errorlevel 1 (
  echo [ERROR] Required command not found in Git Bash: %~1
  exit /b 1
)
echo [OK] Found required command: %~1
exit /b 0

:check_git_identity
if defined GIT_EXE (
  call :get_git_config user.name CHECK_GIT_NAME
  call :get_git_config user.email CHECK_GIT_EMAIL
) else (
  set "CHECK_GIT_NAME="
  set "CHECK_GIT_EMAIL="
)

if defined CHECK_GIT_NAME (
  echo [OK] Git user.name is configured
) else (
  echo [WARN] Git user.name is not configured. Run: git config --global user.name "Name Surname"
)

if defined CHECK_GIT_EMAIL (
  echo [OK] Git user.email is configured
) else (
  echo [WARN] Git user.email is not configured. Run: git config --global user.email name@example.com
)
exit /b 0

:check_ssh_keys
if exist "%USERPROFILE%\.ssh\*.pub" (
  echo [OK] SSH public key found in %USERPROFILE%\.ssh
) else (
  echo [WARN] No SSH public key found in %USERPROFILE%\.ssh. SSH repository access may fail until a key is configured.
)
exit /b 0

:checks_completed
echo.
echo [OK] Checks completed.
exit /b 0

:prepare_install_prefix
if "%ARG_CLEAN%"=="1" (
  if exist "%INSTALL_PREFIX%" (
    if /I "%INSTALL_PREFIX%"=="%USERPROFILE%" (
      echo [ERROR] Refusing to remove user profile: %INSTALL_PREFIX%
      exit /b 1
    )
    if /I "%INSTALL_PREFIX%"=="%SystemDrive%\" (
      echo [ERROR] Refusing to remove drive root: %INSTALL_PREFIX%
      exit /b 1
    )
    rmdir /S /Q "%INSTALL_PREFIX%"
    if errorlevel 1 (
      echo [ERROR] Could not remove install prefix: %INSTALL_PREFIX%
      exit /b 1
    )
  )
)
if not exist "%INSTALL_BIN_DIR%" mkdir "%INSTALL_BIN_DIR%"
if errorlevel 1 exit /b 1
if not exist "%INSTALL_CONFIG_DIR%" mkdir "%INSTALL_CONFIG_DIR%"
if errorlevel 1 exit /b 1
if not exist "%INSTALL_CONFIG_DIR%\overrides" mkdir "%INSTALL_CONFIG_DIR%\overrides"
exit /b 0

:copy_config
set "SOURCE_FILE=%~1"
set "TARGET_FILE=%~2"
if exist "%TARGET_FILE%" (
  if not "%ARG_FORCE_CONFIG%"=="1" (
    echo [WARN] Keeping existing configuration: %TARGET_FILE%
    exit /b 0
  )
)
copy /Y "%SOURCE_FILE%" "%TARGET_FILE%" >nul
exit /b %ERRORLEVEL%

:install_files
copy /Y "%SCRIPT_DIR%bin\cwrgen" "%INSTALL_BIN_DIR%\cwrgen" >nul
if errorlevel 1 exit /b 1
copy /Y "%SCRIPT_DIR%bin\cwrgen.cmd" "%INSTALL_BIN_DIR%\cwrgen.cmd" >nul
if errorlevel 1 exit /b 1
copy /Y "%SCRIPT_DIR%bin\cw.sh" "%INSTALL_BIN_DIR%\cw.sh" >nul
if errorlevel 1 exit /b 1
copy /Y "%SCRIPT_DIR%bin\cwFinish.sh" "%INSTALL_BIN_DIR%\cwFinish.sh" >nul
if errorlevel 1 exit /b 1
call :copy_config "%SCRIPT_DIR%config\cwgen.properties" "%INSTALL_CONFIG_DIR%\cwgen.properties" || exit /b 1
call :copy_config "%SCRIPT_DIR%config\repos.properties" "%INSTALL_CONFIG_DIR%\repos.properties" || exit /b 1
exit /b 0

:add_user_path
set "CWGEN_INSTALL_BIN=%INSTALL_BIN_DIR%"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$bin=$env:CWGEN_INSTALL_BIN; $path=[Environment]::GetEnvironmentVariable('Path','User'); if ([string]::IsNullOrWhiteSpace($path)) { $items=@() } else { $items=$path -split ';' }; if ($items -notcontains $bin) { [Environment]::SetEnvironmentVariable('Path', (($items + $bin) -join ';'), 'User') }"
if errorlevel 1 (
  echo [ERROR] Could not update the user PATH.
  exit /b 1
)
echo ;%PATH%; | find /I ";%INSTALL_BIN_DIR%;" >nul
if errorlevel 1 set "PATH=%INSTALL_BIN_DIR%;%PATH%"
echo [INFO] Added CWGen to the user PATH: %INSTALL_BIN_DIR%
exit /b 0

:print_next_steps
echo.
echo CWGen installed at: %INSTALL_PREFIX%
echo Run directly with:  "%INSTALL_BIN_DIR%\cwrgen.cmd" --help
if "%ARG_UPDATE_PATH%"=="1" (
  echo.
  echo Open a new Command Prompt, PowerShell, or Git Bash terminal, then run:
  echo   cwrgen --help
) else (
  echo.
  echo Add this folder to PATH to use cwrgen from any terminal:
  echo   %INSTALL_BIN_DIR%
)
exit /b 0
