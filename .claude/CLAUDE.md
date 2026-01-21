# n8n Workflow Automation Project

## Project Overview

n8n-based automation system with focus on building workflows from natural language requirements.

- **Primary Capability**: Create n8n workflows from user descriptions
- **Platform**: n8n (Raspberry Pi), Google Drive, Google Sheets, Claude Vision API
- **Example Use Case**: Automatically extract English-Finnish word pairs from textbook images and save to Google Sheets
- **Workflow Pattern**: Trigger → Process → Output (with error handling)

## Environment Information

### Infrastructure
- **n8n Server**: Deployed on Raspberry Pi
- **Network**: Tailscale VPN + MagicDNS
- **n8n URL**: Managed via environment variables (`$N8N_HOST`, `$N8N_PORT`)
  - Web UI: `http://$N8N_HOST:$N8N_PORT`
  - API: `http://$N8N_HOST:$N8N_PORT/api/v1/`

### Google Integration
- **Input Folder**: Google Drive - Environment variable `$GOOGLE_DRIVE_INPUT_FOLDER_ID`
- **Output Sheet**: Google Sheets - Environment variable `$GOOGLE_SHEET_ID`

### APIs
- **Claude API**: Anthropic API - Environment variable `$ANTHROPIC_API_KEY`
- **n8n API**: Environment variable `$N8N_API_KEY`

### Secrets Management
- **Tool**: 1Password CLI (`op`)
- **Config File**: `.env` (git-ignored)
- **Guide**: See `1PASSWORD_SETUP.md`

## Project Structure

```
.
├── PLAN_1_N8N_AUTOMATION.md           # n8n workflow implementation plan
├── PLAN_2_CLAUDE_DIRECTORY_SETUP.md   # .claude setup plan
└── .claude/
    ├── CLAUDE.md                       # (this file)
    ├── settings.json
    ├── agents/
    │   ├── n8n-workflow-helper.md      # PRIMARY: Workflow creation & debugging
    │   └── vocabulary-processor.md
    ├── memory/                         # Learning and pattern tracking
    │   ├── learnings.md
    │   ├── patterns.md
    │   └── improvements.md
    └── skills/
        ├── core/                       # Universal skills
        │   ├── learning-capture/
        │   ├── self-improvement/
        │   └── workflow-optimization/
        └── project/                    # Project-specific skills
            ├── n8n-workflow-builder/   # NEW: Create workflows from requirements
            │   ├── SKILL.md
            │   ├── reference/
            │   │   └── nodes.md        # Complete n8n node reference
            │   └── templates/          # Ready-to-use workflow templates
            │       ├── README.md
            │       ├── drive-to-vision-sheets.json
            │       └── webhook-to-sheets.json
            ├── n8n-debug/              # Troubleshooting & debugging
            └── vocabulary-extract/      # Vocabulary-specific logic
```

## How to Use This Configuration

### Creating New Workflows

**Simple Request**:
```
"Create a workflow that monitors my Drive folder and sends email alerts for new files"
```

**The n8n-workflow-helper agent will**:
1. Ask clarifying questions (folder ID, email address, etc.)
2. Use `n8n-workflow-builder` skill to generate complete workflow JSON
3. Provide import instructions
4. Explain configuration requirements

**Complex Request**:
```
"Build an automation that extracts data from images in Drive using Claude Vision and saves to Sheets"
```

**The agent will**:
1. Use the `drive-to-vision-sheets.json` template as base
2. Customize for your specific needs
3. Add error handling and validation
4. Provide complete working solution

### Available Workflow Templates

Located in `.claude/skills/project/n8n-workflow-builder/templates/`:

1. **drive-to-vision-sheets.json**: Google Drive → Claude Vision → Sheets
2. **webhook-to-sheets.json**: Webhook endpoint → Sheets with validation

See template README for import instructions and customization.

## Main Workflows

### Example: Vocabulary Extraction Pipeline
1. **Google Drive Trigger**: Monitor specific folder for new files
2. **Download Image**: Download uploaded images
3. **Base64 Conversion**: Encode image for API transmission
4. **Claude Vision API**: Extract vocabulary and translate
5. **Parse & Format**: Process JSON data
6. **Google Sheets Append**: Save to spreadsheet

### Output Format
| Date | English | Finnish (Suomi) | Example | Importance | Source File |
|------|---------|-----------------|---------|------------|-------------|

## Working Guidelines

### Security
- NEVER hardcode API keys in code
- Use n8n credentials or environment variables
- Add `.env` file to `.gitignore`
- Manage secrets with 1Password CLI

### Git Security (Required Checks Before GitHub Push)
**Always verify the following before every commit/push:**

```bash
# 1. Check that .env file is not tracked by git
git status | grep -E "\.env$"
# Should have no output (being ignored correctly)

# 2. Scan staged files for secrets
git diff --cached | grep -iE "(api[_-]?key|password|token|secret|credential)"
# If suspicious content found, abort commit

# 3. Verify .gitignore is working
git check-ignore .env
# Should output ".env" (ignore rule is applied)
```

**Files that should NEVER be committed:**
- `.env`, `.env.local`
- `*-credentials.json`
- `.claude/settings.local.json`
- Any file containing actual API keys, tokens, or passwords

### n8n Workflows
- Always export workflow as backup before making changes
- Test with small dataset first
- Add error handling nodes (recommended)

### Claude API
- Check image size limits for Vision API
- Base64 encoding size limit: 5MB recommended
- Consider rate limiting

### Google API
- Periodically check OAuth token expiration
- Monitor API quota limits

## Frequently Used Commands

### Load Secrets
```bash
# Generate .env file from 1Password
./scripts/load-secrets.sh

# Load environment variables
source .env

# Or run command directly with 1Password CLI
op run --env-file=.env -- [command]
```

### Connect to n8n
```bash
# After loading environment variables
source .env

# Web UI
echo "http://$N8N_HOST:$N8N_PORT"

# API Access
curl -H "X-N8N-API-KEY: $N8N_API_KEY" \
  $N8N_API_URL/workflows
```

### Workflow Management
- Export: n8n UI → Select workflow → Download
- Import: n8n UI → Import from File

### Debugging
```bash
# Check environment variables
source .env && env | grep N8N

# Check n8n server status
curl -I http://$N8N_HOST:$N8N_PORT

# Check Tailscale connection
tailscale status
```

## Self-Improvement Guidelines

**Use the core learning skills to capture knowledge as you work on this project:**

### When to Use Learning Skills

**Use `learning-capture` skill when:**
- Solved a difficult n8n workflow issue
- Discovered Claude Vision API prompt improvements
- Found new debugging patterns
- Made important configuration decisions

**Use `self-improvement` skill when:**
- A workflow pattern has been used 3+ times
- Identified recurring debugging steps
- Found reusable n8n node configurations

**Use `workflow-optimization` skill when:**
- Noticed repetitive manual tasks
- Identified automation opportunities
- Found bottlenecks in the pipeline

### Memory File Updates

**Update learnings.md for:**
- Non-obvious solutions to n8n issues
- Claude Vision API prompt discoveries
- Security or configuration insights
- Important architectural decisions

**Update patterns.md for:**
- Recurring debugging workflows (track frequency)
- Common n8n node configuration patterns
- Repeated API integration steps

**Update improvements.md for:**
- New skills added
- Agents updated
- CLAUDE.md changes
- Configuration optimizations

---

## Automated Security Checks Before Git Commit/Push

**The pre-commit hook automatically performs these checks before every commit/push:**

### Automatic Trigger Conditions
When user attempts to execute:
- `git commit`
- `git push`
- `git add .`

### Required Security Checks
```bash
# 1. Check if .env file is being tracked
if git ls-files | grep -qE "\.env$"; then
    echo "❌ ERROR: .env is being tracked by git!"
    exit 1
fi

# 2. Check staged files for secrets
if git diff --cached | grep -iE "(api[_-]?key|password|token|secret|credential).*[:=].*['\"]?[a-zA-Z0-9_-]{20,}"; then
    echo "⚠️  WARNING: Potential secrets in staged files"
    # Ask user for confirmation
fi

# 3. Check if pre-commit hook is installed
if [ ! -x ".git/hooks/pre-commit" ]; then
    echo "⚠️  Pre-commit hook not installed"
    echo "Run: cp .git-hooks/pre-commit .git/hooks/pre-commit && chmod +x .git/hooks/pre-commit"
fi
```

### Recommended Workflow
1. **Complete code changes**
2. **Run automatic security checks** (script above)
3. **If no issues, proceed with commit**
4. **Final check before push**
5. **Push to GitHub**

### Reference Documentation
- `GIT_SETUP.md`: Git initial setup guide
- `.git-hooks/pre-commit`: Automatically executed security check script

## Update History

### 2026-01-21
- **Added n8n workflow builder capabilities** (PRIMARY FEATURE):
  - Created `n8n-workflow-builder` skill for generating workflows from natural language
  - Added comprehensive n8n node reference documentation
  - Created workflow templates (drive-to-vision-sheets, webhook-to-sheets)
  - Enhanced `n8n-workflow-helper` agent to create workflows (not just debug)
  - Added template import/customization guides
  - **New capability**: Users can now request workflows in plain English

### 2026-01-18
- **Added memory system and core learning skills**:
  - Created `memory/` directory with learnings.md, patterns.md, improvements.md
  - Added core skills: learning-capture, self-improvement, workflow-optimization
  - Reorganized skills into core/ and project/ directories
  - Standardized CLAUDE.md language to English
  - Improved self-improvement guidelines with actionable triggers

### 2026-01-17
- Initial .claude directory setup
- Created project context files
- Configured custom agents and skills
- **Security enhancements**:
  - Converted actual URLs and tokens to environment variables
  - Integrated 1Password CLI for secrets management
  - Built .env-based configuration system
  - Created Git pre-commit hook to prevent secret commits
  - Documented Git security guide (GIT_SETUP.md)
- **n8n environment verification**:
  - Confirmed Tailscale connection
  - Successfully tested n8n server access (HTTPS)
  - Verified API authentication method (X-N8N-API-KEY header)
  - **Successful n8n API access test**: `GET /api/v1/workflows` 200 OK

---

## Reference Documentation
- [n8n Documentation](https://docs.n8n.io)
- [Claude API Vision Guide](https://docs.anthropic.com/claude/docs/vision)
- [Google Drive API](https://developers.google.com/drive)
- [Google Sheets API](https://developers.google.com/sheets)
