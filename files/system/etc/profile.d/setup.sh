#!/bin/bash

setup() {
  sudo timedatectl set-timezone Europe/Athens

  # On Atomic, usermod needs a writable entry for each system group.
  local group entry
  for group in input plugdev; do
    if ! grep -q "^$group:" /etc/group; then
      entry=$(grep "^$group:" /usr/lib/group) || {
        echo "Missing system group: $group" >&2
        return 1
      }
      printf '%s\n' "$entry" | sudo tee -a /etc/group >/dev/null || return 1
    fi
  done
  sudo usermod -aG input,plugdev "$(id -un)" || return 1

  mkdir -p ~/projects/alegian
  mkdir -p ~/projects/givelink
  mkdir -p ~/obsidian

  if [ ! -f "$HOME/.ssh/id_rsa" ] && [ ! -f "$HOME/.ssh/id_ed25519" ]; then
    ssh-keygen
  fi

  gtk-launch com.brave.Browser
}

chez() {
  rm -rf "$HOME/.local/share/chezmoi"
  chezmoi init git@github.com:alegian/dotfiles.git --apply
}
