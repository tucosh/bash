
# define_hhist.sh creates the hhist function to manage bash history.
# www.gnu.org/software/bash/manual/html_node/Bash-History-Builtins.html

# Add this line to .bash_aliases:
# source ~/define_hhist.sh

set -o history
HIST_DIR=~/history
HISTFILE=${HIST_DIR}/default
HISTSIZE=10000
HISTCONTROL=ignoreboth:erasedups
HISTIGNORE="hhist *:pwd"
#HISTTIMEFORMAT="%F %T "
unset HISTTIMEFORMAT

# Disable ~/.bash_sessions on Mac
touch ~/.bash_sessions_disable


# This prevents exiting from overwriting history file
shopt -s histappend

if [ ! -d "$HIST_DIR" ]; then
  mkdir -p "$HIST_DIR"
  echo ".. created $HIST_DIR"
else
  echo ".. history files will be stored in $HIST_DIR"
fi


function hhist() {
  #
  case "$1" in
    set)
      # Sets HISTFILE, creating if it does not exist
      if [[ -n "$2" ]]; then
        histfile=${2}
        HISTFILE=${HIST_DIR}/${histfile}
        if [[ ! -e "$HISTFILE" ]]; then
          touch "$HISTFILE"
          echo "..hhist: setting HISTFILE to new history file $HISTFILE"
        else
          echo "..hhist: setting HISTFILE to existing history file $HISTFILE"
        fi
        set_title "histfile: $histfile"
      else
        echo "..hhist: give a histfile"
      fi
      return
      ;;
    get)
      # Shows current HISTFILE
      echo "..hhist: HISTFILE=$HISTFILE"
      ;;
    a)
      # Append current history to HISTFILE
      echo "..hhist: appending history to ${HISTFILE}"
      history -a
      ;;
    r)
      # Restore contents of HISTFILE to current history
      echo "..hhist: restoring history from ${HISTFILE}"
      history -r
      ;;
    l)
      # Show info about current HISTFILE
      wc ${HISTFILE}
      ls -l ${HISTFILE}
      ;;
    ls)
      # Brief list of all existing HISTFILEs
      echo "..hhist: available histories in $HIST_DIR:"
      ls ${HIST_DIR}
      ;;
    ll)
      # Longer list of all existing HISTFILEs
      echo "..hhist: available histories in $HIST_DIR"
      ls -l ${HIST_DIR}
      ;;
    cat)
      # List contents of current HISTFILE
      cat ${HISTFILE}
      ;;
    tail)
      # Tail contents of current HISTFILE
      tail -25 ${HISTFILE}
      ;;
    *)
      echo "..hhist: usage: hhist set|get|a|r|l|ls|ll|cat|tail"
      return
    esac
}
