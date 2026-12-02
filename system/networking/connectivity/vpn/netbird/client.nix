{ ... }:

# Roaming machine setup
#
# TODO: Figure out how to make this reusable and expose in :/flake.nix
#
# Resources:
# - https://wiki.nixos.org/wiki/Netbird
# - https://docs.netbird.io/manage/peers/register-machines-using-setup-keys
{
  services = {
    netbird = {
      enable = true; # NOTE: The UI doesn't work without this

      clients = {
        "home" = {
          port = 51000;

          ui.enable = true; # Enable UI for logging in
          openFirewall = true; # Required for direct connections
          openInternalFirewall = true;
        };
      }; # ..services.netbird.clients
    }; # .services.netbird
  }; # .services
}
