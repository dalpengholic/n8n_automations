---
name: n8n-workflow-builder
description: Build n8n workflows from user requirements. Use when user asks to create, design, or build an n8n workflow, automation, or pipeline.
allowed-tools: Read, Write, Edit, Bash, WebFetch, Grep, Glob
user-invocable: true
---

# n8n Workflow Builder

Create complete n8n workflows from natural language descriptions. This skill translates user requirements into working n8n workflow JSON that can be imported directly.

## When to Use

- User asks to "create a workflow for..."
- User describes an automation they want to build
- User wants to connect services (e.g., "when X happens, do Y")
- User needs help designing workflow logic

## Workflow Creation Process

### Step 1: Understand Requirements

Extract from user request:
1. **Trigger**: What starts the workflow? (manual, schedule, webhook, file upload, etc.)
2. **Data Source**: Where does input data come from?
3. **Processing**: What transformations or logic are needed?
4. **Output**: Where should results go?
5. **Error Handling**: What happens on failure?

**Example Analysis**:
```
User: "When a new file is uploaded to Google Drive, extract text using Claude and save to Sheets"

Trigger: Google Drive file upload
Data Source: Google Drive folder
Processing: Download file → Encode Base64 → Claude Vision API → Parse response
Output: Google Sheets append
Error Handling: (Ask user or use default)
```

### Step 2: Select Appropriate Nodes

Map requirements to n8n nodes:

| Requirement | n8n Node |
|-------------|----------|
| File upload trigger | Google Drive Trigger |
| Schedule/cron | Schedule Trigger |
| HTTP webhook | Webhook |
| Manual start | Manual Trigger |
| Download file | Google Drive (Download) |
| API call | HTTP Request |
| Data transformation | Function / Set |
| Conditional logic | IF / Switch |
| Save to spreadsheet | Google Sheets |
| Send notification | Slack / Email |
| Wait/delay | Wait |
| Error handling | Error Trigger |

### Step 3: Design Workflow Structure

Create workflow JSON structure:

```json
{
  "name": "Workflow Name",
  "nodes": [...],
  "connections": {...},
  "settings": {
    "executionOrder": "v1"
  }
}
```

### Step 4: Configure Each Node

For each node, configure:
- **Type**: Node type identifier (e.g., `n8n-nodes-base.googleDriveTrigger`)
- **Position**: [x, y] coordinates for UI layout
- **Parameters**: Node-specific settings
- **Credentials**: Reference to stored credentials

### Step 5: Define Connections

Connect nodes in sequence:
```json
{
  "connections": {
    "Google Drive Trigger": {
      "main": [[{"node": "Download File", "type": "main", "index": 0}]]
    },
    "Download File": {
      "main": [[{"node": "Function", "type": "main", "index": 0}]]
    }
  }
}
```

### Step 6: Generate Complete Workflow JSON

Output the complete workflow that can be imported to n8n.

## Node Reference

See detailed node documentation in [reference/nodes.md](reference/nodes.md).

### Quick Reference: Common Nodes

#### Triggers
```json
// Manual Trigger
{
  "type": "n8n-nodes-base.manualTrigger",
  "name": "Manual Trigger"
}

// Schedule Trigger (every hour)
{
  "type": "n8n-nodes-base.scheduleTrigger",
  "parameters": {
    "rule": {"interval": [{"field": "hours", "hoursInterval": 1}]}
  }
}

// Webhook
{
  "type": "n8n-nodes-base.webhook",
  "parameters": {
    "path": "my-webhook",
    "httpMethod": "POST"
  }
}

// Google Drive Trigger
{
  "type": "n8n-nodes-base.googleDriveTrigger",
  "parameters": {
    "pollTimes": {"item": [{"mode": "everyMinute"}]},
    "event": "fileCreated",
    "folderId": "{{$env.GOOGLE_DRIVE_FOLDER_ID}}"
  }
}
```

#### Data Processing
```json
// Function Node
{
  "type": "n8n-nodes-base.function",
  "parameters": {
    "functionCode": "// Your JavaScript code\nreturn items;"
  }
}

// Set Node (set values)
{
  "type": "n8n-nodes-base.set",
  "parameters": {
    "values": {
      "string": [{"name": "fieldName", "value": "fieldValue"}]
    }
  }
}

// IF Node (conditional)
{
  "type": "n8n-nodes-base.if",
  "parameters": {
    "conditions": {
      "string": [{
        "value1": "={{$json.status}}",
        "value2": "success"
      }]
    }
  }
}
```

#### HTTP Requests
```json
// HTTP Request (REST API)
{
  "type": "n8n-nodes-base.httpRequest",
  "parameters": {
    "url": "https://api.example.com/endpoint",
    "method": "POST",
    "authentication": "genericCredentialType",
    "genericAuthType": "httpHeaderAuth",
    "sendHeaders": true,
    "headerParameters": {
      "parameters": [
        {"name": "Content-Type", "value": "application/json"}
      ]
    },
    "sendBody": true,
    "bodyParameters": {
      "parameters": [
        {"name": "key", "value": "value"}
      ]
    }
  }
}
```

#### Google Services
```json
// Google Sheets - Append
{
  "type": "n8n-nodes-base.googleSheets",
  "parameters": {
    "operation": "append",
    "documentId": {"value": "{{$env.GOOGLE_SHEET_ID}}"},
    "sheetName": "Sheet1",
    "columns": {
      "mappingMode": "autoMapInputData",
      "value": {}
    }
  }
}

// Google Drive - Download
{
  "type": "n8n-nodes-base.googleDrive",
  "parameters": {
    "operation": "download",
    "fileId": {"value": "={{$json.id}}"}
  }
}
```

## Workflow Templates

See [templates/](templates/) for ready-to-use workflow patterns:
- `api-to-sheets.json` - API data to Google Sheets
- `drive-to-vision.json` - Google Drive image to Claude Vision
- `webhook-processor.json` - Webhook data processing
- `scheduled-report.json` - Scheduled data aggregation

## Output Format

When creating a workflow, provide:

1. **Workflow Description**: What it does
2. **Prerequisites**: Required credentials and setup
3. **Workflow JSON**: Complete importable JSON
4. **Import Instructions**: How to import to n8n
5. **Configuration Notes**: What user needs to customize

**Example Output**:
```
## Workflow: Google Drive Image to Sheets

### Description
Monitors a Google Drive folder for new images, extracts text using Claude Vision API,
and appends results to a Google Sheet.

### Prerequisites
1. Google OAuth2 credentials configured in n8n
2. Anthropic API key stored in n8n credentials
3. Google Drive folder ID
4. Google Sheet ID with appropriate columns

### Workflow JSON
[JSON code block]

### Import Instructions
1. Copy the JSON above
2. Open n8n → Workflows → Import from File/URL
3. Paste JSON or upload file
4. Configure credentials (see red warning icons)
5. Update folder/sheet IDs if needed
6. Activate workflow

### Configuration Notes
- Replace `YOUR_FOLDER_ID` with actual Drive folder ID
- Replace `YOUR_SHEET_ID` with actual Sheets document ID
- Adjust polling interval as needed (default: every minute)
```

## Best Practices

### Workflow Design
1. **Start simple**: Get basic flow working first
2. **Add error handling**: Include Error Trigger node
3. **Use clear names**: Name nodes descriptively
4. **Add notes**: Document complex logic in node notes
5. **Test incrementally**: Test each node before connecting

### Performance
1. **Batch processing**: Process multiple items when possible
2. **Rate limiting**: Add Wait nodes between API calls
3. **Timeout handling**: Set appropriate timeouts
4. **Memory management**: Don't hold large data unnecessarily

### Security
1. **Use credentials**: Never hardcode API keys
2. **Environment variables**: Use `$env.VARIABLE_NAME` for IDs
3. **Validate input**: Check data before processing
4. **Limit permissions**: Use minimum required OAuth scopes

## Common Workflow Patterns

### Pattern 1: Trigger → Process → Output
```
[Trigger] → [Transform] → [Output]
```
Simple linear workflow for basic automations.

### Pattern 2: Trigger → Conditional → Multiple Outputs
```
[Trigger] → [IF] → [Output A]
                 → [Output B]
```
Branching based on conditions.

### Pattern 3: Trigger → Loop → Process → Aggregate
```
[Trigger] → [Split In Batches] → [Process] → [Merge] → [Output]
```
Processing multiple items with aggregation.

### Pattern 4: Trigger → Parallel Processing
```
[Trigger] → [Process A] →
          → [Process B] → [Merge] → [Output]
          → [Process C] →
```
Parallel execution with merge.

### Pattern 5: Error Handling
```
[Trigger] → [Process] → [Output]
                ↓
         [Error Trigger] → [Notification]
```
Catch and handle errors.

## Troubleshooting

### Common Issues

**"Workflow won't start"**
- Check trigger is correctly configured
- Verify credentials are connected
- Ensure workflow is activated

**"Node shows error"**
- Click node to see error details
- Check input data format
- Verify credentials are valid

**"Data not flowing"**
- Check connections between nodes
- Use "Execute Node" to test individually
- Verify data format matches expectations

## Remember

1. **Ask clarifying questions** if requirements are unclear
2. **Provide complete, working JSON** that can be imported
3. **Explain any manual configuration** needed
4. **Suggest improvements** or alternatives when relevant
5. **Follow security best practices** for credentials
