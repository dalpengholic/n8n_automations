# n8n Node Reference

Comprehensive reference for commonly used n8n nodes with complete JSON configurations.

## Table of Contents
1. [Trigger Nodes](#trigger-nodes)
2. [Google Services](#google-services)
3. [HTTP & API](#http--api)
4. [Data Processing](#data-processing)
5. [Flow Control](#flow-control)
6. [Utility Nodes](#utility-nodes)

---

## Trigger Nodes

### Manual Trigger
Start workflow manually from n8n UI.

```json
{
  "parameters": {},
  "id": "manual-trigger-id",
  "name": "Manual Trigger",
  "type": "n8n-nodes-base.manualTrigger",
  "typeVersion": 1,
  "position": [250, 300]
}
```

### Schedule Trigger
Run workflow on a schedule.

```json
{
  "parameters": {
    "rule": {
      "interval": [
        {
          "field": "hours",
          "hoursInterval": 1
        }
      ]
    }
  },
  "id": "schedule-trigger-id",
  "name": "Schedule Trigger",
  "type": "n8n-nodes-base.scheduleTrigger",
  "typeVersion": 1.2,
  "position": [250, 300]
}
```

**Schedule Options**:
- Every X minutes: `{"field": "minutes", "minutesInterval": 5}`
- Every X hours: `{"field": "hours", "hoursInterval": 1}`
- Daily at time: `{"field": "hours", "triggerAtHour": 9}`
- Cron expression: `{"field": "cronExpression", "expression": "0 9 * * 1-5"}`

### Webhook Trigger
Receive HTTP requests.

```json
{
  "parameters": {
    "path": "my-webhook-path",
    "httpMethod": "POST",
    "responseMode": "onReceived",
    "responseData": "allEntries"
  },
  "id": "webhook-id",
  "name": "Webhook",
  "type": "n8n-nodes-base.webhook",
  "typeVersion": 2,
  "position": [250, 300],
  "webhookId": "unique-webhook-id"
}
```

**HTTP Methods**: `GET`, `POST`, `PUT`, `PATCH`, `DELETE`, `HEAD`

### Google Drive Trigger
Monitor Google Drive folder for changes.

```json
{
  "parameters": {
    "pollTimes": {
      "item": [
        {
          "mode": "everyMinute"
        }
      ]
    },
    "triggerOn": "specificFolder",
    "folderToWatch": {
      "__rl": true,
      "value": "={{$env.GOOGLE_DRIVE_FOLDER_ID}}",
      "mode": "id"
    },
    "event": "fileCreated",
    "options": {}
  },
  "id": "drive-trigger-id",
  "name": "Google Drive Trigger",
  "type": "n8n-nodes-base.googleDriveTrigger",
  "typeVersion": 1,
  "position": [250, 300],
  "credentials": {
    "googleDriveOAuth2Api": {
      "id": "credential-id",
      "name": "Google Drive OAuth2"
    }
  }
}
```

**Events**: `fileCreated`, `fileUpdated`, `folderCreated`, `folderUpdated`

**Poll Modes**: `everyMinute`, `everyFiveMinutes`, `everyTenMinutes`, `everyHour`

---

## Google Services

### Google Drive - Download File

```json
{
  "parameters": {
    "operation": "download",
    "fileId": {
      "__rl": true,
      "value": "={{$json.id}}",
      "mode": "id"
    },
    "options": {}
  },
  "id": "drive-download-id",
  "name": "Download File",
  "type": "n8n-nodes-base.googleDrive",
  "typeVersion": 3,
  "position": [450, 300],
  "credentials": {
    "googleDriveOAuth2Api": {
      "id": "credential-id",
      "name": "Google Drive OAuth2"
    }
  }
}
```

### Google Drive - Upload File

```json
{
  "parameters": {
    "operation": "upload",
    "name": "={{$json.fileName}}",
    "folderId": {
      "__rl": true,
      "value": "={{$env.GOOGLE_DRIVE_FOLDER_ID}}",
      "mode": "id"
    },
    "options": {}
  },
  "id": "drive-upload-id",
  "name": "Upload File",
  "type": "n8n-nodes-base.googleDrive",
  "typeVersion": 3,
  "position": [450, 300],
  "credentials": {
    "googleDriveOAuth2Api": {
      "id": "credential-id",
      "name": "Google Drive OAuth2"
    }
  }
}
```

### Google Sheets - Append Row

```json
{
  "parameters": {
    "operation": "append",
    "documentId": {
      "__rl": true,
      "value": "={{$env.GOOGLE_SHEET_ID}}",
      "mode": "id"
    },
    "sheetName": {
      "__rl": true,
      "value": "Sheet1",
      "mode": "list",
      "cachedResultName": "Sheet1"
    },
    "columns": {
      "mappingMode": "defineBelow",
      "value": {
        "date": "={{$json.date}}",
        "english": "={{$json.english}}",
        "finnish": "={{$json.finnish}}",
        "example": "={{$json.example}}",
        "importance": "={{$json.importance}}",
        "source": "={{$json.source}}"
      }
    },
    "options": {}
  },
  "id": "sheets-append-id",
  "name": "Append to Sheet",
  "type": "n8n-nodes-base.googleSheets",
  "typeVersion": 4.5,
  "position": [850, 300],
  "credentials": {
    "googleSheetsOAuth2Api": {
      "id": "credential-id",
      "name": "Google Sheets OAuth2"
    }
  }
}
```

### Google Sheets - Read Rows

```json
{
  "parameters": {
    "operation": "read",
    "documentId": {
      "__rl": true,
      "value": "={{$env.GOOGLE_SHEET_ID}}",
      "mode": "id"
    },
    "sheetName": {
      "__rl": true,
      "value": "Sheet1",
      "mode": "list"
    },
    "options": {
      "range": "A:Z"
    }
  },
  "id": "sheets-read-id",
  "name": "Read Sheet",
  "type": "n8n-nodes-base.googleSheets",
  "typeVersion": 4.5,
  "position": [450, 300],
  "credentials": {
    "googleSheetsOAuth2Api": {
      "id": "credential-id",
      "name": "Google Sheets OAuth2"
    }
  }
}
```

---

## HTTP & API

### HTTP Request - Basic GET

```json
{
  "parameters": {
    "url": "https://api.example.com/data",
    "method": "GET",
    "options": {}
  },
  "id": "http-get-id",
  "name": "HTTP Request",
  "type": "n8n-nodes-base.httpRequest",
  "typeVersion": 4.2,
  "position": [450, 300]
}
```

### HTTP Request - POST with JSON Body

```json
{
  "parameters": {
    "url": "https://api.example.com/endpoint",
    "method": "POST",
    "sendHeaders": true,
    "headerParameters": {
      "parameters": [
        {
          "name": "Content-Type",
          "value": "application/json"
        }
      ]
    },
    "sendBody": true,
    "specifyBody": "json",
    "jsonBody": "={{ JSON.stringify($json) }}",
    "options": {}
  },
  "id": "http-post-id",
  "name": "HTTP Request",
  "type": "n8n-nodes-base.httpRequest",
  "typeVersion": 4.2,
  "position": [450, 300]
}
```

### HTTP Request - Claude Vision API

```json
{
  "parameters": {
    "url": "https://api.anthropic.com/v1/messages",
    "method": "POST",
    "authentication": "genericCredentialType",
    "genericAuthType": "httpHeaderAuth",
    "sendHeaders": true,
    "headerParameters": {
      "parameters": [
        {
          "name": "anthropic-version",
          "value": "2023-06-01"
        },
        {
          "name": "content-type",
          "value": "application/json"
        }
      ]
    },
    "sendBody": true,
    "specifyBody": "json",
    "jsonBody": "={\n  \"model\": \"claude-sonnet-4-20250514\",\n  \"max_tokens\": 4096,\n  \"messages\": [\n    {\n      \"role\": \"user\",\n      \"content\": [\n        {\n          \"type\": \"image\",\n          \"source\": {\n            \"type\": \"base64\",\n            \"media_type\": \"{{ $binary.data.mimeType }}\",\n            \"data\": \"{{ $binary.data.data }}\"\n          }\n        },\n        {\n          \"type\": \"text\",\n          \"text\": \"Extract all English-Finnish vocabulary pairs from this image...\"\n        }\n      ]\n    }\n  ]\n}",
    "options": {}
  },
  "id": "claude-api-id",
  "name": "Claude Vision API",
  "type": "n8n-nodes-base.httpRequest",
  "typeVersion": 4.2,
  "position": [650, 300],
  "credentials": {
    "httpHeaderAuth": {
      "id": "anthropic-credential-id",
      "name": "Anthropic API Key"
    }
  }
}
```

### HTTP Request - With Bearer Token

```json
{
  "parameters": {
    "url": "https://api.example.com/protected",
    "method": "GET",
    "authentication": "genericCredentialType",
    "genericAuthType": "httpHeaderAuth",
    "options": {}
  },
  "id": "http-auth-id",
  "name": "Authenticated Request",
  "type": "n8n-nodes-base.httpRequest",
  "typeVersion": 4.2,
  "position": [450, 300],
  "credentials": {
    "httpHeaderAuth": {
      "id": "bearer-credential-id",
      "name": "Bearer Token"
    }
  }
}
```

---

## Data Processing

### Function Node - JavaScript Processing

```json
{
  "parameters": {
    "functionCode": "// Process input data\nconst items = $input.all();\n\n// Transform each item\nconst results = items.map(item => {\n  return {\n    json: {\n      processed: true,\n      originalData: item.json,\n      timestamp: new Date().toISOString()\n    }\n  };\n});\n\nreturn results;"
  },
  "id": "function-id",
  "name": "Process Data",
  "type": "n8n-nodes-base.function",
  "typeVersion": 1,
  "position": [450, 300]
}
```

### Function Node - Parse Claude Response

```json
{
  "parameters": {
    "functionCode": "// Parse Claude Vision API response\nconst response = $input.first().json;\nconst content = response.content[0].text;\n\n// Parse JSON from response\nlet parsedData;\ntry {\n  // Find JSON in response (may be wrapped in markdown code blocks)\n  const jsonMatch = content.match(/```json\\n([\\s\\S]*?)\\n```/) || \n                    content.match(/\\{[\\s\\S]*\\}/);\n  parsedData = JSON.parse(jsonMatch ? jsonMatch[1] || jsonMatch[0] : content);\n} catch (e) {\n  throw new Error('Failed to parse Claude response: ' + e.message);\n}\n\n// Return formatted items for Google Sheets\nconst fileName = $('Download File').first().json.name || 'unknown';\nconst today = new Date().toISOString().split('T')[0];\n\nreturn parsedData.items.map(item => ({\n  json: {\n    date: today,\n    english: item.english,\n    finnish: item.finnish,\n    example: item.example || '',\n    importance: item.importance || 'medium',\n    source: fileName\n  }\n}));"
  },
  "id": "parse-claude-id",
  "name": "Parse Claude Response",
  "type": "n8n-nodes-base.function",
  "typeVersion": 1,
  "position": [850, 300]
}
```

### Set Node - Set Field Values

```json
{
  "parameters": {
    "mode": "manual",
    "duplicateItem": false,
    "assignments": {
      "assignments": [
        {
          "id": "assignment-1",
          "name": "status",
          "value": "processed",
          "type": "string"
        },
        {
          "id": "assignment-2",
          "name": "timestamp",
          "value": "={{ $now.toISO() }}",
          "type": "string"
        },
        {
          "id": "assignment-3",
          "name": "originalId",
          "value": "={{ $json.id }}",
          "type": "string"
        }
      ]
    },
    "options": {}
  },
  "id": "set-id",
  "name": "Set Values",
  "type": "n8n-nodes-base.set",
  "typeVersion": 3.4,
  "position": [450, 300]
}
```

### Code Node (Modern Alternative to Function)

```json
{
  "parameters": {
    "jsCode": "// Modern code node with better error handling\nconst items = $input.all();\n\nfor (const item of items) {\n  item.json.processed = true;\n  item.json.processedAt = new Date().toISOString();\n}\n\nreturn items;"
  },
  "id": "code-id",
  "name": "Code",
  "type": "n8n-nodes-base.code",
  "typeVersion": 2,
  "position": [450, 300]
}
```

### Split In Batches - Process Items in Groups

```json
{
  "parameters": {
    "batchSize": 10,
    "options": {}
  },
  "id": "split-batches-id",
  "name": "Split In Batches",
  "type": "n8n-nodes-base.splitInBatches",
  "typeVersion": 3,
  "position": [450, 300]
}
```

---

## Flow Control

### IF Node - Conditional Branching

```json
{
  "parameters": {
    "conditions": {
      "options": {
        "caseSensitive": true,
        "leftValue": "",
        "typeValidation": "strict"
      },
      "conditions": [
        {
          "id": "condition-1",
          "leftValue": "={{ $json.status }}",
          "rightValue": "success",
          "operator": {
            "type": "string",
            "operation": "equals"
          }
        }
      ],
      "combinator": "and"
    },
    "options": {}
  },
  "id": "if-id",
  "name": "IF",
  "type": "n8n-nodes-base.if",
  "typeVersion": 2,
  "position": [450, 300]
}
```

**Operators**:
- String: `equals`, `notEquals`, `contains`, `notContains`, `startsWith`, `endsWith`, `regex`
- Number: `equals`, `notEquals`, `gt`, `gte`, `lt`, `lte`
- Boolean: `true`, `false`
- Array: `contains`, `notContains`, `lengthEquals`, `lengthGt`, `lengthLt`, `empty`, `notEmpty`

### Switch Node - Multiple Branches

```json
{
  "parameters": {
    "dataType": "string",
    "value1": "={{ $json.type }}",
    "rules": {
      "rules": [
        {
          "value2": "image",
          "output": 0
        },
        {
          "value2": "document",
          "output": 1
        },
        {
          "value2": "video",
          "output": 2
        }
      ]
    },
    "fallbackOutput": 3
  },
  "id": "switch-id",
  "name": "Switch",
  "type": "n8n-nodes-base.switch",
  "typeVersion": 3.2,
  "position": [450, 300]
}
```

### Merge Node - Combine Data

```json
{
  "parameters": {
    "mode": "combine",
    "mergeByFields": {
      "values": [
        {
          "field1": "id",
          "field2": "id"
        }
      ]
    },
    "options": {}
  },
  "id": "merge-id",
  "name": "Merge",
  "type": "n8n-nodes-base.merge",
  "typeVersion": 3,
  "position": [650, 300]
}
```

**Merge Modes**: `append`, `combine`, `chooseBranch`, `multiplex`

### Wait Node - Add Delay

```json
{
  "parameters": {
    "amount": 3,
    "unit": "seconds"
  },
  "id": "wait-id",
  "name": "Wait",
  "type": "n8n-nodes-base.wait",
  "typeVersion": 1.1,
  "position": [450, 300]
}
```

**Units**: `seconds`, `minutes`, `hours`, `days`

---

## Utility Nodes

### Error Trigger - Catch Errors

```json
{
  "parameters": {},
  "id": "error-trigger-id",
  "name": "Error Trigger",
  "type": "n8n-nodes-base.errorTrigger",
  "typeVersion": 1,
  "position": [250, 500]
}
```

### No Operation (NoOp) - Placeholder

```json
{
  "parameters": {},
  "id": "noop-id",
  "name": "No Operation",
  "type": "n8n-nodes-base.noOp",
  "typeVersion": 1,
  "position": [450, 300]
}
```

### Stop and Error - Halt Workflow

```json
{
  "parameters": {
    "errorMessage": "Validation failed: {{ $json.error }}"
  },
  "id": "stop-error-id",
  "name": "Stop and Error",
  "type": "n8n-nodes-base.stopAndError",
  "typeVersion": 1,
  "position": [450, 300]
}
```

### Execute Workflow - Call Another Workflow

```json
{
  "parameters": {
    "source": "database",
    "workflowId": "workflow-id-to-call",
    "options": {}
  },
  "id": "execute-workflow-id",
  "name": "Execute Workflow",
  "type": "n8n-nodes-base.executeWorkflow",
  "typeVersion": 1,
  "position": [450, 300]
}
```

---

## Expression Reference

### Accessing Data
```javascript
$json                        // Current item's JSON data
$json.fieldName              // Specific field
$json['field-name']          // Field with special characters
$binary.data                 // Binary data
$input.first()               // First input item
$input.last()                // Last input item
$input.all()                 // All input items
$('Node Name').first()       // Data from specific node
```

### Built-in Variables
```javascript
$env.VARIABLE_NAME           // Environment variable
$now                         // Current DateTime
$today                       // Today's date
$runIndex                    // Current run index
$itemIndex                   // Current item index
$workflow.id                 // Workflow ID
$workflow.name               // Workflow name
$execution.id                // Execution ID
```

### Date/Time Functions
```javascript
$now.toISO()                 // ISO string: 2026-01-20T10:30:00.000Z
$now.toFormat('yyyy-MM-dd')  // Formatted: 2026-01-20
$now.plus({days: 7})         // Add 7 days
$now.minus({hours: 2})       // Subtract 2 hours
```

### String Functions
```javascript
$json.text.toUpperCase()     // UPPERCASE
$json.text.toLowerCase()     // lowercase
$json.text.trim()            // Remove whitespace
$json.text.split(',')        // Split to array
$json.text.replace('a', 'b') // Replace
```

### Conditional Expressions
```javascript
{{ $json.status === 'active' ? 'Yes' : 'No' }}
{{ $json.value ?? 'default' }}
{{ $json.items?.length || 0 }}
```
