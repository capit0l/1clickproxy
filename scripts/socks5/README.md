# SOCKS5 Proxy Scripts

This directory contains installation scripts for SOCKS5 proxy servers.

## Available Scripts

### socks5-dante.sh
High-performance SOCKS5 proxy server using Dante.

**Features:**
- Automatic installation and configuration
- Username/password authentication
- Auto-generated secure passwords
- IPv4 and IPv6 support
- Production-ready configuration

**Usage:**
```bash
sudo bash socks5-dante.sh
```

**Default Configuration:**
- Port: Random (10000-30000 range for security)
- Authentication: Username/password
- User: Random 8-character alphanumeric (displayed after installation)
- Password: Auto-generated (displayed after installation)

**Requirements:**
- Ubuntu 20.04+ / Debian 10-13+ / CentOS 8+
- Root or sudo access
- Open the randomly assigned port (displayed after installation)

**Post-Installation:**
1. Save the displayed credentials
2. Configure firewall if needed
3. Test with: `curl -x socks5://user:pass@server:PORT https://ipinfo.io` (use the displayed port)

## Configuration Files

- `/etc/danted.conf` - Main configuration file
- See `../../configs/dante-example.conf` for advanced configuration options

## Troubleshooting

Common issues and solutions:

1. **Service won't start**
   - Check logs: `sudo journalctl -u danted -n 50`
   - Verify port availability: `sudo netstat -tulpn | grep $(grep "port" /etc/danted.conf | grep -oP '\d+')`

2. **Connection refused**
   - Check firewall: `sudo ufw status`
   - Verify service status: `sudo systemctl status danted`
   - Note: The port is randomly assigned, check `/etc/danted.conf` for the actual port

3. **Authentication failed**
   - Reset password: `echo "USERNAME:newpassword" | sudo chpasswd` (replace USERNAME with your actual username)

## Client Configuration

### Command Line
```bash
# Using curl (replace USERNAME, PASSWORD, and PORT with actual values from installation)
curl -x socks5://USERNAME:PASSWORD@server:PORT https://example.com

# Using proxychains (replace USERNAME, PASSWORD, and PORT with actual values from installation)
echo "socks5 server PORT USERNAME PASSWORD" >> /etc/proxychains.conf
proxychains curl https://example.com
```

### Browser Extensions
- **Firefox**: FoxyProxy
- **Chrome**: Proxy SwitchyOmega

### System-wide (Linux)
```bash
# Replace USERNAME, PASSWORD, and PORT with actual values from installation
export ALL_PROXY=socks5://USERNAME:PASSWORD@server:PORT
export all_proxy=$ALL_PROXY
```

## Security Recommendations

1. **Port is already randomized** for security (10000-30000 range)

2. **IP Whitelisting** (replace PORT with your actual port)
   ```bash
   # Get the actual port first
   PORT=$(grep "port" /etc/danted.conf | grep -oP '\d+')
   sudo ufw allow from YOUR_IP to any port $PORT
   ```

3. **Monitor access**
   ```bash
   sudo tail -f /var/log/syslog | grep danted
   ```

## Uninstallation

To remove Dante SOCKS5 proxy:
```bash
sudo ../../utils/uninstall.sh socks5
```

## Contributing

To improve this script or add new SOCKS5 implementations, see [CONTRIBUTING.md](../../CONTRIBUTING.md)
