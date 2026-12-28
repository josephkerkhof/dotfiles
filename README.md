# macOS Workstation

This repository declares Joseph's two Apple Silicon Macs with Determinate Nix,
nix-darwin, Home Manager, nix-homebrew, and a private assets flake. The code is
the reference. This file gives only the manual steps and the procedures that the
code cannot show. The rules for changes are in [AGENTS.md](AGENTS.md).

## Apply a Change

Run `workstation apply` in `~/dotfiles`. The command builds the configuration of
this Mac, then asks before it activates the configuration. Run
`workstation help` for the other commands.

## Set Up a New Mac

1. Install the Xcode Command Line Tools and Determinate Nix.
2. Sign in to the App Store. `mas` cannot install applications without an
   account.
3. Restore the host-local GPG key.
4. Give the Mac SSH access to GitHub and to the private `nix-private-assets`
   repository.
5. Clone this repository to `~/dotfiles`.
6. In `~/dotfiles`, run `nix run path:.#workstation -- apply`.
7. Do the manual application steps for this Mac.

## Manual Application Steps

### Cloudflare for Families DNS (Both Macs)

After activation, install the profile from a local macOS session:

1. Run `install-cloudflare-family-dns` to open
   `/etc/cloudflare-family-dns.mobileconfig`.
2. In **System Settings → General → Device Management**, select **Cloudflare for
   Families**.
3. Click **Install** and approve with an administrator account.

Nix manages the profile file, not the installed profile. Activation does not
open the file or change DNS. If you change the profile, activate the new
configuration, then do the installation steps again. Keep the identifiers and
UUIDs the same so macOS can replace the installed profile.

To stop the filter, remove **Cloudflare for Families** in **Device Management**.
To also remove the file and command from a Mac, set
`services.cloudflare-family-dns.enable = false;` in its host module and
activate. Deactivation of this option and Nix rollbacks do not remove the
installed profile. Apple marks this payload deprecated in macOS 27.

**DNS test**

1. On Wi-Fi, open [Cloudflare Connection Information](https://1.1.1.1/help).
   Make sure that **Connected to 1.1.1.1** and **Using DNS over HTTPS (DoH)**
   both show **Yes**.
2. Open [the adult-content test](https://nudity.testcategory.com/) and
   [the malware test](https://malware.testcategory.com/). Neither page must
   load.
3. Make sure that an ordinary website loads.
4. Repeat the test on Ethernet. Disconnect from Wi-Fi first.
5. Run a Shortcut that uses Cloud Pro with Broad World Knowledge to make sure
   that it operates as before.

For a baseline DNS test, use a browser that uses the macOS resolver. If policy
permits, temporarily disable iCloud Private Relay and disconnect the VPN.
Private Relay and browser-specific DNS can send queries through a different
resolver.

Do the DNS test again with your usual settings. A corporate VPN or split DNS can
use a different resolver for some or all domains. If you use split DNS, make
sure that internal names still resolve. `scutil --dns` shows resolver scopes,
but does not prove that a browser uses DoH. If a conflict occurs on the work
Mac, speak to IT before you change managed settings.

### SoundSource (Both Macs)

1. Open SoundSource. Install the ARK audio driver with your admin password.
2. Give System Audio Access and Microphone Access.
3. In the License window, enter the name and code from the purchase email.
4. Under **System → Output**, add **Headphone EQ**. Select **Add Other
   Profile…**, press Command-Shift-G, and open
   `~/.config/soundsource/Beyerdynamic DT 1990 (analytic earpads).txt`.
5. In the Audio Devices window, set **Advanced → Audio Processing** to off for
   each output device except the DX3 Pro+. Do this again for each new device.
6. Keep the app effects flat and Boost off.

SoundSource applies Output effects to the system output, not to one device. Step
5 keeps the EQ off the other devices. SoundSource copies the profile when it
loads it. Thus, after you change the file, load the profile again.

### Homestar Console (Both Macs)

Run `homestar-console configure` one time in a terminal to enter the iDRAC
credentials. The [package README](packages/homestar-console/README.md) gives the
commands, the limits, and the troubleshooting.

### MuseScore MCP Server (Personal Mac)

1. In **Home → Plugins**, enable **MuseScore MCP (multi-score)** one time.
2. Before an agent uses the MuseScore tools, open a score, select **Plugins →
   MuseScore MCP (multi-score)**, and click **Start bridge**.

### Pi (Both Macs)

On the work Mac, log in to Claude Code (`claude`, then `/login`) before you use
Pi. `pi-claude-subscription` uses that login.

- Add a Pi package to `programs.pi-coding-agent.settings.packages`, not with
  `pi install`. Always pin the exact version (`npm:<name>@<version>`). Pi
  installs the package at the next start.
- To update a package, change the pinned version in the declaration and
  activate. `pi update --extensions` does not update pinned packages.
- To remove a package, remove it from the declaration, then run
  `pi remove <source>`. Activation does not remove packages.
- Pi and Claude Code use one memory directory for each project:
  `~/.local/share/agent-memory/projects/<slug>/memory`. Claude Code uses it
  through the symlink at `~/.claude/projects/<slug>/memory`. The `agent-memory`
  Pi extension makes the same symlink when Pi starts in a new project. If Claude
  Code created a real memory directory first, the next Pi session in that
  project moves it and adds the symlink.
- Declare MCP servers for Pi and Claude Code in `programs.mcp.servers`. Put
  work-private servers in the private assets flake.
- Do not write a credential in a declaration. Export it in `~/.secrets` and
  refer to it as `${NAME}`. Only interactive zsh loads `~/.secrets`. An agent
  that starts from a different process does not get the credential.
- To remove a declared server, remove the declaration, then run
  `pi mcp remove <name>`. Activation does not remove servers from Pi `mcp.json`.

### Safari

Do these steps one time before you use Safari from Pi:

1. Run `/usr/bin/safaridriver --enable`.
2. In **Safari → Settings → Advanced**, select **Show features for web
   developers**.
3. In **Safari → Settings → Developer**, select **Allow remote automation**.

### browse (Work Mac)

browse lets Pi and Claude Code use Chrome. Pair Chrome with browse one time:

1. Start Chrome. If Chrome shows a prompt for the browse extension, enable the
   extension.
2. In a terminal, run `browse pair`.
3. In Chrome, open **Extensions → browse → Options**.
4. Click **Pair with a code**.
5. Enter the code from step 2.
6. Click **Connect**.

Do not run `browse install` or `browse update`. These commands copy browse to
`~/.local/bin`, and Nix does not control that copy.

To update browse, change `version` and `hash` in `packages/browse.nix`. After
activation, run `browse restart`. Until the relay restarts, it continues to use
the previous version.

## Settings That Activation Overwrites

Activation writes these settings each time. A change that you make in the
application is lost at the next activation. Change the source instead:

| Setting                                       | Source                                    |
| --------------------------------------------- | ----------------------------------------- |
| OBS `Screencast` scene collection and profile | `modules/home/obs.nix`                    |
| Rex settings and themes                       | `modules/home/rex.nix`, `rex/themes.json` |
| Pi voice settings (`/voice-settings`)         | `modules/home/pi.nix`                     |
| Declared keys of Pi `settings.json`           | `programs.pi-coding-agent.settings`       |
| Declared keys of Pi `mcp.json`                | `programs.mcp`, `pi/mcp.json`             |

## Remove an Application

Remove its declaration, then activate. Activation does not uninstall the
application. Uninstall it manually after you decide what to do with its data.

## Update Dependencies

Run `nix flake update`, or `nix flake update <input>` for one input. Review the
`flake.lock` diff, then run `workstation apply`.

- An update of `homebrew-core` or `homebrew-cask` changes the versions that
  activation installs and upgrades.
- After an update of `mcp-musescore`, restart MuseScore and the agent.
- The `mcp-musescore` and `musescore-drum-chart` skills are adapted copies of
  the upstream skills at rev `09253df`. A flake update does not change them.
  Adapt them again manually.

## Roll Back

1. Run `sudo -H /run/current-system/sw/bin/darwin-rebuild --list-generations`.
2. Make sure that the previous generation is good.
3. Run `sudo -H /run/current-system/sw/bin/darwin-rebuild --rollback`.

A rollback restores only the Nix-managed state. It does not restore the Git
checkout, `flake.lock`, applications, or application data. Repair or revert the
repository before the next activation.
