#
# ~/.bashrc: interactive shell
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '

# User scripts
export PATH="$HOME/.local/bin:$PATH"

# pnpm global packages
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac

# Machine-specific settings and secrets (tokens etc.), not in git.
[[ -f ~/.bashrc.local ]] && . ~/.bashrc.local
