# Tailscale CLI Reference

Complete reference for Tailscale CLI commands and mesh networking operations.

---

## Installation

```bash
# macOS
brew install tailscale

# Ubuntu/Debian
curl -fsSL https://tailscale.com/install.sh | sh

# Start service (Linux)
sudo systemctl enable --now tailscaled

# Verify installation
tailscale version
```

---

## Connection Management

### Connect/Login

```bash
# Login and connect
tailscale up

# Login with specific options
tailscale up --accept-routes --accept-dns

# Login without DNS
tailscale up --accept-dns=false

# Login with specific exit node
tailscale up --exit-node=exit-node-name

# Login with specific advertised routes
tailscale up --advertise-routes=192.168.1.0/24

# Login with specific tags
tailscale up --advertised-tags=tag:server,tag:prod

# Login with shields up (block all incoming)
tailscale up --shields-up
```

### Disconnect/Logout

```bash
# Disconnect (stay logged in)
tailscale down

# Logout completely
tailscale logout
```

---

## Status and Information

### Connection Status

```bash
# Show status
tailscale status

# Show status with IPs only
tailscale status --peers=false

# Show status in JSON
tailscale status --json

# Show detailed peer information
tailscale status --self=false

# Show web-accessible status
tailscale status --web
```

### IP Addresses

```bash
# Show your Tailscale IPs
tailscale ip

# Show IPv4 only
tailscale ip -4

# Show IPv6 only
tailscale ip -6
```

### Network Check

```bash
# Run network connectivity check
tailscale netcheck

# Run with verbose output
tailscale netcheck --verbose
```

### Ping Devices

```bash
# Ping device by name
tailscale ping device-name

# Ping with count
tailscale ping device-name --c 5

# Ping until stopped
tailscale ping device-name --until-direct
```

---

## File Sharing (Taildrop)

### Send Files

```bash
# Send file to device
tailscale file cp file.txt device-name:

# Send multiple files
tailscale file cp file1.txt file2.txt device-name:

# Send with verbose output
tailscale file cp --verbose file.txt device-name:
```

### Receive Files

```bash
# List pending files
tailscale file get

# Save received file
tailscale file get file.txt

# Save to specific location
tailscale file get file.txt /path/to/destination/

# Get all pending files
tailscale file get .
```

---

## Device Management

### List Devices

```bash
# List all devices (via web)
# No direct CLI command - use:
tailscale status

# Or access via admin console
# https://login.tailscale.com/admin/machines
```

### Set Device Name

```bash
# Set hostname
tailscale up --hostname=my-device-name

# Update existing connection with new hostname
tailscale set --hostname=new-name
```

### Lock Device

```bash
# Enable Tailscale SSH
tailscale up --ssh

# Disable Tailscale SSH
tailscale up --ssh=false
```

---

## Exit Nodes

### Use Exit Node

```bash
# List available exit nodes
tailscale status | grep "exit node"

# Connect using exit node
tailscale up --exit-node=exit-node-name

# Connect to suggested exit node
tailscale up --exit-node=

# Disable exit node
tailscale up --exit-node=
```

### Advertise as Exit Node

```bash
# Advertise as exit node
tailscale up --advertise-exit-node

# Stop advertising as exit node
tailscale up --advertise-exit-node=false
```

---

## Subnet Routing

### Advertise Routes

```bash
# Advertise subnet routes
tailscale up --advertise-routes=192.168.1.0/24

# Advertise multiple subnets
tailscale up --advertise-routes=192.168.1.0/24,10.0.0.0/24

# Stop advertising routes
tailscale up --advertise-routes=
```

### Accept Routes

```bash
# Accept subnet routes from other nodes
tailscale up --accept-routes

# Disable accepting routes
tailscale up --accept-routes=false
```

---

## DNS Configuration

### Enable/Disable DNS

```bash
# Accept DNS configuration
tailscale up --accept-dns

# Disable DNS
tailscale up --accept-dns=false
```

### MagicDNS

```bash
# MagicDNS is enabled by default when you use Tailscale DNS
# Access devices by name: ssh device-name

# Check DNS status
tailscale status --json | jq '.MagicDNS'
```

---

## SSH (Tailscale SSH)

### Enable SSH

```bash
# Enable Tailscale SSH
tailscale up --ssh

# Connect via Tailscale SSH
ssh device-name

# Connect with specific user
ssh user@device-name
```

### Disable SSH

```bash
# Disable Tailscale SSH
tailscale up --ssh=false
```

---

## Network Lock (Tailnet Lock)

### Enable Network Lock

```bash
# Initialize network lock (admin only)
tailscale lock init

# Check lock status
tailscale lock status

# Add signing key
tailscale lock add <key>

# Remove signing key
tailscale lock remove <key>

# Disable network lock
tailscale lock disable
```

---

## Web Interface

### Open Web UI

```bash
# Open local web UI
tailscale web

# Access at http://localhost:8088 by default
```

---

## Debugging and Diagnostics

### Debug Commands

```bash
# Show debug information
tailscale debug

# Show connection preferences
tailscale debug prefs

# Show network map
tailscale debug netmap

# Show DERP (relay) status
tailscale debug derp

# Generate bug report
tailscale bugreport
```

### Logs

```bash
# Follow logs (Linux)
sudo journalctl -u tailscaled -f

# View logs (macOS)
log stream --predicate 'process == "tailscaled"' --level debug
```

---

## ACLs and Access Control

### Test ACLs

```bash
# ACLs are managed via web console
# https://login.tailscale.com/admin/acls

# Test connectivity between devices
tailscale ping device-name
```

---

## Common Workflows

### Basic Setup

```bash
# Install and login
sudo apt install tailscale  # or brew install
tailscale up

# Verify connection
tailscale status
tailscale ip
```

### Share Files Between Devices

```bash
# On receiving device, check for files
tailscale file get

# On sending device
tailscale file cp document.pdf other-device:

# On receiving device, accept file
tailscale file get document.pdf ~/Downloads/
```

### Access Home Network from Outside

```bash
# On home device (advertise subnet)
tailscale up --advertise-routes=192.168.1.0/24

# Approve route in admin console
# https://login.tailscale.com/admin/machines

# On remote device (accept routes)
tailscale up --accept-routes

# Access home device
ssh 192.168.1.100
```

### Use as VPN (Exit Node)

```bash
# On device with good internet (advertise as exit node)
tailscale up --advertise-exit-node

# Approve in admin console

# On client device
tailscale up --exit-node=exit-node-name

# Verify external IP changed
curl ifconfig.me
```

### Connect to Remote Server via SSH

```bash
# On remote server, enable Tailscale SSH
tailscale up --ssh

# From local machine
ssh server-name

# Or with specific user
ssh user@server-name
```

---

## Configuration Files

### Linux

```bash
# Service file
/lib/systemd/system/tailscaled.service

# State directory
/var/lib/tailscale/

# Configuration
/etc/default/tailscaled
```

### macOS

```bash
# Application
/Applications/Tailscale.app

# Logs
~/Library/Logs/Tailscale/
```

---

## Environment Variables

```bash
# Custom DERP server
export TS_DERP_MAP_URL=https://custom-derp-map.example.com/

# Disable DERP (relay servers)
export TS_DEBUG_DISABLE_DERP=true

# Enable verbose logging
export TS_DEBUG_FIREWALL_MODE=auto
```

---

## Advanced Features

### Funnel (Public Access)

```bash
# Expose local service to public internet via Tailscale
# Requires Funnel to be enabled in admin console

tailscale funnel 3000  # Expose localhost:3000

# Check funnel status
tailscale funnel status

# Disable funnel
tailscale funnel off
```

### Serve (Private Access)

```bash
# Share local service within tailnet
tailscale serve 8080

# Share specific path
tailscale serve /app http://localhost:3000

# Check serve status
tailscale serve status

# Disable serve
tailscale serve off
```

---

## Tips & Best Practices

### Security
- Enable MagicDNS for easier device access
- Use Tailscale SSH instead of exposing SSH to internet
- Use ACLs to restrict access between devices
- Enable Network Lock for critical environments
- Use tags to organize devices by role/environment

### Performance
- Use exit nodes close to your location
- Enable DERP relay fallback for NAT traversal
- Use subnet routing instead of individual device VPN
- Monitor `tailscale netcheck` for connectivity issues

### Organization
- Set meaningful device names
- Use tags for grouping (tag:server, tag:laptop)
- Document subnet routes in admin console
- Regularly review and remove unused devices

---

## Troubleshooting

### Connection Issues

```bash
# Check status
tailscale status

# Run network check
tailscale netcheck

# Restart service (Linux)
sudo systemctl restart tailscaled

# Check if firewall blocking
sudo tailscale debug prefs

# Try reconnecting
tailscale down
tailscale up
```

### DNS Not Working

```bash
# Verify DNS is enabled
tailscale status | grep DNS

# Re-enable DNS
tailscale up --accept-dns

# Check system DNS settings (Linux)
resolvectl status
```

### File Transfer Failing

```bash
# Check both devices are connected
tailscale status

# Verify Taildrop is enabled (check admin console)

# Try with full device name
tailscale file cp file.txt device.tail-xxxx.ts.net:
```

### Cannot Access Subnet Routes

```bash
# Verify routes are approved in admin console
# https://login.tailscale.com/admin/machines

# Ensure --accept-routes is enabled
tailscale up --accept-routes

# Check routing table (Linux)
ip route | grep tailscale
```

---

## Key Differences vs Traditional VPN

### Advantages
- Peer-to-peer connections (faster)
- WireGuard-based (modern crypto)
- Automatic NAT traversal
- Per-device access control
- Built-in MagicDNS
- Easy file sharing (Taildrop)

### When to Use
- Remote access to home/office network
- Secure connection between cloud servers
- Safe file sharing between devices
- Alternative to traditional VPN for teams
- Accessing services without port forwarding

---

## Related Resources

- [Official Tailscale Docs](https://tailscale.com/kb/)
- [Tailscale GitHub](https://github.com/tailscale/tailscale)
- [ACL Reference](https://tailscale.com/kb/1018/acls/)
- [Exit Nodes Guide](https://tailscale.com/kb/1103/exit-nodes/)
- [Subnet Routers Guide](https://tailscale.com/kb/1019/subnets/)
