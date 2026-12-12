# Repository Guidance for Assistants

## Scope and Current State

- This repository declares Joseph's macOS workstation with Determinate Nix,
  nix-darwin, Home Manager, nix-homebrew, and a private assets flake.
- `darwinConfigurations.personal` is the personal Apple Silicon system
  (Josephs-MacBook-Pro).
- `darwinConfigurations.work` is the work Apple Silicon system
  (Active-Engagement-MacBook-Pro), enrolled in Rippling MDM.
- Work-private state (the AE Git identity for `~/code/ae/`, work SSH hosts)
  lives in the private assets flake as `homeModules.work`. Never add it here.

## Ownership Boundaries

| Concern                                      | Owner               | Primary source                                              |
| -------------------------------------------- | ------------------- | ----------------------------------------------------------- |
| Flake inputs and outputs                     | Nix flake           | `flake.nix`, `flake.lock`                                   |
| Shared Darwin behavior                       | nix-darwin          | `modules/darwin/*.nix`                                      |
| Shared casks and Homebrew policy             | nix-darwin/Homebrew | `modules/darwin/homebrew.nix`                               |
| Shared macOS defaults and security           | nix-darwin          | `modules/darwin/defaults.nix`                               |
| Shared Git identity and GPG signing          | Home Manager        | `modules/home/git.nix`                                      |
| Personal apps and fonts                      | Personal host       | `hosts/personal/default.nix`                                |
| Personal user configuration                  | Home Manager        | `hosts/personal/home.nix`                                   |
| Work apps, fonts, and Homebrew migration     | Work host           | `hosts/work/default.nix`                                    |
| Work user packages and aliases               | Home Manager        | `hosts/work/home.nix`                                       |
| Work-private Git include and SSH hosts       | Private assets      | `homeModules.work` in `nix-private-assets`                  |
| User CLI packages                            | Home Manager        | `modules/home/packages.nix`                                 |
| Shared agent instructions and skills         | Home Manager        | `modules/home/agents.nix`, `agents/`                        |
| ASD-STE100 standard for agents               | Private assets      | `packages.asd-ste100` in `nix-private-assets`               |
| Claude Code settings and hooks               | Home Manager        | `modules/home/claude-code.nix`, `claude/`                   |
| Pi coding agent and Pi packages              | Home Manager        | `modules/home/pi.nix`, `pi` flake input                     |
| Shell, Git, GPG, SSH, and managed files      | Home Manager        | `modules/home/*.nix`                                        |
| Neovim package, plugins, parsers, and tools  | Nix                 | `packages/neovim.nix`                                       |
| Neovim behavior                              | Packaged source     | `nvim/.config/nvim/`                                        |
| Project runtimes and services                | Project devenv      | Outside this workstation profile                            |
| Workstation lifecycle utility                | Nix/Home Manager    | `packages/workstation.*`, `modules/home/packages.nix`       |
| Screen-recording converter (work)            | Nix/Home Manager    | `packages/mov2web.*`, `hosts/work/home.nix`                 |
| MuseScore MCP server (personal)              | Nix/Home Manager    | `packages/mcp-musescore.nix`, `hosts/personal/home.nix`     |
| OBS screencast scenes and profile            | Home Manager        | `modules/home/obs.nix`, `hosts/*/home.nix`                  |
| SoundSource headphone EQ profile             | Home Manager        | `modules/home/soundsource.nix`, `soundsource/`              |
| Shared Homestar iDRAC console                | Nix/Home Manager    | `packages/homestar-console/`, `modules/home/homestar-console.nix` |

Homebrew is limited to declared casks and the `mas` formula. Most casks are GUI
applications; ngrok, and the font cask are existing explicit exceptions.
Do not add workstation CLI tools through Homebrew when a Nix package is
suitable.
MakeMKV is an imperative personal exception: nixpkgs supports it only on Linux,
and Homebrew disabled its macOS cask because it does not pass Gatekeeper.
Homebrew and its official taps are pinned by `flake.lock`; activation upgrades
installed packages from those pinned definitions without updating taps.
`homebrew.onActivation.cleanup` is `"none"`, so removing a cask declaration
does not uninstall the application automatically. Treat app removal as a
separate, explicit, user-approved action.
On the work Mac, Rippling MDM, UniFi Endpoint, Zoom, and internal app builds
such as Capsule stay unmanaged. Never declare them. The shared Darwin module
allows the unfree `claude-code` package by name with `allowUnfreePredicate`.
Extend that list when another unfree package is needed.

Host-local mutable state must stay outside the Nix store. This includes secrets,
GPG keyrings, application data, credentials, project dependencies, Steam game
data, and the optional `~/.secrets` file. Never add secret material to this
repository or interpolate it into a Nix derivation.
Private infrastructure metadata belongs in the private assets flake: the
`homestar` modules for both hosts, `homeModules.work` for the work Mac only.
SSH keys, `known_hosts`, agent state, and `~/.ssh/config.local`
remain host-local and mutable.

## Active Paths

- Rex.app updates itself with Sparkle. Home Manager installs it from the DMG
  pinned in `modules/home/rex.nix` only when `/Applications/Rex.app` is missing,
  so the pin needs no bump for updates.
  Home Manager links `rex/init.lua` read-only. On activation, it writes the Rex
  settings in `modules/home/rex.nix` and the themes in `rex/themes.json` to the
  `com.superlogical.rex` user defaults.
- OBS is installed through Homebrew. Home Manager copies the generated
  `Screencast` scene collection and profile into the OBS config directory on
  every activation, so edits to that collection do not persist. Per-host
  display, camera, and microphone IDs live in `hosts/*/home.nix`.
- SoundSource is a shared Homebrew cask. Home Manager links the headphone EQ
  profile in `soundsource/` to `~/.config/soundsource`. The license, ARK
  driver, effects, and device settings are mutable app state; never manage them
  in Nix. Effects belong to System Output, not to a device, so Audio Processing
  is off for every output device except the Topping DX3 Pro+.
- `agents/AGENTS.md` is the global instruction file for Claude Code
  (`~/.claude/CLAUDE.md`). Home Manager links the shared skills to
  `~/.claude/skills`.
  `~/.config/agents` links the whole `agents/` folder.
  Put vendor-specific settings and hooks in that vendor's module.
- The `technical-english` skill reads ASD-STE100 Issue 9 (PDF and text copy)
  from `~/.local/share/asd-ste100`. Home Manager links it from the private
  `asd-ste100` package. ASD does not permit distribution, so never copy text
  from the standard into this repository. Claude Code has read rules for the
  link and its Nix store target.
- Claude Code is installed and configured through Home Manager. Its
  `settings.json`, `CLAUDE.md`, hooks, and managed skills are read-only links;
  never edit them in `~/.claude`. Keep work-private settings out of this repo.
- Pi comes from the upstream `pi` flake input, which follows the `stable`
  branch. Pi writes its own state to `~/.pi/agent/settings.json`, so
  `modules/home/pi.nix` merges the declared settings into that file on
  activation and keeps all other content. Pi installs a missing package at
  startup. Never link that file read-only. Pi loads the shared skills from
  `~/.config/agents/skills`. Activation merges `programs.mcp` servers into the
  mutable `~/.pi/agent/mcp.json`; servers with credentials or work-private
  names stay host-local there. `modules/home/agents.nix` enables
  `programs.mcp` on both hosts with the keyless Exa server for web search.
  `~/.pi/agent/pi-voice.json` is a read-only link generated from
  `modules/home/pi.nix`, and the speech model is pinned there from the
  pi-voice catalog. Change voice settings in `pi.nix`, never with
  `/voice-settings`; activation replaces any file that `/voice-settings` writes.
- MuseScore is a personal Homebrew cask. `packages/mcp-musescore.nix` wraps the
  upstream `ghchen99/mcp-musescore` server, pinned by the `mcp-musescore`
  flake input. At first start, uv installs the versions in upstream `uv.lock`
  into `~/.cache/mcp-musescore/venv`. `programs.mcp` in
  `hosts/personal/home.nix` registers it with Claude Code.
  Activation copies the QML plugin into `~/Documents/MuseScore4/Plugins`;
  enabling and starting the plugin in MuseScore stays manual. The shared
  `mcp-musescore` and `musescore-drum-chart` skills in `agents/skills/` are
  adapted copies of the upstream skills at rev `5e14d36`. A flake update does
  not change them. Both hosts get the skills; only the personal Mac has the server.
- `nvim/.config/nvim/` is active as source for the wrapped Nix Neovim package.
- `~/.ssh/config` is generated by Home Manager and includes the mutable
  `~/.ssh/config.local` file.
- `/etc/hosts` is generated by nix-darwin. Its public baseline is in
  `modules/darwin/hosts.nix`; private mappings come from the private assets flake.
- `homestar-console` is shared by both Macs. Its dedicated Colima profile is
  on demand (ARM Linux, VZ/Rosetta, Docker), never an automatic login service.
  Keep its Docker context isolated and browser listener on loopback. Credentials
  remain in `~/.config/homestar-console/credentials.json`, outside Nix and Git.
  The private-assets `homeModules.homestar` declares the non-secret
  `homestar-console/connection.json`; never put credentials in that file.
  Its Nix-built `Homestar Console.app` is copied by Home Manager into
  `~/Applications/Home Manager Apps` for Spotlight discovery.
  Do not stop other runtimes or change Homestar networking/firmware for this client.

## Change Rules

- Add shared CLI packages to `modules/home/packages.nix`.
- Keep multi-file packages under `packages/<name>/` with a `default.nix` entry
  point and package-specific README. Link detailed package documentation from
  the top-level README instead of duplicating it there.
- Declare all workstation runtime prerequisites in Nix, including OS-provided
  installers through idempotent nix-darwin activation when no Nix package exists.
  Rosetta is shared in `modules/darwin/rosetta.nix`; do not leave it as a manual
  prerequisite or enable Intel Homebrew merely to install it. Credentials and
  runtime data remain mutable local state.
- Add personal-only Home Manager state to `hosts/personal/home.nix` and
  work-only state to `hosts/work/home.nix`.
- Add an app used only on one Mac to the Homebrew block of that host module.
- Add a genuinely cross-host cask to `modules/darwin/homebrew.nix`.
- Add Mac App Store applications by ID to `homebrew.masApps` in the host module.
- Keep language runtimes, databases, and services project-scoped through
  devenv unless the user explicitly changes that policy. Three exceptions are
  global: the Go toolchain with its editor tooling, Node.js, which Claude Code
  MCP servers launch through `npx`, and the MySQL client tools (`mysql` and
  `mysqlsh`) for connecting to remote databases.
- Preserve the shared public Git identity in `modules/home/git.nix`, the private
  AE include for `~/code/ae/`, and host-local private GPG key ownership.
- `nix-homebrew.autoMigrate` is `false`. A Mac with an installer-based
  `/opt/homebrew` needs `lib.mkForce true` in its host module for the first
  activation only, with the old `Library/Taps` moved aside. Remove the
  override after that activation.
- Treat `modules/darwin` and `modules/home` as cross-host configuration. Move
  state there only after confirming that both hosts should inherit it.
- Do not change one host as a side effect of work on the other.

## Build and Activation

Evaluate and build as the normal user. The private `private-assets` input uses
SSH, and evaluating the flake under `sudo` may not have access to the user's SSH
agent.

The human-facing `workstation` command wraps this workflow, infers a target from
its declared hostname, and refuses cross-host activation. Its implementation
must preserve the underlying privilege and verification boundaries below.

```sh
nix fmt -- .
nix flake check path:. --print-build-logs
nix build path:.#darwinConfigurations.<workstation>.system --out-link result-<workstation>
```

The workstation nixpkgs input follows GitHub's `nixpkgs-unstable` branch.
Determinate Nix and its own nixpkgs dependencies resolve through FlakeHub.

Activation requires root and consists of both switching the system profile and
running the built activation program. Successful activation retains the newest
five system generations:

```sh
system_path=$(readlink -f result-personal)
sudo -H /nix/var/nix/profiles/default/bin/nix-env \
  --profile /nix/var/nix/profiles/system --set "$system_path"
sudo -H "$system_path/activate"
```

Do not claim activation succeeded until all three paths resolve to the same
store output:

```sh
readlink -f result-personal
readlink -f /nix/var/nix/profiles/system
readlink -f /run/current-system
```

For a shell-related change, also test a clean login environment so an old
terminal application's inherited environment cannot hide startup behavior:

```sh
/usr/bin/env -i \
  HOME="$HOME" USER="$USER" LOGNAME="$USER" SHELL=/bin/zsh \
  TERM=xterm-256color PATH=/usr/bin:/bin:/usr/sbin:/sbin \
  /bin/zsh -lic exit
```

## Verification

- Run `nix fmt -- .` after changing Nix files and inspect any formatter changes.
- Run `nix flake check path:. --print-build-logs` for configuration changes.
- Run `git diff --check` before committing.
- Treat activation as a separate live-system verification step. Confirm the
  relevant command, app, setting, or managed file after activation.
- Keep garbage collection separate from routine activation and verification.

## Rollback and Safety

- Use `sudo -H /run/current-system/sw/bin/darwin-rebuild --list-generations` to
  inspect generations.
- Use `sudo -H /run/current-system/sw/bin/darwin-rebuild --rollback` to switch
  to and activate the previous generation only after confirming it is a
  known-good generation.
- A generation rollback does not roll back the Git checkout or `flake.lock`.
- A generation rollback restores only Nix-managed state. It cannot restore apps,
  package data, services, or other mutable state.
- Never delete mutable application data merely because an application or Nix
  package is removed.
- Successful activation automatically prunes system generations older than the
  newest five. Run garbage collection only as an intentional maintenance
  operation.
