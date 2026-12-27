{ config, lib, ... }:

let
  certificateHelpers = import ../../crypto/certificate_helpers.nix { inherit config lib; };
  inherit (certificateHelpers)
    hostCertificateName
    hostCertificateWebroot
    hostCertificateAddSSL
    hostCertificateForceSSL
    mkSubDomainCertificate
    ;
in

# https://wiki.nixos.org/wiki/Forgejo

{
  services = {
    # https://search.nixos.org/options?channel=unstable&query=services.forgejo
    forgejo = {
      enable = true;

      # https://forgejo.org/docs/latest/admin/config-cheat-sheet/
      settings = {
        service = {
          DISABLE_REGISTRATION = true; # NOTE: Temporarily allow to setup first administrator account
        };
        server = {
          # PROTOCOL = "+unix";
          # DOMAIN = "forgejo.${config.networking.hostName}.${config.networking.domain}"
          # http://localhost:9999/
          HTTP_PORT = 9999;
          # SSH_PORT = lib.head config.services.openssh.ports;

          ROOT_URL = "http://forgejo.${config.networking.hostName}.${config.networking.domain}";
        };
        actions = {
          ENABLED = true;
          # DEFAULT_ACTIONS_URL = "github";
        };
        mailer = {
          # ENABLED = true;
          SMTP_ADDR = "mail.example.com";
          FROM = "noreply@${config.services.forgejo.settings.server.DOMAIN}";
          USER = "noreply@${config.services.forgejo.settings.server.DOMAIN}";
        };
      }; # ..services.forgejo.settings

      # secrets = {
      #   mailer.PASSWD = config.age.secrets.forgejo-mailer-password.path;
      # }; # ..services.forgejo.secrets
    }; # ..services.forgejo

    # Configure a single host local runner with default package set access
    # forgejo-runner = {
    #   instances = {
    #     "default" = {
    #       enable = true;
    #       runtimes.host = true;
    #
    #       settings = {
    #         runner = {
    #           labels = [
    #             # Native Execution on the Host
    #             "native:host"
    #
    #             # If Docker has been setup on the host machine
    #             # "ubuntu-latest:docker://node:16-bullseye"
    #             # "ubuntu-22.04:docker://node:16-bullseye"
    #             # "ubuntu-20.04:docker://node:16-bullseye"
    #             # "ubuntu-18.04:docker://node:16-buster"
    #           ];
    #         };
    #
    #         # server.connections.forgejo = {
    #         #   url = "https://localhost:3000"; # Forgejo Instance URL
    #         #   uuid = "aaaaaaaa-bbbbbbbbbb-cccccccccc-ddddddd"; # UUID of forgejo runner instance
    #         # };
    #       }; # ..services.forgejo-runner.instances."default".settings
    #
    #       secrets.server.connections."forgejo".token_url = "/var/lib/forgejo/forgejoToken.key"; # Path to forgejo runner key file provided by forgejo.
    #     }; # ..services.forgejo-runner.instances."default"
    #   }; # ..services.forgejo-runner.instances
    # }; # ..services.forgejo-runner

    # openssh.settings.AllowUsers = [ "forgejo" ];

    nginx = {
      virtualHosts = {
        # forgejo.$HOSTNAME.$DOMAIN
        "forgejo.${config.networking.hostName}.${config.networking.domain}" = {
          serverAliases =
            [ ]
            ++ lib.optionals (config.networking.domain != "local") [
              # forgejo.$HOSTNAME.local
              "forgejo.${config.networking.hostName}.local"
            ];

          useACMEHost = lib.mkIf config.security.acme.acceptTerms hostCertificateName;
          acmeRoot = hostCertificateWebroot;
          addSSL = hostCertificateAddSSL;
          forceSSL = hostCertificateForceSSL;

          locations = {
            "/" = {
              proxyPass =
                let
                  forgejo_port = config.services.forgejo.settings.server.HTTP_PORT;
                in
                "http://localhost:${toString forgejo_port}";
              proxyWebsockets = true;
              recommendedProxySettings = true;

              # /etc/nginx/nginx.conf
              extraConfig = ''
                # SystemN (~/Projects/systemn/server/forgejo.nix)
                # -------
                keepalive_timeout 300;
                proxy_max_temp_file_size 0;
                sendfile           on;
                sendfile_max_chunk 1000M;
                tcp_nodelay       on;
                tcp_nopush on;

                client_max_body_size 500M;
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
      certs = lib.mkIf config.security.acme.acceptTerms (mkSubDomainCertificate "forgejo");
    }; # ..security.acme
  }; # ..security

  programs.rust-motd.settings.service_status."forgejo" = "forgejo";

  networking = {
    hosts = {
      "127.0.0.1" = [
        # forgejo.$HOSTNAME.$DOMAIN
        "forgejo.${config.networking.hostName}.${config.networking.domain}"
      ]
      ++ lib.optionals (config.networking.domain != "local") [
        # forgejo.$HOSTNAME.local
        "forgejo.${config.networking.hostName}.local"
      ];
    }; # ..networking.hosts
  }; # ..networking
}
