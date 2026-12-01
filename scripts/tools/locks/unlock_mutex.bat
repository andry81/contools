@echo off

setlocal DISABLEDELAYEDEXPANSION

set "LOCK_NAME=%~1"

if defined SCRIPT_TEMP_CURRENT_DIR (
  set "LOCK_PATH=%SCRIPT_TEMP_CURRENT_DIR%"
) else set "LOCK_PATH=%TEMP%"
set "PRE_LOCK_FILE=prelock_mutex0.%LOCK_NAME%"
set "LOCK_DIR=lock_mutex0.%LOCK_NAME%"
set "UNLOCK_DIR=unlock0"
set "UNLOCK_FILE=unlock0"

set "OLD_LOCK_DIR=%LOCK_DIR%.%RANDOM%-%RANDOM%"

:PRE_LOCK_LOOP
rem prelock via redirection to file
set PRE_LOCK_ACQUIRE=0
( ( rem if lock is acquired, then we are in...
    set PRE_LOCK_ACQUIRE=1
    rem clean up if leaked by crash or ctrl-c, won't be removed if already acquired because of lock by current directory in a process of lock_dir_impl.bat
    rename "%LOCK_PATH%\%LOCK_DIR%" "%OLD_LOCK_DIR%" >nul 2>nul && rmdir /S /Q "%LOCK_PATH%\%OLD_LOCK_DIR%" >nul 2>nul

    pushd "%LOCK_PATH%\%LOCK_DIR%\%UNLOCK_DIR%" >nul 2>nul || (
      set LAST_ERROR=-1
      goto EXIT_FROM_PRELOCK
    )
    echo;%UNLOCK_DIR%_%LOCK_NAME% > "%LOCK_PATH%\%LOCK_DIR%\%UNLOCK_DIR%\%UNLOCK_FILE%"
    popd
) 9> "%LOCK_PATH%\%PRE_LOCK_FILE%" ) 2>nul

rem could not prelock operations over the lock directory - somebody is already processing it for locking/unlocking
if %PRE_LOCK_ACQUIRE% NEQ 0 (
  rem directory lock is declared to release under the prelock, now is safe to remove the prelock file
  call :CLEANUP_PRELOCK
  exit /b 0
)

rem rem busy wait for 20 msec
rem call "%%~dp0busy_wait.bat" 20

goto PRE_LOCK_LOOP

:EXIT_FROM_PRELOCK
call :CLEANUP_PRELOCK
exit /b %LAST_ERROR%

:CLEANUP_PRELOCK
rem CAUTION: must check on empty variable to avoid accidental `del /Q ""` case
if defined LOCK_PATH if defined PRE_LOCK_FILE del /F /Q /A:-D "%LOCK_PATH%\%PRE_LOCK_FILE%" >nul 2>nul
exit /b
