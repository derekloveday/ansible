#!/usr/bin/env zsh

alias update='sudo dnf upgrade -y && sudo dnf autoremove -y'
if command -v task &> /dev/null; then
  alias update='task -g upgrade'
fi
