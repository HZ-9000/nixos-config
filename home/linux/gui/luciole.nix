# Luciole — Noctalia's native Wayland file manager. Replaces Thunar; nemo
# (./nemo.nix) stays installed as a fallback.
#
# Colours are not set here: noctalia's built-in `luciole` template writes
# ~/.config/luciole/colors.toml from the active flake theme (see
# ./noctalia/config/config.toml), and `color_scheme = "auto"` follows it live.
#
# Luciole also serves the FileChooser portal (Open/Save dialogs); that half is
# wired up in modules/nixos/desktop/xdg.nix, which needs the system-level
# `xdg.portal` options. services.gvfs (Trash, sftp://, smb://) is enabled in
# modules/nixos/desktop/services.nix.
{
  inputs,
  ...
}:
{
  imports = [
    inputs.luciole.homeModules.default
  ];

  programs.luciole = {
    enable = true;

    # config.toml is the declarative base; runtime tweaks from Luciole's own
    # settings menu land in settings.toml and win until reset there. Validated
    # at build time.
    settings = {
      schema_version = 1;

      browser = {
        color_scheme = "auto";
        # Matches the translucency of ghostty and vicinae.
        background_opacity = 0.85;

        view_mode = "list";
        show_hidden = true;
        show_preview = true;
        directories_first = true;
        sort_by = "name";

        # Unset terminal_command so Luciole falls through to xdg-terminal-exec,
        # which modules/nixos/desktop/xdg.nix points at ghostty.
      };
    };
  };
}
