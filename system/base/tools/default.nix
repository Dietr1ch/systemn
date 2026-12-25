{ pkgs, lib, ... }:

{
  programs = {
    # https://search.nixos.org/options?channel=unstable&query=programs.less
    less = {
      enable = true;

      envVariables = {
        # -X --no-init:             Avoids clearing the screen
        # -q --quiet
        # -R --RAW-CONTROL-CHARS:   Keeps colours
        # -F --quit-if-one-screen:  Simply quits printing output if it fits
        #    --mouse
        "LESS" = "-XqRF --mouse";
      };
    };

    # https://search.nixos.org/options?channel=unstable&query=programs.skim
    skim = {
      enable = true;
    };
  };

  environment = {
    systemPackages =
      with pkgs;
      [
        git

        bat
        eza
        fish
        gnumake
        helix
        jq
        just
        starship
        yazi
        zellij

        killall

        file
        fd
        ripgrep
        tree
        tokei

        # Disk (Also in ://system/storage/default.nix)
        dua
        duf
        ncdu

        parallel

        # Hashing
        b3sum
        rblake3sum

        # Performance
        perf
        pprof
        # BROKEN: perf_data_converter

        # Crisis tools
        # https://www.brendangregg.com/blog/2024-03-24/linux-crisis-tools.html
        procps
        util-linux
        sysstat
        iproute2
        numactl
        tcpdump
        perf
        # bpftrace
        trace-cmd
        nicstat
        ethtool
        tiptop

        msr-tools
        # More
        ptcpdump
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isx86_64 [ cpuid ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isAarch64 [ ];
  };
}
