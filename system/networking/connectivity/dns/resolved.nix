{
  config,
  lib,
  pkgs,
  ...
}:

let
  helpers = import ../../../../system/networking/firewall/helpers.nix { inherit config pkgs; };
  inherit (helpers) mkList match;
in
{
  services = {
    # https://search.nixos.org/options?channel=unstable&query=services.resolved
    #
    # Listens DNS on 127.0.0.53:53 and 127.0.0.54:53
    resolved = {
      enable = lib.mkDefault true;

      settings = {
        # https://www.freedesktop.org/software/systemd/man/latest/resolved.conf.html
        Resolve = {
          MulticastDNS = "resolve"; # resolve, but don't respond

          # Setting fallbackDns to avoid default list
          FallbackDNS = [
            "127.0.0.55" # adguardhome
            # "127.0.0.56"  # dnscrypt-proxy (behind adguardhome already)
          ]; # ..services.resolved.settings.Resolve.FallbackDNS
        }; # ..services.resolved.settings.Resolve
      }; # ..services.resolved.settings
    }; # ..services.resolved

    opensnitch = {
      # https://github.com/evilsocket/opensnitch/wiki/Rules
      rules = {

        # INTENT: Anyone can query resolved at 127.0.0.53:53
        "0-ALLOW-resolved-53" = {
          created = "2024-11-27T22:00:00-03:00";
          updated = "2024-11-27T22:00:00-03:00";

          name = "0-ALLOW-resolved-53";
          enabled = true;
          precedence = true;
          action = "allow";
          duration = "always";
          operator = {
            operand = "list";

            list = [
              {
                operand = "dest.ip";

                type = "simple";
                data = "127.0.0.53";
              }
              {
                operand = "dest.port";

                type = "simple";
                data = "53";
              }
            ];
            type = "list";
          };
        }; # "0-ALLOW-resolved-53"
        # TODO: Allow querying resolved at 127.0.0.54:53

        # Link-local Multicast Name Resolution (LLMNR)
        "0-ALLOW-resolved-llmnr" = {
          created = "2024-11-27T22:00:00-03:00";
          updated = "2024-11-27T22:00:00-03:00";

          name = "0-ALLOW-resolved-llmnr";
          enabled = true;
          precedence = true;
          action = "allow";
          duration = "always";
          operator = {
            operand = "list";

            list = [
              {
                operand = "dest.port";

                type = "simple";
                data = "5353";
              }
              {
                operand = "user.id";

                type = "simple";
                data = "153";
              }
              {
                operand = "process.path";

                type = "simple";
                data = "${lib.getBin pkgs.systemd}/lib/systemd/systemd-resolved";
              }
            ];
            type = "list";
          };
        }; # "0-ALLOW-resolved-llmnr"

        # INTENT: Resolved can reach AdGuardHome
        "0-ALLOW-resolved-adguardhome" = {
          created = "2024-11-27T22:00:00-03:00";
          updated = "2024-11-27T22:00:00-03:00";

          name = "0-ALLOW-resolved-adguardhome";
          enabled = true;
          precedence = true;
          action = "allow";
          duration = "always";
          operator = {
            operand = "list";

            list = [
              # NOTE: AdGuardHome runs at 127.0.0.55:53
              {
                operand = "dest.ip";

                type = "simple";
                data = "127.0.0.55";
              }
              {
                operand = "dest.port";

                type = "simple";
                data = "53";
              }
              {
                operand = "process.path";

                type = "simple";
                data = "${lib.getBin pkgs.systemd}/lib/systemd/systemd-resolved";
              }
            ];
            type = "list";
          };
        }; # "0-ALLOW-resolved-adguardhome"

      }; # ..services.opensnitch.rules
    }; # ..services.opensnitch
  }; # ..services

  # https://nixos.wiki/wiki/Networking
  networking = {
    enableIPv6 = true;

    # https://search.nixos.org/options?channel=unstable&query=networking.nameservers
    nameservers = [
      # NOTE: Can't use specify ports (:53) as it breaks bandwhich's resolve.conf parsing.

      # "127.0.0.53"  # resolved. Self
      # "127.0.0.54"  # resolved. Self
      "127.0.0.55" # adguardhome
      # "127.0.0.56"  # dnscrypt-proxy (behind adguardhome already)
    ]; # ..networking.nameservers

    # https://search.nixos.org/options?channel=unstable&query=networking.networkmanager
    # /etc/NetworkManager/NetworkManager.conf
    networkmanager = {
      enable = true;

      dns = lib.mkDefault "none";

      connectionConfig = {
        # Enable mdns resolution for resolved on all connections
        # See https://man.archlinux.org/man/NetworkManager.conf.5#CONNECTION_SECTION
        "connection.mdns" = 2;
      };
    }; # ..networking.networkmanager

    # https://search.nixos.org/options?channel=unstable&query=networking.resolvconf
    resolvconf = {
      useLocalResolver = false;
    };
  }; # ..networking
}
