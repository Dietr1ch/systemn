{ ... }:

# Headless machine setup
#
# TODO: Figure out how to make this reusable and expose in :/flake.nix
#
# Resources:
# - https://wiki.nixos.org/wiki/Netbird
# - https://docs.netbird.io/manage/peers/register-machines-using-setup-keys
{
  services = {
    netbird = {
      clients = {
        "home" = {
          port = 31300;

          ui.enable = false;

          login = {
            enable = true;
            setupKeyFile = "/var/keys/netbird/home.key"; # NOTE: Must register within 1h
          };
          openFirewall = true; # Required for direct connections
          openInternalFirewall = true;
        };
      }; # ..services.netbird.clients
    }; # .services.netbird
  }; # .services
}
