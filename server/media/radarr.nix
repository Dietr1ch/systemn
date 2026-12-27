{ config, lib, ... }:

let
  certificateHelpers = import ../crypto/certificate_helpers.nix { inherit config lib; };
  inherit (certificateHelpers)
    hostCertificateName
    hostCertificateWebroot
    hostCertificateAddSSL
    hostCertificateForceSSL
    mkSubDomainCertificate
    ;
in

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

          useACMEHost = lib.mkIf config.security.acme.acceptTerms hostCertificateName;
          acmeRoot = hostCertificateWebroot;
          addSSL = hostCertificateAddSSL;
          forceSSL = hostCertificateForceSSL;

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

  security = {
    acme = {
      certs = lib.mkIf config.security.acme.acceptTerms (mkSubDomainCertificate "radarr");
    }; # ..security.acme
  }; # ..security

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
}
