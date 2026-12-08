{ config, pkgs, ... }:

let
  helpers = import ../../../../system/networking/connectivity/vpn/netbird/helpers.nix {
    inherit config pkgs;
  };
  inherit (helpers) mkList match;
in
{
  nixpkgs.overlays = [
    (self: super: {
      librewolf = super.librewolf.overrideAttrs (oldAttrs: {
        # Unset the LD_PRELOAD variable to avoid crashes when using a custom system-wide allocator
        postFixup = (oldAttrs.postFixup or "") + ''
          wrapProgram $out/bin/librewolf --unset LD_PRELOAD
        '';
      });
    })
  ];

  programs = {
    firefox = {
      enable = true;

      package = pkgs.librewolf;
    };
  };

  services = {
    opensnitch = {
      # https://github.com/evilsocket/opensnitch/wiki/Rules
      rules = builtins.mapAttrs mkList {
        "0-ALLOW-Librewolf-HTTPS" = [
          (match.bin "${pkgs.librewolf}/bin/librewolf")
          (match.port_.https)
        ];
        "0-ALLOW-Librewolf-HTTP" = [
          (match.bin "${pkgs.librewolf}/bin/librewolf")
          (match.port_.http)
        ];
      }; # ..services.opensnitch.rules
    }; # ..services.opensnitch
  }; # ..services
}
