{
  config,
  lib,
  pkgs,
  ...
}:

let
  helpers = import ../../../../system/networking/firewall/helpers.nix { inherit config pkgs; };
  inherit (helpers) mkList match known;
in
{
  services = {
    # https://search.nixos.org/options?channel=unstable&query=services.adguardhome
    #
    # Listens DNS on 127.0.0.55:53
    adguardhome = {
      enable = true;

      mutableSettings = false;

      # https://github.com/AdguardTeam/AdGuardHome/wiki/Configuration#configuration-file
      settings = {
        enable = true;

        http = {
          # Web UI: http://127.0.0.1:3053
          address = "127.0.0.1:3053";
        }; # ..services.adguardhome.settings.http

        dns = {
          # Serve on 127.0.0.55:53
          bind_hosts = [ "127.0.0.55" ];
          port = 53;

          upstream_dns = [
            "127.0.0.56:53" # dnscrypt-proxy
          ];
        }; # ..services.adguardhome.settings.dns
        filtering = {
          protection_enabled = true;
          filtering_enabled = true;
        }; # ..services.adguardhome.settings.filtering

        # ../../../secrets.nix
        filters =
          map
            (url: {
              enabled = true;
              url = url;
            })
            [
              "https://adguardteam.github.io/HostlistsRegistry/assets/filter_9.txt" # The Big List of Hacked Malware Web Sites
              "https://adguardteam.github.io/HostlistsRegistry/assets/filter_11.txt" # malicious url blocklist
            ];
      }; # ..services.adguardhome.settings
    }; # ..services.adguardhome

    opensnitch = {
      # https://github.com/evilsocket/opensnitch/wiki/Rules
      rules = builtins.mapAttrs mkList {
        "0-ALLOW-adguardhome-dnscrypt_proxy-DNS" = [
          # NOTE: Adguardhome uses DynamicUser=true
          # (match.user known.user.adguardhome)
          (match.bin "${pkgs.adguardhome}/bin/AdGuardHome")
          (match.ip "127.0.0.56")
          (match.port known.port.dns)
          (match.protocol known.protocol.udp)
        ];
        "0-ALLOW-adguardhome-HTTPS" = [
          # NOTE: Adguardhome uses DynamicUser=true
          # (match.user known.user.adguardhome)
          (match.bin "${pkgs.adguardhome}/bin/AdGuardHome")
          (match.port known.port.https)
          (match.protocol known.protocol.tcp)
        ];
      }; # ..services.opensnitch.rules
    }; # ..services.opensnitch

    prometheus = {
      exporters = {
        ping = {
          settings = {
            dns = {
              nameserver = lib.mkDefault "127.0.0.55";
              refresh = lib.mkDefault "2m15s";
            };
          };
        }; # ..services.prometheus.exporters.ping
      }; # ..services.prometheus.exporters
    }; # ..services.prometheus
  }; # ..services
}
