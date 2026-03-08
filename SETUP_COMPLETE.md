# Dorne Keyboard - Setup Complete

Your Dorne keyboard firmware configuration has been updated based on the ergogen design file.

## ✅ Changes Made

### 1. Matrix Configuration
- **Updated from**: 10 rows × 7 columns (62 keys)
- **Updated to**: 10 rows × 6 columns (60 keys)
- Matrix now matches ergogen design exactly

### 2. Pin Assignments (from Ergogen)
All pins have been mapped from the ergogen Nice Nano configuration to Pro Micro AVR pins:

**Row Pins** (5 rows per side):
- Row 0: B6
- Row 1: F4
- Row 2: F5
- Row 3: F6
- Row 4: F7

**Column Pins** (6 columns per side):
- Col 1: B5
- Col 2: B4
- Col 3: E6
- Col 4: D7
- Col 5: C6
- Col 6: D4

### 3. Split Communication Changed to I2C
- **Previous**: Serial communication via D2 pin
- **Current**: I2C communication via D0 (SDA) and D1 (SCL)
- I2C is faster and more reliable for split keyboards
- TRRS cable now carries: VCC, GND, SDA, SCL

### 4. Handedness Detection
- **Previous**: SPLIT_HAND_PIN B5 (pin conflict with matrix)
- **Current**: EE_HANDS (EEPROM-based handedness)
- Requires one-time handedness setting per keyboard half
- Same firmware binary works for both halves

### 5. Keymap Updates
Both `default` and `vial` keymaps updated:
- Removed extra key from row 4 (was 7 keys, now 6 keys)
- Adjusted thumb cluster layout
- All 4 layers updated: Base, Lower, Raise, Adjust

### 6. Hardware Definition Files Updated
- [`config.h`](keyboard/dorne/config.h): Pin definitions, I2C settings, EE_HANDS
- [`rules.mk`](keyboard/dorne/rules.mk): Added `SPLIT_TRANSPORT = i2c`
- [`info.json`](keyboard/dorne/info.json): Updated matrix dimensions and I2C transport
- [`dorne.h`](keyboard/dorne/dorne.h): Updated LAYOUT macro for 60-key layout

### 7. Documentation Updated
- [`CLAUDE.md`](CLAUDE.md): Comprehensive guide for future development
- [`README.md`](README.md): Quick start guide with correct specifications

## 🚀 Next Steps

### 1. Verify Your Physical Wiring Matches
Check that your hand-wired keyboard follows this matrix:

**Rows** (check continuity from Pro Micro pins to switch rows):
- B6 → Row 0
- F4 → Row 1
- F5 → Row 2
- F6 → Row 3
- F7 → Row 4

**Columns** (check continuity from Pro Micro pins to switch columns):
- B5 → Column 1
- B4 → Column 2
- E6 → Column 3
- D7 → Column 4
- C6 → Column 5
- D4 → Column 6

**I2C/TRRS** (check TRRS cable connections):
- D0 → TRRS pin (SDA/Data)
- D1 → TRRS pin (SCL/Clock)
- VCC → TRRS pin (Power)
- GND → TRRS pin (Ground)

### 2. Install Build Prerequisites
```bash
sudo apt install gcc-avr avr-libc dfu-programmer git make
```

### 3. Build Firmware
```bash
./build.sh build
```

This will:
1. Clone Vial-QMK to `build/vial-qmk/` (first time only)
2. Copy your keyboard config files
3. Compile firmware
4. Output `.hex` files to `firmware/` directory

### 4. Flash Both Halves
```bash
# Put keyboard in bootloader mode, then:
./build.sh flash
```

Flash the same firmware to both Pro Micros.

### 5. Set Handedness (EE_HANDS)
After flashing, you need to set which half is left and which is right.

**Option A**: Use QMK Toolbox
1. Open QMK Toolbox
2. Connect left half
3. Click "Set Handedness" → "Left"
4. Connect right half
5. Click "Set Handedness" → "Right"

**Option B**: Use avrdude (Linux/Mac)
```bash
# For left half (connect left Pro Micro):
avrdude -p atmega32u4 -c avr109 -P /dev/ttyACM0 -U eeprom:w:0:m

# For right half (connect right Pro Micro):
avrdude -p atmega32u4 -c avr109 -P /dev/ttyACM0 -U eeprom:w:1:m
```

Replace `/dev/ttyACM0` with your actual serial port.

### 6. Test Your Keyboard
1. Connect TRRS cable between halves
2. Plug USB into left half (or designated master)
3. Test all keys using a key tester website
4. Verify both halves communicate correctly

### 7. Customize with Vial (Optional)
1. Download Vial from https://get.vial.today
2. Open Vial with your keyboard connected
3. Edit keymap in real-time without reflashing

## 📋 Important Notes

### I2C Pull-up Resistors
I2C requires 4.7kΩ pull-up resistors on SDA and SCL lines. These may already be present on your Pro Micro, but if communication is unreliable, you may need to add external resistors:
- One 4.7kΩ resistor between D0 and VCC
- One 4.7kΩ resistor between D1 and VCC

### TRRS Cable Pinout
Verify your TRRS cable wiring matches:
1. **Tip**: VCC (power)
2. **Ring 1**: GND (ground)
3. **Ring 2**: D0/SDA (data)
4. **Sleeve**: D1/SCL (clock)

Different TRRS breakout boards may have different pinouts. Check yours!

### Diode Direction
The firmware is set to `COL2ROW`, meaning:
- Diodes should have cathode (black line) toward the columns
- Current flows from rows to columns through switches and diodes

If your build uses `ROW2COL`, update `DIODE_DIRECTION` in [`config.h`](keyboard/dorne/config.h).

### OLED Displays
The ergogen design includes Nice View display support. For Pro Micro builds:
- OLED is currently **enabled** in [`rules.mk`](keyboard/dorne/rules.mk)
- If not using OLED, comment out `OLED_ENABLE = yes`
- OLED uses the same I2C bus as split communication

## 🛠️ Troubleshooting

### Build Fails
- Ensure all prerequisites are installed
- Run `./build.sh full-clean` then `./build.sh build`
- Check for syntax errors if you modified any files

### One Half Not Working
- Verify TRRS cable is fully inserted (all 4 contacts)
- Check I2C wiring (D0/D1 pins)
- Add 4.7kΩ pull-up resistors if not present
- Verify handedness is set correctly with EE_HANDS

### Keys Not Registering
- Test matrix with multimeter (continuity mode)
- Verify pin assignments match your physical wiring
- Check diode direction (cathode toward columns for COL2ROW)
- Test with QMK debug mode: enable `CONSOLE_ENABLE` in `rules.mk`

### Wrong Key Mappings
- Physical layout might not match matrix
- Use Vial to remap keys without reflashing
- Check [`dorne.h`](keyboard/dorne/dorne.h) LAYOUT macro matches your build

## 📚 Reference Files

- **Ergogen Design**: [`design/ergogen.yaml`](design/ergogen.yaml)
- **Main Config**: [`keyboard/dorne/config.h`](keyboard/dorne/config.h)
- **Build Rules**: [`keyboard/dorne/rules.mk`](keyboard/dorne/rules.mk)
- **Vial Keymap**: [`keyboard/dorne/keymaps/vial/keymap.c`](keyboard/dorne/keymaps/vial/keymap.c)
- **Documentation**: [`CLAUDE.md`](CLAUDE.md) (comprehensive), [`README.md`](README.md) (quick start)

## 🎯 Summary

Your firmware is now configured to match your ergogen-designed, hand-wired Dorne keyboard:
- ✅ 60 keys (6×5 per side)
- ✅ I2C split communication
- ✅ Pin assignments from ergogen
- ✅ EE_HANDS for handedness detection
- ✅ Vial-enabled for easy customization

Ready to build and flash!
