---
name: n8n-debug
description: Debug n8n workflow errors and issues. Use when encountering n8n problems or errors.
allowed-tools: Read, Bash, WebFetch, Grep
user-invocable: true
---

# n8n Workflow Debugging Skill

Use this skill when debugging n8n workflow errors or investigating issues with the automation pipeline.

## Debugging Workflow

### 1. Connection & Server Issues

#### Check n8n server status
```bash
# Verify n8n is running (requires environment variables loaded)
source .env
curl -I http://$N8N_HOST:$N8N_PORT

# Check Tailscale connection
tailscale status
```

#### Symptoms
- Cannot access n8n UI
- Workflows not triggering
- Connection timeout errors

#### Solutions
- Verify Tailscale is connected
- Restart n8n service on Raspberry Pi
- Check network firewall rules

### 2. Credential & Authentication Issues

#### Google OAuth
**Problem**: "Authentication failed" or "Token expired"

**Check**:
1. Go to n8n UI → Credentials
2. Find Google OAuth2 credential
3. Click "Reconnect"
4. Complete OAuth flow in browser

**Prevention**: OAuth tokens expire periodically. Reconnect every 30-60 days.

#### API Keys
**Problem**: "Invalid API key" or "Unauthorized"

**Check**:
1. Verify Anthropic API key is correct
2. Check API key has sufficient credits
3. Ensure key is properly stored in n8n credentials (not hardcoded)

### 3. Node-Specific Errors

#### Google Drive Trigger
**Error**: "Folder not found" or "Permission denied"

**Debug**:
```bash
# Folder ID format: 1a2b3c4d5e...
# Should be the last part of the folder URL
```

**Solutions**:
- Verify folder ID is correct
- Check folder is shared with the Google account used in n8n
- Ensure "Anyone with link can view" or explicit share permissions

#### Claude Vision API (HTTP Request Node)
**Error**: "Request failed with status code 400"

**Common Causes**:
1. Image too large (>5MB encoded)
2. Invalid Base64 encoding
3. Wrong API endpoint
4. Missing required headers

**Debug checklist**:
```javascript
// In Function node before API call, check:
console.log('Image size:', $binary.data.length);
console.log('Media type:', $binary.mimeType);

// Should see:
// Image size: < 5000000 (5MB)
// Media type: image/jpeg or image/png
```

**Solutions**:
- Compress images before upload
- Verify Base64 encoding is correct
- Check API endpoint: `https://api.anthropic.com/v1/messages`
- Verify headers:
  - `x-api-key`: `{{$credentials.anthropicApiKey}}`
  - `anthropic-version`: `2023-06-01`
  - `content-type`: `application/json`

#### Google Sheets Append
**Error**: "Invalid range" or "Sheet not found"

**Debug**:
```javascript
// Range format must be: SheetName!A:F
// NOT: SheetName A:F or SheetName A-F
```

**Solutions**:
- Verify sheet name matches exactly (case-sensitive)
- Use `!` separator between sheet name and range
- Check sheet ID in the URL is correct
- Ensure columns exist (A through F for 6 columns)

### 4. Data Processing Errors

#### Function Node - JSON Parsing
**Error**: "Unexpected token" or "Invalid JSON"

**Debug**:
```javascript
// Add try-catch in Function node
try {
  const data = JSON.parse(items[0].json.body);
  return data;
} catch (error) {
  console.log('Parse error:', error.message);
  console.log('Raw data:', items[0].json.body);
  throw error;
}
```

**Common Issues**:
- Response is not valid JSON
- Using single quotes instead of double quotes
- Missing closing brackets
- Extra commas

#### Function Node - Data Transformation
**Error**: "Cannot read property 'map' of undefined"

**Debug**:
```javascript
// Check data structure first
console.log('Input structure:', JSON.stringify($input.all(), null, 2));

// Safely access nested properties
const items = $input.first()?.json?.items || [];
```

### 5. Rate Limiting & Performance

#### Anthropic API Rate Limits
**Error**: "Rate limit exceeded"

**Solutions**:
- Add "Wait" node (2-5 seconds) between API calls
- Process images in smaller batches
- Check your API tier limits

**Example Wait Configuration**:
```
Node: Wait
Amount: 3
Unit: Seconds
```

#### Large File Handling
**Problem**: Workflow times out or runs slowly

**Solutions**:
- Reduce image resolution before upload
- Process files in batches (5-10 at a time)
- Increase workflow timeout in n8n settings

### 6. Testing & Validation

#### Test Individual Nodes
1. Click on a node in n8n UI
2. Click "Execute node" button
3. Check output in "OUTPUT" tab
4. Verify data format matches expectations

#### Test Data Flow
```javascript
// Add at start of Function nodes to log data
console.log('=== Node Input ===');
console.log(JSON.stringify($input.all(), null, 2));
```

#### Test with Sample Data
Before processing real images:
1. Create a test workflow with static data
2. Verify each node works correctly
3. Then connect to live triggers

### 7. Common Error Messages & Solutions

| Error Message | Likely Cause | Solution |
|--------------|--------------|----------|
| "Invalid JSON" | Function node syntax error | Validate JSON structure |
| "Authentication failed" | Expired OAuth token | Reconnect Google account |
| "Rate limit exceeded" | Too many API calls | Add delays between requests |
| "File not found" | Wrong folder/file ID | Verify IDs and permissions |
| "Image too large" | Base64 > 5MB | Compress image before encoding |
| "Invalid range" | Wrong Sheets range format | Use `SheetName!A:F` format |
| "Timeout" | Workflow took too long | Optimize or increase timeout |

### 8. Workflow Export for Debugging

If you need to share the workflow for help:

```bash
# In n8n UI:
# 1. Open the workflow
# 2. Click "..." menu (top right)
# 3. Select "Download"
# 4. Save as .json file
```

Then examine the JSON structure to find configuration issues.

## Quick Diagnostic Commands

```bash
# Load environment variables first
source .env

# Check if n8n is accessible
curl -I http://$N8N_HOST:$N8N_PORT

# Check Tailscale connectivity
tailscale status | grep -i online

# View n8n logs (if SSH access to Raspberry Pi)
ssh pi@$N8N_HOST "docker logs n8n" | tail -50
```

## Prevention Tips

1. **Always test with one file first** before batch processing
2. **Export workflows regularly** as backups
3. **Use clear node names** for easier debugging
4. **Add error trigger nodes** to catch failures
5. **Monitor API usage** to avoid hitting limits
6. **Keep credentials updated** and check expiration

---

When a new error pattern is discovered and solved, update this skill with the solution for future reference.
