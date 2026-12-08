# Minimal mango configuration

A fresh starting point: Niri and OpenCode, plus the essentials needed to boot,
log in, use networking, edit this Git-backed flake, and drive the NVIDIA GPU.

```text
flake.nix
flake.lock
mango/
  default.nix                # Machine, user, networking, NVIDIA, imports
  hardware.nix               # Existing disks and boot hardware; preserve this
modules/
  base/default.nix            # Alacritty, Git, Neovim, CLI essentials, Nix and networking
  ai/opencode.nix
  desktop/niri/
    default.nix              # Enable Niri and manage its configuration
    config.kdl               # Minimal Niri settings
  desktop/rofi/default.nix    # Rofi launcher with Wayland support
  apps/default.nix            # Explicit list of application modules
  apps/discord/default.nix    # Discord on Wayland (nixpkgs#596428 backport)
  apps/spotify/default.nix    # Spotify
```

## Apply safely

This repository does not apply itself. Save your work, then run:

```sh
cd ~/.dotfiles
nix flake check --no-update-lock-file
sudo nixos-rebuild boot --flake /home/andres/.dotfiles#mango
```

Reboot when ready. `boot` prepares the next boot without tearing down your
current graphical session.

There is no graphical login manager. Log in as `andres` at the console.
Run `opencode` there to continue working, or `niri-session` to start Niri.
Alacritty and Rofi (with Wayland support) are installed. In Niri, Super+Space
opens the application launcher, Super+Q opens Alacritty, Super+Shift+Q closes
the focused window, and Super+Shift+E quits.
No bar, wallpaper utility, browser, or sound setup is installed yet.
Use Ctrl+Alt+F2 to reach another console when needed.
For networking, use `nmcli`; `nmcli --ask device wifi connect "SSID"` can
connect to Wi-Fi without putting a password in shell history.

Existing personal files, application data, credentials, and unmanaged
`~/.config` settings have NOT been deleted. The existing unmanaged
`~/.config/niri/config.kdl` will be moved to `config.kdl.backup` by Home Manager
on activation, and replaced with a managed link to the repository configuration.
If that backup name already exists at activation time, preserve it under another
name first; do not overwrite it.
Home Manager will remove its old managed configuration links on activation.
Packages installed separately outside this configuration are not removed.

## Working from dotfiles

There is NO symlink between `/etc/nixos` and `.dotfiles`. The flake flag selects
the configuration directly: `--flake /home/andres/.dotfiles#mango` uses the
repository, NOT `/etc/nixos/configuration.nix`. Keep all everyday changes in
`.dotfiles`, where Git can track them. The files in `/etc/nixos` are just a
separate minimal baseline, not automatically synchronized with the repository.
Do not use a plain `nixos-rebuild` when you intend to apply your flake.
Only rebuild reviewed code: the repository controls the system when you run a
privileged rebuild.

Niri settings live in `modules/desktop/niri/config.kdl`. Edit that source,
validate with `niri validate --config modules/desktop/niri/config.kdl`, and
rebuild. Importing `modules/desktop/niri` loads its `default.nix`.
Home Manager places the built configuration at `~/.config/niri/config.kdl`.

## Build up from here

Add a feature module, import it from `mango/default.nix`, and rebuild.
Keep everyday applications in `modules/apps/<app>/default.nix` (for example,
`modules/apps/discord/default.nix`). The machine imports `../modules/apps`,
which loads `modules/apps/default.nix`. That file explicitly imports each app:

```nix
{
  imports = [
    ./discord
    ./spotify
  ];
}
```

Paths are relative to the file containing them. Each app directory loads its
own `default.nix`. To add another app, create its module and add `./<app>` to
this list. Remove its entry to stop including that module. Creating a folder
alone does not enable an app, and no directory is scanned automatically.
For new files, first make them visible to the Git-backed flake:

```sh
git add --intent-to-add modules
sudo nixos-rebuild switch --flake /home/andres/.dotfiles#mango
```

Compatibility versions and disk identifiers were preserved. Each successful
`nixos-rebuild boot` or `switch` creates a system generation automatically.
The boot menu displays up to five generations. Daily automatic garbage collection
keeps the latest five generations of each profile (including the system) and
removes unreferenced store paths. After a rollback, generations newer than the
selected generation are also preserved.

## Backup before reset

The complete repository, including Git history and uncommitted changes, was
archived at:

```text
~/.local/state/dotfiles-backups/20261207-185102-before-minimal-niri/dotfiles.tar.gz
```

The existing system is unchanged until you activate/reboot. If the new setup
fails, choose a previous NixOS generation in the boot menu.

An additional snapshot of the repository, old `/etc/nixos`, and original
Niri configuration was already created earlier at:

```text
~/.local/state/dotfiles-backups/20261207-190043-before-single-source/
```

Those earlier snapshots have not been deleted. The `scripts/` directory has
been removed; rebuilds do not run any `/etc/nixos` cleanup script.
