@echo off
setlocal EnableExtensions

set "CWGEN_ENTRY=%~dp0cwrgen"
set "GIT_BASH="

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

if not defined GIT_BASH (
  echo [ERROR] Git Bash was not found.
  echo Install Git for Windows, then rerun install.bat or set CWGEN_GIT_BASH.
  exit /b 1
)

"%GIT_BASH%" -lc "entry=$(cygpath -u ""$CWGEN_ENTRY""); exec ""$entry"" ""$@""" cwrgen %*
exit /b %ERRORLEVEL%
