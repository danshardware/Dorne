#!/bin/bash

# Dorne Keyboard Firmware Build Script
# This script automates the process of building Vial firmware for the Dorne keyboard

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Directories
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="${SCRIPT_DIR}/build"
VIAL_QMK_DIR="${BUILD_DIR}/vial-qmk"
KEYBOARD_DIR="${SCRIPT_DIR}/keyboard"
FIRMWARE_OUTPUT_DIR="${SCRIPT_DIR}/firmware"

# Keyboard configuration
KEYBOARD_NAME="dorne"
DEFAULT_KEYMAP="vial"

# Print functions
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check prerequisites
check_prerequisites() {
    print_info "Checking prerequisites..."

    local missing_deps=()

    if ! command_exists git; then
        missing_deps+=("git")
    fi

    if ! command_exists make; then
        missing_deps+=("make")
    fi

    if ! command_exists avr-gcc; then
        missing_deps+=("avr-gcc (install with: sudo apt install gcc-avr avr-libc)")
    fi

    if ! command_exists dfu-programmer; then
        print_warning "dfu-programmer not found (optional for flashing)"
    fi

    if [ ${#missing_deps[@]} -ne 0 ]; then
        print_error "Missing required dependencies:"
        for dep in "${missing_deps[@]}"; do
            echo "  - $dep"
        done
        exit 1
    fi

    print_success "All prerequisites met"
}

# Clone or update vial-qmk
setup_vial_qmk() {
    print_info "Setting up Vial-QMK..."

    if [ ! -d "${VIAL_QMK_DIR}" ]; then
        print_info "Cloning Vial-QMK repository..."
        mkdir -p "${BUILD_DIR}"
        git clone --depth 1 https://github.com/vial-kb/vial-qmk.git "${VIAL_QMK_DIR}"
        print_success "Vial-QMK cloned successfully"
    else
        print_info "Vial-QMK already exists at ${VIAL_QMK_DIR}. Skipping. To update, run this script with the 'full-clean' command and then 'build' again."
    fi

    # Initialize submodules
    print_info "Initializing Vial-QMK submodules..."
    cd "${VIAL_QMK_DIR}"
    git submodule update --init --recursive
    print_success "Submodules initialized"
}

# Copy keyboard files to vial-qmk
copy_keyboard_files() {
    print_info "Copying keyboard files to Vial-QMK..."

    local target_dir="${VIAL_QMK_DIR}/keyboards/${KEYBOARD_NAME}"

    # Remove existing directory if present
    if [ -d "${target_dir}" ]; then
        print_warning "Removing existing keyboard directory..."
        rm -rf "${target_dir}"
    fi

    # Copy keyboard files
    cp -r "${KEYBOARD_DIR}/${KEYBOARD_NAME}" "${target_dir}"

    print_success "Keyboard files copied to ${target_dir}"
}

# Build firmware
build_firmware() {
    local keymap="${1:-${DEFAULT_KEYMAP}}"

    print_info "Building firmware for keymap: ${keymap}..."

    cd "${VIAL_QMK_DIR}"

    # Clean previous build
    # print_info "Cleaning previous build..."
    # make clean

    # Build firmware
    print_info "Compiling firmware (this may take a few minutes)..."
    make "${KEYBOARD_NAME}:${keymap}"

    if [ $? -eq 0 ]; then
        print_success "Firmware built successfully!"

        # Create firmware output directory
        mkdir -p "${FIRMWARE_OUTPUT_DIR}"

        # Copy firmware files
        print_info "Copying firmware files to ${FIRMWARE_OUTPUT_DIR}..."
        cp "${VIAL_QMK_DIR}/.build/${KEYBOARD_NAME}_${keymap}.hex" "${FIRMWARE_OUTPUT_DIR}/" 2>/dev/null || true
        cp "${VIAL_QMK_DIR}/.build/${KEYBOARD_NAME}_${keymap}.bin" "${FIRMWARE_OUTPUT_DIR}/" 2>/dev/null || true

        print_success "Firmware files:"
        ls -lh "${FIRMWARE_OUTPUT_DIR}"/${KEYBOARD_NAME}_${keymap}.*

        return 0
    else
        print_error "Firmware build failed"
        return 1
    fi
}

# Flash firmware to keyboard
flash_firmware() {
    local keymap="${1:-${DEFAULT_KEYMAP}}"

    print_warning "About to flash firmware to keyboard"
    print_warning "Make sure your keyboard is in bootloader mode!"
    print_info "To enter bootloader mode:"
    print_info "  - Press the reset button on the Pro Micro, OR"
    print_info "  - Use the QK_BOOT key if configured in your keymap"
    echo
    read -p "Press Enter when ready to flash, or Ctrl+C to cancel..."

    cd "${VIAL_QMK_DIR}"
    make "${KEYBOARD_NAME}:${keymap}:flash"
}

# Set left hand
set_left_hand() {
    print_info "Setting controller as LEFT hand..."
    print_warning "Connect the LEFT Pro Micro and put it in bootloader mode"
    print_info "To enter bootloader mode:"
    print_info "  - Press the reset button on the Pro Micro twice quickly"
    echo
    read -p "Press Enter when ready, or Ctrl+C to cancel..."

    cd "${VIAL_QMK_DIR}"
    if make "${KEYBOARD_NAME}:${DEFAULT_KEYMAP}:avrdude-split-left"; then
        print_success "Left hand set successfully!"
        print_info "You can now disconnect this controller and flash the firmware to both halves"
    else
        print_error "Failed to set left hand"
        return 1
    fi
}

# Set right hand
set_right_hand() {
    print_info "Setting controller as RIGHT hand..."
    print_warning "Connect the RIGHT Pro Micro and put it in bootloader mode"
    print_info "To enter bootloader mode:"
    print_info "  - Press the reset button on the Pro Micro twice quickly"
    echo
    read -p "Press Enter when ready, or Ctrl+C to cancel..."

    cd "${VIAL_QMK_DIR}"
    if make "${KEYBOARD_NAME}:${DEFAULT_KEYMAP}:avrdude-split-right"; then
        print_success "Right hand set successfully!"
        print_info "You can now disconnect this controller and flash the firmware to both halves"
    else
        print_error "Failed to set right hand"
        return 1
    fi
}

# Flash bootloader to Pro Micro in DFU mode
flash_bootloader() {
    print_info "Flashing Caterina bootloader to Pro Micro..."
    print_warning "Make sure your Pro Micro is in DFU mode (currently connected)"
    echo

    local bootloader_file="${VIAL_QMK_DIR}/util/bootloader_atmega32u4_1.0.0.hex"

    if [ ! -f "$bootloader_file" ]; then
        print_error "Bootloader file not found at: $bootloader_file"
        print_info "Checking alternative locations..."

        # Try alternative bootloader location
        bootloader_file="${VIAL_QMK_DIR}/bootloaders/caterina/Caterina.hex"

        if [ ! -f "$bootloader_file" ]; then
            print_error "Could not find bootloader file"
            print_info "Downloading bootloader..."

            mkdir -p "${BUILD_DIR}/bootloader"
            bootloader_file="${BUILD_DIR}/bootloader/Caterina-promicro16.hex"

            if ! curl -L "https://raw.githubusercontent.com/sparkfun/Arduino_Boards/main/sparkfun/avr/bootloaders/caterina/Caterina-promicro16.hex" -o "$bootloader_file"; then
                print_error "Failed to download bootloader"
                return 1
            fi
        fi
    fi

    print_info "Using bootloader: $bootloader_file"
    print_info "Flashing with avrdude using DFU programmer..."
    echo

    if avrdude -p atmega32u4 -c flip1 -U flash:w:"$bootloader_file":i -U lfuse:w:0xFF:m -U hfuse:w:0xD8:m -U efuse:w:0xCB:m; then
        print_success "Bootloader flashed successfully!"
        print_info "The Pro Micro will now reset into Caterina bootloader mode"
        print_info "You can now use './build.sh flash' to flash firmware"
    else
        print_error "Failed to flash bootloader"
        print_info "Make sure the Pro Micro is in DFU mode and dfu-programmer is installed"
        print_info "You may need to install: sudo apt install dfu-programmer"
        return 1
    fi
}

# Clean build artifacts
clean() {
    print_info "Cleaning build artifacts..."

    if [ -d "${VIAL_QMK_DIR}" ]; then
        cd "${VIAL_QMK_DIR}"
        make clean
        print_success "Build artifacts cleaned"
    fi

    if [ -d "${FIRMWARE_OUTPUT_DIR}" ]; then
        rm -rf "${FIRMWARE_OUTPUT_DIR}"
        print_success "Firmware output directory cleaned"
    fi
}

# Full clean (removes vial-qmk)
full_clean() {
    print_warning "This will delete the entire build directory including Vial-QMK"
    read -p "Are you sure? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        rm -rf "${BUILD_DIR}"
        rm -rf "${FIRMWARE_OUTPUT_DIR}"
        print_success "Full clean completed"
    else
        print_info "Clean cancelled"
    fi
}

# Show help
show_help() {
    cat << EOF
Dorne Keyboard Firmware Build Script

Usage: $0 [COMMAND] [OPTIONS]

Commands:
    build [keymap]    Build firmware (default keymap: ${DEFAULT_KEYMAP})
    flash [keymap]    Build and flash firmware to keyboard
    bootloader        Flash Caterina bootloader to Pro Micro in DFU mode
    set-left          Set connected controller as LEFT hand (EE_HANDS)
    set-right         Set connected controller as RIGHT hand (EE_HANDS)
    clean             Clean build artifacts
    full-clean        Remove entire build directory including Vial-QMK
    help              Show this help message

Examples:
    $0 build          Build firmware with default keymap (${DEFAULT_KEYMAP})
    $0 build default  Build firmware with default keymap
    $0 flash          Build and flash firmware with default keymap
    $0 bootloader     Flash bootloader to Pro Micro in DFU mode
    $0 set-left       Set left controller handedness (do this once per controller)
    $0 set-right      Set right controller handedness (do this once per controller)
    $0 clean          Clean build artifacts

Setting up a new/blank Pro Micro:
    1. Flash bootloader (if needed): $0 bootloader
    2. Build the firmware:           $0 build
    3. Set left controller:          $0 set-left
    4. Set right controller:         $0 set-right
    5. Flash both controllers:       $0 flash (flash each controller separately)

EOF
}

# Main script
main() {
    local command="${1:-build}"
    local keymap="${2:-${DEFAULT_KEYMAP}}"

    case "$command" in
        build)
            check_prerequisites
            setup_vial_qmk
            copy_keyboard_files
            build_firmware "$keymap"
            ;;
        flash)
            check_prerequisites
            setup_vial_qmk
            copy_keyboard_files
            build_firmware "$keymap"
            if [ $? -eq 0 ]; then
                flash_firmware "$keymap"
            fi
            ;;
        bootloader)
            check_prerequisites
            setup_vial_qmk
            flash_bootloader
            ;;
        set-left)
            check_prerequisites
            setup_vial_qmk
            copy_keyboard_files
            set_left_hand
            ;;
        set-right)
            check_prerequisites
            setup_vial_qmk
            copy_keyboard_files
            set_right_hand
            ;;
        clean)
            clean
            ;;
        full-clean)
            full_clean
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            print_error "Unknown command: $command"
            echo
            show_help
            exit 1
            ;;
    esac
}

# Run main function
main "$@"
