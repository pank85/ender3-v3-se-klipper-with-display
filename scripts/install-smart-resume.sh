#!/usr/bin/env bash
# Install or update pank85/klipper-smart-resume into Klipper's config directory.
set -euo pipefail

SMART_RESUME_REPO="${SMART_RESUME_REPO:-https://github.com/pank85/klipper-smart-resume.git}"
SMART_RESUME_DIR="${SMART_RESUME_DIR:-$HOME/klipper-smart-resume}"
PRINTER_DATA="${PRINTER_DATA:-$HOME/printer_data}"

if ! command -v git >/dev/null 2>&1; then
    echo "Error: git is required to install klipper-smart-resume." >&2
    exit 1
fi

if [ -d "$SMART_RESUME_DIR/.git" ]; then
    echo "Updating klipper-smart-resume in $SMART_RESUME_DIR..."
    git -C "$SMART_RESUME_DIR" pull --ff-only
elif [ -e "$SMART_RESUME_DIR" ]; then
    echo "Error: $SMART_RESUME_DIR exists and is not a git repo." >&2
    exit 1
else
    echo "Cloning $SMART_RESUME_REPO into $SMART_RESUME_DIR..."
    git clone "$SMART_RESUME_REPO" "$SMART_RESUME_DIR"
fi

PRINTER_DATA="$PRINTER_DATA" "$SMART_RESUME_DIR/install.sh"

cat <<'EOF'

Optional: add Smart Resume to the E3V3SE display Misc menu (use a free MACRO#):

  [e3v3se_display MACRO8]
  gcode: SMART_RESUME
  label: Smart resume
  icon: 14

  [e3v3se_display MACRO9]
  gcode: SMART_RESUME_EVAL
  label: Resume eval
  icon: 14

See e3v3se_docs/smart-resume.md for full usage and Moonraker update_manager setup.
EOF
