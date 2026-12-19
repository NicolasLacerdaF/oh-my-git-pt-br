@echo off
setlocal
rem O escopo da politica de execucao se limita a este processo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Instalar-PT-BR.ps1" %*
set "status=%ERRORLEVEL%"
if not "%status%"=="0" (
    echo.
    echo A instalacao nao foi concluida. Confira a mensagem acima.
) else (
    echo.
    echo A instalacao terminou.
)
pause
exit /b %status%
