# Dorne Keyboard Firmware

Custom Vial-QMK firmware configuration for the Dorne keyboard - a hand-wired split keyboard derived from an ergogen design (60 keys total).

## Quick Start

### Prerequisites

Install required tools:

```bash
# Debian/Ubuntu
sudo apt install gcc-avr avr-libc dfu-programmer git make

# Arch
sudo pacman -S avr-gcc avr-libc dfu-programmer git make

# macOS
brew install avr-gcc dfu-programmer git make
```

### Build Firmware

```bash
./build.sh build
```

First run will:
1. Clone Vial-QMK repository to `build/vial-qmk/`
2. Copy keyboard configuration files
3. Compile firmware
4. Output `.hex` and `.bin` files to `firmware/` directory

### Flash to Keyboard

```bash
./build.sh flash
```

Put your keyboard in bootloader mode by:
- Pressing the reset button on the Pro Micro, OR
- Using the QK_BOOT key (Tab key on layer 3 by default)

## Keyboard Specifications

- **Layout**: 60 keys (6 keys × 5 rows per side)
- **Controller**: 2× Arduino Pro Micro (ATmega32U4)
- **Connection**: I2C via TRRS cable
- **Firmware**: Vial-QMK (with real-time keymap editing support)
- **Hand Detection**: EE_HANDS (EEPROM-based)
- **Design Source**: Ergogen (see [`design/ergogen.yaml`](design/ergogen.yaml))

## Layout

```
Left Hand:                      Right Hand:
┌───┬───┬───┬───┬───┬───┐      ┌───┬───┬───┬───┬───┬───┐
│ 1 │ 2 │ 3 │ 4 │ 5 │ 6 │      │ 7 │ 8 │ 9 │ 0 │ - │ = │  Row 0 (Numbers)
├───┼───┼───┼───┼───┼───┤      ├───┼───┼───┼───┼───┼───┤
│Tab│ Q │ W │ E │ R │ T │      │ Y │ U │ I │ O │ P │Bsp│  Row 1
├───┼───┼───┼───┼───┼───┤      ├───┼───┼───┼───┼───┼───┤
│Esc│ A │ S │ D │ F │ G │      │ H │ J │ K │ L │ ; │ ' │  Row 2
├───┼───┼───┼───┼───┼───┤      ├───┼───┼───┼───┼───┼───┤
│Sft│ Z │ X │ C │ V │ B │      │ N │ M │ , │ . │ / │Sft│  Row 3
├───┼───┼───┼───┼───┼───┤      ├───┼───┼───┼───┼───┼───┤
│Ctl│GUI│Alt│ [ │Low│Spc│      │Ent│Ras│ \ │Lft│Dwn│Rgt│  Row 4 (Thumb)
└───┴───┴───┴───┴───┴───┘      └───┴───┴───┴───┴───┴───┘
```

### Layers

- **Layer 0 (Base)**: QWERTY layout
- **Layer 1 (Lower)**: Numbers, symbols, function keys
- **Layer 2 (Raise)**: Navigation and media controls
- **Layer 3 (Adjust)**: System controls (reset, etc.)

Access Lower/Raise by holding the respective thumb keys. Hold both for Adjust layer.

## Customization

### Edit Keymap

Edit the keymap file:
```bash
nano keyboard/dorne/keymaps/vial/keymap.c
```

Then rebuild:
```bash
./build.sh build
```

### Use Vial GUI

After flashing Vial-enabled firmware, download [Vial](https://get.vial.today) to edit your keymap in real-time without reflashing.

### Pin Configuration

Pin assignments in [`keyboard/dorne/config.h`](keyboard/dorne/config.h) are derived from the ergogen design:

- **Rows**: B6, F4, F5, F6, F7
- **Columns**: B5, B4, E6, D7, C6, D4
- **I2C**: D0 (SDA), D1 (SCL)

These should match your hand-wired build if following the ergogen PCB layout. If your wiring differs:

1. Update `MATRIX_ROW_PINS` and `MATRIX_COL_PINS` in `config.h`
2. Verify `DIODE_DIRECTION` (COL2ROW)
3. Update I2C pins if using different TRRS wiring
4. Rebuild and test

## Repository Structure

```
.
├── build.sh                   # Build automation script
├── keyboard/dorne/            # Keyboard configuration
│   ├── config.h              # Hardware configuration
│   ├── rules.mk              # Build rules
│   ├── info.json             # Layout metadata
│   ├── dorne.h               # Layout macro
│   ├── dorne.c               # Initialization code
│   └── keymaps/
│       ├── default/          # Standard QMK keymap
│       └── vial/             # Vial-enabled keymap (default)
├── build/                     # Build directory (gitignored)
└── firmware/                  # Compiled firmware output
```

## Available Commands

```bash
./build.sh build [keymap]    # Build firmware (default: vial)
./build.sh flash [keymap]    # Build and flash to keyboard
./build.sh clean             # Clean build artifacts
./build.sh full-clean        # Remove build directory
./build.sh help              # Show help message
```

## Troubleshooting

### Build Errors

**Missing dependencies**: Run the prerequisite installation commands above.

**Keyboard not found**: Verify `keyboard/dorne/` directory structure is intact.

### Flashing Issues

**Keyboard not detected**:
- Check USB cable connection
- Verify bootloader is in programming mode
- Try a different USB port

**Keys not working correctly**:
- Update pin definitions in `config.h` to match your wiring
- Verify diode direction setting
- Check TRRS cable connection between halves

### Split Communication (I2C)

**Right half not responding**:
- Check TRRS cable is fully inserted on both sides (all 4 contacts)
- Verify I2C pins D0/D1 are correctly wired to TRRS
- Check for 4.7kΩ pull-up resistors on SDA/SCL lines
- Ensure proper ground connection between halves
- Verify handedness is set correctly with EE_HANDS

## Additional Resources

- [QMK Documentation](https://docs.qmk.fm/)
- [Vial Documentation](https://get.vial.today/docs/)
- [Pro Micro Pinout](https://learn.sparkfun.com/tutorials/pro-micro--fio-v3-hookup-guide/hardware-overview-pro-micro)

## License

This project uses GPL-2.0-or-later license, consistent with QMK and Vial.
