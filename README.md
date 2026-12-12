# macOS Workstation

This repository is the source of truth for Joseph's macOS workstation. It uses
Determinate Nix, nix-darwin, Home Manager, nix-homebrew, and a private assets
flake.

Two Apple Silicon hosts are declared: `personal` (Josephs-MacBook-Pro) and
`work` (Active-Engagement-MacBook-Pro). The `workstation` command selects the
configuration from the current hostname.

## How The System Is Organized

| What                     | Managed by          | Where to change it            |
| ------------------------ | ------------------- | ----------------------------- |
| Flake dependencies       | Nix                 | `flake.nix`, `flake.lock`     |
| Shared macOS behavior    | nix-darwin          | `modules/darwin/*.nix`        |
| macOS preferences        | nix-darwin          | `modules/darwin/defaults.nix` |
| Personal apps and fonts  | nix-darwin/Homebrew | `hosts/personal/default.nix`  |
| Personal user settings   | Home Manager        | `hosts/personal/home.nix`     |
| Work apps and fonts      | nix-darwin/Homebrew | `hosts/work/default.nix`      |
| Work user packages       | Home Manager        | `hosts/work/home.nix`         |
| Work-private Git and SSH | Private assets      | `homeModules.work` (private)  |
| Shared Homebrew casks    | nix-darwin/Homebrew | `modules/darwin/homebrew.nix` |
| Command-line tools       | Home Manager        | `modules/home/packages.nix`   |
| Shell, Git, GPG, and SSH | Home Manager        | `modules/home/*.nix`          |
| OBS screencast scenes    | Home Manager/Brew   | `modules/home/obs.nix`        |
| SoundSource headphone EQ | Home Manager/Brew   | `modules/home/soundsource.nix`, `soundsource/` |
| Shared agent rules/skills | Home Manager       | `modules/home/agents.nix`, `agents/` |
| Claude Code              | Home Manager        | `modules/home/claude-code.nix`, `claude/` |
| Neovim package and tools | Nix                 | `packages/neovim.nix`         |
| Neovim behavior          | Neovim source       | `nvim/.config/nvim/`          |
| Workstation utility      | Nix/Home Manager    | `packages/workstation.*`      |
| Homestar iDRAC console   | Nix/Home Manager    | [`packages/homestar-console/`](packages/homestar-console/README.md), `modules/home/homestar-console.nix` |
| Screen-recording convert | Nix/Home Manager    | `packages/mov2web.*`          |
| MuseScore MCP (personal) | Nix/Home Manager    | `packages/mcp-musescore.nix`, `hosts/personal/home.nix` |

The ownership rule is:

- Files under `modules/darwin` and `modules/home` are shared by every declared
  host. Host-specific system and user state belongs under `hosts/<name>`.
- Nix owns workstation command-line tools and managed configuration.
- Homebrew owns declared casks and the single `mas` formula. Most casks are GUI
  apps; ngrok, and the font cask are current exceptions. Homebrew and its
  official taps are pinned by `flake.lock`.
- Project runtimes, databases, and services generally belong in each project's
  devenv. Three workstation exceptions: the Go toolchain, Node.js for MCP
  servers that Claude Code starts through `npx`, and the MySQL client tools
  (`mysql` and `mysqlsh`) for remote databases.
- Secrets, credentials, GPG keys, application data, and game data remain local
  mutable state.
- The public Git identity is shared by both hosts in `modules/home/git.nix`.
  The work identity for `~/code/ae/` is a conditional include from the private
  assets flake.
- Private connection metadata comes from the private assets flake: the
  `homestar` modules for both hosts, the `work` home module for the work Mac
  only. SSH keys, `known_hosts`, and host-local entries remain under `~/.ssh`.
- On the work Mac, Rippling MDM, UniFi Endpoint, Zoom, and internal app builds
  stay unmanaged.
- MakeMKV remains an imperative personal installation because nixpkgs supports
  it only on Linux and Homebrew disabled its macOS cask for failing Gatekeeper.

## Apply A Change

The `workstation` command guides the normal test and activation workflow. It
infers the current workstation from the Mac's hostname, explains each step, and
asks before changing the running system:

```sh
cd ~/dotfiles
workstation apply
```

Keep testing and activation separate when you want to inspect the candidate
first:

```sh
workstation test
workstation status
workstation activate
```

Use the built-in help for workflows, examples, and the safety behavior of each
command:

```sh
workstation help
workstation help activate
workstation list
```

Pass a workstation explicitly to test a different declared configuration. Both
option forms are accepted:

```sh
workstation test --workstation=personal
workstation --workstation personal test
```

Cross-workstation testing is allowed, but activation is refused unless the
configuration's declared hostname matches the current Mac.

Before the utility has been activated for the first time, run the packaged
version directly from the checkout:

```sh
nix run path:.#workstation -- apply
```

### What the utility does

`workstation test` captures one immutable source snapshot, runs the
repository-wide flake checks against it, and builds the selected configuration
into `result-<workstation>`. It evaluates and builds as the normal user so the
private SSH flake input remains accessible.

`workstation activate` resolves that exact candidate, shows the current and
candidate store paths, asks for confirmation, and then runs the established
profile selection and activation commands:

```sh
system_path=$(readlink -f result-personal)
sudo -H /nix/var/nix/profiles/default/bin/nix-env \
  --profile /nix/var/nix/profiles/system --set "$system_path"
sudo -H "$system_path/activate"
```

Activation applies macOS, Homebrew, Home Manager, and user configuration. It
then verifies that the candidate, selected system profile, and running system
all resolve to the same store path. Successful activation retains the newest
five system generations and removes older generation links.

Test the command, application, or preference you changed before committing the
result.

For shell changes, test without environment inherited from an old terminal
process:

```sh
/usr/bin/env -i \
  HOME="$HOME" USER="$USER" LOGNAME="$USER" SHELL=/bin/zsh \
  TERM=xterm-256color PATH=/usr/bin:/bin:/usr/sbin:/sbin \
  /bin/zsh -lic exit
```

## Common Changes

### Add or remove a command-line tool

Edit `modules/home/packages.nix`, then follow the normal check, build, and
activation workflow.

Do not install workstation CLI tools with Homebrew when a suitable Nix package
exists. Language runtimes and databases should usually be added to a project's
devenv instead. Go with its editor tools, Node.js for `npx`-launched MCP
servers, and the MySQL client tools are the explicit global exceptions.

### Add a GUI application

- Add a personal-only cask to `hosts/personal/default.nix`.
- Add a work-only cask to `hosts/work/default.nix`.
- Add a genuinely shared cask to `modules/darwin/homebrew.nix`.
- Add an App Store application and its numeric ID to `homebrew.masApps` in the
  host module.

Activation installs missing declared applications. The App Store must already
be signed in for `mas` applications. Existing Homebrew packages are upgraded
from the revisions pinned in `flake.lock`; Homebrew does not update taps on its
own.

On the personal Mac, activation installs Xcode through the App Store and uses
Xcode's installer when no usable iOS simulator runtime is present. If activation
reports that Xcode's first-launch setup is pending, open Xcode and complete that
setup, then run `workstation apply` again.

### Remove a GUI application

Remove its declaration and activate the new system, then uninstall the app
separately after confirming that its mutable data should be retained or removed.

Homebrew cleanup is deliberately set to `"none"`. Removing a cask from Nix does
not automatically uninstall the application or delete its data.

### Change macOS preferences

Edit `modules/darwin/defaults.nix`. Activation may restart affected macOS
components such as the Dock.

Not every preference is managed. For example, Dock pins are currently left to
macOS, so manually removing a stale Dock icon remains effective after future
activations.

### Change Neovim

Nix compiles Neovim from a pinned GitHub release. To update Neovim, set the
release version and source hash in `packages/neovim.nix`, then run the build
below. Nixpkgs supplies the build recipe and dependencies.

- Edit `nvim/.config/nvim/` for editor behavior.
- Edit `packages/neovim.nix` for plugins, parsers, language servers, formatters,
  and debug adapters.
- Build only Neovim with `nix build path:.#neovim` for a focused package check.

The packaged language servers, formatters, and toolchains are fallbacks. When
Neovim starts in a devenv shell, the project's own versions come first on `PATH`.

Neovim does not use Lazy, Mason, or runtime Treesitter downloads. Its runtime
dependencies are part of the Nix package.

### Change agent instructions and skills

- Edit `agents/AGENTS.md` for the global instructions of Claude Code.
- Add or edit a skill folder in `agents/skills/`. Home Manager links the shared
  skills to `~/.claude/skills`.
- The `technical-english` skill reads the ASD-STE100 standard from
  `~/.local/share/asd-ste100`. The private assets flake supplies it. Never copy
  text from the standard into this public repository.

### Change Claude Code

- Edit `modules/home/claude-code.nix` for `settings.json` and the list of hooks.
- Edit `claude/` for hook scripts.

Home Manager links these files read-only into `~/.claude`. Sessions, history,
plugin caches, project memory, and unmanaged skills remain mutable there.

### Change SSH

- Edit `modules/home/ssh.nix` for public SSH client policy.
- Edit the private assets flake for private host definitions: `homestar` for
  both hosts, `work` for the work Mac only.
- Edit `~/.ssh/config.local` for host-local entries.

Home Manager owns `~/.ssh/config`. Private keys, `known_hosts`, agent state, and
the included local configuration remain mutable and must not enter this public
repository or a Nix derivation.

### Homestar iDRAC 6 console (both Macs)

`homestar-console` provides on-demand browser access to Homestar's iDRAC 6
console through a dedicated Colima VM. It is shared by both Macs and installed
through `workstation apply`.
Activation also installs **Homestar Console.app** under `~/Applications/Home Manager Apps`
for launching the viewer from Spotlight.

See the [package README](packages/homestar-console/README.md) for setup,
credentials, launch/stop commands, troubleshooting, and verification details.

### SoundSource headphone EQ (both Macs)

SoundSource is a shared Homebrew cask. Home Manager links the headphone EQ
profile in `soundsource/` to `~/.config/soundsource`.

Do these steps one time on each Mac:

1. Open SoundSource. Install the ARK audio driver with your admin password.
2. Give System Audio Access and Microphone Access.
3. In the License window, enter the name and code from the purchase email.
4. Under **System → Output**, add **Headphone EQ**. Select
   **Add Other Profile…**, press Command-Shift-G, and open
   `~/.config/soundsource/Beyerdynamic DT 1990 (analytic earpads).txt`.
5. In the Audio Devices window, set **Advanced → Audio Processing** to off for
   each output device except the DX3 Pro+. Do this again for each new device.

SoundSource keeps Output effects on the system output, not on one device.
Step 5 keeps the EQ off the other devices. Keep app effects flat and Boost off.
SoundSource copies the profile when it loads it, so load it again after you
change the file. The license, driver, and effect settings stay in SoundSource's
own mutable settings.

### MuseScore MCP server (personal Mac)

MuseScore is a personal Homebrew cask. The `ghchen99/mcp-musescore` server is
pinned by the `mcp-musescore` flake input and registered as `musescore` with
Claude Code through `programs.mcp` in `hosts/personal/home.nix`. At first start, uv installs the Python versions
from upstream `uv.lock` into `~/.cache/mcp-musescore/venv`.

Activation copies the QML plugin into `~/Documents/MuseScore4/Plugins`. Once,
enable **MuseScore API Server** in **Plugins → Plugin Manager**. Before an
agent uses the tools, open a score and run **Plugins → MuseScore API Server**.
The plugin listens on `ws://localhost:8765`.

Update the server and plugin together with `nix flake update mcp-musescore`,
then restart MuseScore and the agent.

The `mcp-musescore` and `musescore-drum-chart` skills in `agents/skills/` are
adapted copies of the upstream skills at rev `5e14d36`, with their upstream
license. A flake update does not change them; copy and adapt them again by hand.
Both hosts get the skills, but only the personal Mac has the server.

### Pi coding agent (both Macs)

The `pi` flake input follows the upstream `stable` branch. Use
`nix flake update pi` to get a new Pi release.

`modules/home/pi.nix` uses the Home Manager `programs.pi-coding-agent` module
with `mutableSettings`. Activation merges the declared settings into
`~/.pi/agent/settings.json` and keeps the other content of that file, because
Pi writes its own state there.

Add Pi packages to `settings.packages`, not with `pi install`. Pi installs a
missing package when it starts. Use `pi update --extensions` to update the
packages. Activation does not remove a package. To remove one, remove it from
`settings.packages` and run `pi remove <source>`.

Pi loads the shared skills in `agents/skills/` through
`~/.config/agents/skills`. Use `/skill:<name>` to load a skill explicitly.
The `codemode` tool is always on.

Pi reads MCP servers from `~/.pi/agent/mcp.json`. Activation merges the
`programs.mcp` servers into that file and keeps the other servers, because
`/mcp` and `pi mcp add` write to it. Both Macs get the keyless Exa server
(`modules/home/agents.nix`) for web search and page fetches; it sends queries
to Exa without an account. Add servers with credentials or work-private names
with `pi mcp add`, not in this repository.

`pi-claude-subscription` sends Claude requests through the Claude Code login.
Log in to Claude Code before you use it.

### Change the hosts file

- Edit `modules/darwin/hosts.nix` for the public macOS hosts-file baseline.
- Edit the private assets flake for private address mappings.

nix-darwin owns `/etc/hosts`. Do not edit it directly after activation.

## Update Nix Dependencies

Update all inputs recorded in `flake.lock`:

```sh
cd ~/dotfiles
nix flake update
nix flake check path:. --print-build-logs
```

Update one input, such as nixpkgs:

```sh
nix flake update nixpkgs
```

The workstation nixpkgs input follows GitHub's `nixpkgs-unstable` branch.
Determinate Nix and its own nixpkgs dependencies resolve through FlakeHub.

Review the `flake.lock` diff, build, activate, and test before committing an
update. Updating inputs can change many packages at once even when no module was
edited. Updating `homebrew-core` or `homebrew-cask` also changes the package
definitions used by Homebrew during the next activation.

## Inspect And Roll Back

List system generations:

```sh
sudo -H /run/current-system/sw/bin/darwin-rebuild --list-generations
```

After confirming the previous entry is a known-good generation, switch to and
activate it:

```sh
sudo -H /run/current-system/sw/bin/darwin-rebuild --rollback
```

A generation rollback restores Nix-managed configuration only. It does not
restore applications, services, package data, or other mutable state.

Rollback also does not change the Git checkout or `flake.lock`. Fix or revert
the repository separately before the next normal activation.

To inspect the selected and running systems directly:

```sh
readlink -f /nix/var/nix/profiles/system
readlink -f /run/current-system
```

## Store Maintenance

Keep `result-<workstation>` as the current candidate build. Successful activation
automatically retains the newest five system generations, providing bounded
rollback history. This does not garbage-collect unreferenced store paths.

Use the guided garbage-collection command:

```sh
workstation gc
```

It lists retained generations, previews machine-wide store garbage, and asks
before collecting anything. `workstation gc --yes` still performs the preview
but skips the final confirmation. Garbage collection is not scoped by
`--workstation` and remains separate from normal activation or verification. It
never replaces backups for mutable application data, credentials, project
state, or game data.

## Fresh Mac

1. Install the Xcode Command Line Tools and Determinate Nix.
2. Sign in to the App Store.
3. Restore the host-local GPG key and configure SSH access to GitHub and the
   private `nix-private-assets` repository.
4. Clone this repository to `~/dotfiles`.
5. Run the normal check, build, and activation workflow above. The utility
   selects `personal` or `work` from the hostname.

## Sync Neovim With kickstart.nvim

The Neovim configuration is based on
[kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim) and tracked as a
Git subtree. Custom modules live under `lua/custom/plugins/` to reduce merge
conflicts. A subtree pull creates a commit, so perform it on a temporary branch:

```sh
cd ~/dotfiles
git switch -c update/kickstart
git subtree pull \
  --prefix nvim/.config/nvim \
  https://github.com/nvim-lua/kickstart.nvim.git master --squash
```

Resolve conflicts before continuing. Review the resulting commit for any plugin
or tool installation performed at runtime, including Lazy, Mason, `vim.pack`, or
Treesitter downloads. Represent required dependencies in `packages/neovim.nix`
instead.

Build the package and test startup with isolated mutable state:

```sh
nix build path:.#neovim --out-link result-neovim
test_home=$(mktemp -d)
HOME="$test_home" \
  XDG_CONFIG_HOME="$test_home/config" \
  XDG_DATA_HOME="$test_home/data" \
  XDG_STATE_HOME="$test_home/state" \
  XDG_CACHE_HOME="$test_home/cache" \
  ./result-neovim/bin/nvim --headless \
  -c 'lua assert(vim.fn.exists(":Lazy") == 0); assert(vim.fn.exists(":Mason") == 0)' \
  -c qa
rm -rf "$test_home"
nix flake check path:. --print-build-logs
```

The startup assertion covers the known mutable package managers; review is what
catches new mechanisms added upstream. After the checks pass, fast-forward the
`nix` branch to the reviewed update and delete the temporary branch.
