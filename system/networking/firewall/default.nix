{
  config,
  lib,
  pkgs,
  ...
}:

let
  helpers = import ./helpers.nix { inherit config pkgs; };
  inherit (helpers) mkList match known;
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
          (match.user known.user.timesync)
          (match.bin "${lib.getBin pkgs.systemd}/lib/systemd/systemd-timesyncd")
          (match.port known.port.time)
          (match.protocol known.protocol.udp)
        ];
        "0-ALLOW-kernel-ipv4_localhost" = [
          (match.user known.user.root)
          (match.bin "Kernel connection")
          (match.net known.net.v4.localhost)
        ];

        "0-ALLOW-resolved-STUN-p3478" = [
          (match.user known.user.resolved)
          (match.bin "${pkgs.systemd}/lib/systemd/systemd-resolved")
          (match.port 3478)
        ];
        "0-ALLOW-resolved-STUN-p5349" = [
          (match.user known.user.resolved)
          (match.bin "${pkgs.systemd}/lib/systemd/systemd-resolved")
          (match.port 5349)
        ];
      }; # ..services.opensnitch.rules
    }; # ..services.opensnitch
  }; # ..services
}
