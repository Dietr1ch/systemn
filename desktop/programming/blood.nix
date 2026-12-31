{ pkgs, ... }:

{
  environment = {
    systemPackages = [
      # Not in nixpkgs yet, so the package lives alongside the module.
      (pkgs.callPackage ./blood/package.nix { })
    ]; # ..environment.systemPackages
  }; # ..environment
}
