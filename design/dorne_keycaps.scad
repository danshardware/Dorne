/*
 * Dorne Keyboard Keycaps - KeyV2 Configuration
 *
 * This file generates 3D printable keycaps for the Dorne split keyboard (60 keys)
 * using the rsheldiii/KeyV2 OpenSCAD library.
 *
 * === PREREQUISITES ===
 * 1. Install OpenSCAD: https://openscad.org/downloads.html
 * 2. Clone KeyV2 library:
 *    git clone https://github.com/rsheldiii/KeyV2.git
 * 3. Update the KEYV2_PATH below to point to your KeyV2 installation
 *
 * === HOW TO USE ===
 *
 * SINGLE KEY MODE (RENDER_ALL_KEYS = false):
 * 1. Set KEY_INDEX (0-59) to select which key to render
 * 2. Adjust configuration parameters below ($key_profile_type, fonts, sizes)
 * 3. Press F5 to preview, F6 to render
 * 4. Export to STL: File > Export > Export as STL
 *
 * GRID MODE (RENDER_ALL_KEYS = true, RECOMMENDED):
 * 1. Set RENDER_ALL_KEYS = true
 * 2. Adjust GRID_SPACING_X/Y to control spacing between keys
 * 3. Adjust KEY_ROTATION vector [x, y, z] for print orientation
 *    (default [0, 0, 180] = upside down, stem-up)
 * 4. Press F6 to render all 60 keys in a 12x6 grid
 * 5. Export to STL: File > Export > Export as STL
 * 6. Import in your slicer, add auto-supports if needed, print!
 *
 * === BATCH RENDERING (Alternative) ===
 * Use OpenSCAD CLI to render individual key files:
 *
 * for i in {0..59}; do
 *   openscad -o "keycap_$i.stl" -D "KEY_INDEX=$i" dorne_keycaps.scad
 * done
 *
 * === PRINT SETTINGS ===
 * - Orientation: Upside down (stem facing up)
 * - Layer height: 0.2mm
 * - Supports: Not needed for most profiles
 * - Material: PLA or ABS recommended
 */

// ============================================================================
// CONFIGURATION PARAMETERS
// ============================================================================

// Path to KeyV2 library (update this to your installation path)
include </home/dafonso/Dev/KeyV2/includes.scad>

// Render mode: true = render all keys in grid, false = render single key
RENDER_ALL_KEYS = true;

// Which key to render when RENDER_ALL_KEYS = false (0-59, see key map below)
KEY_INDEX = 54;

// Grid layout settings (when RENDER_ALL_KEYS = true)
GRID_COLS = 12;                    // Number of columns (keys per row)
GRID_SPACING_X = 20;               // Horizontal spacing between keys (mm, 20mm = ~1.5mm gap)
GRID_SPACING_Y = 20;               // Vertical spacing between keys (mm, 20mm = ~1.5mm gap)
KEY_ROTATION = [0, 0, 180];        // Rotation for printing [x, y, z] in degrees
                                   // [0, 0, 180] = upside down, stem up (standard)
                                   // [0, 0, 0] = right side up
                                   // Note: Grid will be ~240mm x 100mm (12 cols x 5 rows)

// Key profile: "g20", "dsa", "sa", "cherry", etc.
$key_profile_type = "g20";

// Font settings - KeyV2 uses global variables
$font = "Liberation Sans:style=Bold";  // Font for all legends
$font_size = 4;                        // Corner legend size (mm)
$secondary_font_size = 2.8;            // LOWER/RAISE legend size (mm)
$center_font_size = 4;                 // Center legend size for modifier keys (mm)

// Legend positions (adjust for different profiles)
// Position vectors are [x, y] relative to center of keycap
$corner_offset = 0.8;                  // Distance from center to corner for legends
BASE_LEGEND_POS = [-$corner_offset, -$corner_offset];      // Top left
LOWER_LEGEND_POS = [$corner_offset, -$corner_offset];      // Top right
RAISE_LEGEND_POS = [-$corner_offset, $corner_offset];      // Bottom left
CENTER_LEGEND_POS = [0, 0];            // Dead center

// ============================================================================
// KEY DATA
// ============================================================================
// Array structure: [row, col, side, base_legend, lower_legend, raise_legend,
//                   center_legend, profile_row, key_size]
//
// Fields:
//   row, col: Physical position in matrix (0-4 rows, 0-5 columns)
//   side: 0=left half, 1=right half
//   base_legend: Top-left corner (BASE layer character)
//   lower_legend: Top-right corner (LOWER layer function)
//   raise_legend: Bottom-left corner (RAISE layer function)
//   center_legend: Large centered text (for modifiers like Esc, Tab, Shift)
//   profile_row: 1=top row, 2=upper, 3=home, 4=lower, 5=bottom/thumb
//   key_size: 1=standard 1u key, 1.25=1.25u wide key
//
// Examples:
//   [1, 1, 0, "Q", "", "", "", 2, 1]           // Q key, no layers, standard size
//   [2, 0, 0, "", "", "", "Tab", 3, 1]         // Tab with centered text
//   [4, 5, 0, "", "", "", "Space", 5, 1.25]    // 1.25u Space key
//   [2, 1, 0, "A", "!", "", "", 3, 1]          // A with ! on LOWER layer
// ============================================================================

keys = [
  // LEFT SIDE - Row 0 (Number row)
  [0, 0, 0, "`",    "",   "", "", 3, 1],           // Grave
  [0, 1, 0, "1", "F1", "!", "", 5, 1],      // 1 with ! above
  [0, 2, 0, "2", "F2", "@", "", 5, 1],      // 2 with @ above
  [0, 3, 0, "3", "F3", "#", "", 5, 1],      // 3 with # above
  [0, 4, 0, "4", "F4", "$", "", 5, 1],      // 4 with $ above
  [0, 5, 0, "5", "F5", "%", "", 5, 1],      // 5 with % above

  // RIGHT SIDE - Row 0
  [0, 0, 1, "6", "F6", "^", "", 5, 1],      // 6 with ^ above
  [0, 1, 1, "7", "F7", "&", "", 5, 1],      // 7 with & above
  [0, 2, 1, "8", "F8", "*", "", 5, 1],      // 8 with * above
  [0, 3, 1, "9", "F9", "(", "", 5, 1],      // 9 with ( above
  [0, 4, 1, "0", "F10", ")", "", 5, 1],     // 0 with ) above
  [0, 5, 1, "-", "F11", "_", "", 5, 1],     // - with _ above

  // LEFT SIDE - Row 1 (Top letter row)
  [1, 0, 0, "", "`", "", "Esc", 3, 1],        // Escape (center legend)
  [1, 1, 0, "Q", "", "", "", 3, 1],           // Q
  [1, 2, 0, "W", "", "", "", 3, 1],           // W
  [1, 3, 0, "E", "", "", "", 3, 1],           // E
  [1, 4, 0, "R", "", "", "", 3, 1],           // R
  [1, 5, 0, "T", "", "", "", 3, 1],           // T

  // RIGHT SIDE - Row 1
  [1, 0, 1, "Y", "", "Vol+", "", 3, 1],       // Y
  [1, 1, 1, "U", "", "Home", "", 3, 1],       // U
  [1, 2, 1, "I", "", "↑", "", 3, 1],          // I
  [1, 3, 1, "O", "", "End", "", 3, 1],        // O
  [1, 4, 1, "P", "", "", "", 3, 1],           // P
  [1, 5, 1, "", "Del", "", "Bksp", 3, 1],     // Backspace (center legend)

  // LEFT SIDE - Row 2 (Home row)
  [2, 0, 0, "", "", "", "Tab", 3, 1],         // Tab (center legend)
  [2, 1, 0, "A", "!", "", "", 3, 1],          // A
  [2, 2, 0, "S", "@", "", "", 3, 1],          // S
  [2, 3, 0, "D", "#", "", "", 3, 1],          // D
  [2, 4, 0, "F", "$", "", "", 3, 1],          // F
  [2, 5, 0, "G", "%", "", "", 3, 1],          // G

  // RIGHT SIDE - Row 2 (Home row)
  [2, 0, 1, "H", "^", "Mute", "", 3, 1],      // H
  [2, 1, 1, "J", "&", "←", "", 3, 1],         // J
  [2, 2, 1, "K", "*", "↓", "", 3, 1],         // K
  [2, 3, 1, "L", "(", "→", "", 3, 1],         // L
  [2, 4, 1, ";", ")", "", "", 3, 1],          // Semicolon
  [2, 5, 1, "'", "", "", "", 3, 1],           // Quote

  // LEFT SIDE - Row 3 (Bottom letter row)
  [3, 0, 0, "", "", "", "⏫", 3, 1],       // Left Shift (double up emoji)
  [3, 1, 0, "Z", "", "", "", 3, 1],           // Z
  [3, 2, 0, "X", "", "", "", 3, 1],           // X
  [3, 3, 0, "C", "", "", "", 3, 1],           // C
  [3, 4, 0, "V", "", "", "", 3, 1],           // V
  [3, 5, 0, "B", "", "", "", 3, 1],           // B

  // RIGHT SIDE - Row 3
  [3, 0, 1, "N", "", "Vol-", "", 3, 1],       // N
  [3, 1, 1, "M", "_", "Prv", "", 3, 1],       // M
  [3, 2, 1, ",", "+", "Play", "", 3, 1],      // Comma
  [3, 3, 1, ".", "{", "Nxt", "", 3, 1],       // Period
  [3, 4, 1, "/", "}", "", "", 3, 1],          // Slash
  [3, 5, 1, "", "|", "", "Alt", 3, 1],        // Right Alt (center legend)

  // LEFT SIDE - Row 4 (Thumb cluster)
  [4, 0, 0, "", "", "", "GUI", 5, 1],         // Left GUI/Super (center)
  [4, 1, 0, "", "", "", "Ctrl", 5, 1.25],        // Left Ctrl (center)
  [4, 2, 0, "", "", "", "Alt", 5, 1.25],         // Left Alt (center)
  [4, 3, 0, "", "", "", "Ctrl", 5, 1],        // Ctrl (center)
  [4, 4, 0, "", "", "", "", 5, 1],       // Lower layer key (center)
  [4, 5, 0, "", "", "", "Space", 5, 1.25],    // Space (center, 1.25u wide)

  // RIGHT SIDE - Row 4 (Thumb cluster)
  [4, 0, 1, "", "", "", "Enter", 5, 1.25],    // Enter (center, 1.25u wide)
  [4, 1, 1, "", "", "", "Bksp", 5, 1],        // Backspace (center)
  [4, 2, 1, "", "Home", "", "Del", 5, 1],     // Delete (center + lower)
  [4, 3, 1, "←", "PgDn", "", "", 5, 1],       // Left arrow
  [4, 4, 1, "↓", "PgUp", "", "", 5, 1],       // Down arrow
  [4, 5, 1, "→", "End", "", "", 5, 1]         // Right arrow
];

// ============================================================================
// KEYV2 INTEGRATION
// ============================================================================

// Get current key data
function get_key(idx) = keys[idx];

// Module to render a single keycap with legends
module render_keycap(key_data) {
  row = key_data[0];
  col = key_data[1];
  side = key_data[2];
  base_legend = key_data[3];
  lower_legend = key_data[4];
  raise_legend = key_data[5];
  center_legend = key_data[6];
  profile_row = key_data[7];
  key_size = key_data[8];

  // Helper module to recursively add legends
  module add_legends(legends_remaining) {
    if (len(legends_remaining) == 0) {
      key();
    } else {
      legend_data = legends_remaining[0];
      text = legend_data[0];
      pos = legend_data[1];
      size = legend_data[2];
      remaining = [for (i=[1:len(legends_remaining)-1]) legends_remaining[i]];

      legend(text, pos, size=size)
        add_legends(remaining);
    }
  }

  // Build list of legends to add (only non-empty ones)
  legends_list = concat(
    center_legend != "" ? [[center_legend, CENTER_LEGEND_POS, $center_font_size]] : [],
    base_legend != "" ? [[base_legend, BASE_LEGEND_POS, $font_size]] : [],
    lower_legend != "" ? [[lower_legend, LOWER_LEGEND_POS, $secondary_font_size]] : [],
    raise_legend != "" ? [[raise_legend, RAISE_LEGEND_POS, $secondary_font_size]] : []
  );

  // Apply key size modifier and profile
  // KeyV2 uses modifier functions like 1_25u() that wrap the key generation
  if (key_size == 1.25) {
    1_25u() key_profile($key_profile_type, row=profile_row) {
      add_legends(legends_list);
    }
  } else {
    // Default 1u key
    key_profile($key_profile_type, row=profile_row) {
      add_legends(legends_list);
    }
  }
}

// Main rendering logic
if (RENDER_ALL_KEYS) {
  // Render all 60 keys in a grid layout
  for (i = [0:len(keys)-1]) {
    grid_col = i % GRID_COLS;
    grid_row = floor(i / GRID_COLS);

    translate([
      grid_col * GRID_SPACING_X,
      grid_row * GRID_SPACING_Y,
      0
    ])
    rotate(KEY_ROTATION)
    render_keycap(get_key(i));
  }
} else {
  // Render single key
  rotate(KEY_ROTATION)
  render_keycap(get_key(KEY_INDEX));
}

// ============================================================================
// KEY MAP REFERENCE
// ============================================================================

/*
 * Key Index Reference (viewed from above):
 *
 * LEFT HALF:                          RIGHT HALF:
 * Row 0:  0   1   2   3   4   5       6   7   8   9  10  11
 * Row 1: 12  13  14  15  16  17      18  19  20  21  22  23
 * Row 2: 24  25  26  27  28  29      30  31  32  33  34  35
 * Row 3: 36  37  38  39  40  41      42  43  44  45  46  47
 * Row 4: 48  49  50  51  52  53      54  55  56  57  58  59
 *
 * SINGLE KEY MODE: Set KEY_INDEX to any value 0-59 to render that key.
 * GRID MODE: All 60 keys are automatically arranged in a 12x6 grid:
 *   - Keys 0-11 in first row, 12-23 in second row, etc.
 *   - Spacing controlled by GRID_SPACING_X and GRID_SPACING_Y
 *   - All keys rotated by KEY_ROTATION vector [x, y, z]
 *     (default [0, 0, 180] = upside down for print orientation)
 *
 * KEY LEGEND SYSTEM:
 *   - Center legends: Large text centered on key (Esc, Tab, Shift, modifiers)
 *   - Corner legends: Smaller text in corners for layer functions
 *     - Top-left: BASE layer (main character)
 *     - Top-right: LOWER layer
 *     - Bottom-left: RAISE layer
 *   - Profile rows: 1=top number row, 2=upper, 3=home row, 4=lower, 5=bottom/thumb
 *   - Key sizes: 1u standard (default), 1.25u for Space/Enter
 */
