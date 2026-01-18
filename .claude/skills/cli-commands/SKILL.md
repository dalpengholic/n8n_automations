---
name: CLI Commands Quick Reference
description: Quick reference for frequently used CLI tools (1Password, GitHub CLI, Tailscale). Use this skill when user mentions op, gh, or tailscale commands, or when working with GitHub repos, SSH keys, or network access.
keywords: [1password, op, gh, github, tailscale, cli, ssh, authentication]
allowed-tools: [Bash, Read]
version: 1.0.0
---

# CLI Commands Quick Reference

Quick reference for the most frequently used commands. For detailed documentation, see the `reference/` folder.

---

## 1Password CLI (`op`)

### Most Common Commands

```bash
# Sign in (interactive)
op signin

# Get item by name
op item get "Item Name"

# Get specific field from item
op item get "Item Name" --fields label=password

# List SSH keys in agent
ssh-add -l

# Get SSH agent socket path
echo $SSH_AUTH_SOCK
```

**For detailed commands**: See [`reference/1password.md`](./reference/1password.md)

---

## GitHub CLI (`gh`)

### Most Common Commands

```bash
# Authenticate
gh auth login

# Check auth status
gh auth status

# Create repo and push
gh repo create REPO_NAME --private --source=. --remote=origin --push

# Create PR
gh pr create --title "Title" --body "Description"

# View PR details
gh pr view [NUMBER]

# List repos
gh repo list
```

**For detailed commands**: See [`reference/gh.md`](./reference/gh.md)

---

## Tailscale

### Most Common Commands

```bash
# Check connection status
tailscale status

# Connect/login
tailscale up

# Disconnect
tailscale down

# Show IP addresses
tailscale ip

# Get file from another device
tailscale file get FILE_NAME
```

**For detailed commands**: See [`reference/tailscale.md`](./reference/tailscale.md)

---

## When to Use This Skill

Use this skill when:
- User mentions 1Password, `op`, SSH keys, or authentication
- User mentions GitHub CLI, `gh`, repo creation, or PRs
- User mentions Tailscale, VPN, or mesh networking
- User asks about command syntax for these tools
- You need to execute operations with these CLIs

For complex workflows or less common commands, read the detailed reference files.
