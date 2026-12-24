#!/bin/sh
# Claude Lean GPU - opens claude.ai in a stripped-down Chromium window for
# low-memory machines that HAVE a working GPU, such as a Raspberry Pi.
# No GPU? Use claude-lean.sh instead. Uses your normal Claude account.
#   sh claude-lean-gpu.sh --install    add it to the applications menu
#   sh claude-lean-gpu.sh              open it now
#   sh claude-lean-gpu.sh --check      see whether this machine has a usable GPU
#   sh claude-lean-gpu.sh --memory     show how much memory it is using
#   sh claude-lean-gpu.sh --reset      sign out and clear its saved data
set -u

URL="https://claude.ai/new"
# Not named claude-lean-gpu: claude-lean.sh would mistake it for its own.
PROFILE="${XDG_CONFIG_HOME:-$HOME/.config}/gpu-claude-lean"
DEST="$HOME/.local/share/claude-lean-gpu/claude-lean-gpu.sh"

# A render node means Linux has a graphics driver that programs can draw with.
has_gpu() {
    for node in /dev/dri/renderD*; do [ -e "$node" ] && return 0; done
    return 1
}

in_use() { pgrep -u "$(id -u)" -f -- "--user-data-dir=$PROFILE" ; }

if [ "$(id -u)" -eq 0 ]; then
    echo "Run this as your normal user, without sudo." >&2
    exit 1
fi

case "${1:-}" in
--install)
    mkdir -p "$(dirname "$DEST")" "$HOME/.local/share/applications"
    [ "$(readlink -f "$0")" = "$(readlink -f "$DEST")" ] || cp "$0" "$DEST"
    chmod 755 "$DEST"
    cat > "$HOME/.local/share/applications/claude-lean-gpu.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Claude Lean GPU
Comment=Claude in a low-memory Chromium window, drawn by the GPU
Exec=/bin/sh "$DEST"
Icon=chromium
Terminal=false
Categories=Network;
EOF
    echo "Installed. Look for Claude Lean GPU in the applications menu, under Internet."
    exit 0 ;;
--check)
    if ! has_gpu; then
        echo "No usable GPU found. Use claude-lean.sh on this machine."
        exit 1
    fi
    name=""
    if command -v glxinfo >/dev/null; then
        name=$(glxinfo -B 2>/dev/null | sed -n 's/^OpenGL renderer string: //p')
    fi
    case "$name" in
    "")  echo "A graphics driver is present. For the GPU's name, install mesa-utils and run this again." ;;
    *llvmpipe*|*softpipe*|*SwiftShader*)
         echo "Graphics are being drawn by the CPU ($name). Use claude-lean.sh on this machine."
         exit 1 ;;
    *)   echo "GPU found: $name" ;;
    esac
    exit 0 ;;
--memory)
    # Counts swap as well as RAM. The exact figures (smaps) can be unreadable for
    # Chromium's sandboxed page processes; those are estimated from statm/status.
    page=$(($(getconf PAGESIZE) / 1024))
    main=$(in_use | tr '\n' ' ')
    ps -u "$(id -u)" -o pid=,ppid=,comm= | awk -v main="$main" -v page="$page" '
        BEGIN { n = split(main, m, " "); for (i = 1; i <= n; i++) lean[m[i]] = 1 }
        { pid[NR] = $1; parent[$1] = $2; name[$1] = $3 }
        END {
            do {    # anything started by a Claude Lean GPU process belongs to it
                again = 0
                for (i = 1; i <= NR; i++)
                    if (!(pid[i] in lean) && (parent[pid[i]] in lean)) { lean[pid[i]] = 1; again = 1 }
            } while (again)
            for (i = 1; i <= NR; i++) {
                p = pid[i]; g = (p in lean) ? 1 : (name[p] ~ /^chrom/) ? 2 : 0
                if (!g) continue
                exact = 0; r = 0; w = 0; file = "/proc/" p "/smaps"
                while ((getline line < file) > 0) {
                    if (line ~ /^Pss:/) { split(line, f, " "); r += f[2]; exact = 1 }
                    else if (line ~ /^SwapPss:/) { split(line, f, " "); w += f[2] }
                }
                close(file)
                if (!exact) {
                    file = "/proc/" p "/statm"
                    if ((getline line < file) > 0) { split(line, f, " "); r = (f[2] - f[3]) * page }
                    close(file)
                    file = "/proc/" p "/status"
                    while ((getline line < file) > 0)
                        if (line ~ /^VmSwap:/) { split(line, f, " "); w = f[2] }
                    close(file)
                }
                if (r + w == 0) continue
                ram[g] += r; swap[g] += w; if (!exact) guess[g]++
                count[g]++
            }
            show("Claude Lean GPU", 1); show("Other Chromium windows", 2)
        }
        function show(label, g) {
            if (!count[g]) { print label ": not running"; return }
            printf "%s: about %d MB (%d MB in RAM, %d MB in swap), %d processes, %d estimated\n", label,
                (ram[g] + swap[g]) / 1024, ram[g] / 1024, swap[g] / 1024, count[g], guess[g]
        }'
    exit 0 ;;
--reset)
    if in_use >/dev/null; then echo "Close Claude Lean GPU first." >&2; exit 1; fi
    rm -rf -- "$PROFILE"
    echo "Cleared. You will need to sign in again next time."
    exit 0 ;;
"") ;;
*)  echo "Unknown option: $1" >&2; exit 1 ;;
esac

BROWSER=$(command -v chromium || command -v chromium-browser) || {
    echo "Chromium was not found. Install it with: sudo apt install chromium" >&2
    exit 1
}

# One window, one page process
set -- --app="$URL" --user-data-dir="$PROFILE" --process-per-site --renderer-process-limit=1

# Draw pages with the GPU. Chromium still falls back to the CPU by itself if it
# knows the graphics driver is faulty.
set -- "$@" --enable-gpu-rasterization
has_gpu || echo "Warning: no usable GPU found. claude-lean.sh will work better here." >&2

# Smaller caches
set -- "$@" --enable-low-end-device-mode --disk-cache-size=52428800

# Background extras Claude does not need
set -- "$@" --disable-extensions --disable-sync --disable-component-update \
    --disable-background-networking --disable-breakpad --no-first-run --no-default-browser-check \
    --disable-features=Translate,MediaRouter,OptimizationHints,Prerender2,SpareRendererForSitePerProcess,GlobalMediaControls,AutofillServerCommunication,BackForwardCache

exec "$BROWSER" "$@"
