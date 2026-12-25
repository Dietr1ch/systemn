{ config, lib, ... }:

# MISSING: https://wiki.nixos.org/wiki/Lidarr
{
  services = {
    # https://search.nixos.org/options?channel=unstable&query=services.lidarr
    lidarr = {
      enable = true;
    }; # ..services.lidarr

    nginx = {
      virtualHosts = {

        # lidarr.$HOSTNAME.$DOMAIN
        "lidarr.${config.networking.hostName}.${config.networking.domain}" = {
          serverAliases =
            [ ]
            ++ lib.optionals (config.networking.domain != "local") [
              # lidarr.$HOSTNAME.local
              "lidarr.${config.networking.hostName}.local"
            ];

          enableACME = config.security.acme.acceptTerms;
          # forceSSL = true;

          locations = {
            "/" = {
              proxyPass = "http://localhost:${toString config.services.lidarr.settings.server.port}";
              proxyWebsockets = true;
              recommendedProxySettings = true;

              # /etc/nginx/nginx.conf
              extraConfig = ''
                # SystemN (~/Projects/systemn/server/media/lidarr.nix)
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
      "lidarr" = {
        isNormalUser = false;
        group = "lidarr";
        extraGroups = [ "media" ];
      }; # ..users.users."lidarr"
    }; # ..users.users

    groups = {
      "lidarr" = { };
    }; # ..users.groups
  }; # ..users

  programs.rust-motd.settings.service_status."lidarr" = "lidarr";

  networking = {
    hosts = {
      "127.0.0.1" = [
        # lidarr.$HOSTNAME.$DOMAIN
        "lidarr.${config.networking.hostName}.${config.networking.domain}"
      ]
      ++ lib.optionals (config.networking.domain != "local") [
        # lidarr.$HOSTNAME.local
        "lidarr.${config.networking.hostName}.local"
      ];
    }; # ..networking.hosts
  }; # ..networking

  systemd = {
    services = {
      # "acme-order-renew-lidarr.$HOSTNAME.$DOMAIN"
      "acme-order-renew-lidarr.${config.networking.hostName}.${config.networking.domain}" = {
        after = lib.mkIf config.services.step-ca.enable [ "step-ca.service" ];
        requires = lib.mkIf config.services.step-ca.enable [ "step-ca.service" ];
      }; # ..systemd.services."acme-order-renew-$HOSTNAME.$DOMAIN"
    }; # ..systemd.services
  }; # ..systemd
}
