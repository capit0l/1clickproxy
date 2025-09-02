# Troubleshooting Guide

## Quick Diagnostics

Run this command to check your proxy status:
```bash
# For SOCKS5 (Dante)
sudo systemctl status danted
sudo netstat -tulpn | grep 22888
sudo journalctl -u danted -n 50
```

## Common Issues and Solutions

### 🔴 Installation Issues

#### Error: "Package dante-server not found"
**Cause**: Package repository not configured or outdated package lists.

**Solution**:
```bash
# Ubuntu/Debian
sudo apt update
sudo apt install software-properties-common
sudo add-apt-repository universe
sudo apt update
sudo apt install dante-server

# CentOS/RHEL
sudo yum install epel-release
sudo yum update
sudo yum install dante-server
```

#### Error: "Permission denied"
**Cause**: Script not running with proper privileges.

**Solution**:
```bash
# Run with sudo
sudo bash scripts/socks5/socks5-dante.sh

# Or change permissions
chmod +x scripts/socks5/socks5-dante.sh
sudo ./scripts/socks5/socks5-dante.sh
```

### 🔴 Service Issues

#### Service won't start
**Symptoms**: 
- `systemctl status danted` shows "failed"
- Service exits immediately after starting

**Common Causes & Solutions**:

1. **Port already in use**
   ```bash
   # Check what's using the port
   sudo lsof -i :22888
   # or
   sudo netstat -tulpn | grep 22888
   
   # Kill the process or change port in config
   ```

2. **Configuration syntax error**
   ```bash
   # Test configuration
   danted -V -f /etc/danted.conf
   
   # Check for errors in log
   sudo journalctl -u danted -n 100
   ```

3. **Network interface issue**
   ```bash
   # Check available interfaces
   ip addr show
   
   # Update /etc/danted.conf with correct interface
   # Replace 'eth0' with your actual interface (e.g., 'ens3', 'enp0s3')
   ```

#### Service running but can't connect
**Symptoms**:
- Service shows as active
- Cannot connect from client
- Connection timeout or refused

**Solutions**:

1. **Check firewall**
   ```bash
   # UFW
   sudo ufw status verbose
   sudo ufw allow 22888/tcp
   
   # iptables
   sudo iptables -L -n | grep 22888
   ```

2. **Verify binding address**
   ```bash
   # Check if service is listening
   sudo ss -tulpn | grep 22888
   
   # Should show 0.0.0.0:22888 or *:22888
   ```

3. **Test locally first**
   ```bash
   # Test from the server itself
   curl -x socks5://sincere:PASSWORD@localhost:22888 https://ipinfo.io
   ```

### 🔴 Authentication Issues

#### Error: "Authentication failed"
**Causes**:
- Wrong username/password
- User doesn't exist
- PAM configuration issue

**Solutions**:
```bash
# Verify user exists
id sincere

# Reset password
sudo passwd sincere

# Check PAM configuration
sudo cat /etc/pam.d/danted

# Recreate user if needed
sudo userdel sincere
sudo useradd -m -s /bin/bash sincere
echo "sincere:YourPassword" | sudo chpasswd
```

### 🔴 Performance Issues

#### Slow connection speed
**Possible causes**:
- Network congestion
- CPU limitations
- Incorrect buffer sizes

**Solutions**:
1. **Check server resources**
   ```bash
   top
   iostat -x 1
   netstat -i
   ```

2. **Optimize configuration**
   Add to `/etc/danted.conf`:
   ```
   # Increase buffer sizes
   socket.recvbuf.udp: 256k
   socket.sendbuf.udp: 256k
   socket.recvbuf.tcp: 256k
   socket.sendbuf.tcp: 256k
   ```

3. **Check bandwidth limits**
   ```bash
   # Test server bandwidth
   speedtest-cli
   ```

### 🔴 Client Configuration Issues

#### Browser can't connect
**Common issues**:
- Wrong proxy type selected (HTTP instead of SOCKS5)
- Incorrect port or credentials
- DNS resolution issues

**Solutions**:
1. Ensure SOCKS5 (not HTTP) is selected
2. Use IP address instead of hostname
3. Check "Remote DNS" option if available
4. Test with command-line tool first

#### System-wide proxy not working
**Note**: Not all applications respect system proxy settings.

**Solutions**:
```bash
# Linux - Set environment variables
export ALL_PROXY=socks5://sincere:password@server:22888
export all_proxy=socks5://sincere:password@server:22888

# Test
curl https://ipinfo.io
```

## Diagnostic Commands

### Check Service Status
```bash
# Service status
sudo systemctl status danted
sudo systemctl is-active danted
sudo systemctl is-enabled danted

# View logs
sudo journalctl -u danted -f  # Follow mode
sudo journalctl -u danted --since "1 hour ago"
sudo journalctl -u danted -p err  # Only errors
```

### Network Diagnostics
```bash
# Check listening ports
sudo netstat -tulpn | grep danted
sudo ss -tulpn | grep 22888
sudo lsof -i :22888

# Test connectivity
telnet YOUR_SERVER_IP 22888
nc -zv YOUR_SERVER_IP 22888

# Check firewall
sudo iptables -L -n -v
sudo ufw status numbered
```

### Configuration Validation
```bash
# Test Dante configuration
danted -V -f /etc/danted.conf

# Check configuration syntax
danted -f /etc/danted.conf -V
```

## Log Files

### Important log locations:
- **Dante logs**: `/var/log/syslog` or `journalctl -u danted`
- **System logs**: `/var/log/messages` or `/var/log/syslog`
- **Authentication logs**: `/var/log/auth.log`

### Enable verbose logging:
Add to `/etc/danted.conf`:
```
debug: 1
logoutput: /var/log/danted.log
```

## Emergency Recovery

### Complete Reset
If nothing else works, perform a complete reset:

```bash
#!/bin/bash
# Stop service
sudo systemctl stop danted

# Backup config
sudo cp /etc/danted.conf /etc/danted.conf.backup

# Remove and reinstall
sudo apt remove --purge dante-server
sudo apt autoremove
sudo apt install dante-server

# Restore or regenerate config
# Run the installation script again
sudo bash scripts/socks5/socks5-dante.sh
```

## Getting Further Help

If you're still experiencing issues:

1. **Collect diagnostic information**:
   ```bash
   # Save this output
   sudo systemctl status danted > debug.log
   sudo journalctl -u danted -n 200 >> debug.log
   sudo netstat -tulpn >> debug.log
   cat /etc/danted.conf >> debug.log
   ```

2. **Check existing issues**: [GitHub Issues](https://github.com/YOUR_USERNAME/1clickproxy/issues)

3. **Create a new issue** with:
   - OS and version: `cat /etc/os-release`
   - Error messages from `debug.log`
   - Steps you've already tried
   - Expected vs actual behavior

## FAQ

**Q: Can I change the port after installation?**
A: Yes, edit `/etc/danted.conf`, change the port number, and restart the service.

**Q: How do I add multiple users?**
A: Create system users with `useradd` and set passwords. Dante uses system authentication by default.

**Q: Is it safe to run on production servers?**
A: Yes, but implement proper security measures: firewall rules, IP whitelisting, and regular updates.

**Q: Can I limit bandwidth per user?**
A: Dante doesn't support per-user bandwidth limits natively. Consider using `tc` (traffic control) or a different proxy solution.

**Q: How do I enable IPv6?**
A: Add IPv6 addresses to the internal/external directives in `/etc/danted.conf`:
```
internal: :: port = 22888
external: eth0
```
