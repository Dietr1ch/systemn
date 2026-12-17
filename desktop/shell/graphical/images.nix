{ pkgs, ... }:

{
  environment = {
    systemPackages = with pkgs; [
      gimp
      inkscape
      kdePackages.gwenview
      krita

      # ArtCraft
      effectcraft # Motion graphics and visual effects. (After Effects)
      filmcraft # Video editing, color and sound. (Premiere Pro)
      lightcraft # Photo library and raw development. (Lightroom)
      photocraft # Image editor with layered PSD/PSB support. (Photoshop)
      vectorcraft # Vector illustration. (Illustrator)

      ffmpeg
      ghostscript
      imagemagick
    ];
  };
}
