{ config, pkgs, ... }:

let
  helpers = import ../../system/networking/firewall/helpers.nix { inherit config pkgs; };
  inherit (helpers) mkList match known;
in
{
  programs = {
    wireshark = {
      enable = true;
    };
  };
  environment = {
    systemPackages = with pkgs; [
      aria2
      dogedns
      ethtool
      iperf
      rsync
      rustscan
      wget
      wol
      xh
    ];
  };

  services = {
    opensnitch = {
      # https://github.com/evilsocket/opensnitch/wiki/Rules
      rules = builtins.mapAttrs mkList {
        # doge
        # ----
        # TODO: Add rules for doge

        # wol
        # --
        "0-ALLOW-wol" = [
          (match.bin "${pkgs.wol}/bin/wol")
          (match.ip known.ip.v4.broadcast)
          (match.port 40000)
        ];

        # xh
        # --
        "0-ALLOW-xh-HTTPS" = [
          (match.bin "${pkgs.xh}/bin/xh")
          (match.port known.port.https)
        ];
        "0-ALLOW-xh-HTTP" = [
          (match.bin "${pkgs.xh}/bin/xh")
          (match.port known.port.http)
        ];
        "0-ALLOW-xh-local_v4" = [
          (match.bin "${pkgs.xh}/bin/xh")
          (match.net known.net.v4.localhost)
        ];
        "0-ALLOW-xh-local_v6" = [
          (match.bin "${pkgs.xh}/bin/xh")
          (match.net known.net.v6.localhost)
        ];
      }; # ..services.opensnitch.rules
    }; # ..services.opensnitch
  }; # ..services
}
