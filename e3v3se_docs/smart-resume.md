# Smart Resume (Optional)

This fork integrates with the standalone [klipper-smart-resume](https://github.com/pank85/klipper-smart-resume) repository instead of duplicating its code inside Klipper core. It provides eval-mode G-code fast-forward and zero-Z-home print recovery (`SET_KINEMATIC_POSITION` + `G28 X Y`) with zero Klipper core patches required.

## Prerequisites

- Klipper with the [`gcode_shell_command`](https://github.com/dw-0/kiauh) extra installed (via KIAUH)
- `[force_move] enable_force_move: True` (installed automatically via `recovery_force_move.cfg`)
- A saved bed mesh profile named `default`
- Python 3.8+ (standard library only)

## Installation

Run the helper script from this repository to clone or update `pank85/klipper-smart-resume` and invoke its installer:

```sh
./scripts/install-smart-resume.sh
```

Environment overrides are supported if your layout differs:

| Variable | Default | Description |
| --- | --- | --- |
| `SMART_RESUME_REPO` | `https://github.com/pank85/klipper-smart-resume.git` | Git repository URL |
| `SMART_RESUME_DIR` | `$HOME/klipper-smart-resume` | Local clone destination |
| `PRINTER_DATA` | `$HOME/printer_data` | Klipper `printer_data` directory |

Then add these two includes to `~/printer_data/config/printer.cfg` and run `RESTART` in Klipper:

```ini
[include recovery_force_move.cfg]
[include smart_resume.cfg]
```

## Optional: Add to the E3V3SE Display Menu

To trigger Smart Resume directly from the Ender 3 V3 SE screen (`Misc` menu), add unused `[e3v3se_display MACRO<N>]` entries to your `printer.cfg` (or `screen.cfg`):

```ini
[e3v3se_display MACRO8]
gcode: SMART_RESUME
label: Smart resume
icon: 14

[e3v3se_display MACRO9]
gcode: SMART_RESUME_EVAL
label: Resume eval
icon: 14
```

## Optional: Moonraker Auto-Updates

To track updates in Mainsail/Fluidd via Moonraker, add this section to `~/printer_data/config/moonraker.conf`:

```ini
[update_manager klipper-smart-resume]
type: git_repo
primary_branch: main
path: ~/klipper-smart-resume
origin: https://github.com/pank85/klipper-smart-resume.git
install_script: install.sh
managed_services: klipper
```

## Macros

| Macro | Description |
| --- | --- |
| `SMART_RESUME_EVAL` | Dry-run preview: shows the detected file, stop line/byte, layer, `X/Y/Z`, temps, fan, dynamics, and active object without writing files or moving the printer. |
| `SMART_RESUME_BUILD` | Evaluates and builds `<name>_SMART_RESUME_L<layer>.gcode` (`NO_Z_HOME=1` by default) without starting the print. |
| `SMART_RESUME` | One-click recovery: evaluates, builds the resume G-code, and immediately starts printing (`NO_Z_HOME=1` by default). |

Optional parameters accepted by these macros: `FILE`, `LAYER`, `LINE`, `BYTE_POS`, `NO_Z_HOME` (default `1`), `Z_OVERRIDE`, and `Z_LIFT` (default `15`).

## Safety Checklist

- Verify bed adhesion before resuming if the bed cooled down.
- Remove any stray blob at the stop point once the nozzle softens (`170°C`) and lifts.
- Watch the first few seconds of resumed extrusion and adjust Z baby-step (`±0.05 mm`) if needed.
- Only pass `NO_Z_HOME=0` when Z physically slipped and `[safe_z_home]` is guaranteed clear of the print.
- Do **not** restart Klipper while a print is active.

For full details, CLI usage, and internals, see [pank85/klipper-smart-resume](https://github.com/pank85/klipper-smart-resume).
