{ config, lib, ... }:

# https://smallstep.com/docs/step-ca/

# Generating keys (NOTE: This needs step-cli)
#
#     sudo STEPPATH=/var/lib/step-ca step ca init \
#         --name "$HOSTNAME.$DOMAIN CA" \
#         --dns "$HOSTNAME.$DOMAIN" \
#         --dns "$HOSTNAME.local" \
#         --dns 'localhost' \
#         --dns '127.0.0.1' \
#         --address ":8443" \
#         --provisioner "your.address@example.com" \
#         --deployment-type 'standalone' \
#         --password-file /run/keys/step-ca/intermediate.pwd
#
#     # Publish your certificate!
#     sudo cat /var/lib/step-ca/certs/root_ca.crt
#
#     sudo chown -R step-ca:step-ca \
#        /run/keys/step-ca/intermediate.pwd \
#        /var/lib/step-ca/certs
#
#     sudo chmod 700 /var/lib/step-ca/secrets
#     sudo chmod 600 /var/lib/step-ca/secrets/{intermediate,root}_ca_key
{
  options = {
    services = {
      step-ca = {
        extraDnsNames = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
        };
      };
    };
  };

  config = {
    services = {

      # https://search.nixos.org/options?channel=unstable&query=services.step-ca
      step-ca = {
        enable = true;

        address = "0.0.0.0";
        port = 8443;

        openFirewall = true;

        intermediatePasswordFile = "/run/keys/step-ca/intermediate.pwd";

        # https://smallstep.com/docs/step-ca/configuration
        settings = {
          # DNS names for the CA server
          dnsNames = [
            "${config.networking.hostName}.local" # $HOSTNAME.local
            "localhost"
            "127.0.0.1"
            "::1"
          ]
          ++ lib.optionals (config.networking.domain != "local") [
            "${config.networking.hostName}.${config.networking.domain}" # $HOSTNAME.$DOMAIN
          ]
          ++ config.services.step-ca.extraDnsNames;

          # Root certificate and intermediate certificate/key paths
          root = "/var/lib/step-ca/certs/root_ca.crt";
          crt = "/var/lib/step-ca/certs/intermediate_ca.crt";
          key = "/var/lib/step-ca/secrets/intermediate_ca_key";

          db = {
            type = "badgerv2";
            dataSource = "/var/lib/step-ca/db";
          };

          authority = {
            provisioners = [
              {
                name = "ACME"; # Directory URL: "https://${config.networking.hostName}.${config.networking.domain}:8443/acme/ACME/directory"
                type = "ACME";
              }
            ];
          };
        }; # ..services.step-ca.settings
      }; # ..services.step-ca

    }; # ..services

    security = {
      acme = {
        acceptTerms = true;

        # defaults = {
        #   email = "your.address@example.com";
        # };

        certs = {
          # "$HOSTNAME.$DOMAIN"
          "${config.networking.hostName}.${config.networking.domain}" = {
            # NOTE: Bypass web server and connect to step-ca directly
            server =
              let
                port = config.services.step-ca.port;
                provisionerName = "ACME";
              in
              "https://localhost:${toString port}/acme/${provisionerName}/directory";

            webroot = "/var/lib/acme/.challenges";
            group = "nginx";
          };
        };

      }; # ..security.acme
    }; # ..security

    systemd = {
      services = {
        step-ca = {
          unitConfig = {
            RequiresMountsFor = [ "/run/keys/step-ca" ];
          };
        }; # ..systemd.services.step-ca

        # "acme-order-renew-$HOSTNAME.$DOMAIN"
        "acme-order-renew-${config.networking.hostName}.${config.networking.domain}" = {
          # Ensure ACME renewal starts after step-ca
          after = [ "step-ca.service" ];
          requires = [ "step-ca.service" ];
        }; # ..systemd.services."acme-order-renew-$HOSTNAME.$DOMAIN"
      }; # ..systemd.services

      tmpfiles = {
        rules = [
          "d /run/keys 0750 root keys"
          "d /run/keys/step-ca 0750 root keys"
          # "f /run/keys/step-ca-intermediate.pwd 0600 root root - <YOUR-PASSWORD>"
        ]; # ..systemd.tmpfiles.rules
      }; # ..systemd.tmpfiles
    }; # ..systemd

    # NOTE: `step-cli` is only needed to generate the keys
    # environment = {
    #   systemPackages = with pkgs; [
    #     step-cli
    #   ]; # ..environment.systemPackages
    # }; # ..environment

    programs.rust-motd.settings.service_status."step-ca" = "step-ca";

    assertions = [
      {
        assertion = config.networking.domain != null;
        message = "'networking.domain' must be set.";
      }
      {
        assertion = config.networking.domain != "";
        message = "'networking.domain' must be to a non-empty string.";
      }
      {
        assertion = config.networking.domain != "local";
        message = "'networking.domain' must be set to a value other than 'local'";
      }
    ];

  };

}
