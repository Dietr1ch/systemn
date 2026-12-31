{ config, lib, ... }:

{
  options.systemn.email.domains = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ config.networking.domain ];
    defaultText = lib.literalExpression "[ config.networking.domain ]";
    example = [
      "example.org"
      "example.net"
    ];
    description = ''
      Domains for which to publish client autoconfiguration. Each domain gets
      `autoconfig.<domain>` and `autodiscover.<domain>` virtual hosts and
      certificate names.
    '';
  };
}
