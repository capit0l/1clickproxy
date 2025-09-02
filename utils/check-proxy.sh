#!/bin/bash

# Script: check-proxy.sh
# Description: Check the status and test connectivity of installed proxy servers
# Usage: ./check-proxy.sh [proxy-type]

set -e

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function: Print colored output
print_message() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

# Function: Check SOCKS5 (Dante)
check_socks5() {
    print_message "$BLUE" "\n=== Checking SOCKS5 Proxy (Dante) ==="
    
    # Check if service is installed
    if ! command -v danted &> /dev/null; then
        print_message "$RED" "❌ Dante is not installed"
        return 1
    fi
    
    # Check service status
    if systemctl is-active --quiet danted; then
        print_message "$GREEN" "✅ Dante service is running"
    else
        print_message "$RED" "❌ Dante service is not running"
        print_message "$YELLOW" "   Try: sudo systemctl start danted"
    fi
    
    # Check if port is listening
    local port=$(grep "internal.*port" /etc/danted.conf 2>/dev/null | grep -oP '\d+' | head -1)
    if [[ -z "$port" ]]; then
        port="10000-30000"  # Random port range
        echo "⚠️  Port not found in config, using random port range"
        return 1
    fi
    
    if netstat -tuln | grep -q ":$port "; then
        print_message "$GREEN" "✅ Port $port is listening"
    else
        print_message "$RED" "❌ Port $port is not listening"
    fi
    
    # Show recent logs
    print_message "$BLUE" "\nRecent logs:"
    sudo journalctl -u danted -n 5 --no-pager 2>/dev/null || echo "No logs available"
    
    # Test connectivity if credentials are provided
    if [[ -n "$PROXY_USER" && -n "$PROXY_PASS" ]]; then
        print_message "$BLUE" "\nTesting proxy connectivity..."
        if curl -s -x socks5://${PROXY_USER}:${PROXY_PASS}@localhost:${port} https://ipinfo.io/ip &>/dev/null; then
            local external_ip=$(curl -s -x socks5://${PROXY_USER}:${PROXY_PASS}@localhost:${port} https://ipinfo.io/ip)
            print_message "$GREEN" "✅ Proxy test successful. External IP: $external_ip"
        else
            print_message "$RED" "❌ Proxy test failed"
        fi
    else
        print_message "$YELLOW" "ℹ️  Set PROXY_USER and PROXY_PASS environment variables to test connectivity"
        print_message "$YELLOW" "   Note: Username and password are randomly generated during installation"
    fi
}

# Function: Check HTTP proxy (Squid)
check_http() {
    print_message "$BLUE" "\n=== Checking HTTP Proxy (Squid) ==="
    
    if ! command -v squid &> /dev/null; then
        print_message "$RED" "❌ Squid is not installed"
        return 1
    fi
    
    if systemctl is-active --quiet squid; then
        print_message "$GREEN" "✅ Squid service is running"
    else
        print_message "$RED" "❌ Squid service is not running"
    fi
    
    if netstat -tuln | grep -q ":3128 "; then
        print_message "$GREEN" "✅ Port 3128 is listening"
    else
        print_message "$RED" "❌ Port 3128 is not listening"
    fi
}

# Function: Check all proxies
check_all() {
    print_message "$BLUE" "Checking all installed proxies..."
    check_socks5
    check_http
    # Add more proxy checks as needed
}

# Function: Show system information
show_system_info() {
    print_message "$BLUE" "\n=== System Information ==="
    echo "Hostname: $(hostname)"
    echo "OS: $(cat /etc/os-release | grep PRETTY_NAME | cut -d'"' -f2)"
    echo "Kernel: $(uname -r)"
    echo "Architecture: $(uname -m)"
    echo "Public IP: $(curl -s https://ipinfo.io/ip 2>/dev/null || echo "Unable to determine")"
    echo "Memory: $(free -h | grep Mem | awk '{print $3 "/" $2}')"
    echo "Load: $(uptime | awk -F'load average:' '{print $2}')"
}

# Function: Show usage
show_usage() {
    echo "Usage: $0 [OPTION]"
    echo "Check the status of installed proxy servers"
    echo ""
    echo "Options:"
    echo "  socks5    Check SOCKS5 proxy (Dante)"
    echo "  http      Check HTTP proxy (Squid)"
    echo "  all       Check all proxies (default)"
    echo "  info      Show system information"
    echo "  help      Show this help message"
    echo ""
    echo "Environment variables:"
    echo "  PROXY_USER    Username for proxy testing"
    echo "  PROXY_PASS    Password for proxy testing"
    echo ""
    echo "Example:"
echo "  PROXY_USER=a1b2c3d4 PROXY_PASS=randompassword $0 socks5"
}

# Main execution
main() {
    case "${1:-all}" in
        socks5)
            check_socks5
            ;;
        http)
            check_http
            ;;
        all)
            check_all
            ;;
        info)
            show_system_info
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
    
    print_message "$BLUE" "\n=== Check Complete ==="
}

# Check if running as root for some commands
if [[ $EUID -ne 0 ]] && [[ "${1:-all}" != "help" ]]; then
   print_message "$YELLOW" "Note: Some checks require root privileges. Run with sudo for complete information."
fi

# Run main function
main "$@"
