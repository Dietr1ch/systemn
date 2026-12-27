{
  config,
  lib,
  pkgs,
  ...
}:

let
  certificateHelpers = import ./crypto/certificate_helpers.nix { inherit config lib; };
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
    # https://search.nixos.org/options?channel=unstable&query=nix-serve
    nix-serve = {
      enable = true;

      package = pkgs.nix-serve-ng; # https://github.com/aristanetworks/nix-serve-ng

      # Listens on http://127.0.0.1:5000
      bindAddress = "127.0.0.1";
      port = 5000;

      extraParams = lib.concatStringsSep " " [
        "--priority 35" # Slightly higher priority than https://cache.nixos.org/nix-cache-info
      ];

      # ../secrets.nix
      # Generate keys with,
      # sudo nix-store \
      #   --generate-binary-cache-key \
      #   "nix-store--$(hostname)" \
      #   /var/nix-store-private.pem \
      #   /var/nix-store-public.pem
      # secretKeyFile = "/var/nix-store-private.pem";
    }; # ..services.nix-serve

    nginx = {
      virtualHosts = {
        # nix.$HOSTNAME.$DOMAIN
        "nix.${config.networking.hostName}.${config.networking.domain}" = {
          serverAliases =
            [ ]
            ++ lib.optionals (config.networking.domain != "local") [
              # nix.$HOSTNAME.local
              "nix.${config.networking.hostName}.local"
            ];

          useACMEHost = lib.mkIf config.security.acme.acceptTerms hostCertificateName;
          acmeRoot = hostCertificateWebroot;
          addSSL = hostCertificateAddSSL;
          forceSSL = hostCertificateForceSSL;

          locations = {
            "/" = {
              proxyPass = "http://127.0.0.1:${toString config.services.nix-serve.port}";

              # proxyWebsockets = true;
              recommendedProxySettings = true;

              # /etc/nginx/nginx.conf
              extraConfig = ''
                # SystemN (~/Projects/systemn/server/nix-serve.nix)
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
      };
    }; # ..services.nginx
  }; # ..services

  security = {
    acme = {
      certs = lib.mkIf config.security.acme.acceptTerms (mkSubDomainCertificate "nix");
    }; # ..security.acme
  }; # ..security

  programs.rust-motd.settings.service_status."nix-serve" = "nix-serve";

  networking = {
    hosts = {
      "127.0.0.1" = [
        # nix.$HOSTNAME.$DOMAIN
        "nix.${config.networking.hostName}.${config.networking.domain}"
      ]
      ++ lib.optionals (config.networking.domain != "local") [
        # nix.$HOSTNAME.local
        "nix.${config.networking.hostName}.local"
      ];
    }; # ..networking.hosts
  }; # ..networking
}
