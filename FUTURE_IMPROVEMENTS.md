# Future Improvements - n8n Vocabulary Automation

**Last Updated**: 2026-01-18

---

## High Priority

### 1. Direct Workflow Updates via n8n API

**Current Issue**:
- Cannot update workflow via API PATCH/PUT requests
- Must make changes in UI, then export via API GET
- Inefficient for programmatic workflow management

**Research Needed**:
```bash
# Current approach (doesn't work):
curl -X PATCH \
  -H "X-N8N-API-KEY: $N8N_API_KEY" \
  -H "Content-Type: application/json" \
  -d @workflow.json \
  "https://$N8N_HOST/api/v1/workflows/{id}"
```

**Possible Solutions**:

#### Option A: Use n8n CLI
```bash
# Install n8n CLI (if available)
npm install -g n8n

# Export workflow
n8n export:workflow --id=17Hh3_ZrT6JnbMijpswyp --output=./workflows/

# Import workflow (update)
n8n import:workflow --input=./workflows/vocab_automation_workflow.json
```

#### Option B: Investigate API Payload Format
- Current payload might be missing required fields
- Check n8n API documentation for correct PATCH format
- Compare GET response structure vs required PATCH payload
- May need `versionId`, `activeVersionId`, etc.

#### Option C: Delete + Recreate Strategy
```bash
# 1. Export current workflow (backup)
curl -H "X-N8N-API-KEY: $N8N_API_KEY" \
  "$N8N_API_URL/workflows/{id}" > backup.json

# 2. Delete workflow
curl -X DELETE \
  -H "X-N8N-API-KEY: $N8N_API_KEY" \
  "$N8N_API_URL/workflows/{id}"

# 3. Create new workflow with same config
curl -X POST \
  -H "X-N8N-API-KEY: $N8N_API_KEY" \
  -H "Content-Type: application/json" \
  -d @updated_workflow.json \
  "$N8N_API_URL/workflows"
```

**Action Items**:
- [ ] Read n8n API documentation thoroughly
- [ ] Test PATCH with minimal payload
- [ ] Check n8n community forums for API update examples
- [ ] Consider n8n SDK if available
- [ ] Document working solution in this file

---

### 2. Automatic Sheet Formatting via Google Sheets API

**Current State**:
- Manual formatting required (font size 14, borders)
- Must format each new date tab manually
- Takes ~30 seconds per tab

**Goal**:
- Automatic formatting when new tab is created
- Font: 14pt
- Borders: All cells
- Optional: Bold headers, freeze row 1

**Implementation Strategy**:

#### Add HTTP Request Node After "Create sheet"
```javascript
// Node: "Format new sheet"
// Type: HTTP Request
// Method: POST
// URL: https://sheets.googleapis.com/v4/spreadsheets/{spreadsheetId}:batchUpdate

// Authentication: Google OAuth2 (use same credential)

// Body (JSON):
{
  "requests": [
    {
      "updateSheetProperties": {
        "properties": {
          "sheetId": "={{ $json.sheetId }}",
          "gridProperties": {
            "frozenRowCount": 1
          }
        },
        "fields": "gridProperties.frozenRowCount"
      }
    },
    {
      "repeatCell": {
        "range": {
          "sheetId": "={{ $json.sheetId }}"
        },
        "cell": {
          "userEnteredFormat": {
            "textFormat": {
              "fontSize": 14
            },
            "borders": {
              "top": {"style": "SOLID"},
              "bottom": {"style": "SOLID"},
              "left": {"style": "SOLID"},
              "right": {"style": "SOLID"}
            }
          }
        },
        "fields": "userEnteredFormat(textFormat,borders)"
      }
    },
    {
      "repeatCell": {
        "range": {
          "sheetId": "={{ $json.sheetId }}",
          "startRowIndex": 0,
          "endRowIndex": 1
        },
        "cell": {
          "userEnteredFormat": {
            "textFormat": {
              "bold": true,
              "fontSize": 14
            }
          }
        },
        "fields": "userEnteredFormat.textFormat"
      }
    }
  ]
}
```

**Workflow Changes**:
```
Create sheet
    ↓ (outputs sheetId)
Format new sheet (NEW HTTP Request node)
    ↓
Split pairs
    ↓
Append rows
```

**Action Items**:
- [ ] Test Google Sheets API batchUpdate in Postman
- [ ] Create HTTP Request node in n8n
- [ ] Map sheetId from "Create sheet" output
- [ ] Test with new tab creation
- [ ] Document in workflow

---

### 3. HEIC to JPEG Conversion in Workflow

**Current Issue**:
- iPhone default format (HEIC) not supported by Claude API
- User must manually convert before upload

**Goal**:
- Accept HEIC files
- Auto-convert to JPEG in workflow
- Transparent to user

**Implementation Options**:

#### Option A: Add Code Node with ImageMagick
```javascript
// Requires ImageMagick on n8n server
const { exec } = require('child_process');
const fs = require('fs');

const inputFile = '/tmp/input.heic';
const outputFile = '/tmp/output.jpg';

// Write binary to file
fs.writeFileSync(inputFile, Buffer.from($binary.data));

// Convert using ImageMagick
exec(`convert ${inputFile} ${outputFile}`, (error) => {
  if (error) throw error;

  // Read converted file
  const jpegData = fs.readFileSync(outputFile);
  return { binary: { data: jpegData } };
});
```

#### Option B: Use External Conversion API
- CloudConvert API
- Convertio API
- Free tier might be sufficient

#### Option C: Pre-processing Script
- Add to Google Drive with Apps Script
- Auto-convert on upload
- Transparent to n8n

**Recommended**: Option C (Apps Script) - no workflow changes needed

**Action Items**:
- [ ] Research Google Apps Script HEIC conversion
- [ ] Test with Drive API triggers
- [ ] Implement if feasible

---

## Medium Priority

### 4. Error Handling & Notifications

**Add Error Notifications**:
- Slack/Discord/Email when workflow fails
- Retry logic for transient failures
- Log problematic images

**Implementation**:
```
On Error Path:
    ↓
IF node (check error type)
    ↓
Send Notification (Slack/Email)
    ↓
Log to separate Google Sheet
```

**Action Items**:
- [ ] Add error catcher nodes
- [ ] Configure Slack/Email integration
- [ ] Create error log sheet

---

### 5. Vocabulary Quality Checks

**Current State**:
- All Claude output accepted as-is
- No validation of vocabulary pairs

**Improvements**:
- Validate JSON structure
- Check for empty fields
- Detect potential OCR errors (gibberish)
- Filter out non-vocabulary content

**Add Code Node**: "Validate vocabulary"
```javascript
const vocabulary = $json.vocabulary;

// Validation rules
const validated = vocabulary.filter(item => {
  // Must have both English and Finnish
  if (!item.english || !item.finnish) return false;

  // Minimum length (avoid single chars)
  if (item.english.length < 2 || item.finnish.length < 2) return false;

  // No excessive special characters (OCR errors)
  if (/[#$%^&*()]{3,}/.test(item.english)) return false;

  return true;
});

return { json: { vocabulary: validated } };
```

---

### 6. Cost Tracking & Analytics

**Add Metadata Tracking**:
- Track API costs per execution
- Count vocabulary words extracted
- Monitor execution times

**Create Analytics Sheet**:
| Date | Image Name | Words Extracted | API Cost | Execution Time |
|------|------------|-----------------|----------|----------------|

**Implementation**:
- Add Code node to calculate costs
- Append to separate analytics sheet
- Monthly cost reports

---

### 7. Batch Processing

**Current Limitation**:
- Processes one image at a time
- Must wait for each trigger

**Improvement**:
- Process multiple images in one execution
- Queue system for bulk uploads
- Progress tracking

---

## Low Priority / Nice to Have

### 8. Web Dashboard

**Features**:
- View recent uploads
- See extraction results
- Retry failed images
- Manual corrections

**Tech Stack**:
- Next.js + Vercel
- Google Sheets as backend
- n8n webhook for submissions

---

### 9. Mobile App Integration

**Use Case**:
- Take photo of textbook with phone
- Instant upload to Drive
- Push notification when processed

**Options**:
- iOS Shortcut
- Android Tasker
- Simple web upload form

---

### 10. Multi-Language Support

**Expand Beyond Finnish**:
- English-Swedish
- English-German
- Configurable target language

**Changes**:
- Update Claude prompt with language parameter
- Dynamic sheet column names
- Language detection

---

### 11. OCR Fallback

**Backup Plan**:
- If Claude fails, use Google Vision OCR
- Extract raw text
- Manual review required

---

### 12. Version Control for Workflows

**Automated Workflow Backup**:
```bash
# Cron job: Daily export
#!/bin/bash
source .env

curl -s -H "X-N8N-API-KEY: $N8N_API_KEY" \
  "$N8N_API_URL/workflows" | \
  jq '.data[] | {id, name, nodes, connections}' \
  > "backups/workflows_$(date +%Y%m%d).json"

git add backups/
git commit -m "Workflow backup $(date +%Y-%m-%d)"
git push
```

**Action Items**:
- [ ] Create backup script
- [ ] Set up cron job
- [ ] Add to `.github/workflows/` for automation

---

### 13. Workflow Monitoring Dashboard

**n8n Metrics**:
- Success/failure rates
- Average execution time
- API usage stats

**Tools**:
- n8n built-in executions view
- External: Grafana + Prometheus
- Simple: Google Data Studio with Sheets

---

## Research Topics

### API Update Investigation Checklist

**Things to Try**:
- [ ] Check n8n version for API compatibility
- [ ] Test with minimal workflow (1-2 nodes)
- [ ] Compare UI network requests (DevTools)
- [ ] Review n8n GitHub issues for API update examples
- [ ] Test with different Content-Type headers
- [ ] Try PUT instead of PATCH
- [ ] Include all metadata fields from GET response
- [ ] Check if workflow must be inactive before update

**Documentation to Read**:
- [ ] n8n API Reference: https://docs.n8n.io/api/
- [ ] n8n Community Forums: Workflow API updates
- [ ] n8n GitHub: API examples and discussions

**Test Workflow Update Script**:
```bash
#!/bin/bash
# test_api_update.sh

source .env

WORKFLOW_ID="17Hh3_ZrT6JnbMijpswyp"

# 1. Get current workflow
echo "📥 Fetching current workflow..."
curl -s -H "X-N8N-API-KEY: $N8N_API_KEY" \
  "$N8N_API_URL/workflows/$WORKFLOW_ID" > /tmp/current.json

# 2. Make a small change (update name)
echo "✏️  Modifying workflow..."
jq '.name = .name + " (Updated)"' /tmp/current.json > /tmp/updated.json

# 3. Try different update methods
echo "🔄 Testing PATCH..."
curl -v -X PATCH \
  -H "X-N8N-API-KEY: $N8N_API_KEY" \
  -H "Content-Type: application/json" \
  -d @/tmp/updated.json \
  "$N8N_API_URL/workflows/$WORKFLOW_ID" 2>&1 | tee /tmp/patch_result.txt

echo "🔄 Testing PUT..."
curl -v -X PUT \
  -H "X-N8N-API-KEY: $N8N_API_KEY" \
  -H "Content-Type: application/json" \
  -d @/tmp/updated.json \
  "$N8N_API_URL/workflows/$WORKFLOW_ID" 2>&1 | tee /tmp/put_result.txt

echo "📋 Results saved to /tmp/*_result.txt"
```

---

## Ideas from Community

*Space for future ideas and suggestions*

- Collaborative vocabulary review
- Spaced repetition integration (Anki)
- Audio pronunciation via TTS
- Context-aware examples from corpus

---

## Contribution Guidelines

When adding improvements:
1. Update this file with implementation details
2. Export updated workflow to `workflows/`
3. Update `SESSION_SUMMARY` with changes
4. Commit with descriptive message
5. Test thoroughly before marking complete

---

**Last Review Date**: 2026-01-18
**Next Review**: When implementing any improvement above
