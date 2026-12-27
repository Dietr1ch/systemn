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

# https://wiki.nixos.org/wiki/Immich

# System Configuration:
#
# services = {
#   # https://search.nixos.org/options?channel=unstable&query=services.immich
#   immich = {
#     # http://localhost:2283/
#     host = "0.0.0.0";
#     port = 2283;
#
#     # Data
#     mediaLocation = "/var/lib/immich";  # Must be owned by immich:immich
#     # https://search.nixos.org/options?channel=unstable&query=services.immich.database
#     database = {
#       host = "/run/postgresql";
#       port = 5432;
#     };
#     # https://search.nixos.org/options?channel=unstable&query=services.immich.redis
#     redis = {
#       host = config.services.redis.servers.immich.unixSocket;
#       port = 0;
#     };
#
#     # https://immich.app/docs/install/config-file/
#     settings = {
#       server = {
#         externalDomain = "${config.networking.hostName}.local";
#       }; # ..services.immich.server
#     }; # ..services.immich.settings
#
#     # https://docs.immich.app/install/environment-variables/
#     environment = {
#       "CPU_CORES" = 4;
#       "IMMICH_LOG_LEVEL" = "log";
#     }; # ..services.immich.environment
#
#     machine-learning = {
#       # https://docs.immich.app/install/environment-variables/#machine-learning
#       environment = {
#         "MACHINE_LEARNING_MODEL_TTL" = "600";
#       };
#     }; # ..services.immich.machine-learning
#
#     accelerationDevices = null;  # Allow all devices
#     # accelerationDevices = [];  # Allow no devices
#
#   }; # ..services.immich
# }; # ..services

{
  services = {
    # https://search.nixos.org/options?channel=unstable&query=services.immich
    immich = {
      enable = true;

      # https://immich.app/docs/install/config-file/
      settings = { };
    }; # ..services.immich

    # immich-public-proxy = {
    # }; # ..services.immich-public-proxy
    # immich-kiosk = {
    # }; # ..services.immich-kiosk
    # immichframe = {
    # }; # ..services.immichframe

    nginx = {
      virtualHosts = {
        # immich.$HOSTNAME.$DOMAIN
        "immich.${config.networking.hostName}.${config.networking.domain}" = {
          serverAliases =
            [ ]
            ++ lib.optionals (config.networking.domain != "local") [
              # immich.$HOSTNAME.local
              "immich.${config.networking.hostName}.local"
            ];

          useACMEHost = lib.mkIf config.security.acme.acceptTerms hostCertificateName;
          acmeRoot = hostCertificateWebroot;
          addSSL = hostCertificateAddSSL;
          forceSSL = hostCertificateForceSSL;

          locations = {
            "/" = {
              proxyPass = "http://localhost:${toString config.services.immich.port}";
              proxyWebsockets = true;
              recommendedProxySettings = true;
              extraConfig = ''
                # SystemN (~/Projects/systemn/server/media/immich.nix)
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
  }; # ..services

  security = {
    acme = {
      certs = lib.mkIf config.security.acme.acceptTerms (mkSubDomainCertificate "immich");
    }; # ..security.acme
  }; # ..security

  systemd = {
    services = {
      # man:systemd.unit
      # man:systemd.service
      "immich-server" = {
        unitConfig = {
          RequiresMountsFor = lib.concatStringsSep " " [ config.services.immich.mediaLocation ];
        };

        # https://www.freedesktop.org/software/systemd/man/systemd.service.html
        serviceConfig = {
          # Resource Control
          # ----------------
          # https://www.freedesktop.org/software/systemd/man/latest/systemd.resource-control.html#CPUQuota
          # Limit overall CPU usage to 60% per core
          CPUQuota = lib.mkDefault "${toString (60 * config.nix.settings.cores)}%";

          # https://www.freedesktop.org/software/systemd/man/latest/systemd.resource-control.html#IOWeight=weight
          IOWeight = "80";
        };
      }; # ..systemd.services."immich-server"
      "immich-machine-learning" = {
        unitConfig = {
          RequiresMountsFor = lib.concatStringsSep " " [ config.services.immich.mediaLocation ];
        };

        # https://www.freedesktop.org/software/systemd/man/systemd.service.html
        serviceConfig = {
          # Resource Control
          # ----------------
          # https://www.freedesktop.org/software/systemd/man/latest/systemd.resource-control.html#CPUWeight=weight
          CPUWeight = "20";
          # https://www.freedesktop.org/software/systemd/man/latest/systemd.resource-control.html#CPUQuota
          # Limit overall CPU usage to 60% per core
          CPUQuota = lib.mkDefault "${toString (60 * config.nix.settings.cores)}%";

          # https://www.freedesktop.org/software/systemd/man/latest/systemd.resource-control.html#IOWeight=weight
          IOWeight = "40";
        };
      }; # ..systemd.services."immich-machine-learning"
    }; # ..systemd.services
  }; # ..systemd

  users = {
    users = {
      "immich" = {
        isNormalUser = false;
        group = "immich";
        extraGroups = [
          "media"

          "video"
          "render"
        ];
      }; # ..users.users."immich"
    }; # ..users.users

    groups = {
      "immich" = { };
    }; # ..users.groups
  }; # ..users

  programs.rust-motd.settings.service_status."immich" = "immich";

  networking = {
    hosts = {
      "127.0.0.1" = [
        # immich.$HOSTNAME.$DOMAIN
        "immich.${config.networking.hostName}.${config.networking.domain}"
      ]
      ++ lib.optionals (config.networking.domain != "local") [
        # immich.$HOSTNAME.local
        "immich.${config.networking.hostName}.local"
      ];
    }; # ..networking.hosts
  }; # ..networking

  assertions = [
    {
      assertion = config.nix.settings.cores != 0;
      message = "'nix.settings.cores' must be set.";
    }
  ];
}
