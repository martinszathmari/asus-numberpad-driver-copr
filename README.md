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
| Update | daily | New release of the driver: updates the spec, tests it, builds it in the testing COPR and opens an issue |
| Build | changes, weekly | Builds and tests the package for all supported versions of Fedora and rawhide |
| Publish to stable | manually | Builds the version from `main` in the stable COPR and closes the issue |

The only manual step is to try the version from the testing COPR on a laptop and to run *Publish to stable*.
The issue with the label `publish` (GitHub sends an e-mail about it) says when a version is waiting for that.
GitHub also sends an e-mail when something fails.

Test locally: `ci/build.sh 45`

## One-time setup

1. In COPR create projects `asus-numberpad-driver-testing` and `asus-numberpad-driver` with chroots fedora-44,
   fedora-45 and fedora-rawhide (x86_64 and aarch64).
2. In both add the package `asus-numberpad-driver`: source type SCM, clone URL of this repository, method
   `make srpm`, auto-rebuild disabled (the workflows start the builds). Committish is `main` for testing and `stable` for the other one.
3. In *Settings / Integrations* of both projects copy the custom webhook URL, replace the package name in it
   and save it here as the secret `COPR_TESTING_WEBHOOK` or `COPR_STABLE_WEBHOOK`.
   Anyone who knows the URL can start a build, but cannot change what is built.
4. Save the COPR user name as the variable `COPR_OWNER`.

API token of COPR is not needed.
