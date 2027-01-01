@echo off
cd /d "%~dp0"
if not exist out mkdir out
for %%f in (*.mp4) do ffmpeg -y -i "%%f" -c copy -bsf:v "h264_metadata=colour_primaries=1:transfer_characteristics=1:matrix_coefficients=1" -movflags +faststart "out\%%f"
echo.
echo Durations:
for %%f in (out\*.mp4) do (
  for /f %%d in ('ffprobe -v error -show_entries format^=duration -of csv^=p^=0 "%%f"') do echo   %%~nxf  %%d
)
pause