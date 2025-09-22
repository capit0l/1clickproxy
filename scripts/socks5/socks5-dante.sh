#!/bin/bash

# Exit on error
set -e

# Color codes for better output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored messages
print_msg() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

print_msg "$GREEN" "🚀 SOCKS5 Proxy Installation Script"
print_msg "$GREEN" "======================================"

# Check OS type (Ubuntu/Debian)
OS_TYPE="Unknown"
if grep -q "Ubuntu" /etc/os-release; then
    OS_TYPE="Ubuntu"
elif grep -q "Debian" /etc/os-release; then
    OS_TYPE="Debian"
else
    print_msg "$YELLOW" "⚠️  Warning: This script is optimized for Ubuntu/Debian"
fi
print_msg "$BLUE" "Detected OS: $OS_TYPE"

# Update and install required packages
print_msg "$YELLOW" "Installing required packages..."
apt update
apt install -y dante-server curl net-tools || apt install -y danted curl net-tools

# Generate a random port between 10000-30000
PORT=$(shuf -i 10000-30000 -n 1)

# Generate a random username (8 characters, alphanumeric)
USERNAME=$(openssl rand -hex 4)

# Generate a random password (16 characters)
PASSWORD=$(openssl rand -base64 12)

# Get server's public IPv4 address (force IPv4 to avoid IPv6 on Hetzner)
print_msg "$YELLOW" "Detecting server's public IPv4 address..."
PUBLIC_IP=$(curl -4 -s ifconfig.me 2>/dev/null || curl -4 -s ipinfo.io/ip 2>/dev/null || curl -4 -s icanhazip.com 2>/dev/null || curl -4 -s checkip.amazonaws.com 2>/dev/null || echo "unknown")
print_msg "$GREEN" "✅ Public IPv4: $PUBLIC_IP"

# Detect the correct network interface
print_msg "$YELLOW" "Detecting network interface..."
INTERFACE=$(ip route | grep default | awk '{print $5}' | head -1)
if [ -z "$INTERFACE" ]; then
    # Fallback: try to find any non-loopback interface
    INTERFACE=$(ip link show | grep -E "^[0-9]+:" | grep -v lo | awk -F: '{print $2}' | tr -d ' ' | head -1)
fi

if [ -z "$INTERFACE" ]; then
    print_msg "$YELLOW" "⚠️  Warning: Could not detect network interface, using eth0 as fallback"
    INTERFACE="eth0"
fi
print_msg "$GREEN" "✅ Network interface: $INTERFACE"

# Check and configure firewall
print_msg "$YELLOW" "Configuring firewall..."

# Check for UFW
if command -v ufw &> /dev/null; then
    UFW_STATUS=$(ufw status | head -1 | awk '{print $2}')
    if [ "$UFW_STATUS" = "active" ]; then
        print_msg "$BLUE" "Adding UFW rule for port $PORT..."
        ufw allow $PORT/tcp comment 'SOCKS5 Proxy' &>/dev/null
        print_msg "$GREEN" "✅ Port $PORT opened in UFW"
    fi
fi

# Check iptables
if command -v iptables &> /dev/null; then
    if ! iptables -L INPUT -n | grep -q "dpt:$PORT"; then
        print_msg "$BLUE" "Adding iptables rule for port $PORT..."
        iptables -A INPUT -p tcp --dport $PORT -j ACCEPT
        # Save rules if possible
        if command -v iptables-save &> /dev/null; then
            if [ -d /etc/iptables ]; then
                iptables-save > /etc/iptables/rules.v4 2>/dev/null || true
            fi
        fi
        print_msg "$GREEN" "✅ Port $PORT opened in iptables"
    fi
fi

# Disable IPv6 for better compatibility on Hetzner and other VPS providers
print_msg "$YELLOW" "Disabling IPv6 for proxy stability..."
echo 'net.ipv6.conf.all.disable_ipv6 = 1' >> /etc/sysctl.conf
echo 'net.ipv6.conf.default.disable_ipv6 = 1' >> /etc/sysctl.conf
sysctl -p &>/dev/null || true

# Configure dante server (IPv4 only)
print_msg "$YELLOW" "Configuring dante server for IPv4..."
cat > /etc/danted.conf << EOF
logoutput: /var/log/danted.log
# Internal address to listen on (IPv4 only)
internal: 0.0.0.0 port = $PORT
# External interface for outgoing connections (IPv4 only)  
external: $INTERFACE
# Authentication method (username/password)
socksmethod: username
# User privileges
user.privileged: root
user.notprivileged: nobody
user.unprivileged: nobody
# Client access control (IPv4 only)
client pass {
    from: 0.0.0.0/0 to: 0.0.0.0/0
    log: connect disconnect error
}
# SOCKS command rules (IPv4 only)
socks pass {
    from: 0.0.0.0/0 to: 0.0.0.0/0
    command: bind connect udpassociate
    log: connect disconnect error
    socksmethod: username
}
EOF

# Create log file with proper permissions
touch /var/log/danted.log
chown nobody:nogroup /var/log/danted.log 2>/dev/null || chown nobody:nobody /var/log/danted.log

# Check if user already exists
print_msg "$YELLOW" "Setting up user authentication..."
if id "$USERNAME" &>/dev/null; then
    print_msg "$BLUE" "User '$USERNAME' already exists, updating password..."
    echo "$USERNAME:$PASSWORD" | chpasswd
else
    print_msg "$BLUE" "Creating user '$USERNAME'..."
    useradd -m -s /bin/bash $USERNAME
    echo "$USERNAME:$PASSWORD" | chpasswd
fi

# Restart the dante service
print_msg "$YELLOW" "Starting dante service..."
systemctl enable danted 2>/dev/null || true
systemctl restart danted || service danted restart

# Wait for service to start
sleep 2

# Check if service is running
if systemctl is-active --quiet danted; then
    print_msg "$GREEN" "✅ Dante server successfully configured and started"
else
    print_msg "$RED" "⚠️  Warning: Dante server is not running"
    print_msg "$YELLOW" "Check logs with: journalctl -u danted -n 50"
    print_msg "$YELLOW" "Or: tail -f /var/log/danted.log"
fi

# Test port accessibility
print_msg "$YELLOW" "Testing port accessibility..."
if command -v ss &> /dev/null; then
    if ss -tlnp 2>/dev/null | grep -q ":$PORT "; then
        print_msg "$GREEN" "✅ Port $PORT is listening"
    else
        print_msg "$RED" "⚠️  Port $PORT is not listening"
    fi
elif command -v netstat &> /dev/null; then
    if netstat -tlnp 2>/dev/null | grep -q ":$PORT "; then
        print_msg "$GREEN" "✅ Port $PORT is listening"
    else
        print_msg "$RED" "⚠️  Port $PORT is not listening"
    fi
fi

# Output the credentials with multiple formats
echo ""
print_msg "$GREEN" "======================================"
print_msg "$GREEN" "🔐 SOCKS5 Proxy Configuration"
print_msg "$GREEN" "======================================"
echo ""
print_msg "$YELLOW" "Server IP:    $BLUE$PUBLIC_IP"
print_msg "$YELLOW" "Port:         $BLUE$PORT"
print_msg "$YELLOW" "Username:     $BLUE$USERNAME"
print_msg "$YELLOW" "Password:     $BLUE$PASSWORD"
print_msg "$YELLOW" "Interface:    $BLUE$INTERFACE"
echo ""
print_msg "$GREEN" "======================================"
print_msg "$GREEN" "📋 Connection Formats"
print_msg "$GREEN" "======================================"
echo ""
print_msg "$YELLOW" "Simple format:"
echo "$PUBLIC_IP:$PORT:$USERNAME:$PASSWORD"
echo ""
print_msg "$YELLOW" "SOCKS5 URL:"
echo "socks5://$USERNAME:$PASSWORD@$PUBLIC_IP:$PORT"
echo ""
print_msg "$YELLOW" "cURL test command (IPv4):"
echo "curl -4 -x socks5://$USERNAME:$PASSWORD@$PUBLIC_IP:$PORT https://ipinfo.io"
echo ""
print_msg "$GREEN" "======================================"
print_msg "$RED" "⚠️  IMPORTANT: Save these credentials NOW!"
print_msg "$RED" "They will not be shown again!"
print_msg "$GREEN" "======================================"
echo ""
print_msg "$YELLOW" "Useful commands:"
echo "  Check status:  systemctl status danted"
echo "  View logs:     journalctl -u danted -f"
echo "  Restart:       systemctl restart danted"
echo "  Reset password: echo '$USERNAME:NEWPASS' | chpasswd"