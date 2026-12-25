{ config, lib, ... }:

# https://wiki.nixos.org/wiki/Radarr
{
  services = {
    # https://search.nixos.org/options?channel=unstable&query=services.radarr
    radarr = {
      enable = true;
    }; # ..services.radarr

    nginx = {
      virtualHosts = {

        # radarr.$HOSTNAME.$DOMAIN
        "radarr.${config.networking.hostName}.${config.networking.domain}" = {
          serverAliases =
            [ ]
            ++ lib.optionals (config.networking.domain != "local") [
              # radarr.$HOSTNAME.local
              "radarr.${config.networking.hostName}.local"
            ];

          enableACME = config.security.acme.acceptTerms;
          # forceSSL = true;

          locations = {
            "/" = {
              proxyPass = "http://localhost:${toString config.services.radarr.settings.server.port}";
              proxyWebsockets = true;
              recommendedProxySettings = true;

              # /etc/nginx/nginx.conf
              extraConfig = ''
                # SystemN (~/Projects/systemn/server/media/radarr.nix)
                # -------
                keepalive_timeout 300;
                proxy_max_temp_file_size 0;
                sendfile           on;
                sendfile_max_chunk 10M;
                tcp_nodelay       on;
                tcp_nopush on;
              '';
            };
          };
        };

      }; # ..services.nginx.virtualHosts
    }; # ..services.nginx
  }; # ..services

  users = {
    users = {
      "radarr" = {
        isNormalUser = false;
        group = "radarr";
        extraGroups = [ "media" ];
      }; # ..users.users."radarr"
    }; # ..users.users

    groups = {
      "radarr" = { };
    }; # ..users.groups
  }; # ..users

  programs.rust-motd.settings.service_status."radarr" = "radarr";

  networking = {
    hosts = {
      "127.0.0.1" = [
        # radarr.$HOSTNAME.$DOMAIN
        "radarr.${config.networking.hostName}.${config.networking.domain}"
      ]
      ++ lib.optionals (config.networking.domain != "local") [
        # radarr.$HOSTNAME.local
        "radarr.${config.networking.hostName}.local"
      ];
    }; # ..networking.hosts
  }; # ..networking

  systemd = {
    services = {
      # "acme-order-renew-radarr.$HOSTNAME.$DOMAIN"
      "acme-order-renew-radarr.${config.networking.hostName}.${config.networking.domain}" = {
        after = lib.mkIf config.services.step-ca.enable [ "step-ca.service" ];
        requires = lib.mkIf config.services.step-ca.enable [ "step-ca.service" ];
      }; # ..systemd.services."acme-order-renew-$HOSTNAME.$DOMAIN"
    }; # ..systemd.services
  }; # ..systemd
}
