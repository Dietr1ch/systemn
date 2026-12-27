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

# https://wiki.nixos.org/wiki/Prometheus
# https://xeiaso.net/blog/prometheus-grafana-loki-nixos-2020-11-20/
{
  imports = [
    ./exporters/node.nix
    # ./exporters/ping.nix
  ];

  services = {
    # https://search.nixos.org/options?channel=unstable&query=services.prometheus
    prometheus = {
      enable = true;

      # Listens on http://localhost:9090/
      # listenAddress = "0.0.0.0";
      # port = 9090;

      retentionTime = lib.mkDefault "1d";

      # https://search.nixos.org/options?channel=unstable&query=services.prometheus.globalConfig
      globalConfig = {
        scrape_interval = lib.mkDefault "10s";
      };
    }; # ..services.prometheus

    nginx = {
      virtualHosts = {

        # prometheus.$HOSTNAME.$DOMAIN
        "prometheus.${config.networking.hostName}.${config.networking.domain}" = {
          serverAliases =
            [ ]
            ++ lib.optionals (config.networking.domain != "local") [
              # prometheus.$HOSTNAME.local
              "prometheus.${config.networking.hostName}.local"
            ];

          useACMEHost = lib.mkIf config.security.acme.acceptTerms hostCertificateName;
          acmeRoot = hostCertificateWebroot;
          addSSL = hostCertificateAddSSL;
          forceSSL = hostCertificateForceSSL;

          locations = {
            "/" = {
              proxyPass = "http://localhost:${toString config.services.prometheus.port}";

              # proxyWebsockets = true;
              recommendedProxySettings = true;

              # /etc/nginx/nginx.conf
              extraConfig = ''
                # SystemN (~/Projects/systemn/server/observability/prometheus.nix)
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
      certs = lib.mkIf config.security.acme.acceptTerms (mkSubDomainCertificate "prometheus");
    }; # ..security.acme
  }; # ..security

  programs.rust-motd.settings.service_status."prometheus" = "prometheus";

  networking = {
    extraHosts = ''
      127.0.0.1 prometheus.${config.networking.hostName}.${config.networking.domain}
    '';
  }; # ..networking
}
