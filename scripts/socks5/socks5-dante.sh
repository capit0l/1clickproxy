#!/bin/bash

# Exit on error
set -e

# Update and install dante-server
echo "Updating and installing dante-server..."
apt update && apt install dante-server -y

# Generate a random port between 10000-30000
PORT=$(shuf -i 10000-30000 -n 1)

# Generate a random username (8 characters, alphanumeric)
USERNAME=$(openssl rand -hex 4)

# Generate a random password (16 characters)
PASSWORD=$(openssl rand -base64 12)

# Configure dante server
echo "Configuring dante server..."
cat > /etc/danted.conf << EOF
logoutput: stderr
# Internal address to listen on
internal: 0.0.0.0 port = $PORT
# External interface for outgoing connections
external: eth0
# Authentication method (username/password)
method: username
# User privileges
user.privileged: root
user.notprivileged: nobody
# Client access control
client pass {
    from: 0.0.0.0/0 to: 0.0.0.0/0
    log: connect disconnect error
}
# Server pass rules
pass {
    from: 0.0.0.0/0 to: 0.0.0.0/0
    command: bind connect
    log: connect disconnect error
}
EOF

# Check if user already exists
if id "$USERNAME" &>/dev/null; then
    echo "User '$USERNAME' already exists, updating password..."
    echo "$USERNAME:$PASSWORD" | chpasswd
else
    echo "Creating user '$USERNAME'..."
    useradd -m -s /bin/bash $USERNAME
    echo "$USERNAME:$PASSWORD" | chpasswd
fi

# Restart the dante service
echo "Restarting dante service..."
service danted restart

# Check if service is running
if systemctl is-active --quiet danted; then
    echo "✅ Dante server successfully configured and started"
else
    echo "⚠️ Warning: Dante server is not running, check logs with 'journalctl -u danted'"
fi

# Output the credentials
echo "======================================"
echo "🔐 SOCKS5 Credentials"
echo "======================================"
echo "Username: $USERNAME"
echo "Password: $PASSWORD"
echo "Port: $PORT"
echo "======================================"
echo "Please save these credentials in a secure location."