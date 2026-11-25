# OBS webcam effects and a dedicated virtual camera for calls.
{ config, pkgs, userName, ... }:

{
  programs.obs-studio = {
    enable = true;
    plugins = [ pkgs.obs-studio-plugins.obs-backgroundremoval ];
  };

  # The Osmo Action 4 uses video0 and video1. Configure the module directly
  # because enableVirtualCamera currently hardcodes video_nr=1 in nixpkgs.
  boot = {
    kernelModules = [ "v4l2loopback" ];
    extraModulePackages = [ config.boot.kernelPackages.v4l2loopback ];
    extraModprobeConfig = ''
      options v4l2loopback devices=1 video_nr=10 card_label="OBS Virtual Camera" exclusive_caps=1
    '';
  };

  security.polkit.enable = true;
  programs.dconf.enable = true;
  users.users.${userName}.extraGroups = [ "video" ];
  environment.systemPackages = [ pkgs.v4l-utils ];
}
