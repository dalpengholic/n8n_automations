# n8n Workflow Templates

Ready-to-use workflow templates for common automation patterns.

## Available Templates

### 1. drive-to-vision-sheets.json
**Description**: Monitor Google Drive folder, process images with Claude Vision API, save results to Google Sheets.

**Use Cases**:
- Extract vocabulary from textbook images
- OCR for document processing
- Image analysis automation

**Required Setup**:
- Google Drive OAuth2 credentials
- Google Sheets OAuth2 credentials
- Anthropic API key (HTTP Header Auth)
- Google Drive folder ID
- Google Sheet ID

**Configuration**:
1. Replace `YOUR_FOLDER_ID` with actual Drive folder ID
2. Replace `YOUR_SHEET_ID` with actual Sheet document ID
3. Replace `YOUR_CREDENTIAL_ID` with your n8n credential IDs
4. Replace `YOUR_ANTHROPIC_CREDENTIAL_ID` with Anthropic credential ID
5. Adjust Claude Vision prompt as needed

**Features**:
- Automatic polling (every minute)
- Base64 image encoding
- JSON response parsing with error handling
- Structured data output
- Error trigger with logging

---

### 2. webhook-to-sheets.json
**Description**: Receive webhook data and save to Google Sheets with validation.

**Use Cases**:
- Log API events
- Collect form submissions
- Store webhook notifications
- Data collection endpoint

**Required Setup**:
- Google Sheets OAuth2 credentials
- Webhook path configuration
- Google Sheet ID

**Configuration**:
1. Replace `YOUR_SHEET_ID` with actual Sheet document ID
2. Replace `YOUR_CREDENTIAL_ID` with your n8n credential ID
3. Customize webhook path (default: `/data-webhook`)
4. Adjust data validation rules as needed

**Features**:
- POST endpoint
- Input validation
- Automatic timestamp
- Error handling
- Immediate response to caller

**Webhook URL**: `http://your-n8n-host:5678/webhook/data-webhook`

**Test with curl**:
```bash
curl -X POST http://your-n8n-host:5678/webhook/data-webhook \
  -H "Content-Type: application/json" \
  -d '{"key": "value", "data": "test"}'
```

---

## How to Import Templates

### Method 1: Import from File
1. Open n8n web UI
2. Click "Workflows" in left sidebar
3. Click "+" → "Import from File"
4. Select template JSON file
5. Click "Import"

### Method 2: Import from URL
1. Open n8n web UI
2. Click "Workflows" → "+" → "Import from URL"
3. Enter raw GitHub URL of template
4. Click "Import"

### Method 3: Copy-Paste JSON
1. Open template JSON file
2. Copy entire contents
3. Open n8n → Workflows → "+" → "Import from File"
4. Paste JSON in text area
5. Click "Import"

## After Import Checklist

- [ ] Configure credentials (red warning icons)
- [ ] Update environment-specific values (IDs, paths)
- [ ] Test each node individually
- [ ] Run full workflow with test data
- [ ] Review error handling
- [ ] Activate workflow

## Customization Tips

### Adjusting Polling Frequency
```json
"pollTimes": {
  "item": [
    {"mode": "everyMinute"}      // Every minute
    {"mode": "everyFiveMinutes"} // Every 5 minutes
    {"mode": "everyHour"}        // Every hour
  ]
}
```

### Changing Output Columns
Edit the `columns.value` in Google Sheets node:
```json
"columns": {
  "mappingMode": "defineBelow",
  "value": {
    "ColumnName1": "={{ $json.field1 }}",
    "ColumnName2": "={{ $json.field2 }}"
  }
}
```

### Adding Rate Limiting
Insert Wait node between API calls:
```json
{
  "parameters": {
    "amount": 3,
    "unit": "seconds"
  },
  "type": "n8n-nodes-base.wait"
}
```

## Common Issues

### "Credentials not set"
- Click red warning icon on node
- Select appropriate credential from dropdown
- Create new credential if needed

### "Folder/Sheet not found"
- Verify IDs are correct
- Check sharing permissions
- Ensure credential account has access

### "Workflow not triggering"
- Verify workflow is activated (toggle in top right)
- Check trigger configuration
- Review execution log for errors

## Creating Your Own Templates

To create a template from existing workflow:

1. Open workflow in n8n
2. Click "..." menu → "Download"
3. Remove sensitive data:
   - Replace credential IDs with `YOUR_CREDENTIAL_ID`
   - Replace real IDs with `YOUR_FOLDER_ID`, `YOUR_SHEET_ID`
   - Remove `webhookId` values
4. Add descriptive `meta.description`
5. Document required setup
6. Save as `.json` in templates folder

## Template Best Practices

- Use environment variables for IDs: `{{ $env.VARIABLE_NAME }}`
- Include error handling (Error Trigger node)
- Add validation before API calls
- Use clear node names
- Add node notes for complex logic
- Test with minimal data first
