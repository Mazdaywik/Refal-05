#!/bin/bash
if [ ! -e c-plus-plus.conf.sh ]; then
  cp lib/c-plus-plus.conf.sh.template c-plus-plus.conf.sh
fi

if [ "$1" == "lambda" ]; then
  STABLE=lambda
else
  STABLE=stable
fi

( cd src && ./makeself.sh $STABLE ) || exit 1
( cd src && ./makeself.sh ) || exit 1
( cd autotests && ./run.sh )
