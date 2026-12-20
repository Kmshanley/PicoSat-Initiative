#!/usr/bin/env bash
# Render the top and bottom of every board to out/<board dir>/{top,bottom}.png,
# for the board READMEs. Run as `nix develop -c ci/render.sh`, or name board
# directories (Hardware/OBCProto) to render only those.
#
# A board is Hardware/<dir>/<name>.kicad_pcb with a matching .kicad_pro, so
# backups, panels and mock-ups are skipped. Keep to one board per directory.
set -euo pipefail

cd "$(dirname "$0")/.."
[ $# -gt 0 ] || set -- Hardware/*/

render() {
  if [ -n "${DISPLAY:-}" ]; then
    kicad-cli pcb render "$@"
  else
    xvfb-run -a -s "-screen 0 1920x1080x24" kicad-cli pcb render "$@"
  fi
}

failed=0
for dir in "$@"; do
  dir=${dir%/}
  for pro in "$dir"/*.kicad_pro; do
    pcb=${pro%.kicad_pro}.kicad_pcb
    if ! grep -qsE '\((footprint|module) ' "$pcb"; then
      # Fine for a board not laid out yet (RF Board), but a README means
      # there are images to keep up.
      if [ -e "$dir/README.md" ] || [ ! -d "$dir" ]; then
        echo "::error::no board layout to render: $pcb"
        failed=1
      else
        echo "skip: $dir (no layout)"
      fi
      continue
    fi
    out=out/${dir#Hardware/}
    mkdir -p "$out"
    for side in top bottom; do
      png=$out/$side.png
      echo "== $png"
      # Zoomed out so overhanging connectors fit, then trimmed to the board.
      # `high` quality takes ten times as long and adds a grey floor.
      if ! { render --side "$side" --quality basic --zoom 0.75 -w 2000 --height 2000 -o "$png" "$pcb" &&
        magick "$png" -trim +repage "$png"; }; then
        echo "::error::render failed: $png"
        failed=1
      fi
    done
  done
done
exit "$failed"
