# ~/.bash_aliases: sourced by ~/.bashrc

# --- git (same names as Oh My Zsh's git plugin) ---
alias g='git'
alias gst='git status'
alias ga='git add'
alias gaa='git add --all'
alias gc='git commit --verbose'
alias gcmsg='git commit --message'
alias gcam='git commit --all --message'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gsw='git switch'
alias gb='git branch'
alias gd='git diff'
alias gds='git diff --staged'
alias gf='git fetch'
alias gl='git pull'
alias gp='git push'
alias grb='git rebase'
alias glo='git log --oneline --decorate'
alias glog='git log --oneline --decorate --graph'
alias gsta='git stash push'
alias gstp='git stash pop'

# --- Kubernetes ---
alias k='kubectl'
alias ktx='kubectx'
alias kns='kubens'

# --- Tab completion for the aliases ---
# bash-completion loads a command's completion only when that command is
# typed, so load these now and attach them to the alias names.
if declare -F _comp_load >/dev/null; then
  if _comp_load git; then
    __git_complete g __git_main
    # gco -> _git_checkout, gds -> _git_diff, etc. (the alias's git subcommand)
    for a in gst ga gaa gc gcmsg gcam gco gcb gsw gb gd gds gf gl gp grb glo glog gsta gstp; do
      set -- ${BASH_ALIASES[$a]}
      __git_complete "$a" "_git_${2}"
    done
    set --
    unset a
  fi
  _comp_load kubectl && complete -o default -F __start_kubectl k
  _comp_load kubectx && complete -F _kube_contexts ktx
  _comp_load kubens && complete -F _kube_namespaces kns
fi
