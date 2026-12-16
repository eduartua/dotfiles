#
# ~/.bashrc: interactive shell
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
[[ -f ~/.bash_aliases ]] && . ~/.bash_aliases
PS1='[\u@\h \W]\$ '  # fallback; starship replaces it below

# User scripts
export PATH="$HOME/.local/bin:$PATH"

# ssh-agent from systemd (systemctl --user enable --now ssh-agent)
export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent.socket"

# pnpm global packages
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac

# Google Cloud SDK (installed by hand into ~/google-cloud-sdk)
[[ -f ~/google-cloud-sdk/path.bash.inc ]] && . ~/google-cloud-sdk/path.bash.inc
[[ -f ~/google-cloud-sdk/completion.bash.inc ]] && . ~/google-cloud-sdk/completion.bash.inc
# Move the SDK's bin to the end of PATH, so pacman's kubectl wins over its copy.
if [[ :$PATH: == *":$HOME/google-cloud-sdk/bin:"* ]]; then
  PATH=:$PATH:
  PATH=${PATH//":$HOME/google-cloud-sdk/bin:"/:}
  PATH=${PATH#:}
  PATH=${PATH%:}:$HOME/google-cloud-sdk/bin
fi

# Tab completion (bash-completion) is loaded by /etc/bash.bashrc.

# fzf: Ctrl+R history, Ctrl+T files, Alt+C cd, `**<Tab>` completion
command -v fzf >/dev/null && eval "$(fzf --bash)"

# Machine-specific settings and secrets (tokens etc.), not in git.
[[ -f ~/.bashrc.local ]] && . ~/.bashrc.local

# Prompt; starship wants to be last (config: ~/.config/starship.toml)
command -v starship >/dev/null && eval "$(starship init bash)"
