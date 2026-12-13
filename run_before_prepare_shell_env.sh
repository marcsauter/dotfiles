#!/bin/sh

echo "INFO: $0"

test -r ${HOME}/.ssh/opkssh/config || (mkdir -p ${HOME}/.ssh/opkssh && touch ${HOME}/.ssh/opkssh/config)
test -r ${HOME}/.ssh/private || mkdir -p ${HOME}/.ssh/private