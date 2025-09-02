#!/bin/bash

# Script: get-port.sh
# Description: Get the current port used by installed proxy servers
# Usage: ./get-port.sh [proxy-type]

# Color codes
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

# Function: Get SOCKS5 port
get_socks5_port() {
    if [[ -f /etc/danted.conf ]]; then
        local port=$(grep "internal.*port" /etc/danted.conf 2>/dev/null | grep -oP '\d+' | head -1)
        if [[ -n "$port" ]]; then
            echo -e "${GREEN}SOCKS5 (Dante) port: $port${NC}"
            return 0
        fi
    fi
    echo -e "${RED}SOCKS5 not configured or port not found${NC}"
    return 1
}

# Function: Show usage
show_usage() {
    echo "Usage: $0 [OPTION]"
    echo "Get the port numbers of installed proxy servers"
    echo ""
    echo "Options:"
    echo "  socks5    Get SOCKS5 proxy port"
    echo "  all       Get all proxy ports (default)"
    echo "  help      Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 socks5"
    echo "  $0"
}

# Main function
main() {
    case "${1:-all}" in
        socks5)
            get_socks5_port
            ;;
        all)
            echo -e "${BLUE}=== Proxy Port Information ===${NC}"
            get_socks5_port
            # Add other proxy types here as needed
            ;;
        help|--help|-h)
            show_usage
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            show_usage
            exit 1
            ;;
    esac
}

# Run main function
main "$@"
