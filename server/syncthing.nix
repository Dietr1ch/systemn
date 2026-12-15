{ config, pkgs, ... }:

let
  helpers = import ../system/networking/firewall/helpers.nix { inherit config pkgs; };
  inherit (helpers) mkList match known;
in
{
  services = {
    # https://search.nixos.org/options?channel=unstable&query=services.syncthing
    syncthing = {
      enable = true;

      openDefaultPorts = true;

      settings = {
        options = {
          localAnnounceEnabled = true;
        }; # ..services.syncthing.settings.options
      }; # ..services.syncthing.settings

    }; # ..services.syncthing

    opensnitch = {
      # https://github.com/evilsocket/opensnitch/wiki/Rules
      rules = builtins.mapAttrs mkList {
        "0-ALLOW-syncthing-IPv4_announce" = [
          (match.bin "${pkgs.syncthing}/bin/syncthing")
          (match.host "discovery-announce-v4.syncthing.net")
          (match.port known.port.https)
          (match.protocol known.protocol.tcp)
        ];
        "0-ALLOW-syncthing-local_discovery" = [
          (match.bin "${pkgs.syncthing}/bin/syncthing")
          (match.net known.net.multicast)
        ];

        "0-ALLOW-syncthing-STUN-voipstunt" = [
          (match.bin "${pkgs.syncthing}/bin/syncthing")
          (match.host "stun.voipstunt.com")
        ];
      }; # ..services.opensnitch.rules
    }; # ..services.opensnitch
  }; # ..services
}
