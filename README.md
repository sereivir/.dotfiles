# Andres's NixOS configuration

NixOS + Home Manager for **mango**, organized by feature, following
[champiw's dotfiles layout](https://github.com/champiw/.dotfiles).
Only the organization is inspired by that repository: the actual hardware,
packages, Hyprland settings, and Noctalia settings remain Andres's.

## Folder map

```text
.
├── flake.nix                 # Inputs and machine definitions
├── flake.lock                # Exact dependency versions
├── hosts/
│   └── mango/
│       ├── default.nix       # Features this PC imports; machine/user identity
│       └── hardware.nix      # Generated disk and hardware settings
└── modules/
    ├── base/                 # Common locale, user, Nix, user directories
    ├── hardware/             # NVIDIA graphics and PipeWire audio
    ├── network/              # NetworkManager and its tray applet
    ├── desktop/              # Hyprland, Noctalia, login, fonts
    │   ├── hyprland.nix
    │   ├── hyprland/hyprland.lua
    │   ├── noctalia.nix
    │   └── noctalia/settings.toml
    ├── programs/             # One feature/application per Nix file
    └── ai/                   # OpenCode package
```

There is no `modules/services/` yet because this PC has no standalone
server/self-hosting features to put there. Add it when needed.

### How this organization works

`flake.nix` selects `hosts/mango/default.nix`. That file imports only the
features this machine needs. Importing a directory loads its `default.nix`.

Each feature file is a **NixOS module**. It may configure the system directly
and also configure the user through `home-manager.users.andres`. For example,
`programs/file-explorer.nix` installs Nautilus for Andres and enables GVFS
for working Trash support. This keeps both halves of the feature together,
rather than separating them into system and home folders.

Small application-only modules just install the existing package; they do
not invent new application settings.

Machine-specific settings (hostname, boot loader, disks, time zone, user
identity, compatibility versions) belong in `hosts/mango/`. These feature
modules currently target the existing user `andres`; reusing them for a
different username would require adapting that name.

## Common edits

| What you want to change | File |
| --- | --- |
| Which features this PC uses | `hosts/mango/default.nix` |
| NVIDIA driver settings | `modules/hardware/nvidia-gpu.nix` |
| Audio settings | `modules/hardware/pipewire.nix` |
| Keyboard shortcuts, monitors, appearance | `modules/desktop/hyprland/hyprland.lua` |
| Noctalia's saved base settings | `modules/desktop/noctalia/settings.toml` |
| Steam settings | `modules/programs/steam.nix` |
| Discord updater workaround | `modules/programs/discord.nix` |
| Neovim, Obsidian, Firefox, etc. | Their files in `modules/programs/` |
| Binary caches and Nix options | `modules/base/nix.nix` |

To add an application, create its module in `modules/programs/`, then import
it from `hosts/mango/default.nix`. Keeping it in a file alone does not enable
it: the import is what activates the feature.

## Check and apply

Use this repository explicitly: `/etc/nixos` is a separate copy and has not
been overwritten.

```sh
cd ~/.dotfiles
# Make any newly created files visible to the Git-backed flake.
git add --intent-to-add hosts modules
nix flake check --no-update-lock-file
nix build .#nixosConfigurations.mango.config.system.build.toplevel --no-link
sudo nixos-rebuild switch --flake /home/andres/.dotfiles#mango
```

The check and build do not activate anything. `switch` updates the running
system and boot default, including Home Manager. Save work first.
Do not change `system.stateVersion` or `home.stateVersion` just to update
packages: those are compatibility settings.

To roll back the most recent system activation:

```sh
sudo nixos-rebuild switch --rollback
```

## Hyprland

Edit `modules/desktop/hyprland/hyprland.lua`, then rebuild. Home Manager
installs a read-only symlink at `~/.config/hypr/hyprland.lua`.
The original Lua config was copied, then the unused sample `epic-mouse-v1`
device rule was removed during cleanup.

The earlier `hyprland.lua.backup` was preserved as
`~/.config/hypr/hyprland.lua.backup-before-dotfiles-20261206-212213`.
Home Manager can use the `.backup` name during first activation. If a
future activation reports a backup collision, preserve that backup under
another name rather than deleting it.

## Generation retention

The systemd-boot menu shows at most **3 NixOS generations**. Daily automatic
garbage collection deletes profile generations older than **10 days** and
collects unreferenced store files. Missed cleanup runs are caught up after boot.
These limits are independent: this does not guarantee three generations remain
available if older generations exceed ten days. Active/current generations and
other GC roots can retain store files.

## Login screen

`modules/desktop/login.nix` uses greetd with **tuigreet**, a text-only login
prompt with a clock and a remembered username. Authentication still requires
your password, then starts Hyprland through UWSM. This replaces ReGreet and
does not change Noctalia's in-session lock screen.

To apply without disrupting the current desktop session:

```sh
sudo nixos-rebuild boot --flake /home/andres/.dotfiles#mango
```

Reboot when ready to see the new login. If login fails, use Ctrl+Alt+F2 to
sign in on another console, or select the previous NixOS generation at boot.

## Noctalia

This configuration keeps your installed Noctalia 5.6, not the different
Noctalia setup used in champiw's repository.
It reads base TOML from `~/.config/noctalia/` and applies writable GUI
overrides from `~/.local/state/noctalia/settings.toml`.

To save new GUI choices into this repository:

```sh
cd ~/.dotfiles
noctalia config export merged --credentials omit > modules/desktop/noctalia/settings.toml
noctalia config validate modules/desktop/noctalia
git diff -- modules/desktop/noctalia/settings.toml
```

Then rebuild and back up with Git. GUI overrides take precedence over base
settings, and GUI changes are not automatically committed.
Do not delete the state directory to resolve overrides: it contains
unrelated runtime data too.

The repository contains a credential-filtered export, not notification
history, usage data, or the entire state folder. Still review before sharing:
credential filtering is not a general secret scanner.

## GitHub backup

The remote remains `git@github.com:sereivir/.dotfiles.git`.

```sh
cd ~/.dotfiles
git status
git diff HEAD
# Explicitly stage the new layout and remove the old root files from Git.
git add -A
git diff --cached --stat
git commit -m "Organize dotfiles by host and feature"
git push origin main
```

Review before publishing; do not add SSH keys, tokens, or all of `~/.config`
or `~/.local/state`. The first commit includes your pre-existing GVFS,
Neovim, and Obsidian changes, which were preserved.

## Backups and activation

Original files before the first reorganization:
`~/.local/state/dotfiles-backups/20261206-212213/`

Full repository snapshot before adopting this feature-based layout:
`~/.local/state/dotfiles-backups/20261206-213823-before-champiw-layout/`

No commit or push has been made by the assistant. Activation requires your
interactive sudo password.

Validation after reorganizing: flake checks, a full system build, Noctalia
validation, matching package sets and compatibility versions, and byte-for-byte
comparison of both desktop configuration files against the snapshot all passed.

## Cleanup review

- Removed the duplicate Home Manager Git declaration; Git remains installed
  system-wide.
- Removed an empty user package list and empty directories from the old layout.
- Removed the sample Hyprland `epic-mouse-v1` device rule, which did not match
  any connected device.
- Kept Dunst and Hyprlauncher pending a usage decision. They are not explicitly
  started or bound by this Hyprland config; the launcher shortcut uses Fuzzel.
- Kept Hyprpaper and nm-applet because the current session starts both.
- Kept all imported feature modules, compatibility versions, the lockfile,
  hardware configuration, and external backups.
