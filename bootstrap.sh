#!/bin/bash
if [ ! -e develop.conf.sh ]; then
  cp lib/develop.conf.sh.template develop.conf.sh
fi

if [ "$1" == "lambda" ]; then
  STABLE=lambda
else
  STABLE=stable
fi

( cd src && ./makeself.sh $STABLE ) || exit 1
( cd src && ./makeself.sh ) || exit 1
( cd autotests && ./run.sh )
