@echo off
REM Force packages (e.g. tsdown) to run under Bun, not Node.
REM Plain `bunx` on Windows 1.4.x can start the tool with Node, and tsdown then
REM asks for `unrun` to load TypeScript configs / hits Node APIs like styleText
REM that older Node (18) does not export.
REM Vite itself still runs under Node via node_modules/.bin; root package.json
REM scripts pass `--configLoader runner` so workspace `.ts` exports load.
set "BUN_BIN="
if exist "%USERPROFILE%\.bun\bin\bun.exe" set "BUN_BIN=%USERPROFILE%\.bun\bin\bun.exe"
if not defined BUN_BIN if exist "%LOCALAPPDATA%\bun\bin\bun.exe" set "BUN_BIN=%LOCALAPPDATA%\bun\bin\bun.exe"
if not defined BUN_BIN (
  where bun >nul 2>&1
  if not errorlevel 1 for /f "delims=" %%I in ('where bun 2^>nul') do (
    set "BUN_BIN=%%I"
    goto :run
  )
)
:run
if not defined BUN_BIN set "BUN_BIN=bun"
"%BUN_BIN%" x --bun %*
