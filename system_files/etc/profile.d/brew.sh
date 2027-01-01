#!/usr/bin/env bash

# Prioritize system binaries to prevent brew overriding things like dbus
# See: https://github.com/ublue-os/brew/blob/54b30cc07d3211fca65ca5cc724e9812c8c79b77/system_files/usr/lib/systemd/system/brew-upgrade.service#L17-L22
# Never evaluate user-owned Homebrew shellenv output as root.
if [[ $EUID -ne 0 && -z "${HOMEBREW_PREFIX:-}" && -d /home/linuxbrew/.linuxbrew ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv | grep -Ev '\bPATH=')"
  HOMEBREW_PREFIX="${HOMEBREW_PREFIX:-/home/linuxbrew/.linuxbrew}"
  for brew_path in "${HOMEBREW_PREFIX}/bin" "${HOMEBREW_PREFIX}/sbin"; do
    # Skip directories already in PATH.
    case ":$PATH:" in
      *":$brew_path:"*) continue ;;
    esac

    # Append the directory to PATH.
    export PATH="${PATH:+$PATH:}$brew_path"
  done
  unset brew_path
fi
