# MCU name
MCU = atmega32u4

# Bootloader selection
BOOTLOADER = caterina

# Build Options
BOOTMAGIC_ENABLE = yes      # Enable Bootmagic Lite
MOUSEKEY_ENABLE = yes       # Mouse keys
EXTRAKEY_ENABLE = yes       # Audio control and System control
CONSOLE_ENABLE = no         # Console for debug
COMMAND_ENABLE = no         # Commands for debug and configuration
NKRO_ENABLE = yes           # Enable N-Key Rollover
BACKLIGHT_ENABLE = no       # Enable keyboard backlight functionality
RGBLIGHT_ENABLE = no        # Enable keyboard RGB underglow
AUDIO_ENABLE = no           # Audio output
SPLIT_KEYBOARD = yes        # Split keyboard support
SPLIT_TRANSPORT = i2c      # Use I2C for split communication

# Optional features (uncomment to enable)
# ENCODER_ENABLE = yes      # Rotary encoder support
# OLED_ENABLE = yes         # OLED display support (disabled to save space)
# WPM_ENABLE = yes          # Words per minute calculation (disabled to save space)

# LTO (Link Time Optimization) - reduces firmware size
LTO_ENABLE = yes
