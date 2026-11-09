#!/bin/bash
(
  MODULES="main generator parser"
  LIBS="LibraryEx R5FW-Parser R5FW-Plainer Platform"
  OPTIONS='-nts -l20'

  mkdir -p ../bin

  if [[ "$1" == "stable" ]]; then
    refc ${MODULES}
    mkdir -p rsl
    mv *.rsl rsl
    EXECUTABLE="refgo rsl(${MODULES// /+})+${LIBS// /+}"
  else
    EXECUTABLE="../bin/refal05c"
  fi

  if [[ "$1" == "lambda" ]]; then
    rlmake --debug -o${EXECUTABLE} --ref5rsl main.ref
    OPTIONS=
    echo
  fi

  if [[ "$2" == "and_stop" ]]; then
    exit
  fi

  if
    $R05_ENABLE_PVS_STUDIO \
    && ( pvs-studio-analyzer --version && strace --version ) &>/dev/null
  then
    EXECUTABLE="pvs-studio-analyzer trace -- $EXECUTABLE"
  fi

  source ../c-plus-plus.conf.sh
  export R05CFLAGS="-orefal05c $R05CFLAGS"
  export R05PATH=../lib
  echo Y | ${EXECUTABLE} ${OPTIONS} ${MODULES} ${LIBS} refal05bif refal05rts

  # Копирование необходимо при компиляции при помощи Cygwin или MSYS,
  # поскольку на платформе Windows невозможно перезаписать исполнимый
  # файл, если соответствующая ему программма выполняется.
  # Поэтому создаём файл в текущей папке и перекладываем в ../bin
  if [ -e refal05c ]; then
    mv refal05c ../bin
  else
    touch fail.txt
  fi

  mkdir -p cfiles
  mv *.c cfiles

  # Завершаем мониторинг только после перемещения сгенерированных .c-файлов,
  # чтобы избежать их проверки
  if $R05_ENABLE_PVS_STUDIO && pvs-studio-analyzer --version &>/dev/null; then
    pvs-studio-analyzer analyze \
      --quiet \
      -a 'GA;OP' \
      -o report.log \
      -R settings/pvsconfig.pvsconfig
    plog-converter report.log \
      --noHelpMessages \
      -a 'GA:1,2,3;OP:1,2,3' \
      -t errorfile -w \
      || touch fail.txt
    rm report.log strace_out
  fi

  if [ -e fail.txt ]; then
    rm fail.txt
    exit 1
  fi
)
