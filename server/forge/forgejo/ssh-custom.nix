{ ... }:

# https://wiki.nixos.org/wiki/Forgejo
{
  services = {

    # https://search.nixos.org/options?channel=unstable&query=services.forgejo
    forgejo = {
      settings = {
        server = {
          # Disable external OpenSSH integration
          START_SSH_SERVER = true;
          DISABLE_SSH = false;

          # Built-in SSH server listens on port 2222 (avoid conflict with system sshd)
          SSH_LISTEN_PORT = 2222;
          # Port displayed in clone URLs
          SSH_PORT = 2222;
          # SSH username used in clone URLs
          BUILTIN_SSH_SERVER_USER = "git";
        };
      }; # ..services.forgejo.settings
    }; # ..services.forgejo

  }; # ..services

  networking.firewall.allowedTCPPorts = [ 2222 ];
}
