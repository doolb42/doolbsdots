#!/bin/bash
# Run from inside the cloned repo: ./bootstrap.sh
set -e
DOTS="$(cd "$(dirname "$0")" && pwd)"

# packages (official repos)
sudo pacman -S --needed base-devel git neovim fish zsh kitty \
  hyprland hypridle hyprlock hyprpaper xdg-desktop-portal-hyprland \
  waybar wofi swaync network-manager-applet blueman polkit-gnome \
  wl-clipboard cliphist pamixer brightnessctl dolphin kservice \
  mpd pipewire pipewire-pulse wireplumber

# yay + AUR bits
if ! command -v yay >/dev/null; then
  tmp=$(mktemp -d) && git clone https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
  (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
fi
yay -S --needed hyprshot rmpc   # yay pulls from repos or AUR, whichever has it

# link configs (back up anything already there, e.g. Hyprland's auto-generated config)
mkdir -p ~/.config
for d in nvim waybar hypr mpd rmpc kitty; do
  target=~/.config/$d
  if [ -e "$target" ] && [ ! -L "$target" ]; then mv "$target" "$target.bak.$(date +%s)"; fi
  ln -sfn "$DOTS/config/$d" "$target"
done
[ -d ~/.oh-my-zsh ] || git clone https://github.com/ohmyzsh/ohmyzsh ~/.oh-my-zsh
ln -sfn "$DOTS/config/.zshrc" ~/.zshrc
mkdir -p ~/Pictures/screenshots
echo "done - log out and back into Hyprland"
