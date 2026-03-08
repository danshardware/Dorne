# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Dorne is a custom split keyboard firmware configuration based on the Jorne keyboard with additional keys (60 keys total). The keyboard is hand-wired and runs on 2 Arduino Pro Micros (atmega32u4). This repository contains only the keyboard configuration files and build automation - the actual Vial-QMK firmware is cloned during the build process.

The design is derived from an ergogen YAML configuration stored in [`design/ergogen.yaml`](design/ergogen.yaml).

### Key Layout
- **5 rows × 6 columns per side** = 30 keys per side
- **Total**: 60 keys across split keyboard
- Row 4 includes the thumb cluster keys

## Repository Structure

```
.
├── build.sh                    # Main build automation script
├── keyboard/dorne/             # Keyboard configuration directory
│   ├── config.h               # Hardware configuration (pins, USB, Vial settings)
│   ├── rules.mk               # Build rules and feature flags
│   ├── info.json              # Keyboard metadata and physical layout
│   ├── dorne.h                # Keyboard layout macro definition
│   ├── dorne.c                # Keyboard initialization code
│   └── keymaps/
│       ├── default/           # Standard QMK keymap
│       │   └── keymap.c
│       └── vial/              # Vial-enabled keymap (default build target)
│           ├── keymap.c
│           ├── config.h       # Vial-specific configuration
│           ├── rules.mk       # Vial feature flags
│           └── vial.json      # Vial layout definition for GUI
├── build/                     # Created during build (contains Vial-QMK clone)
└── firmware/                  # Output directory for compiled .hex/.bin files
```

## Build Commands

The `build.sh` script automates all build operations:

### Build firmware
```bash
./build.sh build [keymap]
```
- Default keymap is `vial` if not specified
- First run: clones Vial-QMK to `build/vial-qmk/`
- Copies keyboard files from `keyboard/dorne/` to Vial-QMK
- Compiles firmware and outputs to `firmware/` directory

### Flash firmware to keyboard
```bash
./build.sh flash [keymap]
```
- Builds firmware then flashes to keyboard
- Keyboard must be in bootloader mode (press reset button or use QK_BOOT key)

### Clean build artifacts
```bash
./build.sh clean           # Clean compiled files only
./build.sh full-clean      # Remove entire build/ directory including Vial-QMK
```

## Modifying Keymaps

Keymaps are **easy to modify** as per design requirements:

### Vial Keymap (recommended)
1. Edit [`keyboard/dorne/keymaps/vial/keymap.c`](keyboard/dorne/keymaps/vial/keymap.c)
2. Run `./build.sh build` to compile
3. Flash to keyboard with `./build.sh flash`
4. Use Vial GUI (https://get.vial.today) for real-time keymap changes without reflashing

### Default Keymap
1. Edit [`keyboard/dorne/keymaps/default/keymap.c`](keyboard/dorne/keymaps/default/keymap.c)
2. Run `./build.sh build default` to compile
3. Flash to keyboard

### Adding New Layers
Both keymaps use 4 layers by default:
- `_BASE`: Main QWERTY layer
- `_LOWER`: Numbers, symbols, function keys
- `_RAISE`: Navigation and media keys
- `_ADJUST`: Accessed by holding both LOWER and RAISE

Add new layers by:
1. Adding enum value in `keymap.c`
2. Defining layer in `keymaps` array
3. Adding layer access keys (e.g., `MO(_NEWLAYER)`)

## Hardware Configuration

### Pin Assignments
Current pin configuration in [`keyboard/dorne/config.h`](keyboard/dorne/config.h) (derived from ergogen design):
- **Row pins**: B6, F4, F5, F6, F7 (rows 0-4)
- **Column pins**: B5, B4, E6, D7, C6, D4 (columns 1-6)
- **I2C communication** (TRRS): D0 (SDA), D1 (SCL)
- **Hand detection**: EE_HANDS (stored in EEPROM)

These pin assignments match the ergogen PCB design and are production-ready.

### Matrix Verification
The matrix is defined as 10 rows × 6 columns (5 rows × 6 columns per side). This configuration is derived from the ergogen design and should match the physical hand-wired build.

If pins need adjustment:
1. Verify physical wiring matches ergogen design
2. Update `MATRIX_ROW_PINS` and `MATRIX_COL_PINS` in [`keyboard/dorne/config.h`](keyboard/dorne/config.h)
3. Verify `DIODE_DIRECTION` matches physical diode orientation (COL2ROW)
4. Update I2C pins if using different TRRS wiring
5. Rebuild and test firmware

## Vial Configuration

### Vial UID
Each keyboard needs a unique 8-byte identifier in [`keyboard/dorne/config.h`](keyboard/dorne/config.h:45):
```c
#define VIAL_KEYBOARD_UID {0x12, 0x34, 0x56, 0x78, 0x9A, 0xBC, 0xDE, 0xF0}
```
Generate a new UID if sharing this configuration publicly.

### Vial Unlock Combo
Unlock keyboard in Vial by pressing top-left and top-right keys simultaneously (Row 0, Col 0 on each side).

### Vial Insecure Mode
Development builds use `VIAL_INSECURE` mode (enabled in [`keyboard/dorne/keymaps/vial/config.h`](keyboard/dorne/keymaps/vial/config.h)). Remove this line for production builds to enable secure mode.

## Optional Features

Uncomment in [`keyboard/dorne/rules.mk`](keyboard/dorne/rules.mk) to enable:
- **RGB underglow**: Requires `RGB_DI_PIN` definition in `config.h`
- **OLED displays**: Enable `OLED_ENABLE = yes`
- **Rotary encoders**: Enable `ENCODER_ENABLE = yes` and define pins
- **WPM counter**: Enable `WPM_ENABLE = yes`

## Build Prerequisites

Install before first build:
```bash
# Debian/Ubuntu
sudo apt install gcc-avr avr-libc dfu-programmer git make

# Arch
sudo pacman -S avr-gcc avr-libc dfu-programmer git make

# macOS
brew install avr-gcc dfu-programmer git make
```

The build script checks for these dependencies automatically.

## Troubleshooting

### Build fails with "keyboard not found"
Ensure `keyboard/dorne/` directory structure is intact and matches the repository layout above.

### Keyboard not detected after flashing
1. Verify bootloader is `caterina` (Pro Micro default)
2. Check USB cable and connection
3. Confirm correct handedness detection (SPLIT_HAND_PIN or EE_HANDS)

### Keys not registering correctly
1. Verify pin definitions match physical wiring
2. Check diode direction (`COL2ROW` vs `ROW2COL`)
3. Test matrix with QMK debug mode: add `CONSOLE_ENABLE = yes` to `rules.mk`

### I2C communication issues between halves
1. Verify TRRS cable is fully inserted on both sides (all 4 contacts)
2. Check I2C pins D0 (SDA) and D1 (SCL) are correctly wired
3. Verify 4.7kΩ pull-up resistors on SDA and SCL lines (may be built into Pro Micro)
4. Check for shorts between I2C lines and power/ground
5. Try reducing I2C speed in `config.h` if experiencing communication errors

## Architecture Notes

### Build Process Flow
1. `build.sh` clones Vial-QMK to `build/vial-qmk/` (first run only)
2. Copies `keyboard/dorne/` → `build/vial-qmk/keyboards/dorne/`
3. Runs `make dorne:vial` inside Vial-QMK directory
4. Copies resulting `.hex`/`.bin` files to `firmware/` directory

### Why This Structure?
- **Separation of concerns**: Keyboard config is version-controlled separately from QMK
- **Easy updates**: Pull latest Vial-QMK without affecting keyboard config
- **Clean repository**: Build artifacts isolated in `build/` (gitignored)
- **Multiple keyboards**: Can add more keyboard configs in `keyboard/` directory

### Keymap Philosophy
The default keymaps prioritize:
- **QWERTY base** for familiarity
- **Layer access via thumb keys** (LOWER/RAISE)
- **Number row on Row 0** (primary reason for Dorne over Jorne)
- **Symmetric layout** where possible (muscle memory across halves)

## Common Development Tasks

### Adding a new feature (e.g., RGB)
1. Uncomment `RGBLIGHT_ENABLE = yes` in [`keyboard/dorne/rules.mk`](keyboard/dorne/rules.mk)
2. Add pin definition in [`keyboard/dorne/config.h`](keyboard/dorne/config.h):
   ```c
   #define RGB_DI_PIN D3
   #define RGBLED_NUM 54
   #define RGBLED_SPLIT { 27, 27 }
   ```
3. Rebuild: `./build.sh build`

### Testing a different keymap
1. Create new directory: `keyboard/dorne/keymaps/test/`
2. Copy `keymap.c` from existing keymap as template
3. Build: `./build.sh build test`

### Updating to latest Vial-QMK
```bash
cd build/vial-qmk
git pull
cd ../..
./build.sh build
```

## Ergogen Integration

The keyboard was designed in Ergogen. If Ergogen YAML is available:
- Store it in `design/dorne.yaml` for reference
- Use it to verify physical dimensions match `info.json` layout coordinates
- Update key positions in [`keyboard/dorne/info.json`](keyboard/dorne/info.json) if physical changes occur

## Split Keyboard Specifics

### Communication Protocol
The keyboard uses **I2C** for split communication between halves via TRRS cable:
- **SDA**: D0 (pin 3 on Pro Micro)
- **SCL**: D1 (pin 2 on Pro Micro)
- **GND**: Shared ground via TRRS
- **VCC**: Shared power via TRRS

I2C is faster and more reliable than serial for split keyboards.

### Handedness Detection
Currently configured to use **EE_HANDS** (EEPROM handedness):
- Requires one-time EEPROM flashing per side to set handedness
- Firmware is identical for both halves
- Alternative methods available in [`keyboard/dorne/config.h`](keyboard/dorne/config.h):
  - **MASTER_LEFT/MASTER_RIGHT**: Hardcode handedness in firmware
  - **SPLIT_HAND_PIN**: Auto-detect based on a pin state (requires free pin)

### Setting Handedness with EE_HANDS
After flashing firmware to both halves, set handedness once:

**Left half:**
```bash
echo "#define EE_HANDS" > /tmp/eehands.h && avrdude -p atmega32u4 -c avr109 -P /dev/ttyACM0 -U eeprom:w:0x00:m
```

**Right half:**
```bash
echo "#define EE_HANDS" > /tmp/eehands.h && avrdude -p atmega32u4 -c avr109 -P /dev/ttyACM0 -U eeprom:w:0x01:m
```

Or use QMK's built-in commands after flashing.

### Flashing Both Halves
1. Flash left half: Connect left Pro Micro, run `./build.sh flash`
2. Flash right half: Connect right Pro Micro, run `./build.sh flash`
3. Set handedness for each half using EE_HANDS method above
4. Same firmware binary works for both halves
