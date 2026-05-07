#!/bin/bash

# =============================================================================
# wifiStatus.sh — Wireless Interface Status
# Displays IPv4 address, MAC address, and connection details for the
# active wireless interface.
# =============================================================================

# Color codes
BRIGHT_LIGHT_BLUE='\033[1;36m'
BRIGHT_GREEN='\033[1;32m'
NC='\033[0m'

# Auto-detect the first active wireless interface
IFACE=$(iw dev 2>/dev/null | awk '$1=="Interface"{print $2}' | head -n 1)

if [ -z "$IFACE" ]; then
    echo ""
    echo -e "${BRIGHT_LIGHT_BLUE}No wireless interface found.${NC}"
    echo ""
    exit 1
fi

# Extract IPv4 and MAC address
ifconfig_output=$(ifconfig "$IFACE")
ipv4_address=$(echo "$ifconfig_output" | awk '/inet /{print $2}')
mac_address=$(echo "$ifconfig_output" | awk '/ether /{print $2}')

echo ""
echo -e "${BRIGHT_LIGHT_BLUE}Interface:    ${BRIGHT_GREEN}${IFACE}${NC}"
echo -e "${BRIGHT_LIGHT_BLUE}IPv4 Address: ${ipv4_address}${NC}"
echo -e "${BRIGHT_LIGHT_BLUE}MAC Address:  ${mac_address}${NC}"
echo ""

# Run iwconfig and colorize ESSID
iwconfig_output=$(iwconfig "$IFACE")
colored_essid=$(echo "$iwconfig_output" | awk -F'ESSID:' '{
    if (NF > 1) {
        split($2, a, " ");
        essid = a[1];
        sub(/"[^"]*"/, "\x1b[1;32m&\x1b[0m", essid);
        print $1 "ESSID:" essid " " a[2];
    } else {
        print $0;
    }
}')

echo "$colored_essid"
echo ""