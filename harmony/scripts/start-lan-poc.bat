@echo off
setlocal EnableExtensions
if /I not "%~1"=="_KEEP" (
  cmd /k "%~f0" _KEEP
  exit /b
)

cd /d "%~dp0..\.."
echo === OpenPencil HarmonyOS LAN POC ===
echo Repo: %CD%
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
REM Prefer GNU host when MSVC link.exe is missing (build scripts still link on the host).
where link >nul 2>&1
if errorlevel 1 (
  rustup set default-host x86_64-pc-windows-gnu >nul 2>&1
  rustup toolchain install 1.98.1-x86_64-pc-windows-gnu --profile minimal >nul 2>&1
)
echo Ensuring wasm32-unknown-unknown target...
rustup target add wasm32-unknown-unknown
if errorlevel 1 echo [WARN] rustup target add failed - build may fail.

REM stylo (html-engine) needs python.exe / PYTHON3 (prefer .tools over WindowsApps stub)
if exist "%CD%\.tools\python\python.exe" (
  set "PATH=%CD%\.tools\python;%PATH%"
  set "PYTHON3=%CD%\.tools\python\python.exe"
)
if not defined PYTHON3 (
  where python >nul 2>&1
  if errorlevel 1 (
    echo [WARN] python not found. html-engine.wasm needs Python 3 for stylo codegen.
    echo        Install Python 3.12+ or place it at .tools\python\
  ) else (
    for /f "delims=" %%I in ('where python 2^>nul') do set "PYTHON3=%%I" & goto :python_ok
  )
)
:python_ok
if defined PYTHON3 echo PYTHON3=%PYTHON3%
echo.

set "HDC="
where hdc >nul 2>&1
if not errorlevel 1 set "HDC=hdc"
if not defined HDC if exist "%LOCALAPPDATA%\Huawei\Sdk\default\openharmony\toolchains\hdc.exe" (
  set "HDC=%LOCALAPPDATA%\Huawei\Sdk\default\openharmony\toolchains\hdc.exe"
)
if not defined HDC if exist "%ProgramFiles%\Huawei\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe" (
  set "HDC=%ProgramFiles%\Huawei\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe"
)
if not defined HDC (
  echo [WARN] hdc not found. After DevEco connects the tablet, run:
  echo        hdc rport tcp:1420 tcp:1420
  echo.
)

echo [1/3] bun install...
call "%BUN%" install
if errorlevel 1 (
  echo [ERROR] bun install failed.
  goto :end
)

echo.
echo [2/3] Starting Vite window - build:packages may take several minutes for WASM...
REM Bind 127.0.0.1 (IPv4): hdc rport connects via IPv4; Vite's default localhost is often [::1] only.
start "OpenPencil Vite :1420" cmd /k "cd /d ""%CD%"" && set ""PATH=%SHIM%;%USERPROFILE%\.bun\bin;%USERPROFILE%\.cargo\bin;%PATH%"" && if defined PYTHON3 set ""PYTHON3=%PYTHON3%"" && ""%BUN%"" run build:packages && ""%BUN%"" run dev -- --host 127.0.0.1"

echo Waiting 20s for build to start...
timeout /t 20 /nobreak >nul

echo.
echo [3/3] hdc rport tcp:1420 tcp:1420
if defined HDC (
  echo Connected targets:
  "%HDC%" list targets
  echo.
  "%HDC%" rport tcp:1420 tcp:1420
  if errorlevel 1 (
    echo [WARN] rport failed. Connect wireless debug, then run:
    echo        hdc rport tcp:1420 tcp:1420
  ) else (
    echo OK - tablet http://127.0.0.1:1420/ -^> PC Vite
  )
) else (
  echo Skipped - hdc not found.
)

echo.
echo Next: wait until the Vite window shows the local URL, then DevEco Run on MatePad.
echo lanUrl must stay http://127.0.0.1:1420/
echo Stop: close the Vite window, then: hdc fport rm tcp:1420 tcp:1420

:end
echo.
echo Window stays open. Type exit to close.
endlocal
