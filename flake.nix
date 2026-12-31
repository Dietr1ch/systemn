{
  description = "System N";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  }; # ..inputs

  outputs =
    { self, nixpkgs, ... }@inputs:
    {
      nixosModules =
        let
          import = path: path; # let the module system know what we are exporting
        in
        {
          # Hardware
          # --------
          hardware = import ./hardware;
          hardware-bluetooth = import ./hardware/bluetooth.nix;
          hardware-graphics = import ./hardware/graphics;
          hardware-graphics-amd = import ./hardware/graphics/amd.nix;
          hardware-keyboard-ergodox_ez = import ./hardware/keyboard/ergodox_ez.nix;
          hardware-mouse-razer = import ./hardware/mouse/razer.nix;
          hardware-memtest = import ./hardware/memtest.nix;
          hardware-phone = import ./hardware/phone.nix;
          hardware-printing = import ./hardware/printing.nix;
          hardware-scanning = import ./hardware/scanning.nix;
          hardware-storage = import ./hardware/storage.nix; # (default)
          hardware-truerng = import ./hardware/truerng.nix;
          hardware-monitor = import ./hardware/monitor.nix;
          hardware-hdd = import ./hardware/hdd.nix;
          hardware-i2c = import ./hardware/i2c.nix;
          hardware-usb = import ./hardware/usb.nix; # (default)
          # Laptop
          hardware-laptop = import ./hardware/laptop;
          hardware-laptop-power = import ./hardware/laptop/power.nix;
          # Workstation
          hardware-workstation = import ./hardware/workstation;
          hardware-workstation-power = import ./hardware/workstation/power.nix;

          # System
          # ------
          # Things in between the hardware and the user level
          system = import ./system;

          system-base = import ./system/base;
          system-base-editor-emacs = import ./system/base/editor/emacs.nix;
          system-base-editor-emacs_service = import ./system/base/editor/emacs_service.nix;
          system-base-hardware_information = import ./system/base/hardware_information.nix;
          system-base-tools-bpf = import ./system/base/tools/bpf.nix;
          system-base-vcs-clients-forgejo = import ./system/base/vcs/clients/forgejo.nix;
          system-base-vcs-clients-github = import ./system/base/vcs/clients/github.nix;
          system-base-vcs-clients-gitlab = import ./system/base/vcs/clients/gitlab.nix;
          system-base-vcs-jj = import ./system/base/vcs/jj.nix;
          system-base-vcs-mergiraf = import ./system/base/vcs/mergiraf.nix;
          system-base-watchdog = import ./system/base/watchdog.nix;

          system-boot-efi = import ./system/boot/efi.nix;
          system-boot-silent = import ./system/boot/silent.nix;
          system-boot-plymouth = import ./system/boot/plymouth.nix;

          system-kernel-rt = import ./system/kernel/rt.nix;

          system-security = import ./system/security;
          system-security-yubikey = import ./system/security/yubikey.nix;
          # Audit
          system-storage = import ./system/storage;

          system-input = import ./system/input;
          system-input-keyboard-dvorak = import ./system/input/keyboard/dvorak.nix;
          system-input-keyboard-intl = import ./system/input/keyboard/intl.nix;
          system-input-mouse = import ./system/input/mouse.nix;
          system-input-touchpad = import ./system/input/touchpad.nix;
          system-input-controllers = import ./system/input/controllers;
          system-input-racing_wheel = import ./system/input/racing_wheel.nix;
          system-input-leap = import ./system/input/leap.nix;

          system-cpu-corectrl = import ./system/cpu/corectrl.nix;
          system-cpu-scx = import ./system/cpu/scx.nix;
          system-memory-zramswap = import ./system/memory/zramswap.nix;
          system-memory-zswap = import ./system/memory/zswap.nix;

          # Networking
          system-networking = import ./system/networking;
          system-networking-connectivity = import ./system/networking/connectivity;
          system-networking-connectivity-dns = import ./system/networking/connectivity/dns;
          system-networking-connectivity-wireguard = import ./system/networking/connectivity/wireguard.nix;
          system-networking-connectivity-vpn-netbird-firewall = import ./system/networking/connectivity/vpn/netbird/firewall.nix;
          system-networking-connectivity-zerotier = import ./system/networking/connectivity/zerotier.nix;
          system-networking-firewall = import ./system/networking/firewall.nix;
          system-networking-i2pd = import ./system/networking/i2pd.nix;
          system-networking-yggdrasil = import ./system/networking/yggdrasil.nix;
          # Updates
          system-updates = import ./system/updates.nix;

          # Desktop
          # -------
          desktop = import ./desktop;
          desktop-gaming = import ./desktop/gaming;
          desktop-gaming-chess = import ./desktop/gaming/chess.nix;
          desktop-gaming-wine = import ./desktop/gaming/wine.nix;
          desktop-media = import ./desktop/media;
          desktop-media-music = import ./desktop/media/music;
          desktop-media-music-tagging = import ./desktop/media/music/tagging.nix;
          desktop-programming = import ./desktop/programming;
          desktop-programming-android = import ./desktop/programming/android.nix;
          desktop-programming-blood = import ./desktop/programming/blood.nix;
          desktop-programming-c = import ./desktop/programming/c.nix;
          desktop-programming-config = import ./desktop/programming/config;
          desktop-programming-cpp = import ./desktop/programming/cpp.nix;
          desktop-programming-fish = import ./desktop/programming/fish.nix;
          desktop-programming-go = import ./desktop/programming/go.nix;
          desktop-programming-haskell = import ./desktop/programming/haskell.nix;
          desktop-programming-python = import ./desktop/programming/python.nix;
          desktop-programming-rust = import ./desktop/programming/rust.nix;
          desktop-programming-zig = import ./desktop/programming/zig.nix;
          desktop-shell-graphical = import ./desktop/shell/graphical;
          desktop-shell-graphical-audio = import ./desktop/shell/graphical/audio.nix;
          desktop-shell-graphical-browser = import ./desktop/shell/graphical/browser;
          desktop-shell-graphical-browser-chromium = import ./desktop/shell/graphical/browser/chromium.nix;
          desktop-shell-graphical-browser-librewolf = import ./desktop/shell/graphical/browser/librewolf.nix;
          desktop-shell-graphical-browser-misc = import ./desktop/shell/graphical/browser/misc.nix;
          desktop-shell-graphical-cad = import ./desktop/shell/graphical/cad.nix;
          desktop-shell-graphical-documents = import ./desktop/shell/graphical/documents.nix;
          desktop-shell-graphical-env = import ./desktop/shell/graphical/env;
          desktop-shell-graphical-env-dux = import ./desktop/shell/graphical/env/dux.nix;
          desktop-shell-graphical-env-hyprland = import ./desktop/shell/graphical/env/hyprland.nix;
          desktop-shell-graphical-env-plasma = import ./desktop/shell/graphical/env/plasma.nix;
          desktop-shell-graphical-guitar = import ./desktop/shell/graphical/guitar.nix;
          desktop-shell-graphical-images = import ./desktop/shell/graphical/images.nix;
          desktop-shell-graphical-login = import ./desktop/shell/graphical/login;
          desktop-shell-graphical-login-plasma = import ./desktop/shell/graphical/login/plasma.nix;
          desktop-shell-graphical-office = import ./desktop/shell/graphical/office.nix;
          desktop-shell-graphical-video = import ./desktop/shell/graphical/video.nix;
          desktop-shell-terminal = import ./desktop/shell/terminal;
          desktop-shell-terminal-documents = import ./desktop/shell/terminal/documents.nix;
          desktop-shell-terminal-pay_respects = import ./desktop/shell/terminal/pay-respects.nix;
          desktop-sound = import ./desktop/sound.nix;

          # Workstation
          # -----------
          workstation = import ./workstation;
          workstation-virtualisation = import ./workstation/virtualisation;
          #workstation-shares = import ./workstation/shares;

          # Server
          # ------
          server-aria2 = import ./server/aria2.nix;
          server-crypto-certificate_authority = import ./server/crypto/certificate_authority.nix;
          server-crypto-certificate_renewal = import ./server/crypto/certificate_renewal.nix;
          server-database-postgres = import ./server/database/postgres.nix;
          server-email = import ./server/email;
          server-email-stalwart = import ./server/email/stalwart.nix;
          server-file_sharing-ipfs = import ./server/file_sharing/ipfs.nix;
          server-file_sharing-nfs = import ./server/file_sharing/nfs.nix;
          server-file_sharing-samba = import ./server/file_sharing/samba.nix;
          # TODO: Migrate to server-forgejo -> server-forge-forgejo + server-forge-forgejo-ssh-custom
          server-forgejo = import ./server/forge/forgejo/default.nix;
          server-forge-forgejo = import ./server/forge/forgejo/default.nix;
          server-forge-forgejo-ssh-custom = import ./server/forge/forgejo/ssh-custom.nix;
          server-forge-forgejo-ssh-system = import ./server/forge/forgejo/ssh-system.nix;
          server-grafana = import ./server/grafana.nix;
          server-media = import ./server/media;
          server-media-bazarr = import ./server/media/bazarr.nix;
          server-media-immich = import ./server/media/immich.nix;
          server-media-invidious = import ./server/media/invidious.nix;
          server-media-jellyfin = import ./server/media/jellyfin.nix;
          server-media-lidarr = import ./server/media/lidarr.nix;
          server-media-prowlarr = import ./server/media/prowlarr.nix;
          server-media-radarr = import ./server/media/radarr.nix;
          server-media-seerr = import ./server/media/seerr.nix;
          server-media-sonarr = import ./server/media/sonarr.nix;
          server-monero = import ./server/monero.nix;
          server-nix_serve = import ./server/nix-serve.nix;
          server-nix_ssh = import ./server/nix-ssh.nix;
          server-observability-exporters-node = import ./server/observability/exporters/node.nix;
          server-observability-exporters-ping = import ./server/observability/exporters/ping.nix;
          server-observability-prometheus = import ./server/observability/prometheus.nix;
          # TODO: Migrate to server-prometheus -> server-observability-prometheus
          server-prometheus = import ./server/observability/prometheus.nix;
          server-ollama = import ./server/ollama.nix;
          server-syncthing = import ./server/syncthing.nix;
          server-tor = import ./server/tor.nix;
          server-tor_relay = import ./server/tor_relay.nix;
          server-transmission = import ./server/transmission.nix;
          server-web = import ./server/web.nix;
        }; # ..outputs.nixosModules
    }; # ..outputs
}
