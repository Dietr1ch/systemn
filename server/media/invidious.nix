{ config, lib, ... }:

# MISSING: https://wiki.nixos.org/wiki/Invidious
# https://invidious.io/
# https://docs.invidious.io/
{
  services = {
    # https://search.nixos.org/options?channel=unstable&query=services.invidious
    invidious = {
      enable = true;

      address = "127.0.0.1";

      # https://github.com/iv-org/invidious/blob/master/config/config.example.yml
      # settings = {
      #   "https_only" = false;
      # };
    }; # ..services.invidious

    nginx = {
      virtualHosts = {

        # invidious.$HOSTNAME.$DOMAIN
        "invidious.${config.networking.hostName}.${config.networking.domain}" = {
          serverAliases =
            [ ]
            ++ lib.optionals (config.networking.domain != "local") [
              # invidious.$HOSTNAME.local
              "invidious.${config.networking.hostName}.local"
            ];

          enableACME = config.security.acme.acceptTerms;
          # forceSSL = true;

          locations = {
            "/" = {
              proxyPass = "http://localhost:${toString config.services.invidious.port}";
              proxyWebsockets = true;
              recommendedProxySettings = true;

              # /etc/nginx/nginx.conf
              extraConfig = ''
                # SystemN (~/Projects/systemn/server/media/invidious.nix)
                # -------
                keepalive_timeout 300;
                proxy_max_temp_file_size 0;
                sendfile           on;
                sendfile_max_chunk 10000M;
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
      "invidious" = {
        isSystemUser = true;
        group = "invidious";
        extraGroups = [ "media" ];
      }; # ..users.users."invidious"
    }; # ..users.users

    groups = {
      "invidious" = { };
    }; # ..users.groups
  }; # ..users

  programs.rust-motd.settings.service_status."invidious" = "invidious";

  networking = {
    hosts = {
      "127.0.0.1" = [
        # invidious.$HOSTNAME.$DOMAIN
        "invidious.${config.networking.hostName}.${config.networking.domain}"
      ]
      ++ lib.optionals (config.networking.domain != "local") [
        # invidious.$HOSTNAME.local
        "invidious.${config.networking.hostName}.local"
      ];
    }; # ..networking.hosts
  }; # ..networking

  systemd = {
    services = {
      # "acme-order-renew-invidious.$HOSTNAME.$DOMAIN"
      "acme-order-renew-invidious.${config.networking.hostName}.${config.networking.domain}" = {
        after = lib.mkIf config.services.step-ca.enable [ "step-ca.service" ];
        requires = lib.mkIf config.services.step-ca.enable [ "step-ca.service" ];
      }; # ..systemd.services."acme-order-renew-$HOSTNAME.$DOMAIN"
    }; # ..systemd.services
  }; # ..systemd
}
