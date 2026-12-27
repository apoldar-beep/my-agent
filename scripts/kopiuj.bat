@echo off
setlocal
REM Zapamietaj biezaca strone kodowa, aby przywrocic ja na koncu
for /f "tokens=2 delims=:." %%a in ('chcp') do set "STARACP=%%a"
set "STARACP=%STARACP: =%"
chcp 65001 >nul

REM Data wykonania w formacie RRRR-MM-DD (niezalezna od ustawien regionalnych)
for /f %%d in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd"') do set "DATA=%%d"

REM === USTAWIENIA - wpisz wlasne sciezki ===
REM Skad pobierane sa dane
set "ZRODLO=C:\Dane\Zrodlo"
REM Dokad maja zostac skopiowane
set "CEL=D:\Kopia\Cel"
REM Pelna sciezka pliku z logiem; %DATA% to data wykonania
set "LOG=C:\Logi\kopiuj_%DATA%.log"
REM =========================================
REM Uzycie:  kopiuj.bat        - kopiuje
REM          kopiuj.bat test   - tylko pokazuje, co zostaloby skopiowane
REM          kopiuj.bat auto   - kopiuje bez czekania na klawisz (Harmonogram zadan)

REM Ukosnik na koncu sciezki (np. D:\) psuje cudzyslow w robocopy
if "%ZRODLO:~-1%"=="\" set "ZRODLO=%ZRODLO%."
if "%CEL:~-1%"=="\" set "CEL=%CEL%."

set "TRYB="
if /i "%~1"=="test" set "TRYB=/L"

if not exist "%ZRODLO%\" goto :brak_zrodla

REM Utworz folder na log, jesli nie istnieje
for %%i in ("%LOG%") do if not exist "%%~dpi" mkdir "%%~dpi"

robocopy "%ZRODLO%" "%CEL%" /E /COPY:DAT /DCOPY:DAT /XJ /R:2 /W:5 /NP /TEE /UNILOG+:"%LOG%" %TRYB%
set "KOD=%ERRORLEVEL%"

REM Kody robocopy 0-7 oznaczaja powodzenie, 8 i wyzej - blad
if %KOD% GEQ 8 goto :blad

echo Gotowe. Kod robocopy: %KOD%. Log: "%LOG%"
set "WYNIK=0"
goto :koniec

:brak_zrodla
echo BLAD: nie znaleziono folderu zrodlowego: "%ZRODLO%"
set "WYNIK=1"
goto :koniec

:blad
echo BLAD kopiowania. Kod robocopy: %KOD%. Szczegoly w logu: "%LOG%"
set "WYNIK=1"

:koniec
chcp %STARACP% >nul
if /i not "%~1"=="auto" pause
exit /b %WYNIK%
