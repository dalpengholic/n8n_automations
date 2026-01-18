# Patterns: Recurring Workflows

This file tracks recurring workflows and approaches that appear multiple times.

**Purpose**: Identify patterns that should become Skills through repetition.

**Rule**: When a pattern occurs 3+ times, convert it to a Skill using `self-improvement`.

**Format**: Update "Last Used" date each time you use the pattern.

**Usage**:
- Check before solving problems (reuse existing patterns)
- Review monthly to identify Skill candidates
- Track frequency to prioritize Skill creation

---

## n8n Workflow Debugging Process

**Recognition**: How to know this pattern applies
- n8n workflow not triggering or failing
- Errors in workflow execution logs
- Integration issues with Google services or APIs
- Connection problems to Raspberry Pi

**Frequency**: Used 1 time (initial setup)

**Steps**:
1. Check n8n server status: `curl -I http://$N8N_HOST:$N8N_PORT`
2. Verify Tailscale connection: `tailscale status`
3. Test node individually in n8n UI (Execute Node button)
4. Check credentials validity (especially OAuth tokens)
5. Examine execution logs for specific error messages
6. Verify environment variables are loaded: `source .env && env | grep N8N`
7. Test API endpoints directly with curl
8. Review workflow JSON for configuration issues

**Code Template**:
```bash
# Quick diagnostic script
source .env

echo "=== n8n Server Status ==="
curl -I http://$N8N_HOST:$N8N_PORT

echo -e "\n=== Tailscale Connection ==="
tailscale status | head -5

echo -e "\n=== Environment Variables ==="
env | grep -E "(N8N|GOOGLE|ANTHROPIC)" | sed 's/=.*/=***/'

echo -e "\n=== n8n API Test ==="
curl -s -H "X-N8N-API-KEY: $N8N_API_KEY" \
  "$N8N_API_URL/workflows" | jq '.data[0].name' 2>/dev/null
```

**Variations**:
- **OAuth token expired**: Go to n8n UI → Credentials → Reconnect
- **Image too large**: Add compression step before Base64 encoding
- **Rate limiting**: Add Wait node between API calls
- **Workflow timeout**: Increase timeout in workflow settings

**Candidate for Skill**: Not yet (only used once during setup)

**Last Used**: 2026-01-17

**Tags**: #n8n #debugging #troubleshooting

---

## Secrets Management Workflow

**Recognition**: How to know this pattern applies
- Need to access API keys, tokens, or credentials
- Setting up new environment or service
- Onboarding team member to project
- Rotating credentials for security

**Frequency**: Used 1 time (initial setup)

**Steps**:
1. Store secrets in 1Password with clear naming convention
2. Create `.env` template file documenting required variables
3. Generate `.env` from 1Password: `./scripts/load-secrets.sh`
4. Load environment variables: `source .env`
5. Verify variables loaded: `env | grep <PREFIX>`
6. Add `.env` to `.gitignore` (verify with `git check-ignore .env`)
7. Document environment variables in CLAUDE.md

**Code Template**:
```bash
#!/bin/bash
# Load secrets from 1Password

set -e

echo "Loading secrets from 1Password..."

# Generate .env file
op inject -i .env.template -o .env

echo "✅ Secrets loaded to .env"
echo "⚠️  Remember to run: source .env"
```

**Variations**:
- **Direct execution**: Use `op run --env-file=.env -- <command>`
- **CI/CD environment**: Use platform-specific secret management
- **Team sharing**: Share 1Password vault, not .env files

**Candidate for Skill**: Not yet (only used once during setup)

**Last Used**: 2026-01-17

**Tags**: #security #secrets-management #1password

---

<!-- Your patterns start below this line -->
