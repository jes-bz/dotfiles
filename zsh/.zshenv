# ~/.zshenv is a symlink to this file. Keep the rest of the zsh config in ~/.config/zsh.
export ZDOTDIR="$HOME/.config/zsh"

# Nix
if [ -e /etc/profile.d/nix.sh ]; then
  . /etc/profile.d/nix.sh
fi
