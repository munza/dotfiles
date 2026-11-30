# dotfiles

My Nix configuration for **macOS** — nix-darwin and home-manager from a single flake, set up so anyone can fork it and make it their own. The same flake also runs my [NixOS home server](#home-server-nixos).

**[munza.github.io/dotfiles](https://munza.github.io/dotfiles)** — the short version, with every command ready to copy.

Built with [blueprint](https://github.com/numtide/blueprint) for auto-discovery of hosts and modules, [nix-darwin](https://github.com/nix-darwin/nix-darwin) for the system, [home-manager](https://github.com/nix-community/home-manager) for user-level config, [nix-homebrew](https://github.com/zhaofengli/nix-homebrew) for GUI apps, and [nh](https://github.com/nix-community/nh) for rebuilds with a package diff. The server is installed over SSH with [nixos-anywhere](https://github.com/nix-community/nixos-anywhere), its disk laid out by [disko](https://github.com/nix-community/disko).

## Structure

```
.
├── flake.nix                  # Inputs & blueprint entry point
├── formatter.nix              # treefmt (nixfmt, deadnix, statix, shfmt, shellcheck)
├── devshell.nix               # gitleaks + formatter; turns on the pre-commit hook
├── .githooks/pre-commit       # blocks commits containing credentials
├── .github/workflows/         # CI: leak scan + nix flake check
├── lib/
│   └── default.nix            # flake.lib.mkModule — modules with use / merge / override
├── checks/                    # tests for lib and the secrets modules
├── config/                    # editable files every host links: Neovim, OpenCode, AGENTS.md, skills
├── modules/
│   ├── common/
│   │   ├── user.nix           # dotfiles.user — name and email, shared by both sides
│   │   └── home.nix           # home-manager for the host's user, shared by darwin and NixOS
│   ├── darwin/
│   │   ├── default.nix        # entry point a host imports
│   │   ├── nix.nix            # flakes, garbage collection, store optimisation
│   │   ├── homebrew/          # Homebrew via nix-homebrew; undeclared apps left alone; tap/ for formulae it lacks
│   │   └── system.nix         # Touch ID for sudo, firewall, no guest login
│   ├── nixos/default.nix      # entry point a NixOS host imports: /home, zsh as login shell
│   └── home/                  # one module per tool, shared across hosts
│       ├── zsh.nix  git.nix  gh.nix  glab.nix  starship.nix  fzf.nix  zoxide.nix  eza.nix
│       ├── direnv.nix  nix-index.nix  nh.nix  fonts.nix  bat.nix  ripgrep.nix  tealdeer.nix
│       ├── ghostty.nix  zed.nix  neovim.nix  aerospace.nix  herdr.nix  colima.nix
│       ├── yazi.nix  lazygit.nix  btop.nix  clamav.nix  tree.nix  tinycast.nix
│       ├── atuin.nix  jujutsu.nix  ssh.nix
│       ├── pi.nix  opencode.nix  claude-code.nix   # AI coding agents
│       ├── agents.nix         # agent rules and skills, refreshed on every switch
│       ├── secrets-env.nix    # secrets for one Mac — a local env file
│       ├── secrets-sops.nix   # secrets shared by several Macs — sops in the repo
│       ├── casks.nix          # dotfiles.casks — Homebrew casks a module needs
│       └── config-links.nix   # links config/ files into ~/.config, the host's over the shared
└── hosts/
    ├── example/               # copy this to make your own host
    │   ├── darwin-configuration.nix
    │   ├── users/example.nix
    │   └── config/            # its own editable files, over the shared ones: ghostty, nvim
    ├── macmini/               # my Mac Mini (aarch64-darwin)
    │   ├── darwin-configuration.nix
    │   ├── system/            # packages, Homebrew apps, macOS preferences, hotkeys
    │   ├── users/munza/       # home-manager config, one file per tool; homelab.nix reaches the server
    │   └── config/            # its own editable files: TinyCast's settings
    └── homelab/               # my home server, a Minisforum UM790 Pro (x86_64-linux, NixOS)
        ├── configuration.nix  # boot, Wi-Fi, key-only SSH, the user, Nix
        ├── hardware.nix       # from nixos-generate-config, without file systems
        ├── disko.nix          # the NVMe: EFI + ext4, created by the install
        └── users/munza.nix    # home-manager: the shell and CLI tools, for working over SSH
```

## What You Get

On by default — turn one off with `dotfiles.<name>.enable = false`:

- **zsh** — suggestions, highlighting, shared history, history search on ↑/↓
- **git** — your name and email, common settings and aliases, delta for diffs
- **gh** — GitHub CLI and git credential helper, with gh-dash
- **glab** — GitLab CLI
- **starship** — a two-line prompt with Nerd Font icons; or, with `dotfiles.starship.defaults = false`, from an editable `config/starship.toml`
- **fzf, zoxide, eza** — fuzzy finding, jumping to directories, a better `ls` (`ll`)
- **bat, ripgrep, tealdeer** — `cat` with highlighting that follows light and dark mode, `rg` that searches hidden files but not `.git`, `tldr` pages kept up to date
- **direnv** — per-project environments, cached with nix-direnv
- **nix-index** — tells you which package has a missing command; `, <command>` runs it without installing
- **nh** — rebuild with a package diff and a confirm
- **fonts** — Maple Mono and JetBrains Mono Nerd Fonts, for the terminal and editor to pick from
- **secrets.env** — loads `~/.config/secrets.env` into every shell

Opt in with `dotfiles.<name>.enable = true`:

- **ghostty**, **zed**, **neovim** — terminal and editors
- **aerospace** — tiling window manager
- **herdr** — terminal session manager
- **colima** — Docker in a lightweight VM, with `docker`, `docker compose` and `docker buildx`
- **yazi**, **lazygit**, **btop** — file manager, git TUI, resource monitor
- **tree** — directory listings; `tree` shows dotfiles and skips `.git`
- **atuin** — searchable shell history on Ctrl-R, with optional encrypted sync between Macs
- **jujutsu** — `jj`, a Git-compatible VCS with no staging area and undo for everything
- **ssh** — `~/.ssh/config` from Nix, keys added to the agent with passphrases in the keychain
- **clamav** — on-demand virus scans (`clam-update`, `clam-scan`)
- **tinycast** — links Tinycast's settings file from the host's `config/`

AI coding agents, also opt in:

- **pi** — the Pi coding agent; settings merged into its writable `settings.json`, packages installed on change
- **opencode** — the OpenCode coding agent, with every file in `config/opencode/` linked into `~/.config/opencode`
- **claude-code** — Claude Code, with its own `settings.json` left writable
- **agents** — rules and skills for pi and Claude Code: links `config/AGENTS.md` as their global rules and `config/skills/` as skills, and installs `dotfiles.agents.skills`, refreshed from their repos on every switch

On the system side: Nix with flakes and garbage collection, Homebrew installed for you, and Touch ID for `sudo` (inside tmux and herdr too), firewall on, no guest login.

## Quick Start

On a Mac with Apple silicon:

1. **Install the command line tools** — Homebrew and Neovim's parsers need a compiler:

   ```sh
   xcode-select --install
   ```

2. **Install Nix:**

   ```sh
   sh <(curl -L https://nixos.org/nix/install)
   ```

3. **Clone your fork** into `~/.dotfiles` — `nh` and the editable config files expect it there:

   ```sh
   git clone https://github.com/<you>/dotfiles.git ~/.dotfiles
   cd ~/.dotfiles
   ```

4. **Copy the example host** — named after your Mac, with a user file named after your login:

   ```sh
   cp -r hosts/example "hosts/$(scutil --get LocalHostName)"
   mv "hosts/$(scutil --get LocalHostName)/users/example.nix" \
      "hosts/$(scutil --get LocalHostName)/users/$(whoami).nix"
   ```

5. **Customise** — your name and email in `hosts/<mac-name>/darwin-configuration.nix`, and the apps you want in `hosts/<mac-name>/users/<login>.nix`.

6. **Track the new host** — flakes only see files git knows about:

   ```sh
   git add hosts
   ```

7. **Move the installer's shell files aside** — the Nix installer adds a few lines to these, and nix-darwin takes them over but won't overwrite changes it didn't make:

   ```sh
   sudo mv /etc/zshrc /etc/zshrc.before-nix-darwin
   sudo mv /etc/bashrc /etc/bashrc.before-nix-darwin
   ```

8. **Build & switch** — the first time, before nix-darwin is installed:

   ```sh
   sudo nix --extra-experimental-features 'nix-command flakes' \
     run --inputs-from . 'nix-darwin#darwin-rebuild' -- \
     switch --flake ".#$(scutil --get LocalHostName)"
   ```

Then open a new terminal. Files already in the way, like an old `~/.zshrc`, go to the Trash rather than being overwritten.

`hosts/macmini` is my own Mac — delete it in your fork, or keep it around as a fuller example.

## Daily Use

```sh
nh darwin switch --ask            # build, show the package diff, switch on yes
nh darwin switch --update --ask   # same, after updating flake inputs
nh search <term>                  # find a package
nh clean all --keep-since 30d     # delete old generations
sudo darwin-rebuild --rollback    # back to the previous generation
```

All of these work from any directory. In zsh, quote anything with a `#` in it (`'.#my-mac'`) — `#` is a glob character there.

## Home Server (NixOS)

[`hosts/homelab`](hosts/homelab) is a NixOS machine managed from the Mac: installed once over SSH, then updated with one command. It builds its own system, so the Mac needs no Linux builder.

**Install** (wipes the disk named in `disko.nix`):

1. Boot the [NixOS minimal ISO](https://nixos.org/download/) from a USB stick. On a Mac, write it with `sudo dd if=<iso> of=/dev/rdiskN bs=4M status=progress`, with the stick's disk from `diskutil list external`.
2. On the machine: join Wi-Fi with `nmcli device wifi connect <ssid> --ask`, set a temporary password with `sudo passwd root`, and note its address with `ip -br a`.
3. From the Mac: `ssh-copy-id root@<ip>`, then look at the hardware with `ssh root@<ip> nixos-generate-config --show-hardware-config --no-filesystems` and `lsblk`, and update `hardware.nix` and `disko.nix` to match.
4. Copy the installer's Wi-Fi profile, so the installed system can connect, without putting the password in the repo:

   ```sh
   mkdir -p /tmp/extra/etc/NetworkManager/system-connections
   ssh root@<ip> 'cat /etc/NetworkManager/system-connections/*.nmconnection' \
     > /tmp/extra/etc/NetworkManager/system-connections/wifi.nmconnection
   chmod 600 /tmp/extra/etc/NetworkManager/system-connections/wifi.nmconnection
   ```

5. Install, then remove the USB stick while it reboots, and delete `/tmp/extra`:

   ```sh
   nix run github:nix-community/nixos-anywhere -- --flake .#homelab \
     --target-host root@<ip> --build-on remote --extra-files /tmp/extra
   ```

   Files from `--extra-files` arrive owned by root; `--chown` isn't needed, and currently cuts long paths short.

6. Logins are by SSH key, so no account has a password. Set one for the console, in case the network ever breaks: boot the USB stick once more and run `sudo mount /dev/nvme0n1p2 /mnt && sudo nixos-enter --root /mnt -c 'passwd munza'` on the machine's keyboard.

**Update**, from the Mac:

```sh
homelab-switch    # build on the server, show the package diff, switch on yes
ssh homelab       # log in
```

`homelab-switch` is `nh os switch` with `--target-host` and `--build-host` set to the server; both it and the `homelab` SSH entry are in [`hosts/macmini/users/munza/homelab.nix`](hosts/macmini/users/munza/homelab.nix). The entry uses the server's [Tailscale](https://tailscale.com) name, so both work away from home; after the install, join it once with `ssh munza@<ip> sudo tailscale up`, and turn off its key expiry in the Tailscale admin console.

## Configuration Guide

### Hosts

A host is two files:

- `hosts/<mac-name>/darwin-configuration.nix` — the machine: Homebrew apps, macOS settings
- `hosts/<mac-name>/users/<login>.nix` — your home: which apps are on, and their settings

The user file can also be a folder, with a `home-configuration.nix` that imports one file per tool — that's how [`hosts/macmini`](hosts/macmini/users/munza) is laid out. Each tool's file turns it on and holds its settings, so dropping the import turns the tool off.

```nix
# darwin-configuration.nix
homebrew.casks = [ "firefox" "raycast" ];
system.defaults.dock.autohide = true;
```

### Defaults: Use, Merge or Override

Every module ships defaults, and for each one a host chooses:

```nix
{ lib, ... }:
{
  # use them — do nothing

  # merge — a value replaces that one default, a list is added to
  programs.git.settings.pull.rebase = false;
  programs.git.ignores = [ "*.log" ];

  # override — drop the module's defaults, keep only what it needs to work
  dotfiles.zsh.defaults = false;
  programs.zsh.autosuggestion.enable = true;

  # replace a whole list
  programs.zsh.setOptions = lib.mkForce [ "AUTO_PUSHD" ];
}
```

The modules are built on [`flake.lib.mkModule`](lib/default.nix), so a new one gets the same behaviour for free.

### Editable Files

Some config is nicer to edit by hand than through Nix. Those files live in `config/` folders, split like modules and hosts: `config/` at the root for files every host uses, and `hosts/<host>/config/` for one host's own. For each file, the host's copy wins when it has one. The Neovim config lives there and is linked into `~/.config`, so you edit it in place, no rebuild. Ghostty also reads `ghostty/config` from both on top of its Nix settings, and with agents on, `AGENTS.md` becomes pi's and Claude Code's global rules and `skills/` holds skills written in the repo. Zed, Herdr, Colima and Pi keep their own settings files writable, with your Nix settings merged in on every rebuild.

### Secrets

Two ways, depending on how many Macs need them:

- **One Mac** — put `KEY=value` lines in `~/.config/secrets.env`, outside the repo, and `chmod 600` it. Every zsh loads it.
- **Several Macs** — keep [sops](https://github.com/getsops/sops)-encrypted JSON files in the repo, decrypted at login with each Mac's SSH key. See [`modules/home/secrets-sops.nix`](modules/home/secrets-sops.nix).

## Development

```sh
nix fmt            # format everything
nix flake check    # run the checks and evaluate every host
```

`direnv allow` in the repo turns on a pre-commit hook that blocks commits containing credentials. CI runs the same leak scan and `nix flake check` on every push.

## Licence

[MIT](LICENSE)
