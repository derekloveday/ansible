#!/usr/bin/env zsh

# color codes
export RESTORE=$(printf '\033[0m')
export NC=$(printf '\033[0m')
export BLACK=$(printf '\033[00;30m')
export RED=$(printf '\033[00;31m')
export GREEN=$(printf '\033[00;32m')
export YELLOW=$(printf '\033[00;33m')
export BLUE=$(printf '\033[00;34m')
export PURPLE=$(printf '\033[00;35m')
export CYAN=$(printf '\033[00;36m')
export SEA=$(printf '\033[38;5;49m')
export LIGHTGRAY=$(printf '\033[00;37m')
export LBLACK=$(printf '\033[01;30m')
export LRED=$(printf '\033[01;31m')
export LGREEN=$(printf '\033[01;32m')
export LYELLOW=$(printf '\033[01;33m')
export LBLUE=$(printf '\033[01;34m')
export LPURPLE=$(printf '\033[01;35m')
export LCYAN=$(printf '\033[01;36m')
export WHITE=$(printf '\033[01;37m')
export OVERWRITE='\e[1A\e[K'

#emoji codes
export CHECK_MARK="${GREEN}\xE2\x9C\x94${NC}"
export X_MARK="${RED}\xE2\x9C\x96${NC}"
export PIN="${RED}\xF0\x9F\x93\x8C${NC}"
export CLOCK="${GREEN}\xE2\x8C\x9B${NC}"
export ARROW="${SEA}\xE2\x96\xB6${NC}"
export BOOK="${RED}\xF0\x9F\x93\x8B${NC}"
export HOT="${ORANGE}\xF0\x9F\x94\xA5${NC}"
export WARNING="${RED}\xF0\x9F\x9A\xA8${NC}"
export RIGHT_ANGLE="${GREEN}\xE2\x88\x9F${NC}"

export LESS_TERMCAP_mb="${LRED}"
export LESS_TERMCAP_md="${LRED}"
export LESS_TERMCAP_me="${RESTORE}"
export LESS_TERMCAP_se="${RESTORE}"
export LESS_TERMCAP_so=$'\e[1;33;44m'
export LESS_TERMCAP_ue="${RESTORE}"
export LESS_TERMCAP_us=$'\e[4;1;32m'
export LESS_TERMCAP_mr=$'\e[7m'
export LESS_TERMCAP_mh=$'\e[2m'
export LESS_TERMCAP_ZN=$'\e[74m'
export LESS_TERMCAP_ZV=$'\e[75m'
export LESS_TERMCAP_ZO=$'\e[73m'
export LESS_TERMCAP_ZW=$'\e[75m'
export MANPAGER='less -R'
export GROFF_NO_SGR=1
