#!/usr/bin/env bash

for device in /dev/hidraw*; do
    name=${device##*/}
    printf '\n%s\n' "$device"
    grep -E '^(HID_NAME|HID_ID|HID_PHYS|HID_UNIQ)=' \
        "/sys/class/hidraw/$name/device/uevent"
done
