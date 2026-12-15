#!/bin/sh

if [ "$#" -ne 1 ]; then
  echo "usage: $0 HOMEBREW_PREFIX" >&2
  exit 1
fi

GNUBIN_PATH=""
for p in $(find $1 -name gnubin -type d); do
  GNUBIN_PATH=${p}:${GNUBIN_PATH}
done 

echo PATH=${GNUBIN_PATH%:}:'${PATH}'
