# Repository Guidance for Assistants

The source code is the source of truth. Read the Nix modules, the packages, and
the scripts to learn what the system does. The documentation gives only the
rules, the reasons, and the manual steps that the code cannot show. If the
documentation does not agree with the code, the code is correct. Repair or
delete the incorrect text in the same change.

## Documentation

- Do not restate code, file names, option values, or command help in prose.
- Write the reason for a line that is not obvious in a comment next to that
  line. A comment has two lines or fewer.
- Write manual steps, limits, and failures that are not obvious in `README.md`
  or in the README of the package.
- Do not record test reports or change history in documentation. Put them in
  the commit message.
- Put a multi-file package in `packages/<name>/` with a `default.nix` entry
  point. If the package needs documentation, put a README in that folder and
  link to it from `README.md`.

## Hosts

- `personal` and `work` are Apple Silicon Macs. Rippling MDM manages the work
  Mac.
- `modules/darwin` and `modules/home` apply to the two hosts. Move state there
  only after you make sure that the two hosts must have it.
- Do not change one host as a side effect of work on the other host.
- On the work Mac, Rippling MDM, UniFi Endpoint, Zoom, and internal app builds
  such as Capsule stay unmanaged. Never declare them.

## Private and Mutable State

- Never put secret material in this repository or in a Nix derivation. Secret
  material includes credentials, keys, GPG keyrings, `~/.secrets`, and
  application data.
- Private metadata goes in the private assets flake (`nix-private-assets`), not
  in this public repository. Examples are the work Git identity for
  `~/code/ae/`, the work SSH hosts, the Homestar connection data, and the
  private `/etc/hosts` mappings.
- These host-local files stay mutable and outside Nix: `~/.ssh/config.local`,
  `~/.ssh/known_hosts`, `~/.config/homestar-console/credentials.json`, and the
  MCP servers that `pi mcp add` writes to `~/.pi/agent/mcp.json`.
- Never delete application data because an application or a package is
  removed. Uninstall an application only when Joseph approves it.
- ASD does not permit distribution of ASD-STE100. Never copy text from the
  standard into this repository.

## Packages and Applications

- Install CLI tools with Nix. Homebrew installs only casks and the `mas`
  formula.
- Language runtimes, databases, and services go in the devenv of each project.
  The global exceptions are Go with its editor tools, Node.js for the MCP
  servers that start through `npx`, and the MySQL client tools for remote
  databases.
- Declare all runtime prerequisites in Nix. If Nix has no package, install the
  prerequisite with an idempotent nix-darwin activation script, as
  `modules/darwin/rosetta.nix` does.
- MakeMKV is a manual installation on the personal Mac. nixpkgs supports it
  only on Linux, and Homebrew disabled its macOS cask because it does not pass
  Gatekeeper.
- Neovim must not download plugins or tools at runtime. Do not add Lazy, Mason,
  `vim.pack`, or Treesitter downloads. Declare the dependencies in
  `packages/neovim.nix`.
- If a Mac has an installer-based `/opt/homebrew`, set
  `nix-homebrew.autoMigrate = lib.mkForce true` in its host module for the
  first activation only. Move the old `Library/Taps` aside before that
  activation. Remove the override after it.

## Homestar Console

- The Colima profile starts only on demand. Never make it a login service.
- Keep its Docker context isolated and its browser listener on loopback.
- Do not stop other runtimes. Do not change the networking or the firmware of
  Homestar for this client.
- Credentials never go in `connection.json` or in the private assets flake.

## Build and Activation

- Evaluate and build as the normal user, not with `sudo`. The private input
  uses the SSH agent of the user.
- After you change Nix files, run `nix fmt -- .`. The flake checks reject
  unformatted code.
- Run `workstation test` to check the flake and build the candidate for this
  Mac. If `workstation` is not installed, run
  `nix run path:.#workstation -- test`.
- Activation needs `sudo` and an interactive terminal. Ask Joseph to run
  `workstation activate`. Do not report that activation succeeded until
  `workstation status` shows that the candidate is selected and running.
- After activation, make sure that the changed command, application, setting,
  or file operates correctly.
- After a shell change, start a clean login shell. An inherited environment can
  hide startup errors:

  ```sh
  /usr/bin/env -i \
    HOME="$HOME" USER="$USER" LOGNAME="$USER" SHELL=/bin/zsh \
    TERM=xterm-256color PATH=/usr/bin:/bin:/usr/sbin:/sbin \
    /bin/zsh -lic exit
  ```

- Run `git diff --check` before you commit.
- Garbage collection is a separate maintenance task. Do not do it during
  activation or verification.
- If you change `packages/workstation.sh`, keep these limits:
  - It builds as the normal user.
  - It uses `sudo` only for activation.
  - It does not activate the configuration of a different host.
  - After activation, it makes sure that the candidate, the system profile,
    and `/run/current-system` are the same store path.

`README.md` has the manual steps for applications and the update procedures.
