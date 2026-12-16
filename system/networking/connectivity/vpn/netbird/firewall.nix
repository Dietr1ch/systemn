{ config, pkgs, ... }:

# Resources:
# - https://wiki.nixos.org/wiki/Netbird
# - https://docs.netbird.io/manage/peers/register-machines-using-setup-keys

let
  helpers = import ../../../../../system/networking/firewall/helpers.nix { inherit config pkgs; };
  inherit (helpers) mkList match known;
in
{
  services = {
    opensnitch = {
      # https://github.com/evilsocket/opensnitch/wiki/Rules
      rules = builtins.mapAttrs mkList {
        # systemd-resolved
        # ----------------
        "0-ALLOW-resolved-NetBird_STUN-ALL" = [
          (match.user known.user.resolved)
          (match.bin "${pkgs.systemd}/lib/systemd/systemd-resolved")
          (match.host "stun.netbird.io")
        ];
        "0-ALLOW-resolved-NetBird_TURN-ALL" = [
          (match.user known.user.resolved)
          (match.bin "${pkgs.systemd}/lib/systemd/systemd-resolved")
          (match.host "turn.netbird.io")
        ];
        "0-ALLOW-resolved-NetBird_api-HTTPS" = [
          (match.user known.user.resolved)
          (match.bin "${pkgs.systemd}/lib/systemd/systemd-resolved")
          (match.host "api.netbird.io")
          (match.port known.port.https)
          (match.protocol known.protocol.tcp)
        ];

        # Netbird
        # -------
        "0-ALLOW-NetBird-STUN" = [
          (match.user known.user.root)
          (match.bin "${pkgs.netbird}/bin/netbird")
          (match.host "stun.netbird.io")
        ];
        "0-ALLOW-NetBird-TURN" = [
          (match.user known.user.root)
          (match.bin "${pkgs.netbird}/bin/netbird")
          (match.host "turn.netbird.io")
        ];
        "0-ALLOW-NetBird-API" = [
          (match.user known.user.root)
          (match.bin "${pkgs.netbird}/bin/netbird")
          (match.host "api.netbird.io")
        ];

        "0-ALLOW-NetBird-signal-HTTPS" = [
          (match.user known.user.root)
          (match.bin "${pkgs.netbird}/bin/netbird")
          (match.host "signal.netbird.io")
          (match.port known.port.https)
          (match.protocol known.protocol.tcp)
        ];

        "0-ALLOW-NetBird-local_discovery" = [
          (match.user known.user.root)
          (match.bin "${pkgs.netbird}/bin/netbird")
          (match.net known.net.lan)
        ];

      }; # ..services.opensnitch.rules
    }; # ..services.opensnitch
  }; # .services
}
