#!/bin/bash
 
# Enhanced script with more PCI device information
 
echo "PCI Devices with BAR0 but no driver loaded:"
echo "============================================="
 
for device in /sys/bus/pci/devices/*/; do
    bdf=$(basename "$device")
    # Check if BAR0 exists and has a non-zero value
    if [ -f "$device/resource" ]; then
        bar0=$(head -n1 "$device/resource" | awk '{print $1}')
        bar0_end=$(head -n1 "$device/resource" | awk '{print $2}')
        bar0_flags=$(head -n1 "$device/resource" | awk '{print $3}')
        if [ "$bar0" != "0x0000000000000000" ] && [ "$bar0" != "0x0" ] && [ -n "$bar0" ]; then
            # Check if no driver is loaded
            if [ ! -L "$device/driver" ]; then
                echo "Device: $bdf"
                echo "  Description: $(lspci -s $bdf | cut -d':' -f3- | sed 's/^ *//')"
                echo "  Vendor:Device: $(cat $device/vendor):$(cat $device/device)"
                echo "  BAR0: $bar0 - $bar0_end (flags: $bar0_flags)"
                echo "  Class: $(cat $device/class)"
                # Calculate BAR0 size
                if [ "$bar0" != "$bar0_end" ] && [ "$bar0_end" != "0x0000000000000000" ]; then
                    size=$((bar0_end - bar0 + 1))
                    echo "  BAR0 Size: $size bytes"
                fi
                echo "  Status: No driver loaded"
                echo ""
            fi
        fi
    fi
done
