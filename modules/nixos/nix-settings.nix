# Nix daemon settings — flakes, store optimisation, garbage collection
{ config, pkgs, ... }:

{
  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      # Hash deduplication is useful for disk usage but adds work during every
      # activation. Prefer faster switches; run store optimisation manually
      # when disk usage warrants it.
      auto-optimise-store = false;
      trusted-users = [ "root" "@wheel" ];

      # ── Binary cache mirrors ─────────────────────────────────────────
      substituters = [
        "https://cache.nixos.org"
        "https://nix-mirror.freetls.fastly.net" # Fastly CDN — global edge nodes
        # devenv's own cache. Projects pin github:cachix/devenv-nixpkgs,
        # which cache.nixos.org does not carry.
        "https://devenv.cachix.org"
      ];
      trusted-public-keys = [
        "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
      ];

      # Build parallelism, download concurrency, and the free-space
      # thresholds are machine capacity, not policy — each host sets them in
      # its platform module under modules/nixos/hardware/.
    };

    gc = {
      automatic = true;
      dates = "daily";
      options = "--delete-older-than 14d";
    };
  };

  # Age-based Nix GC alone preserves a generation from before its cutoff.
  # Explicitly cap system history first: current + one fallback, with the
  # fallback expiring 14 days after the most recent profile switch.
  systemd.services.nix-gc = {
    path = [ config.nix.package ];
    preStart = ''
      ${pkgs.bash}/bin/bash ${../../tools/prune-system-generations.sh}
    '';
  };
}
