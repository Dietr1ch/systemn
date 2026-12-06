{ pkgs, ... }:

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
      rules = {

        "0-ALLOW-Syncthing-IPv4_announce" = {
          created = "2026-12-06T22:00:00-03:00";
          updated = "2026-12-06T22:00:00-03:00";

          name = "0-ALLOW-Syncthing-IPv4_announce";
          enabled = true;
          precedence = true;
          action = "allow";
          duration = "always";
          operator = {
            operand = "list";

            list = [
              {
                operand = "dest.host";

                type = "simple";
                data = "discovery-announce-v4.syncthing.net";
              }
              {
                operand = "dest.port";
                type = "simple";
                data = "443";
              }
              {
                operand = "process.path";

                type = "simple";
                data = "${pkgs.syncthing}/bin/syncthing";
              }
            ];
            type = "list";
          };
        }; # "0-ALLOW-Syncthing-IPv4_announce"

        "0-ALLOW-Syncthing-local_discovery" = {
          created = "2026-12-06T22:00:00-03:00";
          updated = "2026-12-06T22:00:00-03:00";

          name = "0-ALLOW-Syncthing-local_discovery";
          enabled = true;
          precedence = true;
          action = "allow";
          duration = "always";
          operator = {
            operand = "list";

            list = [
              {
                operand = "dest.network";

                type = "network";
                data = "MULTICAST";
              }
              {
                operand = "process.path";

                type = "simple";
                data = "${pkgs.syncthing}/bin/syncthing";
              }
            ];
            type = "list";
          };
        }; # "0-ALLOW-Syncthing-local_discovery"

        "0-ALLOW-Syncthing-stun" = {
          created = "2026-12-06T22:00:00-03:00";
          updated = "2026-12-06T22:00:00-03:00";

          name = "0-ALLOW-Syncthing-stun";
          enabled = true;
          precedence = true;
          action = "allow";
          duration = "always";
          operator = {
            operand = "list";

            list = [
              {
                operand = "dest.host";

                type = "simple";
                data = "stun.voipstunt.com";
              }
              {
                operand = "process.path";

                type = "simple";
                data = "${pkgs.syncthing}/bin/syncthing";
              }
            ];
            type = "list";
          };
        }; # "0-ALLOW-Syncthing-stun"

      }; # ..services.opensnitch.rules
    }; # ..services.opensnitch
  }; # ..services
}
