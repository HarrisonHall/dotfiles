# Terminal configuration (core)

{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # Most core tools are located in the mise config.
    # Tools here are either not installable via mise, or so fundamental it is
    # worth having them in both places.
    
    # Shell
    fish  # Friendly Interactive Shell

    # Core tools
    git  # Required to bootstrap prior to using mise

    # Core utilities
    colordiff  # Diff- with color!
    gnupg  # PGP/GPG signing
    p7zip  # 7z
    xdg-utils  # Application opening/desktop integration

    # Additional tools
    kbd  # Keyboard & virtual terminal utils

    # taskwarrior3  # Tasks
  ];
}
