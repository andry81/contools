* README_EN.txt
* 2026.12.10
* contools

1. DESCRIPTION
2. LICENSE
3. REPOSITORIES
4. CATALOG CONTENT DESCRIPTION
5. PREREQUISITES
6. DEPENDENCIES
7. EXTERNALS
8. DEPLOY
9. TESTS
10. AUTHOR

-------------------------------------------------------------------------------
1. DESCRIPTION
-------------------------------------------------------------------------------
Library of Windows Batch scripts (.bat, .cmd, cmd.exe) and Visual Basic scripts
(.vbs).

The rest is extracted into standalone repositories beginning by `contools--`.

To search on the GitHub:

  https://github.com/andry81?tab=repositories&q=contools

-------------------------------------------------------------------------------
2. LICENSE
-------------------------------------------------------------------------------
The MIT license (see included text file "license.txt" or
https://en.wikipedia.org/wiki/MIT_License)

-------------------------------------------------------------------------------
3. REPOSITORIES
-------------------------------------------------------------------------------
Primary:
  * https://github.com/andry81/contools/branches
    https://github.com/andry81/contools.git
First mirror:
  * https://sf.net/p/contools/contools/ci/master/tree
    https://git.code.sf.net/p/contools/contools
Second mirror:
  * https://gitlab.com/andry81/contools/-/branches
    https://gitlab.com/andry81/contools.git

-------------------------------------------------------------------------------
4. CATALOG CONTENT DESCRIPTION
-------------------------------------------------------------------------------

<root>
 |
 +- /`._install`
 |  | #
 |  | # Installation files directory.
 |  |
 |  +- `__init__.bat`
 |  |   #
 |  |   # A project directory installation initialization script dependent on
 |  |   # `contools` project.
 |  |
 |  +- `script_init.bat`
 |      #
 |      # A project script installation initialization script dependent on
 |      # `contools` project.
 |
 +- /`.log`
 |    #
 |    # Log files directory, where does store all log files from all scripts
 |    # including all nested projects.
 |
 +- /`__init__`
 |  | #
 |  | # Initialization scripts for a directory.
 |  |
 |  +- `__init__.bat`
 |  |   #
 |  |   # A directory initialization script.
 |  |
 |  +- `script_init.bat`
 |      #
 |      # A script initialization script.
 |
 +- /`_externals`
 |    #
 |    # Immediate external projects catalog which could not be moved into the
 |    # 3dparty dependencies catalog.
 |
 +- /`_config`
 |  | #
 |  | # Directory with input configuration files.
 |  |
 |  +- `config.system.vars.in`
 |  |   #
 |  |   # Template file with system set of environment variables
 |  |   # designed to be stored in a version control system.
 |  |
 |  +- `config.0.vars.in`
 |      #
 |      # Template file with user set of environment variables
 |      # designed to be stored in a version control system.
 |
 +- /`_out`
 |    #
 |    # Output directory for all files.
 |
 +- /`scripts`
 |    #
 |    # The root for all scripts and tools excluding external and internal.
 |
 +- /`tools`
 |    #
 |    # Internal (shared) script tools.
 |
 +- `*.bat`
      #
      # The `contools` project maintain scripts.

-------------------------------------------------------------------------------
5. PREREQUISITES
-------------------------------------------------------------------------------
Currently used these set of prerequisites to run with or from:

1. OS platforms
2. Interpreters

1. OS platforms:

* Windows XP x86 SP3/x64 SP2
* Windows 7+

2. Interpreters:

* Windows Script Host 5.8+
  - standard implementation to run vbs scripts

-------------------------------------------------------------------------------
6. DEPENDENCIES
-------------------------------------------------------------------------------
N/A

-------------------------------------------------------------------------------
7. EXTERNALS
-------------------------------------------------------------------------------
See details in `README_EN.txt` in `externals` project:

https://github.com/andry81/externals

-------------------------------------------------------------------------------
8. DEPLOY
-------------------------------------------------------------------------------
To run specific Windows Batch scripts (.bat) you should run the installation
script:

* _install.bat`

You must use `__init__.bat` and `script_init.bat` scripts from `._install`
sub directory if want to install a project dependent on `contools` project.

NOTE:
  The `__init__.bat` from your project must be called at first to properly
  initialize `CONTOOLS_PROJECT_EXTERNALS_ROOT` variable.

NOTE:
  The `__init__.bat` script basically must not consume a command line arguments
  because makes an initialization for a group of scripts of a directory it
  represents. For this reason the `script_init.bat` exists.

-------------------------------------------------------------------------------
9. TESTS
-------------------------------------------------------------------------------
* bat scripts tests:

  ** scripts/tests/manual/bat

    Can form a log file meaning that it must be compared to a previous log file
    to detect a test pass, failure or change.

  ** scripts/tests/unit/bat

    Does an automatic test pass, failure or change detection.
    A test can be skipped depending on the OS version.

  ** scripts/tests/probe/bat

    Probes a different limits or calculates a value.
    Has the same meaning as a manual test, but additionally does output values
    to be registered to compare with later.

  ** scripts/tests/bench/bat

    Benches a script, an expression or a built-in performance.

All categories of tests does form a log if is ran from the `all` scripts.

Tests sub categories:

* Tests for regular scripts.

  Format:

    test_<scope>__<name>[_!exclusive]/     (directory)
    test_<scope>__<name>[_!exclusive].bat  (file)

* Tests for generics or built-ins.

  Format:

    test__<name>[_!exclusive]/     (directory)
    test__<name>[_!exclusive].bat  (file)

The `_!exclusive` suffix does use to exclude a test (a directory or a file)
from run by `all` scripts.

An exclusive test must run manually and can form a standalone log file.

-------------------------------------------------------------------------------
10. AUTHOR
-------------------------------------------------------------------------------
Andrey Dibrov (andry at inbox dot ru)
