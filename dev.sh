#!/bin/sh

# Script for launching VSCode, Github Desktop, Dolphin and Kitty
# with a keybind in hyprland

backend=""

have() {
  command -v "$1" >/dev/null 2>&1
}

die() {
  printf '%s\n' "$*" >&2
  exit 1
}

detect_backend() {
  if have pkgx; then
    backend="pkgx"
  elif have pacman; then
    if have yay; then
      backend="yay"
    else
      backend="pacman"
    fi
  elif have nix; then
    backend="nix"
  elif have pkg; then
    backend="pkg"
  elif have apt; then
    backend="apt"
  else
    die "[[ no supported package backend found ]]"
  fi
}

install() {
  detect_backend

  case "$backend" in
  pacman)
    sudo pacman -S --needed --noconfirm "$@"
    ;;
  yay)
    yay -S --needed --noconfirm "$@"
    ;;
  nix)
    # TODO: handle multiple packages for nix
    nix profile install "nixpkgs#$1"
    ;;
  pkg)
    sudo pkg install -y "$@"
    ;;
  apt)
    sudo apt install -y "$@"
    ;;
  pkgx)
    pkgx add "$@"
    ;;
  esac
}

# targets="kitty code"
#
# missing=""
#
# for t in $targets; do
#   if ! have "$t"; then
#     missing="$missing $t"
#   fi
# done
#
# if [ -z "$missing" ]; then
#   # all installed
#   for t in $targets; do
#     "$t" >/dev/null 2>&1 &
#   done
# else
#   printf 'Missing:%s\n' "$missing"
#   install $missing
#   for t in $targets; do
#     "$t" >/dev/null 2>&1 &
#   done
# fi

targets="kitty code"
missing=""

for t in $targets; do
  have "$t" || missing="$missing $t"
done

if [ -n "$missing" ]; then
  printf 'Missing packages:%s\n' "$missing"
  install $missing
fi

for t in $targets; do
  [ "$t" = "kitty" ] || "$t" >/dev/null 2>&1 &
done

exec kitty
