{ config, lib, ... }:

let
  helpers = import ./certificate_helpers.nix { inherit config lib; };
in

# https://nixos.wiki/wiki/ACME
#
# ```nix
#   systemn.nixosModules.server-crypto-certificate_renewal # ~/Projects/systemn/server/crypto/certificate_renewal.nix
# ```
#
# ```nix
#     {
#       security = {
#         acme = {
#           defaults = {
#             # TODO: Expose email and server as options
#             # email = "your.address@example.com";
#             # server = "https://CERTAUTH.DOMAIN:8443/acme/acme/directory";
#           };
#
#           certs = {
#             # "$HOSTNAME.$DOMAIN"
#             "${config.networking.hostName}.${config.networking.domain}" = {
#               # server = "https://CERTAUTH.DOMAIN:8443/acme/ACME/directory";
#             }; # ..security.acme.certs."$HOSTNAME.$DOMAIN"
#           }; # ..security.acme.certs
#         }; # ..security.acme

#         pki = {
#           certificateFiles = [
#             ./secrets/certs/$MACHINE.crt # File tracked in /etc/nixos/
#           ];
#         }; # ..security.pki
#       }; # ..security

#       services = {
#         nginx = {
#           virtualHosts = {
#             # "$HOSTNAME.$DOMAIN"
#             "${config.networking.hostName}.${config.networking.domain}" = {
#               forceSSL = true;
#             }; # ..services.nginx.virtualHosts."$HOSTNAME.$DOMAIN"
#           }; # ..services.nginx.virtualHosts
#         }; # ..services.nginx
#       }; # ..services
#     }
# ```
{
  security = {
    # https://search.nixos.org/options?channel=unstable&query=security.acme
    acme = {
      acceptTerms = true;

      defaults = {
        # email = "your.address@example.com";

        # TODO: Expose as option
        # server =
        #   let
        #     ca_host = "??";
        #     _domain = config.networking.domain;
        #     fq = "${ca_host}.${_domain}";
        #     port = ??;
        #
        #     provisionerName = "ACME";
        #   in
        #   "https://${fq}:${port}/acme/${provisionerName}/directory";
      };

      certs = {
        # "$HOSTNAME.$DOMAIN"
        "${helpers.hostCertificateName}" = {
          # server = "https://CERTAUTH.DOMAIN:8443/acme/ACME/directory";

          webroot = helpers.hostCertificateWebroot;
          group = "nginx";
        }; # ..security.acme.certs."$HOSTNAME.$DOMAIN"
      }; # ..security.acme.certs
    }; # ..security.acme

    # pki = {
    #   certificateFiles = [
    #     # TODO: Populate
    #     ./secrets/certs/$MACHINE.crt # File tracked in /etc/nixos/
    #   ];
    # }; # ..security.pki
  }; # ..security

  services = {
    nginx = {
      virtualHosts = {
        # "$HOSTNAME.$DOMAIN"
        "${helpers.hostCertificateName}" = {
          enableACME = true;
          acmeRoot = helpers.hostCertificateWebroot;
          forceSSL = helpers.hostCertificateForceSSL;
        }; # ..services.nginx.virtualHosts."$HOSTNAME.$DOMAIN"
      }; # ..services.nginx.virtualHosts
    }; # ..services.nginx
  }; # ..services
}
