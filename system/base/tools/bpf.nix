{ pkgs, ... }:

{
  environment = {
    systemPackages = with pkgs; [
      bpftrace
      bpftools
    ]; # ..environment.systemPackages
  }; # ..environment
}
