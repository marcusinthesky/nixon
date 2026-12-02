# Editors and coding agents retained on every host.
#
# Codex CLI follows the locked nixpkgs-unstable input because it
# releases frequently. Antigravity follows its own flake input. claude-code also
# self-updates into ~/.local/bin, which shell.nix keeps ahead of this copy on
# PATH.
{ pkgs, pkgsUnstable, antigravityPackages, ... }:

let
  herdr = import ../../../nix/packages/herdr.nix { inherit pkgs; };
in
{
  home.packages = with pkgs; [
    neovim
    zed-editor

    # mistral-vibe is broken upstream; use `vibe` from shell.nix.
    opencode
    claude-code
    pkgsUnstable.codex
    pi-coding-agent
    herdr
    antigravityPackages.google-antigravity
    antigravityPackages.google-antigravity-ide
    antigravityPackages.google-antigravity-cli
  ];
}
