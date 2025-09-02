#!/bin/bash

# Script: uninstall.sh
# Description: Uninstall proxy servers installed by 1ClickProxy
# Usage: ./uninstall.sh [proxy-type]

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

# Function: Confirm action
confirm() {
    local message=$1
    read -p "$(echo -e ${YELLOW}${message} [y/N]: ${NC})" -n 1 -r
    echo
    [[ $REPLY =~ ^[Yy]$ ]]
}

# Function: Uninstall SOCKS5 (Dante)
uninstall_socks5() {
    print_message "$BLUE" "\n=== Uninstalling SOCKS5 Proxy (Dante) ==="
    
    if ! command -v danted &> /dev/null; then
        print_message "$YELLOW" "Dante is not installed"
        return 0
    fi
    
    if ! confirm "Are you sure you want to uninstall Dante SOCKS5 proxy?"; then
        print_message "$YELLOW" "Uninstallation cancelled"
        return 0
    fi
    
    # Stop and disable service
    print_message "$BLUE" "Stopping Dante service..."
    sudo systemctl stop danted 2>/dev/null || true
    sudo systemctl disable danted 2>/dev/null || true
    
    # Remove package
    print_message "$BLUE" "Removing Dante package..."
    if [[ -f /etc/debian_version ]]; then
        sudo apt-get remove --purge -y dante-server
        sudo apt-get autoremove -y
    elif [[ -f /etc/redhat-release ]]; then
        sudo yum remove -y dante-server
    fi
    
    # Remove configuration files
    print_message "$BLUE" "Removing configuration files..."
    sudo rm -f /etc/danted.conf
    sudo rm -f /etc/danted.conf.backup
    sudo rm -rf /var/log/danted*
    
    # Ask about removing proxy users (check for users created by the script)
    # Look for users with home directories in /home that might be proxy users
    print_message "$BLUE" "Checking for proxy users..."
    local proxy_users=()
    
    # Get users with home directories (excluding system users)
    while IFS=: read -r username _ uid _ _ home _; do
        if [[ $uid -ge 1000 && $uid -lt 65534 && -d "$home" ]]; then
            # Check if this might be a proxy user (has no login shell or bash)
            if [[ $(getent passwd "$username" | cut -d: -f7) == "/bin/bash" ]]; then
                proxy_users+=("$username")
            fi
        fi
    done < /etc/passwd
    
    if [[ ${#proxy_users[@]} -gt 0 ]]; then
        print_message "$YELLOW" "Found potential proxy users: ${proxy_users[*]}"
        for user in "${proxy_users[@]}"; do
            if confirm "Remove user '$user'? (Only remove if this was created by the proxy script)"; then
                sudo userdel -r "$user" 2>/dev/null || true
                print_message "$GREEN" "✅ User '$user' removed"
            fi
        done
    else
        print_message "$YELLOW" "No proxy users found to remove"
    fi
    
    print_message "$GREEN" "✅ Dante SOCKS5 proxy uninstalled successfully"
}

# Function: Uninstall HTTP proxy (Squid)
uninstall_http() {
    print_message "$BLUE" "\n=== Uninstalling HTTP Proxy (Squid) ==="
    
    if ! command -v squid &> /dev/null; then
        print_message "$YELLOW" "Squid is not installed"
        return 0
    fi
    
    if ! confirm "Are you sure you want to uninstall Squid HTTP proxy?"; then
        print_message "$YELLOW" "Uninstallation cancelled"
        return 0
    fi
    
    # Stop and disable service
    print_message "$BLUE" "Stopping Squid service..."
    sudo systemctl stop squid 2>/dev/null || true
    sudo systemctl disable squid 2>/dev/null || true
    
    # Remove package
    print_message "$BLUE" "Removing Squid package..."
    if [[ -f /etc/debian_version ]]; then
        sudo apt-get remove --purge -y squid
        sudo apt-get autoremove -y
    elif [[ -f /etc/redhat-release ]]; then
        sudo yum remove -y squid
    fi
    
    # Remove configuration files
    print_message "$BLUE" "Removing configuration files..."
    sudo rm -rf /etc/squid/
    sudo rm -rf /var/log/squid/
    sudo rm -rf /var/spool/squid/
    
    print_message "$GREEN" "✅ Squid HTTP proxy uninstalled successfully"
}

# Function: Clean all
clean_all() {
    print_message "$RED" "\n⚠️  WARNING: This will uninstall ALL proxy servers!"
    
    if ! confirm "Are you ABSOLUTELY sure you want to uninstall all proxies?"; then
        print_message "$YELLOW" "Operation cancelled"
        return 0
    fi
    
    uninstall_socks5
    uninstall_http
    # Add more uninstall functions as needed
    
    print_message "$GREEN" "\n✅ All proxies have been uninstalled"
}

# Function: Remove firewall rules
remove_firewall_rules() {
    print_message "$BLUE" "\n=== Removing Firewall Rules ==="
    
    if ! confirm "Remove firewall rules for proxy ports?"; then
        return 0
    fi
    
    # Common proxy ports (including random range)
    local ports=(3128 8388 10086 51820)
    
    # Get actual port from dante config if it exists
    if [[ -f /etc/danted.conf ]]; then
        local dante_port=$(grep "internal.*port" /etc/danted.conf 2>/dev/null | grep -oP '\d+' | head -1)
        if [[ -n "$dante_port" ]]; then
            ports+=($dante_port)
        fi
    fi
    
    for port in "${ports[@]}"; do
        # UFW
        if command -v ufw &> /dev/null; then
            sudo ufw delete allow $port/tcp 2>/dev/null || true
            sudo ufw delete allow $port/udp 2>/dev/null || true
        fi
        
        # iptables
        if command -v iptables &> /dev/null; then
            sudo iptables -D INPUT -p tcp --dport $port -j ACCEPT 2>/dev/null || true
            sudo iptables -D INPUT -p udp --dport $port -j ACCEPT 2>/dev/null || true
        fi
    done
    
    print_message "$GREEN" "✅ Firewall rules removed"
}

# Function: Show usage
show_usage() {
    echo "Usage: $0 [OPTION]"
    echo "Uninstall proxy servers installed by 1ClickProxy"
    echo ""
    echo "Options:"
    echo "  socks5    Uninstall SOCKS5 proxy (Dante)"
    echo "  http      Uninstall HTTP proxy (Squid)"
    echo "  firewall  Remove firewall rules"
    echo "  all       Uninstall all proxies"
    echo "  help      Show this help message"
    echo ""
    echo "Example:"
    echo "  sudo $0 socks5"
    echo ""
    echo "⚠️  WARNING: This will permanently remove the proxy and its configuration!"
}

# Main execution
main() {
    # Check if running as root
    if [[ $EUID -ne 0 ]]; then
        print_message "$RED" "This script must be run as root"
        print_message "$YELLOW" "Try: sudo $0 $@"
        exit 1
    fi
    
    case "${1:-help}" in
        socks5)
            uninstall_socks5
            ;;
        http)
            uninstall_http
            ;;
        firewall)
            remove_firewall_rules
            ;;
        all)
            clean_all
            remove_firewall_rules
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
    
    print_message "$BLUE" "\n=== Uninstallation Complete ==="
}

# Run main function
main "$@"
