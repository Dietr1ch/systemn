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

  hostNames = [
    hostCertificateName
  ]
  ++ extraDnsNames
  ++ lib.optionals (domain != "local") [
    # "$HOSTNAME.local"
    "${hostName}.local"
  ];

  hostAliases = builtins.filter (name: name != hostCertificateName) hostNames;

  # certificate_authority.nix enables the self-hosted step-ca;
  # certificate_renewal.nix uses public ACME (Let's Encrypt).
  hostCertificateSelfSigned = config.services.step-ca.enable;

  # forceSSL redirects HTTP to HTTPS, which is awkward with a self-signed
  # certificate. Self-signed vhosts serve both schemes via addSSL instead.
  hostCertificateAddSSL = lib.mkIf (
    config.security.acme.acceptTerms && hostCertificateSelfSigned
  ) true;
  hostCertificateForceSSL = lib.mkIf (
    config.security.acme.acceptTerms && !hostCertificateSelfSigned
  ) true;

  mkSubDomainNames = subdomain: map (name: "${subdomain}.${name}") hostNames;

  mkSubDomainAliases = subdomain: map (name: "${subdomain}.${name}") hostAliases;
in
{
  inherit
    hostCertificateName
    hostCertificateWebroot
    hostCertificateSelfSigned
    hostCertificateAddSSL
    hostCertificateForceSSL
    hostNames
    hostAliases
    mkSubDomainAliases
    mkSubDomainNames
    ;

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
