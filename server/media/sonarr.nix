{ config, lib, ... }:

let
  certificateHelpers = import ../crypto/certificate_helpers.nix { inherit config lib; };
  inherit (certificateHelpers)
    hostCertificateName
    hostCertificateWebroot
    hostCertificateAddSSL
    hostCertificateForceSSL
    mkSubDomainAliases
    mkSubDomainCertificate
    mkSubDomainNames
    ;
in

# https://wiki.nixos.org/wiki/Sonarr
{
  services = {
    # https://search.nixos.org/options?channel=unstable&query=services.sonarr
    sonarr = {
      enable = true;
    }; # ..services.sonarr

    nginx = {
      virtualHosts = {

        # sonarr.$HOSTNAME.$DOMAIN
        "sonarr.${config.networking.hostName}.${config.networking.domain}" = {
          serverAliases = mkSubDomainAliases "sonarr";

          useACMEHost = lib.mkIf config.security.acme.acceptTerms hostCertificateName;
          acmeRoot = hostCertificateWebroot;
          addSSL = hostCertificateAddSSL;
          forceSSL = hostCertificateForceSSL;

          locations = {
            "/" = {
              proxyPass = "http://localhost:${toString config.services.sonarr.settings.server.port}";
              proxyWebsockets = true;
              recommendedProxySettings = true;

              # /etc/nginx/nginx.conf
              extraConfig = ''
                # SystemN (~/Projects/systemn/server/media/sonarr.nix)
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
      certs = lib.mkIf config.security.acme.acceptTerms (mkSubDomainCertificate "sonarr");
    }; # ..security.acme
  }; # ..security

  users = {
    users = {
      "sonarr" = {
        isNormalUser = false;
        group = "sonarr";
        extraGroups = [ "media" ];
      }; # ..users.users."sonarr"
    }; # ..users.users

    groups = {
      "sonarr" = { };
    }; # ..users.groups
  }; # ..users

  programs.rust-motd.settings.service_status."sonarr" = "sonarr";

  networking = {
    hosts = {
      "127.0.0.1" = mkSubDomainNames "sonarr";
    }; # ..networking.hosts
  }; # ..networking
}
