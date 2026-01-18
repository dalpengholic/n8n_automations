# Learnings: Knowledge Base

This file captures valuable insights, discoveries, and learnings from work sessions.

**Purpose**: Build a searchable knowledge base of non-obvious solutions and important decisions.

**Format**: Most recent entries at the top.

**Usage**:
- Review weekly to identify patterns worth converting to Skills
- Search for similar problems before solving new ones
- Share with team as onboarding material

---

## 2026-01-17 - Initial n8n Vocabulary Automation Setup

**Context**: Building an automated system to extract English-Finnish vocabulary pairs from textbook images for test preparation.

**Challenge**: Create an end-to-end automation pipeline that:
- Monitors Google Drive for new images
- Extracts vocabulary using Claude Vision API
- Saves results to Google Sheets automatically
- Runs securely on Raspberry Pi with proper secrets management

**Solution**: Built n8n workflow with 6 key nodes:

1. **Google Drive Trigger**: Monitors input folder via polling
2. **Download Image**: Fetches uploaded files
3. **Base64 Conversion**: Encodes for API transmission
4. **Claude Vision API**: Extracts vocabulary with structured prompt
5. **Parse & Format**: Transforms JSON to table format
6. **Google Sheets Append**: Saves to spreadsheet

**Key Insights**:
- n8n credentials system is more secure than environment variables for OAuth
- Base64 encoding must stay under 5MB for Claude Vision API
- Tailscale VPN + MagicDNS provides secure remote access to Raspberry Pi
- 1Password CLI integration prevents secrets from being committed to Git
- Pre-commit hooks are essential for preventing API key leaks
- Environment variables should be used for all URLs and IDs (no hardcoding)

**Technical Decisions**:
- Used n8n API key authentication (X-N8N-API-KEY header)
- Stored all sensitive values in 1Password
- Created `.env` file generation script from 1Password items
- Added Git pre-commit hooks to scan for secrets
- Organized .claude directory with project-specific agents and skills

**Architecture Pattern Discovered**:
```
Image Upload → Drive Trigger → Download → Encode
                                              ↓
Sheet Append ← Format ← Parse ← Vision API ←┘
```

**Security Learnings**:
- NEVER commit .env files (add to .gitignore)
- Use `op` CLI for secrets management
- Run `git diff --cached` before every commit to check for secrets
- Reference environment variables like `$N8N_HOST` instead of actual values
- Create pre-commit hooks to automate security checks

**Applicability**:
- Any n8n automation project requiring Claude Vision API
- Projects needing secure secrets management
- Remote Raspberry Pi deployments
- Educational automation workflows

**Related**:
- n8n Documentation: https://docs.n8n.io
- Claude Vision API: https://docs.anthropic.com/claude/docs/vision
- 1Password CLI: https://developer.1password.com/docs/cli
- Files: `.claude/skills/n8n-debug/`, `.claude/agents/n8n-workflow-helper.md`

**Tags**: #n8n #claude-vision #raspberry-pi #automation #secrets-management #google-drive #google-sheets

**Lessons for Future**:
- Test workflows with single files before batch processing
- Export workflow JSON regularly as backup
- Add error handling nodes to catch failures
- Monitor API rate limits and quotas
- Document environment variable requirements clearly

**Next Steps When Extending**:
1. Add error notification system (email/Slack)
2. Implement batch processing with rate limiting
3. Add image preprocessing (compression, format conversion)
4. Create dashboard for monitoring workflow status
5. Add data validation before sheet append

---

<!-- Your learnings start below this line -->
