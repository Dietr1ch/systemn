{ config, lib, ... }:

# https://wiki.nixos.org/wiki/Prowlarr
{
  services = {
    # https://search.nixos.org/options?channel=unstable&query=services.prowlarr
    prowlarr = {
      enable = true;
    }; # ..services.prowlarr

    nginx = {
      virtualHosts = {

        # prowlarr.$HOSTNAME.$DOMAIN
        "prowlarr.${config.networking.hostName}.${config.networking.domain}" = {
          serverAliases =
            [ ]
            ++ lib.optionals (config.networking.domain != "local") [
              # prowlarr.$HOSTNAME.local
              "prowlarr.${config.networking.hostName}.local"
            ];

          enableACME = config.security.acme.acceptTerms;
          # forceSSL = true;

          locations = {
            "/" = {
              proxyPass = "http://localhost:${toString config.services.prowlarr.settings.server.port}";
              proxyWebsockets = true;
              recommendedProxySettings = true;

              # /etc/nginx/nginx.conf
              extraConfig = ''
                # SystemN (~/Projects/systemn/server/media/prowlarr.nix)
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

  # NOTE: Prowlarr uses a dynamic user

  programs.rust-motd.settings.service_status."prowlarr" = "prowlarr";

  networking = {
    hosts = {
      "127.0.0.1" = [
        # prowlarr.$HOSTNAME.$DOMAIN
        "prowlarr.${config.networking.hostName}.${config.networking.domain}"
      ]
      ++ lib.optionals (config.networking.domain != "local") [
        # prowlarr.$HOSTNAME.local
        "prowlarr.${config.networking.hostName}.local"
      ];
    }; # ..networking.hosts
  }; # ..networking

  systemd = {
    services = {
      # "acme-order-renew-prowlarr.$HOSTNAME.$DOMAIN"
      "acme-order-renew-prowlarr.${config.networking.hostName}.${config.networking.domain}" = {
        after = lib.mkIf config.services.step-ca.enable [ "step-ca.service" ];
        requires = lib.mkIf config.services.step-ca.enable [ "step-ca.service" ];
      }; # ..systemd.services."acme-order-renew-$HOSTNAME.$DOMAIN"
    }; # ..systemd.services
  }; # ..systemd
}
