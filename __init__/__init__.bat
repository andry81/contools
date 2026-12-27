@echo off

if "%CMDEXTVERSION%" == "" (
  echo;%0: error: `cmd.exe` extensions must be enabled.
  "%SystemRoot%\System32\cmd.exe" /D /c exit 255 & goto : 2>nul & rem `exit /b 255` replacement for disabled extensions
) >&2

if "!!" == "" (
  echo;%~nx0: error: delayed expansion extension must be disabled.
  exit /b 255
) >&2

if /i "%CONTOOLS_PROJECT_ROOT_INIT0_DIR%" == "%~dp0" exit /b 0

set "CONTOOLS_PROJECT_ROOT_INIT0_DIR=%~dp0"

rem cast to integer
set /A NEST_LVL+=0

rem Initialize externals
if defined CONTOOLS_INIT_EXTERNALS set /A CONTOOLS_INIT_EXTERNALS+=0

rem Initialize with verbose
if defined INIT_VERBOSE set /A INIT_VERBOSE+=0

rem Do not make a file or a directory
if defined NO_GEN set /A NO_GEN+=0

rem Do not make a log directory or a log file
if defined NO_LOG set /A NO_LOG+=0

rem Do not make a log output or stdio duplication into files
if defined NO_LOG_OUTPUT set /A NO_LOG_OUTPUT+=0

rem Do change code page
if defined USE_CHCP set /A USE_CHCP+=0

call "%%~dp0canonical_path_if_ndef.bat" CONTOOLS_PROJECT_ROOT                   "%%~dp0.."
call "%%~dp0canonical_path_if_ndef.bat" CONTOOLS_PROJECT_EXTERNALS_ROOT         "%%CONTOOLS_PROJECT_ROOT%%/_externals"

if not exist "%CONTOOLS_PROJECT_EXTERNALS_ROOT%\*" (
  echo;%~nx0: error: CONTOOLS_PROJECT_EXTERNALS_ROOT directory does not exist: "%CONTOOLS_PROJECT_EXTERNALS_ROOT%".
  exit /b 255
) >&2

call "%%~dp0canonical_path_if_ndef.bat" PROJECT_OUTPUT_ROOT                     "%%CONTOOLS_PROJECT_ROOT%%/_out"
call "%%~dp0canonical_path_if_ndef.bat" PROJECT_LOG_ROOT                        "%%CONTOOLS_PROJECT_ROOT%%/.log"

call "%%~dp0canonical_path_if_ndef.bat" CONTOOLS_PROJECT_INPUT_CONFIG_ROOT      "%%CONTOOLS_PROJECT_ROOT%%/_config"
call "%%~dp0canonical_path_if_ndef.bat" CONTOOLS_PROJECT_OUTPUT_CONFIG_ROOT     "%%PROJECT_OUTPUT_ROOT%%/config/contools"

rem retarget externals of an external project

if %CONTOOLS_INIT_EXTERNALS%0 NEQ 0 (
  call "%%~dp0canonical_path_if_ndef.bat" CONTOOLS_UTILS_PROJECT_EXTERNALS_ROOT   "%%CONTOOLS_PROJECT_EXTERNALS_ROOT%%"
  call "%%~dp0canonical_path_if_ndef.bat" TACKLELIB_PROJECT_EXTERNALS_ROOT        "%%CONTOOLS_PROJECT_EXTERNALS_ROOT%%"
  call "%%~dp0canonical_path_if_ndef.bat" SVNCMD_PROJECT_EXTERNALS_ROOT           "%%CONTOOLS_PROJECT_EXTERNALS_ROOT%%"
)

rem CAUTION:
rem   Only `CONTOOLS_ROOT` variable is available from here.
rem
call "%%~dp0canonical_path_if_ndef.bat" CONTOOLS_ROOT                           "%%CONTOOLS_PROJECT_ROOT%%/scripts/tools"

call "%%CONTOOLS_ROOT%%/std/get_windows_version.bat" || exit /b

rem Windows XP is minimal
call "%%CONTOOLS_ROOT%%/std/check_windows_version.bat" 5 1 || exit /b

if %NO_GEN%0 EQU 0 (
  call "%%CONTOOLS_ROOT%%/build/mkdir_if_notexist.bat" "%%CONTOOLS_PROJECT_OUTPUT_CONFIG_ROOT%%" || exit /b
)

if not defined LOAD_CONFIG_VERBOSE if %INIT_VERBOSE%0 NEQ 0 set LOAD_CONFIG_VERBOSE=1

rem NOTE:
rem   After the config load, all the variables additionally to the `CONTOOLS_ROOT` variable would be available from here.
rem
if %NO_GEN%0 EQU 0 (
  call "%%CONTOOLS_ROOT%%/build/load_config_dir.bat" -+ %%* -gen_user_config -use_os_params -- "%%CONTOOLS_PROJECT_INPUT_CONFIG_ROOT%%" "%%CONTOOLS_PROJECT_OUTPUT_CONFIG_ROOT%%" || exit /b
) else call "%%CONTOOLS_ROOT%%/build/load_config_dir.bat" -+ %%* -use_os_params -- "%%CONTOOLS_PROJECT_INPUT_CONFIG_ROOT%%" "%%CONTOOLS_PROJECT_OUTPUT_CONFIG_ROOT%%" || exit /b

rem init external projects

if %CONTOOLS_INIT_EXTERNALS%0 NEQ 0 (
  call "%%CONTOOLS_ROOT%%/std/call_if_exist.bat" "%%CONTOOLS_PROJECT_EXTERNALS_ROOT%%/contools--utils/__init__/__init__.bat" %%* || exit /b
  call "%%CONTOOLS_ROOT%%/std/call_if_exist.bat" "%%CONTOOLS_PROJECT_EXTERNALS_ROOT%%/tacklelib/__init__/__init__.bat" %%* || exit /b
  call "%%CONTOOLS_ROOT%%/std/call_if_exist.bat" "%%CONTOOLS_PROJECT_EXTERNALS_ROOT%%/svncmd/__init__/__init__.bat" %%* || exit /b
)

if %NO_GEN%0 EQU 0 (
  call "%%CONTOOLS_BUILD_TOOLS_ROOT%%/mkdir_if_notexist.bat" "%%PROJECT_OUTPUT_ROOT%%" || exit /b
)

if defined CHCP if %CHCP% EQU 65000 (
  echo;%~nx0: error: CHCP code page must not be 65000.
  exit /b 255
) >&2

if %USE_CHCP%0 NEQ 0 (
  if defined CHCP call "%%CONTOOLS_ROOT%%/std/chcp.bat" %%CHCP%%
)

rem installation checks

if %CONTOOLS_PROJECT_INSTALL%0 NEQ 0 goto IGNORE_CONTOOLS_PROJECT_INSTALLATION_CHECK

if not exist "\\?\%SystemRoot%\System64\*" (
  echo;%~nx0: error: `System64` directory link is not installed: "%SystemToot%\System64"
  echo;%~nx0: info: run `_install.bat` from `contools` project to install.
  exit /b 255
) >&2

:IGNORE_CONTOOLS_PROJECT_INSTALLATION_CHECK

exit /b 0
