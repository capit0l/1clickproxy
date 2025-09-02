# Utility Scripts

This directory contains helpful utility scripts for managing your proxy installations.

## Available Scripts

### check-proxy.sh
Check the status and test connectivity of installed proxy servers.

**Usage:**
```bash
./check-proxy.sh [proxy-type]
```

**Options:**
- `socks5` - Check SOCKS5 proxy only
- `all` - Check all installed proxies (default)
- `help` - Show help message

**Testing connectivity:**
```bash
PROXY_USER=username PROXY_PASS=password ./check-proxy.sh socks5
```

### uninstall.sh
Safely uninstall proxy servers and clean up configuration.

**Usage:**
```bash
sudo ./uninstall.sh [proxy-type]
```

**Options:**
- `socks5` - Uninstall SOCKS5 proxy
- `firewall` - Remove firewall rules
- `all` - Uninstall all proxies
- `help` - Show help message

### get-port.sh
Display the current port numbers used by installed proxies.

**Usage:**
```bash
./get-port.sh [proxy-type]
```

**Example output:**
```
SOCKS5 (Dante) port: 15432
```

### get-credentials.sh
Help find proxy credentials from system configuration.

**Usage:**
```bash
sudo ./get-credentials.sh
```

**Features:**
- Shows current port number
- Lists possible proxy usernames
- Provides password reset instructions

**Note:** Passwords are not stored in readable format for security. If you lose your credentials, you can either reset the password or reinstall the proxy.

## Security Notes

- Always run uninstall scripts with `sudo`
- Save your credentials immediately after installation
- Use random usernames and passwords (generated automatically)
- Monitor your proxy usage regularly with check-proxy.sh
