# macOS Workstation

This repository declares Joseph's two Apple Silicon Macs with Determinate Nix,
nix-darwin, Home Manager, nix-homebrew, and a private assets flake. The code is
the reference. This file gives only the manual steps and the procedures that
the code cannot show. The rules for changes are in [AGENTS.md](AGENTS.md).

## Apply a Change

Run `workstation apply` in `~/dotfiles`. The command builds the configuration
of this Mac, then asks before it activates the configuration. Run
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

### SoundSource (Both Macs)

1. Open SoundSource. Install the ARK audio driver with your admin password.
2. Give System Audio Access and Microphone Access.
3. In the License window, enter the name and code from the purchase email.
4. Under **System → Output**, add **Headphone EQ**. Select
   **Add Other Profile…**, press Command-Shift-G, and open
   `~/.config/soundsource/Beyerdynamic DT 1990 (analytic earpads).txt`.
5. In the Audio Devices window, set **Advanced → Audio Processing** to off for
   each output device except the DX3 Pro+. Do this again for each new device.
6. Keep the app effects flat and Boost off.

SoundSource applies Output effects to the system output, not to one device.
Step 5 keeps the EQ off the other devices. SoundSource copies the profile when
it loads it. Thus, after you change the file, load the profile again.

### Homestar Console (Both Macs)

Run `homestar-console configure` one time in a terminal to enter the iDRAC
credentials. The [package README](packages/homestar-console/README.md) gives
the commands, the limits, and the troubleshooting.

### MuseScore MCP Server (Personal Mac)

1. In **Plugins → Plugin Manager**, enable **MuseScore API Server** one time.
2. Before an agent uses the MuseScore tools, open a score and select
   **Plugins → MuseScore API Server**.

### Pi (Both Macs)

`pi-claude-subscription` uses the login of Claude Code. Before you use Pi, log
in to Claude Code (`claude`, then `/login`).

- Add a Pi package to `settings.packages` in `modules/home/pi.nix`, not with
  `pi install`. Pi installs the package at the next start.
- To remove a package, remove it from `settings.packages`, then run
  `pi remove <source>`. Activation does not remove packages.
- To update the packages, run `pi update --extensions`.
- Add MCP servers that have credentials or work-private names with
  `pi mcp add`, not in this repository.

## Settings That Activation Overwrites

Activation writes these settings each time. A change that you make in the
application is lost at the next activation. Change the source instead:

| Setting                                          | Source                                    |
| ------------------------------------------------ | ----------------------------------------- |
| OBS `Screencast` scene collection and profile    | `modules/home/obs.nix`                    |
| Rex settings and themes                          | `modules/home/rex.nix`, `rex/themes.json` |
| Pi voice settings (`/voice-settings`)            | `modules/home/pi.nix`                     |
| Declared keys of Pi `settings.json`, `mcp.json`  | `modules/home/pi.nix`, `programs.mcp`     |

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
  the upstream skills at rev `5e14d36`. A flake update does not change them.
  Adapt them again manually.

## Roll Back

1. Run `sudo -H /run/current-system/sw/bin/darwin-rebuild --list-generations`.
2. Make sure that the previous generation is good.
3. Run `sudo -H /run/current-system/sw/bin/darwin-rebuild --rollback`.

A rollback restores only the Nix-managed state. It does not restore the Git
checkout, `flake.lock`, applications, or application data. Repair or revert the
repository before the next activation.

## Merge Changes From kickstart.nvim

`nvim/.config/nvim` started as a squashed Git subtree of
[kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim).

1. Make a temporary branch: `git switch -c update/kickstart`.
2. Pull the upstream changes:

   ```sh
   git subtree pull --prefix nvim/.config/nvim \
     https://github.com/nvim-lua/kickstart.nvim.git master --squash
   ```

3. Resolve the conflicts.
4. Remove each runtime installer that the update adds, for example Lazy, Mason,
   `vim.pack`, or Treesitter downloads. Declare the dependencies in
   `packages/neovim.nix`.
5. Run `workstation test`. The `neovim-startup` check finds only Lazy and
   Mason, so review the diff for other installers.
6. Merge the branch into `main`.
