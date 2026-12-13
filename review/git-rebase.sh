#!/bin/bash

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

TO_CLEAN=`git clean -n`

if [ ! -z "$TO_CLEAN" ]; then
    printf "${RED}Your current git state is not clean, tidy up your work first:${NC}\n${TO_CLEAN}\n"
    exit 1
fi

CURRENT=`git symbolic-ref --short HEAD`
ORIGIN=`git show-branch | grep -v $(git rev-parse --abbrev-ref HEAD) | head -n1 | sed 's/.*\[\(.*\)].*/\1/'`
REBASE_AGAINST=`git merge-base ${CURRENT} ${ORIGIN}`

printf "${GREEN}Current branch '${CURRENT}' originates from '${ORIGIN}'...${NC}\n"

printf "${GREEN}Fetching origin branch...${NC}\n"
git fetch origin ${ORIGIN}

printf "${GREEN}Rebasing current branch against origin...${NC}\n"
git rebase ${ORIGIN}

printf "${GREEN}Rebasing against last commit from origin branch ${REBASE_AGAINST}...${NC}\n"
git rebase -i ${REBASE_AGAINST}