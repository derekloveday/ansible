#!/usr/bin/env zsh

function display_path() {
  path_name=$1
  echo -e ${path_name//:/\\n}
}

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
  test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
  alias grep="grep --color=auto"
  alias egrep="egrep --color=auto"
  alias fgrep="fgrep --color=auto"
fi

alias cp="cp -i"
alias df="df -kTh"
alias dirsize="find . -maxdepth 1 -type d 2>/dev/null | xargs du -hs 2>/dev/null"
alias du="du -ckh --max-depth=1 2>/dev/null | sort -h"
alias empty="rm --recursive --verbose --force ~/.local/share/Trash/files/*"
alias free='free -m'                      # show sizes in MB
alias git="git --no-pager"
alias h="history"
alias hl="rg --passthru"
alias j="jobs -l"
alias less="less -R"
if (( $+commands[eza] )); then
  alias l="eza -lahgBF --color=auto --group-directories-first --time-style '+%Y-%m-%d %H:%M:%S'"
  alias la="eza -ABF --color=auto --group-directories-first --time-style '+%Y-%m-%d %H:%M:%S'"
  alias ll="eza -lhgBF --git --color=auto --group-directories-first --time-style '+%Y-%m-%d %H:%M:%S'"
  alias lla="eza -lhgABF --git --color=auto --group-directories-first --time-style '+%Y-%m-%d %H:%M:%S'"
  alias lr="eza -lhgRBF --git --sort=modified --color=auto --group-directories-first --time-style '+%Y-%m-%d %H:%M:%S'"
  alias lrt="eza -lhgrBF --git --sort=modified --color=auto --group-directories-first --time-style '+%Y-%m-%d %H:%M:%S'"
  alias ls="eza -hgBF --color=auto --group-directories-first --time-style '+%Y-%m-%d %H:%M:%S'"
  alias lsa="eza -lahgBF --color=auto --group-directories-first --time-style '+%Y-%m-%d %H:%M:%S'"
  alias lsr="eza -lhgrBF --git  --sort=size --color=auto --group-directories-first --time-style '+%Y-%m-%d %H:%M:%S'"
else
  alias ls="ls"
  alias l="ls -lahF"
  alias la="ls -AF"
  alias ll="ls -lhF"
  alias lla="ls -lAhF"
  alias lr="ls -lRthF"
  alias lrt="ls -lrthF"
  alias lsa="ls -lahF"
  alias lsr="ls -lrShF"
fi

alias man="MAN_KEEP_FORMATTING=1 man"
alias more="less"
alias mkdir="mkdir -p"
alias mv="mv -i"
# get top process eating memory
alias psmem='ps auxf | sort -nr -k 4 | head -5'

# get top process eating cpu ##
alias pscpu='ps auxf | sort -nr -k 3 | head -5'
alias rm="rm -i"
alias rsync="rsync --progress"
alias tree="tree -Csuh"
alias which="type -a"

alias path="display_path $PATH"
alias libpath="display_path  $LS_LIBRARY_PATH"


# alias dvolumes='docker ps -a --format "{{ .ID }}" | xargs -I {} docker inspect --format="{{ .Name }}{{ printf \"\n\" }}{{ range .Mounts }}{{ printf \"\n\t\" }}{{ .Type }} {{ if eq .Type \"bind\" }}{{ .Source }}{{ end }}{{ .Name }} => {{ .Destination }}{{ end }}{{ printf \"\n\" }}" {}'

# alias dports='docker ps -a --format "{{ .ID }}" | xargs -I {} docker inspect --format="{{ .Name }}{{ printf \"\n\" }}{{ range \$p, \$conf := .NetworkSettings.Ports }}{{ printf \"\n\t\" }}{{ \$p }} => {{ (index \$conf 0).HostIp }}{{printf \":\" }}{{ (index \$conf 0).HostPort }}{{ end }}{{ printf \"\n\" }}" {}'
# alias dpc="docker rm $(docker ps -aq)"

alias npm-install="NODE_TLS_REJECT_UNAUTHORIZED=0 npm install"
alias npm-tree="npm ls --all"

# systemd
alias list_systemctl="systemctl list-unit-files --state=enabled"
