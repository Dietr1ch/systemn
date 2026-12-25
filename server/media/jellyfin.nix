{
  config,
  pkgs,
  lib,
  ...
}:

# https://wiki.nixos.org/wiki/Jellyfin
# https://nixos.wiki/wiki/Jellyfin
{
  services = {
    # https://search.nixos.org/options?channel=unstable&query=services.jellyfin
    jellyfin = {
      enable = true;
      # port = 8096
    }; # ..services.jellyfin

    nginx = {
      virtualHosts = {
        # jellyfin.$HOSTNAME.$DOMAIN
        "jellyfin.${config.networking.hostName}.${config.networking.domain}" = {
          serverAliases =
            [ ]
            ++ lib.optionals (config.networking.domain != "local") [
              # jellyfin.$HOSTNAME.local
              "jellyfin.${config.networking.hostName}.local"
            ];

          enableACME = config.security.acme.acceptTerms;
          # forceSSL = true;

          locations = {
            "/" = {
              # proxyPass = "http://localhost:${toString config.services.jellyfin.port}";
              proxyPass = "http://localhost:8096";
              proxyWebsockets = true;
              recommendedProxySettings = true;

              # /etc/nginx/nginx.conf
              extraConfig = ''
                # SystemN (~/Projects/systemn/server/media/jellyfin.nix)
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
      "jellyfin" = {
        isNormalUser = false;
        group = "jellyfin";
        extraGroups = [ "media" ];
      }; # ..users.users."jellyfin"
    }; # ..users.users

    groups = {
      "jellyfin" = { };
    }; # ..users.groups
  }; # ..users

  environment = {
    systemPackages = with pkgs; [
      jellyfin
      jellyfin-web
      jellyfin-ffmpeg
    ]; # ..environment.systemPackages
  }; # ..environment

  programs.rust-motd.settings.service_status."jellyfin" = "jellyfin";

  networking = {
    hosts = {
      "127.0.0.1" = [
        # jellyfin.$HOSTNAME.$DOMAIN
        "jellyfin.${config.networking.hostName}.${config.networking.domain}"
      ]
      ++ lib.optionals (config.networking.domain != "local") [
        # jellyfin.$HOSTNAME.local
        "jellyfin.${config.networking.hostName}.local"
      ];
    }; # ..networking.hosts
  }; # ..networking

  systemd = {
    services = {
      # "acme-order-renew-jellyfin.$HOSTNAME.$DOMAIN"
      "acme-order-renew-jellyfin.${config.networking.hostName}.${config.networking.domain}" = {
        after = lib.mkIf config.services.step-ca.enable [ "step-ca.service" ];
        requires = lib.mkIf config.services.step-ca.enable [ "step-ca.service" ];
      }; # ..systemd.services."acme-order-renew-$HOSTNAME.$DOMAIN"
    }; # ..systemd.services
  }; # ..systemd
}
