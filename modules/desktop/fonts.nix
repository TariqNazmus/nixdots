{ pkgs, ... }:
{
  # Consolidated system fonts
  # Fonts used in your custom wezterm.lua

  fonts = {
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      nerd-fonts.fira-code
      nerd-fonts.symbols-only
      nerd-fonts.im-writing
      nerd-fonts.blex-mono
      maple-mono.NF
      fira-code
      terminus_font
      font-awesome
      material-icons
      noto-fonts
      noto-fonts-color-emoji
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-monochrome-emoji
    ];
    fontconfig.defaultFonts.monospace = [
      "JetBrainsMono Nerd Font"
      "Symbols Nerd Font Mono"
    ];
  };
}
