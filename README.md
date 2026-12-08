# Mango NixOS configuration

NixOS configuration for `mango`: Niri, a password-protected login screen,
desktop services, applications, and the essentials for networking and NVIDIA.

```text
flake.nix
flake.lock
mango/
  mango.nix                  # Foundation tools, machine, user, networking, NVIDIA, imports
  hardware.nix               # Existing disks and boot hardware; preserve this
modules/
  ai/opencode/opencode.nix
  desktop/niri/niri.nix       # Niri, greetd, Waybar, locking, desktop services
  desktop/niri/config.kdl     # Niri settings (live-reloaded)
  desktop/rofi/rofi.nix       # Rofi launcher with Wayland support
  apps/discord.nix            # Discord on Wayland (nixpkgs#596428 backport)
  apps/spotify.nix            # Spotify
  apps/steam.nix              # Steam and Gamescope
  apps/kitty/
    kitty.nix                # Install Kitty and link its configuration
    kitty.conf               # Editable terminal settings
  apps/fastfetch/
    fastfetch.nix            # Install Fastfetch and link its configuration
    config.jsonc             # Editable system-information display settings
  desktop/yazi/
    yazi.nix                 # Enable Yazi and link its configuration
    config/
      yazi.toml              # File manager settings
      theme.toml             # Colors and styling
      init.lua               # Plugin setup
      plugins/full-border.yazi/main.lua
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

Greetd runs the terminal-style tuigreet login screen on tty1, with `andres`
prefilled. Enter your user password to start Niri (no automatic login).
Kitty, Rofi, and Fuzzel are installed. In Niri, Super+Space opens Rofi,
Super+Q opens Kitty, Super+Alt+L locks the screen, Super+Shift+Q closes
the focused window, and Super+Shift+E quits back to the login screen.
Home Manager starts Waybar, Mako notifications, the polkit agent, and Swayidle.
Swayidle locks after 10 minutes of inactivity and before sleep.
Niri's NixOS module enables desktop portals, GNOME Keyring, polkit, and the
PAM support needed to unlock Swaylock. Xwayland Satellite supports X11 apps.
Swaybg is installed, but no wallpaper is configured. No sound setup is
configured here yet.
Use Ctrl+Alt+F2 to reach another console when needed.
For networking, use `nmcli`; `nmcli --ask device wifi connect "SSID"` can
connect to Wi-Fi without putting a password in shell history.

Existing personal files, application data, credentials, and unmanaged
`~/.config` settings have NOT been deleted. If an unmanaged file conflicts
with a Home Manager-managed file, Home Manager backs it up with the `.backup`
extension on activation. If that backup name already exists, preserve it
under another name first; do not overwrite it.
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
rebuild when changing the Nix module. `modules/desktop/niri/niri.nix` enables Niri.
Home Manager links `~/.config/niri/config.kdl` to the repository file, so edits
to `config.kdl` are live-reloaded without rebuilding.

### Kitty, Yazi, and Fastfetch configuration

These applications have their own modules rather than package declarations
in `mango/mango.nix`. Home Manager creates links from your home configuration
to editable files beside each module:

| Home configuration | Repository source |
| --- | --- |
| `~/.config/kitty/kitty.conf` | `modules/apps/kitty/kitty.conf` |
| `~/.config/fastfetch/config.jsonc` | `modules/apps/fastfetch/config.jsonc` |
| `~/.config/yazi/yazi.toml` | `modules/desktop/yazi/config/yazi.toml` |
| `~/.config/yazi/theme.toml` | `modules/desktop/yazi/config/theme.toml` |
| `~/.config/yazi/init.lua` | `modules/desktop/yazi/config/init.lua` |
| `~/.config/yazi/plugins/full-border.yazi` | `modules/desktop/yazi/config/plugins/full-border.yazi` |

The existing Yazi settings and full-border plugin were copied into the
repository. Kitty starts with its defaults; Fastfetch has an editable list
of common information modules. On the first activation, conflicting unmanaged
files are preserved with the `.backup` extension.

After rebuilding once to create the links, configuration edits do not need a
rebuild: reload Kitty with Ctrl+Shift+F5, restart Yazi, or run Fastfetch again.
Changes to the `.nix` modules or the list of linked files still need a rebuild.

## NixOS and Home Manager

`flake.nix` selects `mango/mango.nix` and enables the Home Manager integration.
`mango/mango.nix` imports each feature by its explicit `.nix` path. All of these
settings are merged into one system configuration.

Inside `modules/desktop/niri/niri.nix`:

- The outer block configures NixOS: enabling Niri and the greetd login service.
- `home-manager.users.andres` configures your user: Waybar, notifications,
  locking, the permission agent, and the Niri configuration link.
- Each function requests its own arguments. The outer `config` is the NixOS
  configuration; the inner `config` is your Home Manager configuration.
  Request `pkgs` in the function where you use packages.

Home Manager is applied through the NixOS rebuild; a separate
`home-manager switch` is not needed for this setup.

## Login and desktop startup

The startup flow is:

```text
Boot → greetd → tuigreet (andres prefilled) → password authentication
     → niri-session → Niri and graphical-session.target → desktop services
```

`greeter` in `services.greetd.settings.default_session.user` runs the login
interface, not your desktop. Tuigreet's `--user andres` prefills your username;
it does not bypass password authentication.

### Waybar

Waybar is managed by your user systemd instance:

```nix
programs.waybar = {
  enable = true;
  systemd.enable = true;
  systemd.targets = [ "graphical-session.target" ];
};
```

`enable` installs Waybar, `systemd.enable` creates its service, and the target
connects its startup and lifetime to the graphical session.

An earlier configuration used `niri-session.target`, which does not exist in
the installed Niri version. Waybar was installed but never automatically
started. `graphical-session.target` is the target this version actually uses.
Do not also add `spawn-at-startup "waybar"` to `config.kdl`; that would create
a second startup mechanism and can launch duplicate bars.

To diagnose or start Waybar in an existing graphical session:

```sh
systemctl --user status waybar.service --no-pager
journalctl --user -b -u waybar.service --no-pager -n 50
systemctl --user start waybar.service
```

A manual start only affects the current session. Rebuild the corrected Nix
configuration to make automatic startup persistent.

## Build up from here

`mango/mango.nix` holds the machine's foundation, including Nix settings,
networking, editors, and essential tools. These settings and the imported
modules are combined into one system build, not installed in separate stages.

Simple application modules live directly in `modules/apps/`. Apps with
supporting configuration files or assets can have their own folder, like
Firefox. Add a feature module and list its full path in `mango/mango.nix`:

```nix
{
  imports = [
    ../modules/apps/discord.nix
    ../modules/apps/spotify.nix
    ../modules/apps/steam.nix
  ];
}
```

Paths are relative to the file containing them. For a simple app, create
`modules/apps/<app>.nix`; for an app with supporting files, create
`modules/apps/<app>/<app>.nix`. Add the corresponding path to the imports in
`mango/mango.nix`. Remove its entry to stop including that module. No directory
is scanned automatically, and there are no implicit `default.nix` imports.
For new files, first make them visible to the Git-backed flake:

```sh
git add --intent-to-add mango modules
nix flake check --no-update-lock-file
sudo nixos-rebuild boot --flake /home/andres/.dotfiles#mango
```

Reboot to use the new configuration. For reviewed changes that should apply
immediately, `nixos-rebuild switch` is also available, but can affect running
services.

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
