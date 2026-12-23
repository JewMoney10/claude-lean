# Claude Lean

A small launcher that opens [claude.ai](https://claude.ai) in a stripped-down Chromium window, for Linux machines with very little RAM and no working GPU.

It was made for a modified PlayStation Classic running Debian 12 (32-bit ARM, 1 GB RAM). It uses your normal Claude account, so there is no API key and no extra charge.

> Unofficial project. Not made by, affiliated with or endorsed by Anthropic, Sony or the Chromium project.

## Memory use

Measured on a PlayStation Classic (988 MB RAM) with the same chat open, one reading each:

| | Chromium app window | Claude Lean |
|---|---|---|
| RAM + swap | 520 MB | 332 MB |

That is about 36% less. Your numbers will vary, and long chats use more.

## Requirements

- Debian 12 or a similar Linux desktop
- Chromium: `sudo apt install chromium`

It has only been tried on a PlayStation Classic so far. Reports from other machines are welcome.

## Install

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

## How it saves memory

- Opens one app window and limits Chromium to as few page processes as it can
- Draws on the CPU and drops the separate graphics process. Debian's Chromium turns GPU drawing on by default, which does not help without a GPU
- Uses Chromium's low-end device mode and a 50 MB disk cache limit
- Turns off extensions, sync, translation, smooth scrolling and background extras

Chromium's security sandbox is left on.

## Troubleshooting

- **The window does not open:** run `sh claude-lean.sh` in a terminal to see the error.
- **It gets slow:** start a new chat. Long chats are the heaviest part.
- **You have a working GPU:** this launcher turns it off, so a normal Chromium window may run better for you.
- **Component updates are off** in this window. Keep Chromium itself up to date with `sudo apt update && sudo apt upgrade`.

## Uninstall

Close Claude Lean, then run:

```sh
sh claude-lean.sh --reset
rm -r ~/.local/share/claude-lean
rm ~/.local/share/applications/claude-lean.desktop
```

## License

MIT. See [LICENSE](LICENSE).
