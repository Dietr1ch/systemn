{ config, pkgs, ... }:

# Resources:
# - https://wiki.nixos.org/wiki/Netbird
# - https://docs.netbird.io/manage/peers/register-machines-using-setup-keys

# TODO: Recover rules from  ~/Temp/opensnitch/2026_12_07/unix-local/
let
  helpers = import ./helpers.nix { inherit config pkgs; };
  inherit (helpers) mkList match;
in
{
  services = {
    opensnitch = {
      # https://github.com/evilsocket/opensnitch/wiki/Rules
      rules = builtins.mapAttrs mkList {
        "0-ALLOW-NetBird-stun" = [
          (match.user_.resolved)
          (match.bin "${pkgs.netbird}/bin/netbird")
          (match.host "stun.netbird.io")
        ];
        "0-ALLOW-NetBird-turn" = [
          (match.user_.resolved)
          (match.bin "${pkgs.netbird}/bin/netbird")
          (match.host "turn.netbird.io")
        ];

        "0-ALLOW-NetBird-local_discovery" = [
          (match.bin "${pkgs.netbird}/bin/netbird")
          (match.host "local")
          (match.port "53")
        ];
        "0-ALLOW-NetBird-local_dns" = [
          (match.bin "${pkgs.netbird}/bin/netbird")
          (match.host "local")
          (match.port "53")
        ];
      }; # ..services.opensnitch.rules
    }; # ..services.opensnitch
  }; # .services
}
