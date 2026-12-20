@echo off
setlocal enabledelayedexpansion

set "REPO_DIR=D:\ComfyUI_windows_portable\ComfyUI\output\z-image_foodzz\prompt_creator\generated_wallpapers\pintrest_poster"
set "CSV_SCRIPT=%REPO_DIR%\generate_pinterest_csv.py"
set "COUNTER_FILE=%REPO_DIR%\.batch_counter"

cd /d "%REPO_DIR%" || (
    echo [ERROR] Could not access repo folder.
    pause
    exit /b 1
)

echo === Checking git status ===
git status -s

:: Use custom commit message if passed (e.g. push_and_generate_csv.bat "batch5"), otherwise auto-increment
if not "%~1"=="" (
    set "COMMIT_MSG=%~1"
) else (
    if exist "%COUNTER_FILE%" (
        set /p BATCH_NUM=<"%COUNTER_FILE%"
    ) else (
        set "BATCH_NUM=0"
    )
    set /a BATCH_NUM+=1
    set "COMMIT_MSG=batch!BATCH_NUM!"
)

echo.
echo === Staging changes ===
git add .
if errorlevel 1 (
    echo [ERROR] git add failed.
    pause
    exit /b 1
)

:: Only commit & push if there are staged changes
git diff --cached --quiet
if errorlevel 1 (
    echo === Committing as "%COMMIT_MSG%" ===
    git commit -m "%COMMIT_MSG%"
    if errorlevel 1 (
        echo [ERROR] git commit failed.
        pause
        exit /b 1
    )

    if "%~1"=="" (
        > "%COUNTER_FILE%" echo !BATCH_NUM!
    )

    echo === Pushing to origin ===
    git push origin
    if errorlevel 1 (
        echo [ERROR] git push failed. CSV will not be generated from unpushed files.
        pause
        exit /b 1
    )
) else (
    echo No new changes to commit. Skipping commit and push.
)

echo.
echo === Generating Pinterest CSV ===
python "%CSV_SCRIPT%"
if errorlevel 1 (
    echo [ERROR] CSV generation failed.
    pause
    exit /b 1
)

echo.
echo Done!
pause
