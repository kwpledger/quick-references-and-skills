@echo off
setlocal DisableDelayedExpansion
title "Update Python Packages & UV Tools"
set "failed=0"
echo === Updating UV Tools ===
uv tool upgrade --all
if errorlevel 1 set "failed=1"

for %%V in (3.13 3.15) do call :update %%V
echo.
if "%failed%"=="0" (echo All updates complete!) else (echo Some steps failed. See messages above.)
pause
exit /b %failed%

:update
echo.
echo === Updating Python %1 ===
set "interp="
for /f "delims=" %%P in ('uv python find --system --no-python-downloads %1') do set "interp=%%P"
if not defined interp (
    echo Python %1 unavailable. Skipping.
    set "failed=1"
    exit /b 1
)
set "req=%TEMP%\req-%1-%RANDOM%-%RANDOM%.txt"
uv pip freeze --system --python "%interp%" > "%req%"
if errorlevel 1 goto :problem
"%interp%" -c "import pathlib,sys; p=pathlib.Path(sys.argv[1]); lines=p.read_text(encoding='utf-8').splitlines(); p.write_text('\n'.join(l.split('==',1)[0] for l in lines),encoding='utf-8')" "%req%"
if errorlevel 1 goto :problem
uv pip install --system --python "%interp%" --upgrade -r "%req%"
if errorlevel 1 set "failed=1"
echo === Checking Python %1 for dependency conflicts ===
"%interp%" -m pip check
if errorlevel 1 set "failed=1"
goto :cleanup
:problem
echo Could not prepare package list for Python %1.
set "failed=1"
:cleanup
if exist "%req%" del "%req%"
exit /b
