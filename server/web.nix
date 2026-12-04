{ config, lib, ... }:

{
  # https://nixos.wiki/wiki/Nginx
  services = {
    # https://search.nixos.org/options?channel=unstable&query=services.nginx
    # ~/Projects/nixpkgs/nixos/modules/services/web-servers/nginx/default.nix
    nginx = {
      enable = true;

      recommendedOptimisation = true;
      # Connection
      recommendedProxySettings = true;
      # recommendedTlsSettings = true;

      # Compression
      recommendedGzipSettings = true;
      recommendedBrotliSettings = true;

      # Config file mentioned in /etc/systemd/system/nginx.service
      virtualHosts = {

        # $HOSTNAME.$DOMAIN
        "${config.networking.hostName}.${config.networking.domain}" = {
          # addSSL = true;
          # enableACME = true;

          default = true;

          serverAliases =
            [ ]
            ++ lib.optionals (config.networking.domain != "local") [
              # $HOSTNAME.local
              "${config.networking.hostName}.local"
            ];

          # https://search.nixos.org/options?channel=unstable&query=services.nginx.virtualHosts.%3Cname%3E.locations
          # https://nginx.org/en/docs/http/ngx_http_core_module.html#location
          locations = {
            "~ /\\." = {
              extraConfig = ''
                deny all;
              '';
            };

            "/" = {
              # /srv/web/$HOSTNAME
              root = "/srv/web/${config.networking.hostName}";
            };
          };
        };

      }; # ..services.nginx.virtualHosts
    }; # ..services.nginx

    prometheus = {
      exporters = {
        node = {
          enabledCollectors = [
            # "nginx"
            # "nginxlog"
          ];
        };
      }; # ..services.prometheus.exporters
    }; # ..services.prometheus
  }; # ..services

  # https://nixos.wiki/wiki/ACME
  security = {
    acme = {
      # acceptTerms = true;
      # defaults = {
      # };
    }; # ..security.acme
  }; # ..security

  programs.rust-motd.settings.service_status."nginx" = "nginx";

  networking = {
    firewall = {
      allowedTCPPorts = [
        80 # Default HTTP
        443 # Default HTTPS
      ];
    }; # ..networking.firewall
  }; # ..networking

  networking = {
    hosts = {
      "127.0.0.1" = [
        # $HOSTNAME.$DOMAIN
        "${config.networking.hostName}.${config.networking.domain}"
      ]
      ++ lib.optionals (config.networking.domain != "local") [
        # $HOSTNAME.local
        "${config.networking.hostName}.local"
      ];
    }; # ..networking.hosts
  }; # ..networking
}
