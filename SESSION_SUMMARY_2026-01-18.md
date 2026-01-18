# Session Summary - n8n Vocabulary Automation Workflow

**Date**: January 18, 2026
**Duration**: Full workflow implementation from scratch
**Status**: ✅ Complete and Working

---

## What We Accomplished

### 1. GitHub Repository Setup
- ✅ Created GitHub repository: `n8n_automations`
- ✅ Configured `.gitignore` for sensitive files
- ✅ Installed pre-commit security hooks
- ✅ Initial commit with all project files
- ✅ Repository URL: https://github.com/dalpengholic/n8n_automations

### 2. Google Cloud OAuth Setup
- ✅ Created Google Cloud project: `n8n-automation`
- ✅ Configured OAuth consent screen (External, Testing mode)
- ✅ Created OAuth Client ID and Secret
- ✅ Enabled APIs: Google Drive API, Google Sheets API
- ✅ Added test user (woojae.gabriel.lim@gmail.com)
- ✅ Saved credentials to 1Password: `google_console_n8n_client_credentials`

### 3. n8n Credentials Configuration
- ✅ Connected Google Drive OAuth2 API
- ✅ Connected Google Sheets OAuth2 API
- ✅ Connected Anthropic API (Claude Sonnet 4.5)
- ✅ All credentials working and authorized

### 4. Google Drive & Sheets Setup
- ✅ Created folder: `n8n_automation/vocab_images`
- ✅ Folder ID: `1mqgbfa-RgNfLmPPO4L93FT737LVW6rbk`
- ✅ Created Google Sheet: "Vocabulary Database"
- ✅ Sheet ID: `1p3dk9bMaimtTNb4rjUtxBINShC46wd9hd9ZHuCYZYy4`

### 5. Anthropic API Setup
- ✅ Created Anthropic account
- ✅ Added billing/credits
- ✅ Generated API key
- ✅ Saved to 1Password: `anthropic_api_key`
- ✅ Model: Claude Sonnet 4.5 (claude-sonnet-4-5-20250929)

### 6. n8n Workflow Implementation

**Workflow Name**: `vocab_automation`
**Workflow ID**: `17Hh3_ZrT6JnbMijpswyp`
**Total Nodes**: 7

#### Workflow Flow:

```
Google Drive Trigger
    ↓ (monitors vocab_images folder every minute)
Download file
    ↓ (downloads image binary)
Analyze image (Claude Sonnet 4.5)
    ↓ (extracts vocabulary JSON)
Get pairs of words (Code)
    ↓ (parses JSON, creates date + vocabulary array)
Create sheet (Google Sheets)
    ↓ (creates tab named YYYY-MM-DD if not exists)
Split pairs (Code)
    ↓ (splits array into individual items)
Append row in sheet (Google Sheets)
    ↓ (writes English & Suomi columns)
✅ Complete
```

#### Node Details:

1. **Google Drive Trigger**
   - Type: `n8n-nodes-base.googleDriveTrigger`
   - Monitors: Folder `1mqgbfa-RgNfLmPPO4L93FT737LVW6rbk`
   - Event: File Created
   - Poll: Every minute

2. **Download file**
   - Type: `n8n-nodes-base.googleDrive`
   - Operation: Download
   - File ID: `={{ $json.id }}`

3. **Analyze image**
   - Type: `@n8n/n8n-nodes-langchain.anthropic`
   - Resource: Image
   - Model: claude-sonnet-4-5-20250929
   - Input: Binary data
   - Prompt: Extract English-Finnish vocabulary pairs as JSON

4. **Get pairs of words**
   - Type: `n8n-nodes-base.code`
   - Function: Parse Claude response, remove markdown, create date + vocabulary array

5. **Create sheet**
   - Type: `n8n-nodes-base.googleSheets`
   - Operation: Create sheet
   - Title: `={{ $json.date }}` (YYYY-MM-DD format)
   - Always Output Data: ✅ Enabled

6. **Split pairs**
   - Type: `n8n-nodes-base.code`
   - Function: Split vocabulary array into individual items with English, Suomi, SheetName

7. **Append row in sheet**
   - Type: `n8n-nodes-base.googleSheets`
   - Operation: Append
   - Sheet: `={{ $json.SheetName }}`
   - Columns: English, Suomi (only)

---

## Configuration Files Updated

### `.env` File
```bash
N8N_HOST=argon-one.tail66bdb1.ts.net
N8N_API_KEY=[saved in .env]
GOOGLE_DRIVE_INPUT_FOLDER_ID=1mqgbfa-RgNfLmPPO4L93FT737LVW6rbk
GOOGLE_SHEET_ID=1p3dk9bMaimtTNb4rjUtxBINShC46wd9hd9ZHuCYZYy4
ANTHROPIC_API_KEY=[saved in .env]
```

### 1Password Items Created
- `google_console_n8n_client_credentials` (Client ID + Secret)
- `anthropic_api_key` (API key)
- Existing: `n8n_automation_api_token` (n8n API key + hostname)

---

## Testing Results

### ✅ Successful Tests:
1. Google Drive Trigger - Detected uploaded image
2. Image Download - Binary data retrieved
3. Claude Vision API - Extracted 16 vocabulary pairs (hammer/vasara, etc.)
4. JSON Parsing - Successfully parsed Claude response
5. Sheet Creation - Created "2026-01-18" tab
6. Data Append - All 16 vocabulary pairs written to sheet

### Output Format:
| English | Suomi |
|---------|-------|
| hammer | vasara |
| pocket knife | taskuveitsi |
| screwdriver | ruuvimeisseli |
| ... | ... |

---

## Known Issues & Workarounds

### Issue 1: HEIC Format Not Supported
- **Problem**: Claude API doesn't support HEIC (iPhone default)
- **Solution**: Convert to JPEG/PNG before upload
- **iPhone Fix**: Settings → Camera → Formats → "Most Compatible"

### Issue 2: Manual Headers Required
- **Problem**: "Add headers" node had schema conflicts after sheet deletion/recreation
- **Solution**: Deleted auto-headers node, manually add "English" and "Suomi" once per tab
- **Workflow**: Simple and reliable, takes 5 seconds per new date tab

### Issue 3: n8n API Update via PATCH Not Working
- **Problem**: Couldn't update workflow via API PATCH request
- **Workaround**: Manual UI updates + export via API GET
- **See**: FUTURE_IMPROVEMENTS.md for API workflow update strategy

---

## User Requirements Met

✅ Upload image to Google Drive folder
✅ Automatic trigger on new file
✅ Extract English-Finnish vocabulary pairs
✅ Create tab named by date (YYYY-MM-DD)
✅ Save only 2 columns: English and Suomi
✅ Manual formatting (font 14, borders) - user preference

---

## How to Use the Workflow

### Initial Setup (One-time):
1. Make sure n8n workflow is **Active** (toggle ON in UI)
2. Ensure Google Drive folder `vocab_images` exists
3. Ensure Google Sheet has proper permissions

### Daily Usage:
1. **Upload vocabulary image** to Google Drive `vocab_images` folder
   - Use JPEG or PNG format (not HEIC)
2. **Wait 1-2 minutes** (trigger polls every minute)
3. **Check Google Sheet** for new tab with today's date
4. **Format new tab** (if first time):
   - Add headers: "English" in A1, "Suomi" in B1
   - Select all → Font size 14
   - Select all → Borders → All borders
5. **Done!** Vocabulary is saved

---

## Files Added to Repository

```
workflows/
└── vocab_automation_workflow.json  (8.0 KB, 7 nodes)

.env (git-ignored, contains API keys)
```

---

## Next Steps (Optional)

1. **Test with new image** - Upload a different vocabulary image
2. **Activate workflow** - Toggle "Active" to ON in n8n
3. **Monitor executions** - Check n8n execution history
4. **Cost tracking** - Monitor Anthropic API usage (current: ~$3/1000 images)
5. **See FUTURE_IMPROVEMENTS.md** for enhancement ideas

---

## Session Statistics

- **Total nodes created**: 7
- **API integrations**: 3 (Google Drive, Google Sheets, Anthropic)
- **OAuth apps configured**: 1 (Google Cloud)
- **Test executions**: ~15+
- **Files committed**: 2 (workflow JSON)
- **Git commits**: 2 (initial setup + workflow)

---

## Key Learnings

1. **n8n Google Sheets node schema** can get confused after sheet deletion/recreation → Refresh or recreate node
2. **Claude Vision requires base64 or binary** → n8n Anthropic node handles binary automatically
3. **HEIC not supported by Claude** → Convert to JPEG/PNG
4. **"Always Output Data"** essential for nodes that might fail (create sheet if exists)
5. **Reference nodes by name** in Code nodes: `$('Node Name').first().json.field`
6. **Pin data for testing** → Saves API costs and time during development

---

**🎉 Project Complete and Production-Ready!**
