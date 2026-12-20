{ pkgs, lib, ... }:

{
  services = {
    emacs = {
      enable = true;

      package = pkgs.emacs-pgtk;

      startWithGraphical = true;
    }; # ..services.emacs
  }; # ..services

  systemd = {
    user = {
      services = {
        # https://search.nixos.org/options?channel=unstable&query=systemd.user.services.%3Cname%3E
        # /etc/systemd/user/emacs.service
        emacs = {

          serviceConfig = {
            # Restart even on successful exits.
            # This makes updating and restarting easier
            Restart = lib.mkForce "always";

            # Allow long startups due to recompilation.
            TimeoutStartSec = 60;
          }; # ..systemd.user.services.emacs.serviceConfig

        }; # ..systemd.user.services.emacs
      }; # ..systemd.user.services
    }; # ..systemd.user
  }; # ..systemd
}
