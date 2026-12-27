{ config, lib }:

let
  hostName = config.networking.hostName;
  domain = config.networking.domain;

  # "$HOSTNAME.$DOMAIN"
  hostCertificateName = "${hostName}.${domain}";

  # Shared by the host certificate and vhosts that reuse it, so ACME
  # challenges are always served from the directory lego writes them to.
  hostCertificateWebroot = "/var/lib/acme/.challenges";

  extraDnsNames = config.services.step-ca.extraDnsNames or [ ];

  mkSubDomainNames =
    subdomain:
    [
      # "$SERVICE.$HOSTNAME.$DOMAIN"
      "${subdomain}.${hostName}.${domain}"
    ]
    ++ (map (name: "${subdomain}.${name}") extraDnsNames)
    ++ lib.optionals (domain != "local") [
      # "$SERVICE.$HOSTNAME.local"
      "${subdomain}.${hostName}.local"
    ];
in
{
  inherit hostCertificateName hostCertificateWebroot mkSubDomainNames;

  # Certificate fragment that adds a service subdomain to the host certificate.
  #
  #     security.acme.certs = mkSubDomainCertificate "immich";
  #
  mkSubDomainCertificate = subdomain: {
    "${hostCertificateName}" = {
      extraDomainNames = mkSubDomainNames subdomain;
    };
  };
}
