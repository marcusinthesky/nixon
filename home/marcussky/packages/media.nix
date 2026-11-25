# Opt-in media and creative applications.
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    gimp
    inkscape
    audacity
    handbrake
    ffmpeg
  ];
}
