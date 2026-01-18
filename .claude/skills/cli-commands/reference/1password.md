# 1Password CLI Reference

Complete reference for 1Password CLI (`op`) commands and SSH agent integration.

---

## Installation

```bash
# Install 1Password CLI
brew install --cask 1password-cli

# Verify installation
op --version
```

---

## Authentication

### Sign In

```bash
# Interactive sign in
op signin

# Sign in to specific account
op signin my.1password.com

# Sign in with environment variables
export OP_SESSION_my=$(op signin my.1password.com --raw)
```

### Check Status

```bash
# Check if signed in
op whoami

# List accounts
op account list
```

---

## Item Operations

### Get Items

```bash
# Get item by name
op item get "Item Name"

# Get item by ID
op item get <item-id>

# Get item in JSON format
op item get "Item Name" --format json

# Get specific field
op item get "Item Name" --fields label=password
op item get "Item Name" --fields label=username

# Get multiple fields
op item get "Item Name" --fields label=username,label=password
```

### List Items

```bash
# List all items
op item list

# List items in specific vault
op item list --vault "Vault Name"

# List items with specific tags
op item list --tags work,dev

# Filter by category
op item list --categories Login,Password
```

### Create Items

```bash
# Create login item
op item create --category=login \
  --title="Service Name" \
  --vault="Vault Name" \
  username=user@example.com \
  password=secret123

# Create secure note
op item create --category="Secure Note" \
  --title="Note Title" \
  notesPlain="Secret information"
```

### Edit Items

```bash
# Edit field value
op item edit "Item Name" username=newuser@example.com

# Add field
op item edit "Item Name" --field label=apikey,value=abc123

# Delete field
op item edit "Item Name" --delete-field apikey
```

### Delete Items

```bash
# Delete item by name
op item delete "Item Name"

# Delete item by ID
op item delete <item-id>

# Archive instead of delete
op item delete "Item Name" --archive
```

---

## SSH Agent Integration

### Configuration

**SSH Config** (`~/.ssh/config`):
```
Host *
    IdentityAgent ~/.1password/agent.sock
```

### Check SSH Agent

```bash
# List keys in 1Password SSH agent
ssh-add -l

# Show full key details
ssh-add -L

# Get agent socket path
echo $SSH_AUTH_SOCK
```

### Test SSH Connection

```bash
# Test GitHub SSH
ssh -T git@github.com

# Test with verbose output
ssh -vT git@github.com

# Test connection to specific host
ssh -T user@hostname
```

### Troubleshooting SSH Agent

```bash
# Check if 1Password agent socket exists
ls -l ~/.1password/agent.sock

# Check SSH config
cat ~/.ssh/config

# Restart 1Password app (GUI) to restart agent

# Test agent with specific key
ssh-add -T ~/.ssh/id_ed25519.pub
```

---

## Document Management

### Get Documents

```bash
# Get document content
op document get "Document Name"

# Save document to file
op document get "Document Name" --output /path/to/file

# Get document by ID
op document get <document-id>
```

### Create Documents

```bash
# Upload document
op document create /path/to/file --title "Document Name"

# Upload to specific vault
op document create /path/to/file \
  --title "Document Name" \
  --vault "Vault Name"
```

---

## Vault Operations

### List Vaults

```bash
# List all vaults
op vault list

# Get vault details
op vault get "Vault Name"
```

### Vault Groups

```bash
# List vault groups
op vault group list "Vault Name"

# Grant group access
op vault group grant "Vault Name" "Group Name"
```

---

## Common Workflows

### Retrieve API Key

```bash
# Get API key from item
API_KEY=$(op item get "Service Name" --fields label=apikey)
echo $API_KEY
```

### Retrieve Database Credentials

```bash
# Get username and password
DB_USER=$(op item get "Database" --fields label=username)
DB_PASS=$(op item get "Database" --fields label=password)

# Export as environment variables
export DB_USER=$(op item get "Database" --fields label=username)
export DB_PASS=$(op item get "Database" --fields label=password)
```

### GitHub Personal Access Token

```bash
# Get GitHub token
GH_TOKEN=$(op item get "GitHub PAT" --fields label=token)

# Use with gh CLI
echo $GH_TOKEN | gh auth login --with-token
```

### SSH Key Management

```bash
# List SSH keys in agent
ssh-add -l

# Test GitHub connection
ssh -T git@github.com

# Add additional key (if not in 1Password)
ssh-add ~/.ssh/id_rsa
```

---

## Advanced Features

### JSON Output

```bash
# Get item as JSON
op item get "Item Name" --format json

# Parse with jq
op item get "Item Name" --format json | jq '.fields[] | select(.label=="username") | .value'
```

### Templates

```bash
# List available templates
op item template list

# Get template
op item template get Login

# Create item from template
op item create --template Login \
  title="New Login" \
  username=user \
  password=pass
```

### Scripting

```bash
#!/bin/bash
# Example: Rotate API key

# Get old key
OLD_KEY=$(op item get "API Service" --fields label=apikey)

# Generate new key (example)
NEW_KEY=$(openssl rand -hex 32)

# Update in 1Password
op item edit "API Service" apikey=$NEW_KEY

# Update in service (service-specific command)
curl -X POST https://api.service.com/rotate \
  -H "Authorization: Bearer $OLD_KEY" \
  -d "{\"new_key\": \"$NEW_KEY\"}"
```

---

## Environment Variables

```bash
# Session token (after signin)
export OP_SESSION_my=<session-token>

# Service account token (for CI/CD)
export OP_SERVICE_ACCOUNT_TOKEN=<token>

# Default vault
export OP_VAULT="Personal"

# Output format
export OP_FORMAT=json
```

---

## Tips & Best Practices

### Security
- Never hardcode credentials in scripts
- Use `op run` to inject secrets at runtime
- Rotate service account tokens regularly
- Use read-only permissions when possible

### Performance
- Cache session tokens for duration of script
- Use item IDs instead of names (faster lookup)
- Batch operations when possible

### Debugging
- Use `--debug` flag for verbose output
- Check `op --help` for latest features
- Verify vault permissions if access denied

---

## Common Issues

### "not signed in" Error
```bash
# Solution: Sign in again
op signin
```

### SSH Agent Not Working
```bash
# Check 1Password app is running
# Check SSH config has IdentityAgent set
cat ~/.ssh/config

# Verify socket exists
ls -l ~/.1password/agent.sock

# Restart 1Password app
```

### "item not found" Error
```bash
# Check exact item name
op item list | grep "Item Name"

# Use quotes for names with spaces
op item get "My Item Name"
```

---

## Related Resources

- [Official 1Password CLI Docs](https://developer.1password.com/docs/cli)
- [1Password SSH Agent](https://developer.1password.com/docs/ssh)
- [Service Accounts](https://developer.1password.com/docs/service-accounts)
