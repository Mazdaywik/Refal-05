@echo off
setlocal
if {%1}=={lambda} (
  set STABLE=lambda
) else (
  set STABLE=stable
)
if not exist develop.conf.cmd (
  copy lib\develop.conf.cmd.template develop.conf.cmd
)
cd src
call makeself.cmd %STABLE% || exit /b 1
call makeself.cmd || exit /b 1
cd ..\autotests
call run.cmd
cd ..
endlocal
