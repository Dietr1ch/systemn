{
  config,
  lib,
  pkgs,
  ...
}:

let
  helpers = import ../../system/networking/connectivity/vpn/netbird/helpers.nix {
    inherit config pkgs;
  };
  inherit (helpers) mkList match;
in
{
  networking = {
    # https://nixos.wiki/wiki/Firewall
    # https://search.nixos.org/options?channel=unstable&query=networking.firewall
    firewall = {
      enable = true;

      allowPing = true;
    };

    # Use nftables as the Firewall
    nftables = {
      enable = true;
    };
  }; # ..networking

  services = {
    # https://wiki.nixos.org/wiki/OpenSnitch
    # https://search.nixos.org/options?channel=unstable&query=services.opensnitch
    opensnitch = {
      enable = lib.mkDefault true;

      # https://search.nixos.org/options?channel=unstable&query=services.opensnitch.settings
      settings = {
        # DefaultAction = lib.mkDefault "deny";

        # Use nftables as the Firewall
        Firewall = "nftables";
      };

      # https://github.com/evilsocket/opensnitch/wiki/Rules
      rules = builtins.mapAttrs mkList {
        "0-ALLOW-timesyncd" = [
          (match.user_.timesync)
          (match.bin "${lib.getBin pkgs.systemd}/lib/systemd/systemd-timesyncd")
          (match.port_.time)
          (match.protocol_.udp)
        ];
      }; # ..services.opensnitch.rules
    }; # ..services.opensnitch
  }; # ..services
}
