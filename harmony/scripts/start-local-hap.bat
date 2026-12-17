@echo off
setlocal EnableExtensions
if /I not "%~1"=="_KEEP" (
  cmd /k "%~f0" _KEEP
  exit /b
)

cd /d "%~dp0..\.."
echo === OpenPencil HarmonyOS standalone HAP (local rawfile) ===
echo Repo: %CD%
echo.
echo Packs the web app into the HAP. After install the MatePad needs no PC Vite.
echo.

set "BUN="
if exist "%USERPROFILE%\.bun\bin\bun.exe" set "BUN=%USERPROFILE%\.bun\bin\bun.exe"
if not defined BUN if exist "%LOCALAPPDATA%\bun\bin\bun.exe" set "BUN=%LOCALAPPDATA%\bun\bin\bun.exe"
if not defined BUN if exist "%APPDATA%\npm\bun.cmd" set "BUN=%APPDATA%\npm\bun.cmd"
if not defined BUN (
  where bun >nul 2>&1
  if not errorlevel 1 for /f "delims=" %%I in ('where bun 2^>nul') do (
    set "BUN=%%I"
    goto :bun_ready
  )
)

:bun_ready
if not defined BUN (
  echo [!] bun not found - installing via npm...
  where npm >nul 2>&1
  if errorlevel 1 (
    echo [ERROR] npm not found. Install Node.js or Bun, then re-run.
    goto :end
  )
  call npm install -g bun
  if exist "%APPDATA%\npm\bun.cmd" set "BUN=%APPDATA%\npm\bun.cmd"
  if not defined BUN if exist "%USERPROFILE%\.bun\bin\bun.exe" set "BUN=%USERPROFILE%\.bun\bin\bun.exe"
)
if not defined BUN (
  echo [ERROR] bun still not found.
  echo Install: https://bun.sh   or:  npm install -g bun
  goto :end
)

REM Bun + bunx --bun shim + Cargo + MinGW (proc-macro link needs gcc/ld on Windows without MSVC)
REM Prefer system Node 20+ over DevEco Studio's bundled Node 18 (Vite/rolldown need styleText).
set "SHIM=%CD%\harmony\scripts\bin"
set "PATH=%SHIM%;%USERPROFILE%\.bun\bin;%USERPROFILE%\.cargo\bin;%PATH%"
if exist "%ProgramFiles%\nodejs\node.exe" set "PATH=%ProgramFiles%\nodejs;%PATH%"
where gcc >nul 2>&1
if errorlevel 1 (
  for /d %%D in ("%LOCALAPPDATA%\Microsoft\WinGet\Packages\BrechtSanders.WinLibs.*") do (
    if exist "%%D\mingw64\bin\gcc.exe" set "PATH=%%D\mingw64\bin;%PATH%"
  )
)
where gcc >nul 2>&1
if errorlevel 1 (
  echo [WARN] gcc/ld not on PATH. html-engine.wasm needs MinGW or VS C++ Build Tools.
  echo        Installed WinLibs? Open a NEW terminal, or install: winget install BrechtSanders.WinLibs.POSIX.UCRT
)

echo Using bun: %BUN%
call "%BUN%" --version
if errorlevel 1 (
  echo [ERROR] bun failed to start.
  goto :end
)
echo.

echo Checking Rust/cargo for html-engine.wasm...
where cargo >nul 2>&1
if errorlevel 1 if exist "%USERPROFILE%\.cargo\bin\cargo.exe" set "PATH=%USERPROFILE%\.cargo\bin;%PATH%"
where cargo >nul 2>&1
if errorlevel 1 goto :install_rust
goto :rust_ok

:install_rust
echo [!] cargo not found. html-engine needs Rust.
echo     Installing rustup stable minimal...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Invoke-WebRequest -Uri https://win.rustup.rs/x86_64 -OutFile $env:TEMP\rustup-init.exe -UseBasicParsing"
if not exist "%TEMP%\rustup-init.exe" (
  echo [ERROR] Could not download rustup-init.exe
  echo Install manually: https://rustup.rs
  goto :end
)
"%TEMP%\rustup-init.exe" -y --default-toolchain stable --profile minimal
set "PATH=%USERPROFILE%\.cargo\bin;%PATH%"

:rust_ok
where cargo >nul 2>&1
if errorlevel 1 (
  echo [ERROR] cargo still not on PATH. Open a NEW terminal after Rust install, then re-run.
  goto :end
)
echo cargo:
cargo --version
echo Ensuring wasm32-unknown-unknown target...
rustup target add wasm32-unknown-unknown
if errorlevel 1 echo [WARN] rustup target add failed - build may fail.
echo.

echo [1/2] bun install...
call "%BUN%" install
if errorlevel 1 (
  echo [ERROR] bun install failed.
  goto :end
)

echo.
echo [2/2] bun run harmony:pack (full web build + copy into rawfile)...
echo This can take several minutes.
call "%BUN%" run harmony:pack
if errorlevel 1 (
  echo [ERROR] harmony:pack failed.
  goto :end
)

echo.
echo === Next (DevEco) ===
echo 1. Open the harmony/ folder in DevEco Studio.
echo 2. Signing Configs bound to this MatePad UUID.
echo 3. Run / Build Hap on the tablet.
echo 4. Do NOT start Vite or hdc rport — AppSource.mode is local.
echo.
echo Smoke: cold start, open/edit/export, kill and reopen (storage).
echo Full checklist: bun run harmony:install-hints
echo Hot-reload with PC Vite instead: harmony\scripts\start-lan-poc.bat

:end
echo.
echo Window stays open. Type exit to close.
endlocal
