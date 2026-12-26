{ lib, ... }:

{
  boot = {
    kernelParams = [
      # "copytoram"  # I'm not sure it really benefits performance
    ];

    loader = {
      timeout = lib.mkDefault 5;
    };

    # https://wiki.nixos.org/wiki/NixOS_Hardening
    blacklistedKernelModules = [
      # Obscure network protocols
      "ax25"
      "netrom"
      "rose"

      # Old or rare or insufficiently audited filesystems
      "adfs"
      "affs"
      "bfs"
      "befs"
      "cramfs"
      "efs"
      "erofs"
      "exofs"
      "freevxfs"
      # "f2fs"
      "hfs"
      "hpfs"
      "jfs"
      "minix"
      "nilfs2"
      # "ntfs"
      "omfs"
      "qnx4"
      "qnx6"
      "sysv"
      "ufs"
    ];
  };
}
