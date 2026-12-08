{ config, pkgs, ... }:

# Resources:
# - https://wiki.nixos.org/wiki/Netbird
# - https://docs.netbird.io/manage/peers/register-machines-using-setup-keys

# TODO: Recover rules from  ~/Temp/opensnitch/2026_12_07/unix-local/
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
        "0-ALLOW-resolved-NetBird_stun-DNS" = [
          (match.user known.user.resolved)
          (match.bin "${pkgs.systemd}/lib/systemd/systemd-resolved")
          (match.host "stun.netbird.io")
          (match.port known.port.dns)
          (match.protocol known.protocol.udp)
        ];
        "0-ALLOW-resolved-NetBird_turn-HTTPS" = [
          (match.user known.user.resolved)
          (match.bin "${pkgs.systemd}/lib/systemd/systemd-resolved")
          (match.host "turn.netbird.io")
          (match.port known.port.https)
          (match.protocol known.protocol.tcp)
        ];
        "0-ALLOW-resolved-NetBird_api" = [
          (match.user known.user.resolved)
          (match.bin "${pkgs.systemd}/lib/systemd/systemd-resolved")
          (match.host "api.netbird.io")
          (match.port known.port.dns)
          (match.protocol known.protocol.udp)
        ];

        # Netbird
        # -------
        "0-ALLOW-NetBird-signal-https" = [
          (match.user known.user.root)
          (match.bin "${pkgs.netbird}/bin/netbird")
          (match.host "signal.netbird.io")
          (match.port known.port.https)
          (match.protocol known.protocol.tcp)
        ];

        "0-ALLOW-NetBird-local_discovery" = [
          (match.bin "${pkgs.netbird}/bin/netbird")
          (match.host "local")
          (match.port known.port.dns)
          (match.protocol known.protocol.udp)
        ];
        "0-ALLOW-NetBird-local_dns" = [
          (match.bin "${pkgs.netbird}/bin/netbird")
          (match.host "local")
          (match.port known.port.dns)
          (match.protocol known.protocol.udp)
        ];
      }; # ..services.opensnitch.rules
    }; # ..services.opensnitch
  }; # .services
}
