#
# ~/.bash_profile: login shell
#

[[ -f ~/.bashrc ]] && . ~/.bashrc

# No display manager: start Mango when logging in on tty1.
if [ -z "$WAYLAND_DISPLAY" ] && [ "$XDG_VTNR" = 1 ]; then
  exec mango
fi
