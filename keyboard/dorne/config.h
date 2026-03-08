/* SPDX-License-Identifier: GPL-2.0-or-later */

#pragma once

/* USB Device descriptor parameter */
#define VENDOR_ID       0xFEED
#define PRODUCT_ID      0x0001
#define DEVICE_VER      0x0001
#define MANUFACTURER    "dafonso"
#define PRODUCT         "Dorne"

/* Key matrix size */
#define MATRIX_ROWS 10  // 5 rows per side
#define MATRIX_COLS 6   // 6 columns per side

/*
 * Keyboard Matrix Assignments
 *
 * Pin configuration derived from ergogen design.
 * These correspond to the Pro Micro wiring as follows:
 *
 * Rows: r0=B6 (Pin 10), r1=F4 (Pin A3), r2=F5 (Pin A2), r3=F6 (Pin A1), r4=F7 (Pin A0)
 * Cols: c1=B5 (Pin 9), c2=B4 (Pin 8), c3=E6 (Pin 7), c4=D7 (Pin 6), c5=C6 (Pin 5), c6=D4 (Pin 4)
 */

// Left side (Pro Micro pins)
#define MATRIX_ROW_PINS { B6, F4, F5, F6, F7 }
#define MATRIX_COL_PINS { B5, B4, E6, D7, C6, D4 }

// Right side uses the same configuration
#define MATRIX_ROW_PINS_RIGHT { B6, F4, F5, F6, F7 }
#define MATRIX_COL_PINS_RIGHT { B5, B4, E6, D7, C6, D4 }

/* COL2ROW or ROW2COL */
#define DIODE_DIRECTION COL2ROW

/* Split keyboard settings */
// Using EEPROM handedness since B5 is used for matrix column
#define EE_HANDS

/* I2C communication between halves */
// I2C uses D0 (SDA) and D1 (SCL) on Pro Micro
// These correspond to P2 (DA) and P3 (CL) in the ergogen design
#define USE_I2C
#define I2C_DRIVER I2CD1
#define I2C1_SCL_PIN D0
#define I2C1_SDA_PIN D1

/* Debounce reduces chatter (unintended double-presses) */
#define DEBOUNCE 5

/* Optional: Enable additional features */
// #define RGB_DI_PIN D3
// #define RGBLED_NUM 54
// #define RGBLED_SPLIT { 27, 27 }

// #define ENCODERS_PAD_A { B6 }
// #define ENCODERS_PAD_B { B7 }
// #define ENCODER_RESOLUTION 4
