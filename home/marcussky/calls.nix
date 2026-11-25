# Microphone processing and a separate OBS profile for video calls.
{ config, lib, pkgs, ... }:

let
  obsProfile = pkgs.writeText "obs-calls-profile.ini" ''
    [General]
    Name=Calls

    [Video]
    BaseCX=1280
    BaseCY=720
    OutputCX=1280
    OutputCY=720
    FPSType=0
    FPSCommon=30

    [Audio]
    SampleRate=48000
    ChannelSetup=Stereo
  '';
in
{
  services.easyeffects = {
    enable = true;
    preset = "Calls";
    extraPresets.Calls.input = {
      blocklist = [ ];
      plugins_order = [ "rnnoise#0" "compressor#0" "limiter#0" ];
      "rnnoise#0" = {
        bypass = false;
        "enable-vad" = false;
        "use-standard-model" = true;
        "input-gain" = 0.0;
        "output-gain" = 0.0;
        wet = 0.0;
      };
      "compressor#0" = {
        bypass = false;
        "input-gain" = 0.0;
        "output-gain" = 0.0;
        threshold = -18.0;
        ratio = 2.0;
        attack = 10.0;
        release = 100.0;
        knee = -6.0;
        makeup = 0.0;
      };
      "limiter#0" = {
        bypass = false;
        "input-gain" = 0.0;
        "output-gain" = 0.0;
        threshold = -1.0;
        "gain-boost" = false;
      };
    };
  };

  # A separate profile leaves existing OBS settings intact. Select Calls in
  # OBS's Profile menu; scene contents and camera controls remain editable.
  home.activation.seedObsCallsProfile = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    profile=${lib.escapeShellArg "${config.xdg.configHome}/obs-studio/basic/profiles/Calls/basic.ini"}
    if [ ! -e "$profile" ]; then
      run ${pkgs.coreutils}/bin/install -Dm644 ${obsProfile} "$profile"
    fi
  '';
}
