# Installation Guide

## Prerequisites

Before installing any proxy script, ensure your system meets these requirements:

### System Requirements
- **Operating System**: Ubuntu 20.04+, Debian 10-13+, or CentOS 8+
- **Architecture**: x86_64 or ARM64
- **Memory**: Minimum 512MB RAM (1GB recommended)
- **Storage**: At least 1GB free space
- **Network**: Public IP address with open ports
- **Access**: Root or sudo privileges

### Required Software
```bash
# Check if you have the required tools
bash --version  # Should be 4.0 or higher
openssl version # Required for password generation
systemctl --version # Required for service management
```

## Installation Methods

### Method 1: Quick Install (Recommended)

Use our one-liner installation commands for quick setup:

#### SOCKS5 Proxy (Dante)
```bash
wget -qO- https://raw.githubusercontent.com/YOUR_USERNAME/1clickproxy/main/scripts/socks5/socks5-dante.sh | sudo bash
```

### Method 2: Manual Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/YOUR_USERNAME/1clickproxy.git
   cd 1clickproxy
   ```

2. **Choose your proxy type**
   ```bash
   ls scripts/
   # Available: socks5, http, shadowsocks, v2ray, wireguard
   ```

3. **Run the installation script**
   ```bash
   # For SOCKS5
   sudo bash scripts/socks5/socks5-dante.sh
   ```

### Method 3: Download Individual Scripts

```bash
# Download specific script
wget https://raw.githubusercontent.com/YOUR_USERNAME/1clickproxy/main/scripts/socks5/socks5-dante.sh

# Make executable
chmod +x socks5-dante.sh

# Run installation
sudo ./socks5-dante.sh
```

## Post-Installation

### 1. Save Your Credentials
After installation, credentials will be displayed:
```
======================================
🔐 Proxy Credentials
======================================
Username: [username]
Password: [auto-generated]
Port: [port]
======================================
```
**⚠️ Important**: Save these credentials immediately in a secure location.

### 2. Configure Firewall

#### Using UFW (Ubuntu/Debian)
```bash
# Get the actual port from configuration (randomized for security)
PORT=$(grep "port" /etc/danted.conf | grep -oP '\d+')

# Allow proxy port
sudo ufw allow $PORT/tcp

# Allow from specific IP only (recommended)
sudo ufw allow from YOUR_CLIENT_IP to any port $PORT

# Enable firewall
sudo ufw enable
```

#### Using iptables
```bash
# Get the actual port and allow it
PORT=$(grep "port" /etc/danted.conf | grep -oP '\d+')
sudo iptables -A INPUT -p tcp --dport $PORT -j ACCEPT

# Save rules
sudo iptables-save > /etc/iptables/rules.v4
```

### 3. Verify Installation

```bash
# Check service status
sudo systemctl status danted  # For SOCKS5

# Test connectivity (use actual username, password, and port from installation output)
curl -x socks5://USERNAME:PASSWORD@localhost:PORT https://ipinfo.io
```

## Troubleshooting

### Common Issues

1. **Permission Denied**
   - Ensure you're running with sudo
   - Check file permissions: `ls -la scripts/`

2. **Service Won't Start**
   - Check logs: `journalctl -u danted -n 50`
   - Verify port availability: `PORT=$(grep "port" /etc/danted.conf | grep -oP '\d+'); netstat -tulpn | grep $PORT`

3. **Connection Refused**
   - Check firewall rules: `sudo ufw status`
   - Verify service is running: `systemctl is-active danted`

4. **Package Not Found**
   - Update package lists: `sudo apt update` or `sudo yum update`
   - Check repository configuration

### Getting Help

If you encounter issues:
1. Check the [Troubleshooting Guide](TROUBLESHOOTING.md)
2. Search [existing issues](https://github.com/YOUR_USERNAME/1clickproxy/issues)
3. Create a [new issue](https://github.com/YOUR_USERNAME/1clickproxy/issues/new) with:
   - OS version and distribution
   - Error messages
   - Steps to reproduce

## Uninstallation

To remove a proxy installation:

```bash
# Stop and disable service
sudo systemctl stop danted
sudo systemctl disable danted

# Remove package
sudo apt remove dante-server  # Debian/Ubuntu
sudo yum remove dante-server  # CentOS/RHEL

# Remove configuration
sudo rm /etc/danted.conf

# Remove user (optional)
sudo userdel sincere
```

## Security Recommendations

1. **Change default ports** after installation
2. **Use IP whitelisting** for production environments
3. **Enable logging** for audit purposes
4. **Regular updates**: Keep proxy software updated
5. **Monitor resources**: Watch for unusual CPU/bandwidth usage
6. **Rotate passwords** periodically

## Next Steps

- [Configure your client](../README.md#usage)
- [Review security best practices](../README.md#security)
- [Contribute to the project](../CONTRIBUTING.md)
