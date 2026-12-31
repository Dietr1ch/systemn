{ config, lib, ... }:

let
  certificateHelpers = import ../crypto/certificate_helpers.nix { inherit config lib; };
  inherit (certificateHelpers)
    hostCertificateName
    hostCertificateWebroot
    hostCertificateAddSSL
    hostCertificateForceSSL
    mkSubDomainAliases
    mkSubDomainNames
    ;

  mailHostName = "mail.${config.networking.hostName}.${config.networking.domain}";
  acmeEnabled = config.security.acme.acceptTerms;

  adminCredential = "admin_password";
  certificateCredential = "tls_certificate";
  privateKeyCredential = "tls_private_key";
in

# https://stalw.art/docs/
#
# Before the first start, provision the fallback administrator password:
#
#     install -d -m 700 /run/keys/stalwart
#     printf %s 'change-me' > /run/keys/stalwart/admin.pwd
#     chmod 600 /run/keys/stalwart/admin.pwd
#
# The password is used verbatim, so do not add a trailing newline. Override
# `services.stalwart.credentials.admin_password` to use a different path.
#
# Nginx serves the webadmin and JMAP endpoint at
# `https://mail.${config.networking.hostName}.${config.networking.domain}` (see
# server/web.nix). Import `certificate_renewal.nix` or
# `certificate_authority.nix` for the host certificate; without ACME the mail
# listeners fall back to Stalwart's self-signed certificate.
#
# Add MX, SPF, DKIM, and DMARC records for each hosted domain, and set the PTR
# for this host to `mail.${config.networking.hostName}.${config.networking.domain}`.
# The Stalwart webadmin shows the generated DKIM keys and other DNS records.
{
  services = {
    stalwart = {
      enable = true;

      # Stalwart's NixOS module changed its data paths and tracer defaults in
      # NixOS 26.05. This is a new deployment, so use the current layout.
      stateVersion = lib.mkDefault "26.05";

      credentials = {
        ${adminCredential} = lib.mkDefault "/run/keys/stalwart/admin.pwd";
      }
      // lib.optionalAttrs acmeEnabled {
        ${certificateCredential} = lib.mkDefault "/var/lib/acme/${hostCertificateName}/fullchain.pem";
        ${privateKeyCredential} = lib.mkDefault "/var/lib/acme/${hostCertificateName}/key.pem";
      };

      settings = lib.mkMerge [
        {
          server = {
            hostname = mailHostName;

            listener = {
              smtp = {
                bind = [ "[::]:25" ];
                protocol = "smtp";
              };
              submission = {
                bind = [ "[::]:587" ];
                protocol = "smtp";
              };
              submissions = {
                bind = [ "[::]:465" ];
                protocol = "smtp";
                tls.implicit = true;
              };
              imap = {
                bind = [ "[::]:143" ];
                protocol = "imap";
              };
              imaps = {
                bind = [ "[::]:993" ];
                protocol = "imap";
                tls.implicit = true;
              };
              http = {
                bind = [ "127.0.0.1:8080" ];
                protocol = "http";
              };
            };
          };

          # The HTTP listener is only reachable through the reverse proxy.
          http.use-x-forwarded = true;

          authentication = {
            fallback-admin = {
              user = "admin";
              secret = "%{file:/run/credentials/stalwart.service/${adminCredential}}%";
            };
          };
        }

        (lib.mkIf acmeEnabled {
          certificate.${hostCertificateName} = {
            cert = "%{file:/run/credentials/stalwart.service/${certificateCredential}}%";
            private-key = "%{file:/run/credentials/stalwart.service/${privateKeyCredential}}%";
            default = true;
          };
        })
      ];
    };

    nginx = {
      virtualHosts = {
        # mail.$HOSTNAME.$DOMAIN
        ${mailHostName} = {
          serverAliases = mkSubDomainAliases "mail";

          useACMEHost = lib.mkIf acmeEnabled hostCertificateName;
          acmeRoot = hostCertificateWebroot;
          addSSL = hostCertificateAddSSL;
          forceSSL = hostCertificateForceSSL;

          locations = {
            "/" = {
              proxyPass = "http://127.0.0.1:8080";
              proxyWebsockets = true;
              recommendedProxySettings = true;
              extraConfig = ''
                # SystemN (~/Projects/systemn/server/email/stalwart.nix)
                # -------
                client_max_body_size 100M;
                proxy_read_timeout   600s;
                proxy_send_timeout   600s;
                send_timeout         600s;
              '';
            };
          };
        };
      };
    };
  };

  security = {
    acme = {
      certs = lib.mkIf acmeEnabled {
        ${hostCertificateName} = {
          extraDomainNames = mkSubDomainNames "mail";
          reloadServices = [ "stalwart.service" ];
        };
      };
    };
  };

  systemd = {
    services = {
      stalwart = lib.mkIf acmeEnabled {
        after = [ "acme-${hostCertificateName}.service" ];
        wants = [ "acme-${hostCertificateName}.service" ];
      };
    };
  };

  networking = {
    firewall = {
      allowedTCPPorts = [
        25
        143
        465
        587
        993
      ];
    };

    hosts = {
      "127.0.0.1" = mkSubDomainNames "mail";
    };
  };

  programs.rust-motd.settings.service_status."stalwart" = "stalwart";
}
