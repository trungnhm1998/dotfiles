@echo off
:: @raycast.schemaVersion 1
:: @raycast.title Fix Grammar
:: @raycast.mode compact
:: @raycast.packageName Writing
:: @raycast.description Fix grammar and typos in clipboard text using Claude, with local model fallback
pwsh -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\..\.config\textfix\textfix.ps1"
:: textfix exits 0 (Claude) or 2 (local model) on success; Raycast treats any non-zero exit as a failure.
if %ERRORLEVEL%==0 (echo Fixed, ready to paste& exit /b 0)
if %ERRORLEVEL%==2 (echo Fixed with the local model, ready to paste& exit /b 0)
echo Clipboard is empty, or Claude and the local model are unavailable
exit /b 1
