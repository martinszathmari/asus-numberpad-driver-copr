# asus-numberpad-driver for Fedora

Fedora package of [asus-numberpad-driver](https://github.com/asus-linux-drivers/asus-numberpad-driver),
the driver for NumberPad on touchpads of Asus laptops.

## Installation

```bash
sudo dnf copr enable martinszathmari/asus-numberpad-driver
sudo dnf install asus-numberpad-driver
systemctl --user enable --now asus-numberpad-driver
```

If you installed the driver by its `install.sh`, uninstall it first.

The layout is detected automatically. Settings are in `~/.config/asus-numberpad-driver/numberpad_dev`.
Activation with a co-activator key (Shift, Control, Alt) does not work by default, because the package does
not allow the driver to read the keyboard.

Please report problems with the package here and problems with the driver
[upstream](https://github.com/asus-linux-drivers/asus-numberpad-driver/issues).

## How it is maintained

| Workflow | When | What |
|---|---|---|
| Update | daily | New release of the driver: updates the spec, tests it and builds it in COPR |
| Build | changes, weekly | Builds and tests the package for all supported versions of Fedora and rawhide; a change in `main` is then built in COPR |

Nothing has to be done by hand. GitHub sends an e-mail when something fails, and nothing is built in COPR then.

Test locally: `ci/build.sh 45`

## One-time setup

1. In COPR create the project `asus-numberpad-driver` with chroots fedora-44, fedora-45 and fedora-rawhide
   (x86_64 and aarch64) and *Follow Fedora branching*.
2. Add the package `asus-numberpad-driver`: source type SCM, clone URL of this repository, committish `main`,
   method `make srpm`, auto-rebuild disabled (the workflows start the builds).
3. In *Settings / Integrations* of the project copy the custom webhook URL, replace the package name in it
   and save it here as the secret `COPR_WEBHOOK`.
   Anyone who knows the URL can start a build, but cannot change what is built.
4. Save the COPR user name as the variable `COPR_OWNER`.

API token of COPR is not needed.
