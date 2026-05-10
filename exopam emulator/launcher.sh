#!/bin/bash
APP_DIR="$HOME/exopam emulator"
terminate_all() {
    pkill -9 qemu-system-x86
    kill -9 $PPID
    exit 0
}
trap terminate_all SIGINT SIGTERM
MAIN_CHOICE=$(zenity --list --title="EXOPAM" --width=400 --height=400 \
  --text="Welcome to Exopam" \
  --column="ACTION" --column="DESCRIPTION" \
  "BOOT SAVE" "View your library of saves" \
  "INSTALL NEW" "Setup a new operating system" \
  "EXIT" "Shut down")
if [ "$MAIN_CHOICE" == "BOOT SAVE" ]; then
    SAVES=$(ls "$APP_DIR"/*.qcow2 2>/dev/null | xargs -n1 basename | sed 's/\.qcow2//')
    if [ -z "$SAVES" ]; then
        zenity --info --text="No saves found. Install a new OS first."
        exec "$0"
    fi
    SELECTED_OS=$(echo "$SAVES" | zenity --list --title="LIBRARY" --width=400 --height=400 \
      --text="Select a system to launch:" \
      --column="OS NAME")
    if [ -n "$SELECTED_OS" ]; then
        qemu-system-x86_64 -m 1024 -enable-kvm -cpu host -drive file="$APP_DIR/$SELECTED_OS.qcow2",format=qcow2 -vga virtio -display gtk,zoom-to-fit=on -device intel-hda -device hda-duplex -net none -full-screen
    fi
fi
if [ "$MAIN_CHOICE" == "INSTALL NEW" ]; then
    NAME=$(zenity --entry --title="New Save" --text="Name your new OS:")
    if [ -n "$NAME" ]; then
        VHD="$APP_DIR/$NAME.qcow2"
        qemu-img create -f qcow2 "$VHD" 20G
        ISO=$(zenity --file-selection --title="Select ISO")
        if [ -n "$ISO" ]; then
            qemu-system-x86_64 -m 2048 -enable-kvm -cpu host -drive file="$VHD",format=qcow2 -cdrom "$ISO" -boot d -vga virtio -display gtk,zoom-to-fit=on -device intel-hda -device hda-duplex -net none -full-screen
        fi
    fi
fi
[ "$MAIN_CHOICE" == "EXIT" ] || [ -z "$MAIN_CHOICE" ] && terminate_all
