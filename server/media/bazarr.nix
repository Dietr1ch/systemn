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

{
  services = {
    # https://search.nixos.org/options?channel=unstable&query=services.bazarr
    bazarr = {
      enable = true;
    }; # ..services.seer

    nginx = {
      virtualHosts = {

        # bazarr.$HOSTNAME.$DOMAIN
        "bazarr.${config.networking.hostName}.${config.networking.domain}" = {
          serverAliases =
            [ ]
            ++ lib.optionals (config.networking.domain != "local") [
              # bazarr.$HOSTNAME.local
              "bazarr.${config.networking.hostName}.local"
            ];

          useACMEHost = lib.mkIf config.security.acme.acceptTerms hostCertificateName;
          acmeRoot = hostCertificateWebroot;
          addSSL = hostCertificateAddSSL;
          forceSSL = hostCertificateForceSSL;

          locations = {
            "/" = {
              proxyPass = "http://localhost:${toString config.services.bazarr.settings.general.port}";
              proxyWebsockets = true;
              recommendedProxySettings = true;

              # /etc/nginx/nginx.conf
              extraConfig = ''
                # SystemN (~/Projects/systemn/server/media/bazarr.nix)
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
      certs = lib.mkIf config.security.acme.acceptTerms (mkSubDomainCertificate "bazarr");
    }; # ..security.acme
  }; # ..security

  users = {
    users = {
      "bazarr" = {
        extraGroups = [ "media" ];
      }; # ..users.users."bazarr"
    }; # ..users.users
  }; # ..users

  programs.rust-motd.settings.service_status."bazarr" = "bazarr";

  networking = {
    hosts = {
      "127.0.0.1" = [
        # bazarr.$HOSTNAME.$DOMAIN
        "bazarr.${config.networking.hostName}.${config.networking.domain}"
      ]
      ++ lib.optionals (config.networking.domain != "local") [
        # bazarr.$HOSTNAME.local
        "bazarr.${config.networking.hostName}.local"
      ];
    }; # ..networking.hosts
  }; # ..networking
}
