{ config, lib, ... }:

# https://stalw.art/docs/
#
# The host configuration must set `services.stalwart.stateVersion` to the NixOS
# release in which Stalwart was first enabled.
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
# Stalwart's HTTP listener serves the webadmin, JMAP, and DAV endpoints. It is
# bound to localhost and only published through nginx under
# `https://mail.${config.networking.hostName}.${config.networking.domain}` when
# ACME is enabled (see server/web.nix). Without ACME it remains local-only.
# Import `certificate_renewal.nix` or `certificate_authority.nix` for the host
# certificate; without ACME the mail listeners fall back to Stalwart's
# self-signed certificate.
#
# Mail users are Stalwart directory principals, not Unix users. There is no
# public account registration; create accounts from WebAdmin. Anonymous OAuth
# client registration is disabled explicitly.
#
# Prometheus scrapes the loopback HTTP listener directly. The metrics endpoint
# is hidden from the public nginx virtual host.
#
# Add MX, SPF, DKIM, and DMARC records for each hosted domain, and set the PTR
# for this host to `mail.${config.networking.hostName}.${config.networking.domain}`.
# The Stalwart webadmin shows the generated DKIM keys and other DNS records.
# For client autoconfiguration, point `autoconfig.DOMAIN` and
# `autodiscover.DOMAIN` at this server for each domain in
# `systemn.email.domains`; these names are added to the host certificate and
# served by nginx.
# For JMAP autodiscovery, publish a `_jmap._tcp.DOMAIN` SRV record pointing at
# port 443 of `mail.${config.networking.hostName}.${config.networking.domain}`.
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

  mailDomains = config.systemn.email.domains;
  discoveryHosts = lib.concatMap (domain: [
    "autoconfig.${domain}"
    "autodiscover.${domain}"
  ]) mailDomains;

  httpPort = 2525;
  httpBind = "127.0.0.1:${toString httpPort}";

  # Both nginx and Prometheus talk directly to Stalwart's HTTP listener. Follow
  # overrides of the listener instead of repeating its address.
  httpListenerAddress = lib.head (
    lib.toList config.services.stalwart.settings.server.listener.http.bind
  );

  proxyToStalwart = {
    proxyPass = "http://${httpListenerAddress}";
    recommendedProxySettings = true;
  };

  discoveryLocations = {
    "/" = {
      return = 404;
    };
    "= /mail/config-v1.1.xml" = proxyToStalwart;
    "= /.well-known/autoconfig/mail/config-v1.1.xml" = proxyToStalwart;
    "= /autodiscover/autodiscover.xml" = proxyToStalwart;
    "= /Autodiscover/Autodiscover.xml" = proxyToStalwart;
  };

  mkDiscoveryVhost = _: {
    useACMEHost = hostCertificateName;
    acmeRoot = hostCertificateWebroot;
    addSSL = hostCertificateAddSSL;
    forceSSL = hostCertificateForceSSL;
    locations = discoveryLocations;
  };

  adminCredential = "admin_password";
  certificateCredential = "tls_certificate";
  privateKeyCredential = "tls_private_key";
in

{
  imports = [
    ./domains.nix
  ];

  services = {
    stalwart = {
      enable = true;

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
                bind = [ httpBind ];
                protocol = "http";
              };
            };
          };

          # The HTTP listener is only reachable through the reverse proxy.
          # Stalwart treats `http.url` as an expression, so the literal URL is
          # wrapped in single quotes.
          http = {
            use-x-forwarded = true;
            url = "'https://${mailHostName}'";
          };

          metrics.prometheus.enable = true;

          # No public account registration is available in Stalwart; keep
          # anonymous OAuth client registration closed as well.
          oauth.client-registration.anonymous = false;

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
      virtualHosts = lib.mkIf acmeEnabled (
        {
          # mail.$HOSTNAME.$DOMAIN
          ${mailHostName} = {
            serverAliases = mkSubDomainAliases "mail";

            useACMEHost = hostCertificateName;
            acmeRoot = hostCertificateWebroot;
            addSSL = hostCertificateAddSSL;
            forceSSL = hostCertificateForceSSL;

            locations = {
              # Prometheus scrapes the loopback listener directly.
              "/metrics" = {
                return = 404;
              };

              "/" = {
                proxyPass = "http://${httpListenerAddress}";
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
        }
        // lib.genAttrs discoveryHosts mkDiscoveryVhost
      );
    };

    prometheus = {
      scrapeConfigs = [
        {
          job_name = "self-stalwart";
          metrics_path = "/metrics/prometheus";
          static_configs = [
            {
              targets = [ httpListenerAddress ];
            }
          ];
        }
      ];
    };
  };

  security = {
    acme = {
      certs = lib.mkIf acmeEnabled {
        ${hostCertificateName} = {
          extraDomainNames = lib.unique (mkSubDomainNames "mail" ++ discoveryHosts);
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
      "127.0.0.1" = lib.unique (mkSubDomainNames "mail" ++ discoveryHosts);
    };
  };

  programs.rust-motd.settings.service_status."stalwart" = "stalwart";
}
