@echo off
:: @raycast.schemaVersion 1
:: @raycast.title Fix Grammar
:: @raycast.mode fullOutput
:: @raycast.packageName Writing
:: @raycast.description Fix grammar and typos in clipboard text using Claude, with local model fallback
:: fullOutput shows stdout in a view whose Copy action copies it, so stdout must be the fixed text only.
:: textfix also puts it on the clipboard. Exit 0 (Claude) or 2 (local model) is success; Raycast fails on non-zero.
pwsh -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\..\.config\textfix\textfix.ps1" -PassThru
if %ERRORLEVEL%==0 exit /b 0
if %ERRORLEVEL%==2 exit /b 0
echo Clipboard is empty, or Claude and the local model are unavailable
exit /b 1
