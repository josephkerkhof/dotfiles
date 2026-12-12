# Homestar iDRAC 6 Console

`homestar-console` runs Dell's Java viewer for the Homestar iDRAC 6 in a
dedicated Colima VM. The viewer shows in the browser at
`http://127.0.0.1:5800`. It operates when Ubuntu on Homestar is off. Keep the
iDRAC NIC Selection on **Shared**.

## Use

Before the first use on each Mac, run `homestar-console configure` in a
terminal. Then use **Homestar Console** from Spotlight, or these commands:

```sh
homestar-console               # start the VM and the viewer, then open the browser
homestar-console status
homestar-console logs          # last 150 container log lines, credentials redacted
homestar-console stop          # remove the console container and its credential copies
homestar-console runtime-stop  # stop the VM; refused while a container runs
```

When you close the browser tab, the console continues to run. After you change
the credentials, run `stop`, then start the console again.

## Limits

- The Dell viewer gets the password as a Java argument inside the VM. Thus,
  each user of the Docker daemon of this profile can read the password.
- The image removes the Java security policy, and the viewer download does not
  check HTTPS certificates. The legacy iDRAC firmware needs these settings.
  They apply only inside the container.
- Virtual media is not available. No ISO folder is mounted.
- The clipboard does not go to Homestar. The browser clipboard goes to the
  container desktop, not to the Dell KVM. For a large quantity of text, use SSH
  when Ubuntu runs.

## Test a Candidate Before Activation

Use the connection metadata of the candidate. Build the system first, so that
the generated file is in the store:

```sh
connection_file=$(nix eval --raw path:.#darwinConfigurations.personal.config.home-manager.users.joseph.xdg.configFile.\"homestar-console/connection.json\".source)
HOMESTAR_CONSOLE_CONNECTION="$connection_file" nix run path:.#homestar-console
```

For the work configuration, use `work` in the attribute path.

## Troubleshooting

- A browser page does not show that the iDRAC login succeeded. Use `status` and
  `logs`. The viewer download needs the iDRAC HTTPS port. The console needs TCP
  port 5900 from the VM. The iDRAC address can be different from the Ubuntu
  address.
- If Safari gets to iDRAC but an agent-started console gets `No route to host`,
  run `stop` and `runtime-stop`. Then start the console from a terminal.
  The macOS local-network permission applies to the process that starts the
  VM. A test from a terminal does not show the permission state of the
  Spotlight app.
- If a different process uses port 5800, the console does not start. Stop that
  process. Do not make the viewer available on the LAN.

## Update the Image

Change the image digest in `homestar-console.py` only after you review the new
image. Then do a test of Java, the browser connection, and a real iDRAC
session.
