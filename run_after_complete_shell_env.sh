#!/bin/sh

SH=
if [ -n "${SHELL:-}" ]; then
    SH=$(basename "$SHELL")
fi

echo "INFO: $0"
echo "INFO: shell = ${SH}"

if [ "$SH" = "bash" ]; then
    test -f .profile && ln -sf .profile .bashrc
fi

if [ "$SH" = "zsh" ]; then
    test -f .profile && ln -sf .profile .zshrc
    ov --completion zsh > ${HOMEBREW_PREFIX}/share/zsh/site-functions/_ov
fi


