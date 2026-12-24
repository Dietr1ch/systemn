{ config, lib, ... }:

# https://wiki.nixos.org/wiki/Forgejo
{
  services = {
    # https://search.nixos.org/options?channel=unstable&query=services.forgejo
    forgejo = {
      settings = {
        server = {
          SSH_PORT = lib.head config.services.openssh.ports;
        };
      }; # ..services.forgejo.settings
    }; # ..services.forgejo

    # openssh.settings.AllowUsers = [ "forgejo" ];

  }; # ..services
}
