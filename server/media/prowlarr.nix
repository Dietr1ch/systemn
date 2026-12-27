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
          serverAliases = mkSubDomainAliases "prowlarr";

          useACMEHost = lib.mkIf config.security.acme.acceptTerms hostCertificateName;
          acmeRoot = hostCertificateWebroot;
          addSSL = hostCertificateAddSSL;
          forceSSL = hostCertificateForceSSL;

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

  security = {
    acme = {
      certs = lib.mkIf config.security.acme.acceptTerms (mkSubDomainCertificate "prowlarr");
    }; # ..security.acme
  }; # ..security

  # NOTE: Prowlarr uses a dynamic user

  programs.rust-motd.settings.service_status."prowlarr" = "prowlarr";

  networking = {
    hosts = {
      "127.0.0.1" = mkSubDomainNames "prowlarr";
    }; # ..networking.hosts
  }; # ..networking
}
