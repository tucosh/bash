
# define_hhist.sh creates the hhist function to manage bash history.
# www.gnu.org/software/bash/manual/html_node/Bash-History-Builtins.html

# Add this line to .bash_aliases:
# source ~/define_hhist.sh

[[ $- == *i* ]] || return 0

set -o history
HIST_DIR=${HIST_DIR:-$HOME/history}
HISTFILE=${HIST_DIR}/default
HISTSIZE=10000
HISTFILESIZE=$HISTSIZE
HISTCONTROL=ignoreboth:erasedups
HISTIGNORE="hhist:hhist *:pwd"
#HISTTIMEFORMAT="%F %T "
unset HISTTIMEFORMAT

# Disable ~/.bash_sessions on Mac
[[ -e ~/.bash_sessions_disable ]] || touch ~/.bash_sessions_disable


# This prevents exiting from overwriting history file
shopt -s histappend

if [ ! -d "$HIST_DIR" ]; then
  mkdir -p "$HIST_DIR"
  echo ".. created $HIST_DIR"
fi


hhist() {
  local cmd=$1 name
  shift
  case "$cmd" in
    set)
      # Switch HISTFILE, creating it if needed
      name=$1
      if [[ -z $name || $name == */* || $name == .* ]]; then
        echo "..hhist: give a plain history name (no / and no leading .)" >&2
        return 1
      fi
      history -a                       # save the current history first
      HISTFILE="$HIST_DIR/$name"
      if [[ -e $HISTFILE ]]; then
        echo "..hhist: switched to existing $HISTFILE"
      else
        : > "$HISTFILE"
        echo "..hhist: switched to new $HISTFILE"
      fi
      history -c                       # clear memory, then load the new file
      history -r
      declare -F set_title >/dev/null && set_title "histfile: $name"
      ;;
    get)  echo "..hhist: HISTFILE=$HISTFILE" ;;
    a)    history -a ;;                              # append session to HISTFILE
    r)    history -c; history -r ;;                  # reload HISTFILE
    l)    [[ -e $HISTFILE ]] && { wc "$HISTFILE"; ls -l "$HISTFILE"; } ;;
    ls)   ls "$HIST_DIR" ;;
    ll)   ls -l "$HIST_DIR" ;;
    cat)  cat "$HISTFILE" ;;
    tail) tail -n "${1:-25}" "$HISTFILE" ;;
    grep) grep -- "$@" "$HIST_DIR"/* ;;
    *)    echo "usage: hhist set <name>|get|a|r|l|ls|ll|cat|tail [n]|grep <pat>" >&2
          return 1 ;;
  esac
}

# Tab completion
_hhist() {
  local cur=${COMP_WORDS[COMP_CWORD]}
  if (( COMP_CWORD == 1 )); then
    COMPREPLY=( $(compgen -W "set get a r l ls ll cat tail grep" -- "$cur") )
  elif [[ ${COMP_WORDS[1]} == set ]]; then
    COMPREPLY=( $(cd "$HIST_DIR" && compgen -f -- "$cur") )
  fi
}
complete -F _hhist hhist
