# Frequently Asked Questions (FAQ)

## General Questions

### What is 1ClickProxy?
1ClickProxy is a collection of automated installation scripts for quickly deploying various proxy servers on Linux systems. It simplifies the complex process of proxy server setup into a single command execution.

### Which operating systems are supported?
We officially support:
- Ubuntu 20.04, 22.04, 23.x, 24.04 LTS
- Debian 10 (Buster), 11 (Bullseye), 12 (Bookworm), 13 (Trixie)
- CentOS 8 and newer
- RHEL 8 and newer
- Rocky Linux 8 and newer
- AlmaLinux 8 and newer

### Do I need technical knowledge to use these scripts?
Basic Linux command-line knowledge is helpful but not required. The scripts are designed to be user-friendly with clear instructions and automatic configuration.

### Is this free to use?
Yes! 1ClickProxy is open-source and free to use under the MIT License. You only pay for your server/VPS costs.

## Installation Questions

### How much server resources do I need?
**Minimum requirements:**
- RAM: 512MB
- CPU: 1 vCPU
- Storage: 1GB free space
- Network: 100 Mbps

**Recommended for production:**
- RAM: 1-2GB
- CPU: 2 vCPUs
- Storage: 10GB free space
- Network: 1 Gbps

### Can I install multiple proxy types on the same server?
Yes, but ensure they use different ports. Default ports:
- SOCKS5 (Dante): 22888
- HTTP (Squid): 3128
- Shadowsocks: 8388
- V2Ray: 10086
- WireGuard: 51820

### How long does installation take?
Typically 1-3 minutes, depending on:
- Server specifications
- Internet connection speed
- Package download size

### Can I run this on a home server?
Yes, but you'll need:
- Static IP or Dynamic DNS
- Port forwarding configured on your router
- ISP that doesn't block proxy protocols

## Security Questions

### Are the generated passwords secure?
Yes, passwords are generated using OpenSSL's cryptographically secure random number generator, creating 16-character passwords with high entropy.

### How can I make my proxy more secure?

1. **Use IP whitelisting:**
   ```bash
   sudo ufw allow from YOUR_IP to any port 22888
   ```

2. **Change default ports:**
   Edit configuration file and restart service

3. **Enable fail2ban:**
   ```bash
   sudo apt install fail2ban
   ```

4. **Regular updates:**
   ```bash
   sudo apt update && sudo apt upgrade
   ```

5. **Monitor logs:**
   ```bash
   sudo journalctl -u danted -f
   ```

### Is my traffic encrypted?
- **SOCKS5**: No built-in encryption (use SSH tunnel for encryption)
- **Shadowsocks**: Yes, encrypted by default
- **V2Ray**: Yes, with various encryption methods
- **WireGuard**: Yes, strong encryption

### Can my ISP see I'm using a proxy?
- SOCKS5/HTTP proxies: Traffic patterns may be detectable
- Shadowsocks/V2Ray: Designed to be harder to detect
- WireGuard: Appears as regular encrypted traffic

## Usage Questions

### How do I test if my proxy is working?
```bash
# Command line test
curl -x socks5://user:pass@server:port https://ipinfo.io

# Should return the server's IP, not your local IP
```

### Can I use this with streaming services?
Proxy servers may work with some services, but:
- Many streaming services actively block proxy/VPN traffic
- Performance may vary
- Check service terms of use

### How many users can connect simultaneously?
Depends on:
- Server specifications (CPU, RAM, bandwidth)
- User activity (browsing vs streaming)
- Proxy type and configuration

**Rough estimates** (1GB RAM, 1 vCPU):
- Light browsing: 50-100 users
- Mixed usage: 20-50 users
- Heavy usage: 10-20 users

### Can I limit bandwidth per user?
Native support varies:
- **Dante (SOCKS5)**: No built-in support
- **Squid (HTTP)**: Yes, with delay pools
- **V2Ray**: Yes, with traffic shaping

Alternative: Use Linux traffic control (`tc` command)

### How do I add more users?

For SOCKS5 (Dante):
```bash
# Create new user
sudo useradd -m -s /bin/bash newuser
echo "newuser:password" | sudo chpasswd
```

## Troubleshooting Questions

### Why can't I connect to my proxy?

Common causes:
1. **Firewall blocking port** - Check firewall rules
2. **Service not running** - Check service status
3. **Wrong credentials** - Verify username/password
4. **Network interface** - Ensure correct interface in config

### My proxy is slow, how can I improve speed?

1. **Check server location** - Closer = faster
2. **Upgrade server specs** - More CPU/RAM helps
3. **Check bandwidth limits** - Both server and client
4. **Optimize configuration** - Increase buffer sizes
5. **Use a different protocol** - Some are faster than others

### Can I change the port after installation?

Yes:
1. Edit the configuration file
2. Update firewall rules
3. Restart the service

Example for SOCKS5:
```bash
sudo nano /etc/danted.conf
# Change: internal: 0.0.0.0 port = NEW_PORT
sudo systemctl restart danted
sudo ufw allow NEW_PORT/tcp
```

### How do I uninstall a proxy?

```bash
# Stop service
sudo systemctl stop service_name
sudo systemctl disable service_name

# Remove package
sudo apt remove package_name  # Debian/Ubuntu
sudo yum remove package_name  # CentOS/RHEL

# Remove configuration
sudo rm /etc/config_file

# Remove user (optional)
sudo userdel proxy_user
```

## Advanced Questions

### Can I use authentication methods other than username/password?

Depends on proxy type:
- **Dante**: Supports PAM, LDAP, Kerberos
- **Squid**: Supports LDAP, NTLM, Kerberos, RADIUS
- **V2Ray**: UUID-based authentication

### How do I set up a proxy chain?

Configure your client to use multiple proxies:
```bash
# Example with proxychains
echo "socks5 proxy1.com 1080 user1 pass1" >> /etc/proxychains.conf
echo "socks5 proxy2.com 1080 user2 pass2" >> /etc/proxychains.conf
```

### Can I log user activity?

Yes, but consider privacy implications:
- **Dante**: Logs connections by default
- **Squid**: Extensive logging options
- **V2Ray**: Configurable access logs

### How do I set up load balancing?

Options:
1. **HAProxy** for multiple proxy backends
2. **nginx** stream module
3. **Built-in** features (V2Ray supports multiple upstreams)

### Can I use this with Docker?

Yes, Docker images can be created. Benefits:
- Easier deployment
- Better isolation
- Simpler updates

Example Dockerfile available in `utils/docker/`

## Contributing Questions

### How can I contribute to the project?

We welcome:
- Bug reports and fixes
- New proxy scripts
- Documentation improvements
- Translation help
- Testing and feedback

See [CONTRIBUTING.md](../CONTRIBUTING.md) for guidelines.

### I found a bug, what should I do?

1. Check if it's already reported in [Issues](https://github.com/YOUR_USERNAME/1clickproxy/issues)
2. If not, create a new issue with:
   - OS and version
   - Steps to reproduce
   - Error messages
   - Expected behavior

### Can I request a new proxy type?

Yes! Open an issue with:
- Proxy software name
- Use case
- Why it would benefit others

### How do I suggest improvements?

- Open an issue for discussion
- Submit a pull request with changes
- Join our community discussions

## Support Questions

### Is there commercial support available?

Currently, we offer community support through:
- GitHub Issues
- Documentation
- FAQ (this document)

For professional deployment assistance, contact contributors directly.

### Where can I get help?

1. Read the [documentation](../README.md)
2. Check [Troubleshooting Guide](TROUBLESHOOTING.md)
3. Search [existing issues](https://github.com/YOUR_USERNAME/1clickproxy/issues)
4. Create a new issue if needed

### How often are scripts updated?

We aim to:
- Fix critical bugs within 48 hours
- Update scripts monthly for improvements
- Test compatibility with new OS versions quarterly

### Can I use this in production?

Yes, but:
- Test thoroughly first
- Implement proper security measures
- Monitor performance and logs
- Keep software updated
- Have a backup plan

---

**Didn't find your answer?** [Open an issue](https://github.com/YOUR_USERNAME/1clickproxy/issues/new) and we'll help!
