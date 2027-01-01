<!-- markdownlint-disable-next-line MD041 -->

[![Build Firmware](https://github.com/Atomique13/ender3-v3-se-klipper-with-display/actions/workflows/build-firmware.yaml/badge.svg)](https://github.com/Atomique13/ender3-v3-se-klipper-with-display/actions/workflows/build-firmware.yaml)

# Modified Klipper for the Creality Ender 3 V3 SE (with Display Support)

This fork (`pank85/ender3-v3-se-klipper-with-display`) builds on [jpcurti/ender3-v3-se-klipper-with-display](https://github.com/jpcurti/ender3-v3-se-klipper-with-display) to run [Klipper](https://www.klipper3d.org/) on the **Creality Ender 3 V3 SE** with full support for the stock screen—no hardware modification or display firmware reflash required.

It combines the [E4ST2W3ST serial bridge](https://github.com/Klipper3d/klipper/commit/6469418d73be6743a7130b50fdb5a57d311435ca) with a Python display interface forked from [0xD34D/klipper_ender3_v3_se](https://github.com/0xD34D/klipper_ender3_v3_se) and [jpcurti/E3V3SE_display_klipper](https://github.com/jpcurti/E3V3SE_display_klipper).

## Key Features & Fork Enhancements

- **Selectable `ui_theme` (`modern` | `classic`)**: Switch between the redesigned dark-slate TJC3224 UI (`modern`, default) in `klippy/extras/e3v3se_display.py` and the original upstream `jpcurti` UI (`classic`) in `klippy/extras/e3v3se_display_classic.py`.
- **Modern dark-slate TJC3224 UI**: Cohesive 240x320 RGB565 palette with sky/cyan active accents, warm amber heating accents, emerald ready/complete indicators, framed header/status bar, nozzle/bed temperature cards, horizontal progress bar with percent badge, and compact `font_6x12` typography across Main, Print, and Menu screens.
- **`prtouch.py` probe compatibility fix**: Updated `PRTouchZOffsetWrapper` to read `z_probe.test_x` / `z_probe.test_y` / `z_probe.test_z` from Klipper's probe result object instead of indexing `z_probe[2]`.
- **Configurable `update_interval`**: Optional `update_interval` (float seconds, default `1.0`, minimum `0.5`) in `[e3v3se_display]` to control periodic status refresh traffic on the serial bridge while keeping knob/button input event-driven.
- **Smart Resume integration**: Optional one-click eval-mode, zero-Z-home print recovery powered by [pank85/klipper-smart-resume](https://github.com/pank85/klipper-smart-resume).

## Smart Resume (Zero-Z-Home Print Recovery)

> **Standalone repository:** **[https://github.com/pank85/klipper-smart-resume](https://github.com/pank85/klipper-smart-resume)**

This fork integrates with **[pank85/klipper-smart-resume](https://github.com/pank85/klipper-smart-resume)** without duplicating it inside Klipper core or requiring core patches.

When a print fails or stops mid-job, Smart Resume evaluates the G-code up to the stop point and builds a recovery file that resumes from the exact interrupted state—**avoiding Z homing** (which would crash the toolhead or gantry into the part on the bed). By default (`NO_Z_HOME=1`), it restores the toolhead's Z coordinate via `SET_KINEMATIC_POSITION`, lifts clear of the print, homes only `X` and `Y` (`G28 X Y`), restores temperatures/fan/dynamics/active object, and continues printing.

### Smart Resume Macros

| Macro | Description |
| ----- | ----------- |
| `SMART_RESUME_EVAL` | Dry-run preview: reports the detected file, stop line/byte, layer, `X/Y/Z`, temps, fan, dynamics, and active object without writing files or moving the printer. |
| `SMART_RESUME_BUILD` | Evaluates and writes `<name>_SMART_RESUME_L<layer>.gcode` (`NO_Z_HOME=1` by default) without starting the print. |
| `SMART_RESUME` | One-click recovery: evaluates, builds the resume G-code, and immediately starts printing (`NO_Z_HOME=1` by default). |

### Install Smart Resume

Run the helper script from this repository:

```sh
./scripts/install-smart-resume.sh
```

Then include `recovery_force_move.cfg` and `smart_resume.cfg` in `printer.cfg` (and optionally add `[e3v3se_display MACRO<N>]` entries to trigger `SMART_RESUME` / `SMART_RESUME_EVAL` from the screen's `Misc` menu).

For prerequisites, environment overrides, Moonraker `update_manager` config, and safety notes, see [`e3v3se_docs/smart-resume.md`](e3v3se_docs/smart-resume.md).

## Quick Install

### Using pre-built binaries

Copy the `.bin` file from a [release](https://github.com/jpcurti/ender3-v3-se-klipper-with-display/releases) to a FAT32-formatted SD card and flash it like standard Klipper firmware.

> [!IMPORTANT]
> Rename the `.bin` file differently from the last flashed binary, otherwise the printer will ignore it.

### Building from source

```sh
git clone https://github.com/pank85/ender3-v3-se-klipper-with-display
cd ender3-v3-se-klipper-with-display
make menuconfig
```

In `make menuconfig`, enable the serial bridge for **USART2** and the Ender 3 V3 SE parameters:

![make menuconfig serial bridge](e3v3se_docs/images/klipper_make_menuconfig_serial_bridge.png)

> [!IMPORTANT]
> If your printer has the newer motherboard revision (`CR4NS200320C14` under `Control > Info > Hardware version`), set:
> - Processor model: `STM32F401`
> - Bootloader offset: `64KB bootloader`
>
> Place the firmware `.bin` inside a folder named `STM32F4_UPDATE` on the SD card instead of the root directory.

Build with `make`, copy `out/klipper.bin` to the SD card, and flash.

## Configuration

Add `[e3v3se_display]` to your `printer.cfg`:

```ini
[e3v3se_display]
language: english
logging: False
update_interval: 1.0
ui_theme: modern
```

| Option | Default | Description |
| ------ | ------- | ----------- |
| `language` | `english` | Display language (`chinese`, `english`, `german`, `russian`, `french`, `turkish`, `spanish`, `italian`, `portuguese`, `japanese`, `korean`) |
| `logging` | `False` | Enable debug logging for the display module |
| `update_interval` | `1.0` | Display status refresh interval in seconds (minimum `0.5`). Knob and button input remain event-driven. |
| `ui_theme` | `modern` | Display UI theme: `modern` (dark-slate layout) or `classic` (upstream `jpcurti` layout) |

### Custom Macros

The `Misc` menu on the screen lists custom Klipper macros defined via `[e3v3se_display MACRO<N>]` (where `<N>` is a unique number per macro):

| Property | Type | Required | Description |
| -------- | ---- | -------- | ----------- |
| `label` | Text | Yes | Text displayed on the screen |
| `icon` | Integer | No | Internal firmware icon ID (default: `14`) |
| `gcode` | Text | Yes | G-code to run when selected (e.g. `G28`) |

Example:

```ini
[e3v3se_display MACRO1]
gcode: LOAD_FILAMENT
label: Load filament
icon: 14

[e3v3se_display MACRO2]
gcode: UNLOAD_FILAMENT
label: Unload filament
icon: 14

[e3v3se_display MACRO3]
gcode: CALIBRATE_Z_OFFSET
label: Calibrate Z offset
icon: 12

[e3v3se_display MACRO4]
gcode: CALIBRATE_BED_MESH
label: Calibrate bed mesh
icon: 29

[e3v3se_display MACRO5]
gcode: CLEAN_NOZZLE
label: Clean nozzle
icon: 9
```

To browse available icon IDs, run `ENDER_SE_DISPLAY_ICON_FINDER` in your Klipper console.

## Supported Features

| Feature | Status |
| ------- | ------ |
| Print file | &check; |
| Tune print | &check; |
| Pause/continue print | &check; |
| Stop print | &check; |
| Move Axis | &check; |
| Home Axis | &check; |
| Set Z offset | &check; |
| Disable step motors | &check; |
| Preheat bed | &check; |
| Cooldown | &check; |
| Set nozzle temperature | &check; |
| Set bed temperature | &check; |
| Manual probe popup | &check; |
| Custom macros menu | &check; |
| Set max speed | &cross; |
| Set max acceleration | &cross; |
| Set steps per-mm | &cross; |

Unsupported features display an unavailable pop-up on the screen.

## Important

- This project targets **E3V3SE display firmware 1.0.6**. Other versions may move assets inside display memory and break the UI mapping. Firmware downloads are on the [Creality website](https://www.creality.com/pages/download-ender-3-v3-se), with update instructions on [YouTube](https://www.youtube.com/watch?v=8oRuCusCyUM&ab_channel=CrealityAfter-sale).

## FAQ

### Printer is not flashing the `.bin`

Rename the binary differently from the previously flashed file (see [Using pre-built binaries](#using-pre-built-binaries)).

### Display looks garbled after installing

Verify that **E3V3SE display firmware 1.0.6** is installed (see [Important](#important)).

### Bugs or questions

For upstream display issues, see [jpcurti/ender3-v3-se-klipper-with-display issues](https://github.com/jpcurti/ender3-v3-se-klipper-with-display/issues) and [discussions](https://github.com/jpcurti/ender3-v3-se-klipper-with-display/discussions).

## Credits & Related Projects

- [DWIN_T5UIC1_LCD](https://github.com/odwdinc/DWIN_T5UIC1_LCD) — Base Python LCD class for Ender 3 V2
- [E4ST2W3ST serial bridge commit](https://github.com/Klipper3d/klipper/commit/6469418d73be6743a7130b50fdb5a57d311435ca) — MCU USB-to-display serial bridge
- [0xD34D/klipper_ender3_v3_se](https://github.com/0xD34D/klipper_ender3_v3_se) — Base Ender 3 V3 SE Klipper fork
- [jpcurti/E3V3SE_display_klipper](https://github.com/jpcurti/E3V3SE_display_klipper) — Python interface for the E3V3SE display
- [pank85/klipper-smart-resume](https://github.com/pank85/klipper-smart-resume) — Standalone Smart Resume print recovery
- [Klipper documentation](https://www.klipper3d.org) · [Moonraker](https://github.com/arksine/moonraker) · [OctoPrint](https://octoprint.org/)
