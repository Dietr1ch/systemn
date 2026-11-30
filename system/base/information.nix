{
  config,
  pkgs,
  lib,
  ...
}:

{
  programs = {
    # https://search.nixos.org/options?channel=unstable&show=programs.rust-motd
    rust-motd = {
      enable = true;

      enableMotdInSSHD = true;
      refreshInterval = "*:0/5";

      # https://github.com/rust-motd/rust-motd/blob/main/README.md#configuration
      # Output: /var/lib/rust-motd/motd

      order = [
        "global"
        "banner"
        "uptime"
        "memory"
        "filesystems"
        "service_status"
        "last_login"
      ];
      settings = {
        global = {
          time_format = "%Y-%m-%d %H:%M:%S";
        };

        banner = {
          color = "red";
          command = "${pkgs.hostname}/bin/hostname";
        };

        uptime = {
          prefix = "Uptime: ";
        };

        memory = {
          swap_pos = "beside";
        };

        filesystems = {
          root = "/";
          nix = "/nix/store";
          home = "/home";
          tmp = "/tmp";
        };

        service_status = {
          "sshd" = "sshd";
        };

        last_login = { };
      };
    };
  };

  systemd = {
    services = {
      # /etc/systemd/system/rust-motd.service
      rust-motd = {
        serviceConfig = {
          # Ensure /run/rust-motd directory exists (tmpfs, automatically cleared on reboot)
          WorkingDirectory = lib.mkForce "/run/rust-motd";
          StateDirectory = lib.mkForce ""; # We don't need state
        };
      };
    };

    tmpfiles = {
      rules = [
        # Ensure the target dir /run/rust-motd (tmpfs) exists
        "d /run/rust-motd 0755 root root -"

        # L+: force creation of symlink, overwriting existing files
        # Format: L+ path mode uid gid age argument
        "L+ /var/lib/rust-motd/motd - - - - /run/rust-motd/motd"
      ];
    };
  };

  environment = {
    systemPackages = with pkgs; [
      htop
      bottom

      nethogs

      nix-output-monitor
    ];
    variables = {
      "HOSTNAME" = config.networking.hostName;
      "DOMAIN" = config.networking.domain;
    };
  };
}
