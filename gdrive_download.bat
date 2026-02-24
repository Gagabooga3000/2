@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

set "OUTDIR=%~dp0downloads"
if not exist "%OUTDIR%" mkdir "%OUTDIR%"

set "LIST=%~dp0files.txt"
if not exist "%LIST%" (
  echo Не найден %LIST%
  pause
  exit /b 1
)

echo === Download to: "%OUTDIR%" ===
echo.

for /f "usebackq tokens=1,* delims=|" %%A in ("%LIST%") do (
  set "ID=%%A"
  set "NAME=%%B"

  if not "!ID!"=="" (
    if "!NAME!"=="" set "NAME=!ID!.bin"

    echo [*] !NAME!

    powershell -NoProfile -ExecutionPolicy Bypass -Command ^
      "& { $id='!ID!'; $out='%OUTDIR%\!NAME!';" ^
      "  $base=('https://drive.google.com/uc?export=download&id=' + $id);" ^
      "  $s=New-Object Microsoft.PowerShell.Commands.WebRequestSession;" ^
      "  $tmp=Join-Path $env:TEMP ('gdl_' + [Guid]::NewGuid().ToString() + '.tmp');" ^
      "  try { Invoke-WebRequest -UseBasicParsing -WebSession $s -Uri $base -OutFile $tmp | Out-Null } catch {}" ^
      "  $head=''; try { $head=[Text.Encoding]::UTF8.GetString([IO.File]::ReadAllBytes($tmp)[0..2047]) } catch {}" ^
      "  if($head -match 'confirm=([0-9A-Za-z_-]+)') { $conf=$Matches[1]; $url=$base + '&confirm=' + $conf; Invoke-WebRequest -UseBasicParsing -WebSession $s -Uri $url -OutFile $tmp | Out-Null }" ^
      "  Move-Item -Force $tmp $out }"

    echo.
  )
)

echo Done.
pause