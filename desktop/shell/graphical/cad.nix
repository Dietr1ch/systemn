{ pkgs, ... }:

{
  environment = {
    systemPackages = with pkgs; [
      openscad
      openscad-lsp

      # ArtCraft
      cadcraft # 2D drafting app for DXF and DWG drawings
      solidcraft # Rust-native parametric 3D CAD app
    ];
  };
}
