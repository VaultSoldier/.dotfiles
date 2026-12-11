#
# ~/.bashrc
#
# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# History
HISTCONTROL=ignoredups
HISTSIZE=2000
HISTFILESIZE=2000

PS1='[\u@\h \W]\$ '

# aliases
source $HOME/.config/zsh/zsh_aliases

eval "$(zoxide init --cmd cd bash)"

# qmd (pi memory search)
export PATH="$HOME/.local/npm/bin:$PATH"

# docker CLI inside distrobox containers -> host podman-compatible socket
if [ -n "$DISTROBOX_ENTER_PATH" ] && [ -S /run/user/1000/podman/podman.sock ]; then
  export DOCKER_HOST="unix:///run/user/1000/podman/podman.sock"
fi
