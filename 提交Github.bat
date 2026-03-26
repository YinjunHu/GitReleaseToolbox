@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

set "MD_FILE=%~dp0提交Github.md"
set "PROJECT_ROOT=%~dp0.."
set "VERSION="
set "COMMIT_MSG="

if not exist "%MD_FILE%" (
    echo [ERROR] Missing file
    goto :end
)

for /f "usebackq tokens=1,* delims=: " %%a in ("%MD_FILE%") do (
    if "%%a"=="版本号" set "VERSION=%%b"
    if "%%a"=="描述" set "COMMIT_MSG=%%b"
)

for /f "tokens=* delims= " %%a in ("!VERSION!") do set "VERSION=%%a"
for /f "tokens=* delims= " %%a in ("!COMMIT_MSG!") do set "COMMIT_MSG=%%a"

if "!VERSION!"=="" ( echo [ERROR] Version not found && goto :end )
if "!COMMIT_MSG!"=="" ( echo [ERROR] Message not found && goto :end )

set "PKG_VER=!VERSION:v=!"

echo.
echo ========================================
echo   Git Release Toolbox
echo ========================================
echo   Version:  !VERSION!
echo   Message:  !COMMIT_MSG!
echo ========================================
echo.

echo [1/5] Check package.json ...
set "PKG_PATH="
cd /d "!PROJECT_ROOT!"
if exist "package.json" (
    set "PKG_PATH=!PROJECT_ROOT!"
) else (
    for /d %%d in (*) do (
        if exist "%%d\package.json" if "!PKG_PATH!"=="" set "PKG_PATH=!PROJECT_ROOT!\%%d"
    )
)
if not "!PKG_PATH!"=="" (
    echo        Found in !PKG_PATH!
    cd /d "!PKG_PATH!"
    call npm version !PKG_VER! --no-git-tag-version --allow-same-version >nul 2>&1
    echo        Updated to !PKG_VER!
) else (
    echo        No package.json, skip
)
cd /d "!PROJECT_ROOT!"

echo [2/5] Write history ...
powershell -ExecutionPolicy Bypass -File "%~dp0write_history.ps1" -MdFile "!MD_FILE!" -Version "!VERSION!" -CommitMsg "!COMMIT_MSG!"
if errorlevel 1 ( echo        Warning: failed ) else ( echo        Done )

echo [3/5] Git add ...
git add -A
echo        Done

echo [4/5] Git commit ...
git commit -m "!COMMIT_MSG!"
if errorlevel 1 echo        Nothing to commit

echo [5/5] Git tag + push ...
git tag -a !VERSION! -m "!COMMIT_MSG!" 2>nul
if errorlevel 1 echo        Tag exists, skip
git push origin main --tags
if errorlevel 1 (
    echo [FAILED] Push failed.
    goto :end
)

echo.
echo ========================================
echo   All done! !VERSION! pushed.
echo ========================================

:end
echo.
echo Press any key to exit...
pause >nul
