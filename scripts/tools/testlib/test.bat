@echo off & goto DOC_END

rem USAGE:
rem   test.bat <commmand-line>...
rem
rem Description:
rem   See `REDME_EN.txt` file for the details.
rem
rem CAUTION:
rem   We must use an uniform code page to avoid a code page change between
rem   calls and so accidental recode on a file read/write.
:DOC_END

if "!!" == "" (
  echo;%~nx0: error: delayed expansion extension must be disabled.
  exit /b 255
) >&2

setlocal DISABLEDELAYEDEXPANSION & set "TEST_PREV_ERROR=%ERRORLEVEL%"

if %TESTLIB__INIT%0 EQU 0 (
  echo;%~nx0: error: test is not initialized.
  exit /b 255
) >&2

if not defined TESTLIB__CHCP_EXE (
  echo;%~nx0: error: `TESTLIB__CHCP_EXE` is not initialized.
  exit /b 255
) >&2

if not defined SETUP_CP goto SKIP_SETUP_CP

rem reread current code page for each test, before run and after run

rem reads the current code page into `TESTLIB__CURRENT_CP` variable
call "%%CONTOOLS_TESTLIB_ROOT%%/.impl/getcp.bat"

rem calls to `set_inner_cp.bat` at the beginning
call "%%CONTOOLS_TESTLIB_ROOT%%/.impl/update_locals.bat" "%%TEST_SCRIPT_SHARED_VARS_FILE_PATH%%" TESTLIB__PREV_CP TESTLIB__CURRENT_CP

:SKIP_SETUP_CP

set "TESTLIB__EXEC_ON_ENDLOCAL="

call :MAIN %%*
set TEST_LAST_ERROR=%ERRORLEVEL%

call "%%CONTOOLS_TESTLIB_ROOT%%/.impl/save_locals.bat" "%%TEST_SCRIPT_SHARED_VARS_FILE_PATH%%"
call "%%CONTOOLS_TESTLIB_ROOT%%/.impl/update_locals.bat" "%%TEST_SCRIPT_SHARED_VARS_FILE_PATH%%" TEST_LAST_ERROR TEST_IMPL_ERROR
copy /Y /B "%TEST_SCRIPT_SHARED_VARS_FILE_PATH%" "%TEST_SCRIPT_TEST_VARS_FILE_PATH%" >nul

rem restores a previous code page (`TESTLIB__PREV_CP`) if is different with the inner code page
if defined SETUP_CP call "%%CONTOOLS_TESTLIB_ROOT%%/.impl/set_prev_cp.bat"

rem Drop internal variables but use some changed value(s) for the return
(
  endlocal

  set "TEST_LAST_ERROR=%TEST_LAST_ERROR%"
  set "TESTLIB__OVERALL_SKIPPED_TESTS=%TESTLIB__OVERALL_SKIPPED_TESTS%"
  set "TESTLIB__OVERALL_PASSED_TESTS=%TESTLIB__OVERALL_PASSED_TESTS%"
  set "TESTLIB__OVERALL_TESTS=%TESTLIB__OVERALL_TESTS%"
  set "TESTLIB__CURRENT_SKIPPED_TESTS=%TESTLIB__CURRENT_SKIPPED_TESTS%"
  set "TESTLIB__CURRENT_PASSED_TESTS=%TESTLIB__CURRENT_PASSED_TESTS%"
  set "TESTLIB__CURRENT_TESTS=%TESTLIB__CURRENT_TESTS%"
  set "TESTLIB__TEST_ORDER_NUMBER=%TESTLIB__TEST_ORDER_NUMBER%"

  rem return user declared variables
  %TESTLIB__EXEC_ON_ENDLOCAL%
)

exit /b %TEST_LAST_ERROR%

:MAIN
call "%%CONTOOLS_TESTLIB_ROOT%%/.impl/load_locals.bat" "%%TEST_SCRIPT_SHARED_VARS_FILE_PATH%%"

rem return code from a user test script handler
set TEST_LAST_ERROR=0

rem return code from a user test script implementation (`impl.bat`)
set TEST_IMPL_ERROR=0

set "TESTLIB__TEST_STATUS_MSG="

set /A TESTLIB__CURRENT_TESTS+=1
set /A TESTLIB__OVERALL_TESTS+=1

if %TESTLIB__OVERALL_TESTS% GTR %TESTLIB__CURRENT_TESTS% (
  set "TESTLIB__TEST_ORDER_NUMBER=%TESTLIB__OVERALL_TESTS%'%TESTLIB__CURRENT_TESTS%"
) else set "TESTLIB__TEST_ORDER_NUMBER=%TESTLIB__CURRENT_TESTS%"

rem call user initialization script
if exist "%TEST_SCRIPT_HANDLERS_DIR%/.%TEST_SCRIPT_FILE_NAME%/init%TEST_SCRIPT_FILE_EXT%" (
  call "%%TEST_SCRIPT_HANDLERS_DIR%%/.%%TEST_SCRIPT_FILE_NAME%%/init%%TEST_SCRIPT_FILE_EXT%%" %%* || ( call set "TEST_LAST_ERROR=%%ERRORLEVEL%%" & goto TEST_REPORT )
) else if not "%TEST_SCRIPT_HANDLERS_DIR%" == "%TEST_SCRIPT_FILE_DIR%" (
  if exist "%TEST_SCRIPT_HANDLERS_DIR%/init%TEST_SCRIPT_FILE_EXT%" (
    call "%%TEST_SCRIPT_HANDLERS_DIR%%/init%%TEST_SCRIPT_FILE_EXT%%" %%* || ( call set "TEST_LAST_ERROR=%%ERRORLEVEL%%" & goto TEST_REPORT )
  )
)

rem restores a previous code page (`TESTLIB__PREV_CP`) if is different with the inner code page
if defined SETUP_CP call "%%CONTOOLS_TESTLIB_ROOT%%/.impl/set_prev_cp.bat"

if %TEST_IMPL_SKIP% NEQ 0 goto TEST_EXIT

rem call user implementation script
if exist "%TEST_SCRIPT_HANDLERS_DIR%/.%TEST_SCRIPT_FILE_NAME%/impl%TEST_SCRIPT_FILE_EXT%" (
  call "%%TEST_SCRIPT_HANDLERS_DIR%%/.%%TEST_SCRIPT_FILE_NAME%%/impl%%TEST_SCRIPT_FILE_EXT%%" || ( call set "TEST_LAST_ERROR=%%ERRORLEVEL%%" & goto TEST_EXIT )
) else (
  rem the one big IF+AND operator
  (
    if not "%TEST_SCRIPT_HANDLERS_DIR%" == "%TEST_SCRIPT_FILE_DIR%" ( call; ) else call
  ) && (
    if exist "%TEST_SCRIPT_HANDLERS_DIR%/impl%TEST_SCRIPT_FILE_EXT%" ( call; ) else call
  ) && (
    ( call "%%TEST_SCRIPT_HANDLERS_DIR%%/impl%%TEST_SCRIPT_FILE_EXT%%" ) || ( call set "TEST_LAST_ERROR=%%ERRORLEVEL%%" & goto TEST_EXIT )
  )
) || (
  echo;%~nx0: error: test script implementation is not found: "%TEST_SCRIPT_FILE_NAME%".
  set "TEST_LAST_ERROR=255"
) >&2

:TEST_EXIT
if %TEST_IMPL_SKIP% NEQ 0 set TEST_IMPL_ERROR=-1

rem call user exit script
if exist "%TEST_SCRIPT_HANDLERS_DIR%/.%TEST_SCRIPT_FILE_NAME%/exit%TEST_SCRIPT_FILE_EXT%" (
  call "%%TEST_SCRIPT_HANDLERS_DIR%%/.%%TEST_SCRIPT_FILE_NAME%%/exit%%TEST_SCRIPT_FILE_EXT%%" || ( call set "TEST_LAST_ERROR=%%ERRORLEVEL%%" & goto TEST_REPORT )
) else if not "%TEST_SCRIPT_HANDLERS_DIR%" == "%TEST_SCRIPT_FILE_DIR%" (
  if exist "%TEST_SCRIPT_HANDLERS_DIR%/exit%TEST_SCRIPT_FILE_EXT%" (
    call "%%TEST_SCRIPT_HANDLERS_DIR%%/exit%%TEST_SCRIPT_FILE_EXT%%" || ( call set "TEST_LAST_ERROR=%%ERRORLEVEL%%" & goto TEST_REPORT )
  )
)

:TEST_REPORT
if not defined SETUP_CP goto SKIP_SETUP_CP

rem reads the current code page into `TESTLIB__CURRENT_CP` variable
call "%%CONTOOLS_TESTLIB_ROOT%%/.impl/getcp.bat"

rem assigns the inner code page if is different with a current code page (`TESTLIB__CURRENT_CP`)
call "%%CONTOOLS_TESTLIB_ROOT%%/.impl/set_inner_cp.bat"

:SKIP_SETUP_CP

if %TEST_IMPL_SKIP% NEQ 0 (
  set /A "TESTLIB__CURRENT_SKIPPED_TESTS+=1" & set /A "TESTLIB__OVERALL_SKIPPED_TESTS+=1" & set "TESTLIB__TEST_STATUS_MSG=SKIPPED"
) else if %TEST_LAST_ERROR% EQU 0 (
  set /A "TESTLIB__CURRENT_PASSED_TESTS+=1" & set /A "TESTLIB__OVERALL_PASSED_TESTS+=1" & set "TESTLIB__TEST_STATUS_MSG=PASSED"
) else set "TESTLIB__TEST_STATUS_MSG=FAILED"

rem call user report script
if exist "%TEST_SCRIPT_HANDLERS_DIR%/.%TEST_SCRIPT_FILE_NAME%/report%TEST_SCRIPT_FILE_EXT%" (
  call "%%TEST_SCRIPT_HANDLERS_DIR%%/.%%TEST_SCRIPT_FILE_NAME%%/report%%TEST_SCRIPT_FILE_EXT%%"
) else (
  rem the one big IF+AND operator
  (
    if not "%TEST_SCRIPT_HANDLERS_DIR%" == "%TEST_SCRIPT_FILE_DIR%" ( call; ) else call
  ) && (
    if exist "%TEST_SCRIPT_HANDLERS_DIR%/report%TEST_SCRIPT_FILE_EXT%" ( call; ) else call
  ) && (
    call "%%TEST_SCRIPT_HANDLERS_DIR%%/report%%TEST_SCRIPT_FILE_EXT%%"
  )
)

rem reset after load
set "TESTLIB__EXEC_ON_ENDLOCAL="

if exist "%TEST_SCRIPT_HANDLERS_DIR%/.%TEST_SCRIPT_FILE_NAME%/return.vars" (
  call "%%CONTOOLS_TESTLIB_ROOT%%/.impl/save_locals.bat" "%%TEST_SCRIPT_RETURN_VARS_FILE_PATH%%" "%%TEST_SCRIPT_HANDLERS_DIR%%/.%%TEST_SCRIPT_FILE_NAME%%/return.vars"
  copy /Y /B "%TEST_SCRIPT_RETURN_VARS_FILE_PATH%" + "%TEST_SCRIPT_SHARED_VARS_FILE_PATH%" "%TEST_SCRIPT_SHARED_VARS_FILE_PATH_TMP%" >nul
  move /Y "%TEST_SCRIPT_SHARED_VARS_FILE_PATH_TMP%" "%TEST_SCRIPT_SHARED_VARS_FILE_PATH%" >nul
  call "%%CONTOOLS_ROOT%%/std/set_vars_from_file_as_cmdline.bat" TESTLIB__EXEC_ON_ENDLOCAL "%TEST_SCRIPT_HANDLERS_DIR%/.%TEST_SCRIPT_FILE_NAME%/return.vars"
) else if not "%TEST_SCRIPT_HANDLERS_DIR%" == "%TEST_SCRIPT_FILE_DIR%" (
  if exist "%TEST_SCRIPT_HANDLERS_DIR%/return.vars" (
    call "%%CONTOOLS_TESTLIB_ROOT%%/.impl/save_locals.bat" "%%TEST_SCRIPT_RETURN_VARS_FILE_PATH%%" "%%TEST_SCRIPT_HANDLERS_DIR%%/return.vars"
    copy /Y /B "%TEST_SCRIPT_RETURN_VARS_FILE_PATH%" + "%TEST_SCRIPT_SHARED_VARS_FILE_PATH%" "%TEST_SCRIPT_SHARED_VARS_FILE_PATH_TMP%" >nul
    move /Y "%TEST_SCRIPT_SHARED_VARS_FILE_PATH_TMP%" "%TEST_SCRIPT_SHARED_VARS_FILE_PATH%" >nul
    call "%%CONTOOLS_ROOT%%/std/set_vars_from_file_as_cmdline.bat" TESTLIB__EXEC_ON_ENDLOCAL "%TEST_SCRIPT_HANDLERS_DIR%/return.vars"
  )
)

exit /b 0
