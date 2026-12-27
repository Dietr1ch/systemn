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
    # https://search.nixos.org/options?channel=unstable&query=services.transmission
    # https://github.com/NixOS/nixpkgs/blob/nixos-unstable/nixos/modules/services/torrent/transmission.nix
    transmission = {
      enable = true;

      package = pkgs.transmission_4-qt; # Can be paired with standalone in ://desktop/shell/graphical/tools.nix

      openPeerPorts = true;
      # https://search.nixos.org/options?channel=unstable&show=services.transmission.performanceNetParameters
      performanceNetParameters = true;
      settings = {
        # https://github.com/transmission/transmission/wiki/Editing-Configuration-Files
        peer-port-random-on-start = true;
        incomplete-dir-enabled = true;
        watch-dir-enabled = true;
      };
    };

    nginx = {
      virtualHosts = {
        # transmission.$HOSTNAME.$DOMAIN
        "transmission.${config.networking.hostName}.${config.networking.domain}" = {
          serverAliases =
            [ ]
            ++ lib.optionals (config.networking.domain != "local") [
              # transmission.$HOSTNAME.local
              "transmission.${config.networking.hostName}.local"
            ];

          useACMEHost = lib.mkIf config.security.acme.acceptTerms hostCertificateName;
          acmeRoot = hostCertificateWebroot;
          addSSL = hostCertificateAddSSL;
          forceSSL = hostCertificateForceSSL;

          locations = {
            "/" = {
              proxyPass = "http://localhost:${toString config.services.transmission.settings.rpc-port}";
              proxyWebsockets = true;
              recommendedProxySettings = true;
              extraConfig = ''
                # SystemN (~/Projects/systemn/server/transmission.nix)
                # -------
                client_max_body_size 50000M;
                proxy_read_timeout   600s;
                proxy_send_timeout   600s;
                send_timeout         600s;
              '';
            };
          };
        };
      }; # ..services.nginx.virtualHosts
    }; # ..services.nginx
  };

  security = {
    acme = {
      certs = lib.mkIf config.security.acme.acceptTerms (mkSubDomainCertificate "transmission");
    }; # ..security.acme
  }; # ..security

  users = {
    users = {
      "transmission" = {
        extraGroups = [ "media" ];
      }; # ..users.users."transmission"
    }; # ..users.users
  }; # ..users

  systemd = {
    services = {
      # man:systemd.unit
      # man:systemd.service
      "transmission" = {
        unitConfig = {
          RequiresMountsFor = lib.concatStringsSep " " [ config.services.transmission.settings.download-dir ];
        }; # ..systemd.services."transmission".Service
      }; # ..systemd.services."transmission"
    }; # ..systemd.services
  }; # ..systemd

  programs.rust-motd.settings.service_status."transmission" = "transmission";

  networking = {
    hosts = {
      "127.0.0.1" = [
        # transmission.$HOSTNAME.$DOMAIN
        "transmission.${config.networking.hostName}.${config.networking.domain}"
      ]
      ++ lib.optionals (config.networking.domain != "local") [
        # transmission.$HOSTNAME.local
        "transmission.${config.networking.hostName}.local"
      ];
    }; # ..networking.hosts
  }; # ..networking
}
