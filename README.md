# Smart Sleep

A macOS LaunchDaemon that keeps a MacBook awake while on AC power, even with the lid closed, and restores normal sleep behavior on battery.

Helpful to keep your agents running when you're away but not destroy your computer's battery.

`src/smart-sleep.sh` listens to `pmset -g pslog`, which blocks and emits a line on every power-source event (no polling). On each event:

- **On AC:** sets `disablesleep 1`, then runs `caffeinate -u -t 2` to promote the machine to a full wake in case it was dark-woken with the lid closed.
- **On battery:** sets `disablesleep 0`; if the clamshell is closed (checked via `ioreg`), runs `pmset sleepnow` so the machine sleeps immediately.

The LaunchDaemon (`src/com.rayhanadev.smart-sleep.plist`) runs the script as root at boot and restarts it if it exits.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/rayhanadev/smart-sleep/main/scripts/install.sh | sudo bash
```

[Read the install script](scripts/install.sh) before piping it into a root shell!

Or from a checkout:

```sh
git clone https://github.com/rayhanadev/smart-sleep.git
cd smart-sleep
sudo bash scripts/install.sh
```

Both methods install the script to `/usr/local/bin/smart-sleep`, the daemon to `/Library/LaunchDaemons/com.rayhanadev.smart-sleep.plist`, and start it immediately.

Verify:

```sh
pmset -g | grep SleepDisabled   # 1 on AC, 0 on battery
```

## Uninstall

```sh
curl -fsSL https://raw.githubusercontent.com/rayhanadev/smart-sleep/main/scripts/uninstall.sh | sudo bash
```

Or from a checkout: `sudo bash scripts/uninstall.sh`

Removes both installed files and resets `disablesleep` to 0, restoring stock sleep behavior.

## Caveats

- While on AC, the machine will not sleep at all — Apple menu → Sleep is also disabled. Don't put the laptop in a bag with the charger attached.
- `disablesleep` is an undocumented pmset setting; a future macOS release could change its behavior. Tested on macOS 27 Golden Gate Beta 3.

## License

[MITNC-1.0](LICENSE)
