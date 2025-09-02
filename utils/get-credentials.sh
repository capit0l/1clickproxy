#!/bin/bash

# Script: get-credentials.sh
# Description: Help find proxy credentials from system configuration
# Usage: ./get-credentials.sh

# Color codes
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_message() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

# Function: Get SOCKS5 credentials
get_socks5_credentials() {
    print_message "$BLUE" "=== SOCKS5 Proxy Credentials ===" 
    
    # Get port
    if [[ -f /etc/danted.conf ]]; then
        local port=$(grep "internal.*port" /etc/danted.conf 2>/dev/null | grep -oP '\d+' | head -1)
        if [[ -n "$port" ]]; then
            print_message "$GREEN" "Port: $port"
        else
            print_message "$RED" "Port: Not found in configuration"
        fi
    else
        print_message "$RED" "Configuration file not found"
        return 1
    fi
    
    # Try to identify proxy users (users with UID >= 1000 and home directories)
    print_message "$BLUE" "\nPossible proxy users:"
    local found_users=false
    
    while IFS=: read -r username _ uid _ _ home shell; do
        if [[ $uid -ge 1000 && $uid -lt 65534 && -d "$home" && "$shell" == "/bin/bash" ]]; then
            # Check if username looks like a random hex string (likely proxy user)
            if [[ $username =~ ^[a-f0-9]{8}$ ]]; then
                print_message "$GREEN" "Username: $username (likely proxy user)"
                found_users=true
            else
                print_message "$YELLOW" "Username: $username (possible proxy user)"
                found_users=true
            fi
        fi
    done < /etc/passwd
    
    if [[ $found_users == false ]]; then
        print_message "$RED" "No proxy users found"
    fi
    
    print_message "$YELLOW" "\nNote: Passwords are not stored in readable format."
    print_message "$YELLOW" "If you lost your credentials, you may need to:"
    print_message "$YELLOW" "1. Reset the password: echo 'username:newpassword' | sudo chpasswd"
    print_message "$YELLOW" "2. Or reinstall the proxy to get new random credentials"
}

# Function: Show usage
show_usage() {
    echo "Usage: $0 [OPTION]"
    echo "Get proxy credentials from system configuration"
    echo ""
    echo "Options:"
    echo "  socks5    Get SOCKS5 proxy credentials"
    echo "  all       Get all proxy credentials (default)"
    echo "  help      Show this help message"
    echo ""
    echo "Note: This script can only retrieve port and username."
    echo "Passwords are not stored in readable format for security."
}

# Main function
main() {
    # Check if running as root for some commands
    if [[ $EUID -ne 0 ]]; then
       print_message "$YELLOW" "Note: Some information requires root privileges. Run with sudo for complete information."
    fi
    
    case "${1:-all}" in
        socks5|all)
            get_socks5_credentials
            ;;
        help|--help|-h)
            show_usage
            ;;
        *)
            print_message "$RED" "Unknown option: $1"
            show_usage
            exit 1
            ;;
    esac
}

# Run main function
main "$@"
