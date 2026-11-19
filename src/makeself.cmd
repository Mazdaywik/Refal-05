@echo off
setlocal
  set MODULES=main generator parser
  set LIBS=LibraryEx R5FW-Parser R5FW-Plainer Platform
  set OPTIONS=-nts -l20

  md ..\bin 2>NUL

  if {%1}=={stable} (
    refc %MODULES%
    md rsl 2>NUL
    move *.rsl rsl >NUL
    set EXECUTABLE=refgo rsl^(%MODULES: =+%^)+%LIBS: =+%
  ) else (
    set EXECUTABLE=..\bin\refal05c.exe
  )

  :: В опцию -o нельзя вставлять %EXECUTABLE%, приводит к ошибке.
  if {%1}=={lambda} (
    call rlmake --debug -o..\bin\refal05c.exe --ref5rsl main.ref
    set OPTIONS=
    echo.
  )

  if {%2}=={and_stop} goto :EOF

  call ..\c-plus-plus.conf.cmd
  set R05PATH=..\lib
  call :PVS_START_MONITOR
  echo Y|%EXECUTABLE% %OPTIONS% %MODULES% %LIBS% refal05bif refal05rts
  if exist main.exe move main.exe refal05c.exe
  if exist a.exe move a.exe refal05c.exe
  if exist *.obj erase *.obj
  if exist *.tds erase *.tds

  if exist refal05c.exe (
    move refal05c.exe ..\bin >NUL
  ) else (
    copy NUL fail.txt
  )

  md cfiles 2>NUL
  move *.c cfiles >NUL
  rem Завершаем мониторинг только после перемещения сгенерированных .c-файлов,
  rem чтобы избежать их проверки
  call :PVS_END_MONITOR

  if exist fail.txt (
    erase fail.txt
    exit /b 1
  )
endlocal
goto :EOF


:PVS_START_MONITOR
  if exist "%R05_PVS_PATH%\CLMonitor.exe" (
    "%R05_PVS_PATH%\CLMonitor.exe" monitor
  )
goto :EOF


:PVS_END_MONITOR
  if not exist "%R05_PVS_PATH%\CLMonitor.exe" goto :EOF
  "%R05_PVS_PATH%\CLMonitor.exe" analyze ^
    -c settings\pvsconfig.pvsconfig ^
    --settings settings\pvssettings.xml ^
    -l report.plog

  "%R05_PVS_PATH%\PlogConverter.exe" ^
    --settings settings\pvssettings.xml ^
    report.plog -t json
  "%R05_PVS_PATH%\HtmlGenerator.exe" ^
    --noHelpMessages ^
    -a "GA:1,2,3;OP:1,2,3" ^
    report.plog.json -t errorfile -w
  if errorlevel 1 (
    copy NUL fail.txt
  )

  erase report.plog report.dpn report.plog.json
goto :EOF
