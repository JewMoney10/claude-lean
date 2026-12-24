# Claude Lean

A small launcher that opens [claude.ai](https://claude.ai) in a stripped-down Chromium window, for Linux machines with very little RAM.

There are two versions:

- **Claude Lean** (`claude-lean.sh`) is made specifically for the PlayStation Classic running Debian, installed with donluca's [PSClassic-Debian](https://github.com/donluca/PSClassic-Debian). That system has 1 GB of RAM and no working GPU acceleration.
- **Claude Lean GPU** (`claude-lean-gpu.sh`) is for other small Linux machines that have a working GPU, such as a Raspberry Pi.

Both use your normal Claude account, so there is no API key and no extra charge.

> Unofficial project. Not made by, affiliated with or endorsed by Anthropic, Sony, the Chromium project or the PSClassic-Debian project.

## Which one to use

| File | Use it when |
|---|---|
| `claude-lean.sh` | You have a **PlayStation Classic running [PSClassic-Debian](https://github.com/donluca/PSClassic-Debian)**. Draws on the CPU and uses the least memory. |
| `claude-lean-gpu.sh` | The machine **has a working GPU**, such as a Raspberry Pi with its normal desktop. Uses more memory, because Chromium runs a separate graphics process. |

Not on a PlayStation Classic and not sure about your GPU? Run `sh claude-lean-gpu.sh --check`. If it finds no usable GPU, `claude-lean.sh` may still work for you, but it has only been tested on the PlayStation Classic.

The two install side by side, with separate menu entries and separate logins. Run only one at a time.

`claude-lean-gpu.sh` is new and has not been measured on real GPU hardware yet. Reports are welcome.

## Memory use

`claude-lean.sh`, measured on a PlayStation Classic running Debian 12 (988 MB RAM) with the same chat open, one reading each:

| | Chromium app window | Claude Lean |
|---|---|---|
| RAM + swap | 520 MB | 332 MB |

That is about 36% less. Your numbers will vary, and long chats use more.

## Requirements

- For `claude-lean.sh`: a PlayStation Classic with Debian installed through [PSClassic-Debian](https://github.com/donluca/PSClassic-Debian) (tested on Debian 12)
- For `claude-lean-gpu.sh`: Debian 12 or a similar Linux desktop with a working GPU
- Chromium: `sudo apt install chromium`

This project does not install Debian on the PlayStation Classic. Follow the PSClassic-Debian instructions for that first, and read its warnings: it backs up and then erases the console's built-in games partition.

## Install

These steps use `claude-lean.sh`. For the GPU version, use `claude-lean-gpu.sh` in its place.

1. Download `claude-lean.sh`.
2. Open a terminal in the folder you saved it to.
3. Run this as your normal user, without `sudo`:

   ```sh
   sh claude-lean.sh --install
   ```

4. Close any other Chromium windows. Running two copies uses up the memory you are trying to save.
5. Open **Claude Lean** from the applications menu, under Internet.
6. Sign in once. Claude Lean keeps its own login, separate from your regular Chromium.

## Commands

| Command | What it does |
|---|---|
| `sh claude-lean.sh` | Opens Claude |
| `sh claude-lean.sh --install` | Adds it to the applications menu |
| `sh claude-lean.sh --memory` | Shows the memory used by Claude Lean and by other Chromium windows |
| `sh claude-lean.sh --reset` | Signs out and clears its saved data (close it first) |
| `sh claude-lean-gpu.sh --check` | GPU version only: shows whether the machine has a usable GPU |

## How it saves memory

- Opens one app window and limits Chromium to as few page processes as it can
- `claude-lean.sh` only: draws on the CPU and drops the separate graphics process. Debian's Chromium turns GPU drawing on by default, which does not help without a GPU
- Uses Chromium's low-end device mode and a 50 MB disk cache limit
- Turns off extensions, sync, translation and background extras (and smooth scrolling in `claude-lean.sh`)

Chromium's security sandbox is left on.

## Troubleshooting

- **The window does not open:** run `sh claude-lean.sh` in a terminal to see the error.
- **It gets slow:** start a new chat. Long chats are the heaviest part.
- **It feels slow and you have a working GPU:** use `claude-lean-gpu.sh`.
- **The GPU version flickers or shows a blank window:** the graphics driver may be the problem. Use `claude-lean.sh`.
- **Component updates are off** in this window. Keep Chromium itself up to date with `sudo apt update && sudo apt install --only-upgrade chromium`. On a PlayStation Classic, avoid a full `apt upgrade` unless you have checked your free space first: running out of internal storage partway through can stop the desktop from starting.

## Uninstall

Close Claude Lean, then run:

```sh
sh claude-lean.sh --reset
rm -r ~/.local/share/claude-lean
rm ~/.local/share/applications/claude-lean.desktop
```

For the GPU version, use `claude-lean-gpu` in place of `claude-lean` in all three lines.

## License

MIT. See [LICENSE](LICENSE).
