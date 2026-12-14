# Machine-specific settings. Change a value here, then rebuild:
#   sudo nixos-rebuild switch --flake ~/nixos-config#nixos
#
# Each name is exported to every session - login shells, Hyprland, anything
# launched from it (nvim, Claude Code) - via home.sessionVariables. A running
# program keeps the old value until restarted; a new value needs a re-login to
# reach Hyprland itself.
#
# The Claude Code dotfiles (CLAUDE.md, skills/session-notes) also get these
# values written in at build time, since Claude's Write tool does not expand
# $VARS and skill permission patterns must be literal paths.
{ home }:
{
  # Default vault for obsidian.nvim and the <leader>ov / <leader>oh panel.
  HOME_VAULT = "${home}/vaults/root-engine";

  # A second vault for work notes. Placeholder path: set your own.
  TIBERIUS_VAULT = "${home}/vaults/dummy";

  # The rhythm note app and the tmux radar are checked out wherever this machine
  # keeps them: the "checkout" key of ~/.config/rhythm/config.json and
  # ~/.config/tmux-radar/config.json says where (default ~/tools/<repo>). The
  # launchers read it at run time, so moving a checkout needs no rebuild.

  FORGEJO_URL = "https://code.grail.tiberius.com";
}
