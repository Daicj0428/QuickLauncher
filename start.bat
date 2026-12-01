@echo off
cd /d "%~dp0"
setlocal enabledelayedexpansion

set "EXE="
if exist "%~dp0QuickLauncher.exe" set "EXE=%~dp0QuickLauncher.exe"
if not defined EXE if exist "%~dp0dist\QuickLauncher.exe" set "EXE=%~dp0dist\QuickLauncher.exe"

if not defined EXE goto :trypy

start "" "%EXE%"
call :waitstart
if not errorlevel 1 exit /b 0

echo QuickLauncher did not start. Cleaning stale temp extract dirs and retrying...
for /d %%D in ("%TEMP%\_MEI*") do rd /s /q "%%D" >nul 2>nul
ping -n 2 127.0.0.1 >nul
start "" "%EXE%"
call :waitstart
if not errorlevel 1 exit /b 0

echo.
echo Still not starting. Start it by hand to see the error dialog:
echo   "%EXE%"
echo Common cause: antivirus blocked the temp extract folder %TEMP%\_MEI*
pause
exit /b 1

:waitstart
set /a _n=0
:waitloop
ping -n 2 127.0.0.1 >nul
tasklist /fi "imagename eq QuickLauncher.exe" 2>nul | findstr /i "QuickLauncher.exe" >nul
if not errorlevel 1 exit /b 0
set /a _n+=1
if !_n! lss 6 goto waitloop
exit /b 1

:trypy
set "PY="
where pythonw.exe >nul 2>nul && set "PY=pythonw.exe"
if not defined PY ( where pyw.exe >nul 2>nul && set "PY=pyw.exe" )
if not defined PY ( if exist "E:\study\Python\pythonw.exe" set "PY=E:\study\Python\pythonw.exe" )
if not defined PY (
  echo QuickLauncher.exe not found and Python not found.
  echo Please put QuickLauncher.exe in this folder, or install Python 3.10+.
  pause
  exit /b 1
)
start "" %PY% launcher.py
exit /b 0
