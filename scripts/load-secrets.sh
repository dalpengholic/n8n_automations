#!/bin/bash

# Load secrets from 1Password and create .env file
# Usage: ./scripts/load-secrets.sh

set -e

echo "🔐 Loading secrets from 1Password..."

# Check if 1Password CLI is installed
if ! command -v op &> /dev/null; then
    echo "❌ Error: 1Password CLI (op) is not installed"
    echo "Install from: https://1password.com/downloads/command-line/"
    exit 1
fi

# Check if signed in
if ! op account list &> /dev/null; then
    echo "🔑 Please sign in to 1Password first:"
    eval $(op signin)
fi

echo "📥 Fetching secrets from 1Password..."

# Fetch secrets from 1Password
# Using actual 1Password item names and field names
# Note: --reveal is needed to get actual values instead of op references
N8N_API_KEY=$(op item get "n8n_automation_api_token" --fields credential --reveal 2>/dev/null || echo "")
N8N_HOST=$(op item get "n8n_automation_api_token" --fields hostname 2>/dev/null || echo "")

# Try to get Anthropic API key (if exists)
ANTHROPIC_API_KEY=$(op item get "Anthropic API Key" --fields credential 2>/dev/null || \
                    op item get "anthropic_api_key" --fields credential 2>/dev/null || echo "")

# Try to get Google config (if exists)
GOOGLE_DRIVE_INPUT_FOLDER_ID=$(op item get "n8n Vocabulary Automation Config" --fields google_drive_input_folder 2>/dev/null || echo "")
GOOGLE_SHEET_ID=$(op item get "n8n Vocabulary Automation Config" --fields google_sheet_id 2>/dev/null || echo "")

# Check if required secrets were found
if [ -z "$N8N_API_KEY" ]; then
    echo "⚠️  Warning: n8n API Key not found in 1Password"
    echo "   Looking for item: 'n8n_automation_api_token' with field: 'credential'"
fi

if [ -z "$N8N_HOST" ]; then
    echo "⚠️  Warning: n8n hostname not found in 1Password"
    echo "   Looking for item: 'n8n_automation_api_token' with field: 'hostname'"
fi

if [ -z "$ANTHROPIC_API_KEY" ]; then
    echo "⚠️  Warning: Anthropic API Key not found in 1Password (optional)"
fi

if [ -z "$GOOGLE_DRIVE_INPUT_FOLDER_ID" ]; then
    echo "⚠️  Warning: Google Drive folder ID not found (optional)"
fi

# Generate .env file
echo "📝 Creating .env file..."

cat > .env <<EOF
# Auto-generated from 1Password
# Generated at: $(date)
# DO NOT COMMIT THIS FILE

# n8n Server Configuration
N8N_HOST=${N8N_HOST:-your-n8n-hostname.ts.net}
N8N_API_KEY=${N8N_API_KEY:-your-n8n-api-key-here}

# Google Drive Configuration
GOOGLE_DRIVE_INPUT_FOLDER_ID=${GOOGLE_DRIVE_INPUT_FOLDER_ID:-your-folder-id}
GOOGLE_DRIVE_OUTPUT_FOLDER_ID=${GOOGLE_DRIVE_OUTPUT_FOLDER_ID:-your-folder-id}

# Google Sheets Configuration
GOOGLE_SHEET_ID=${GOOGLE_SHEET_ID:-your-sheet-id}
GOOGLE_SHEET_NAME=Sheet1

# Anthropic API Configuration
ANTHROPIC_API_KEY=${ANTHROPIC_API_KEY:-your-anthropic-api-key}

# Constructed URLs (don't modify)
N8N_BASE_URL=https://\${N8N_HOST}
N8N_API_URL=https://\${N8N_HOST}/api/v1
EOF

# Set secure permissions
chmod 600 .env

echo "✅ .env file created successfully"
echo "   Location: $(pwd)/.env"
echo "   Permissions: 600 (owner read/write only)"
echo ""
echo "📋 Next steps:"
echo "   1. Review .env file: cat .env"
echo "   2. Source it: source .env"
echo "   3. Test n8n connection: curl -H \"X-N8N-API-KEY: \$N8N_API_KEY\" \$N8N_API_URL/workflows"
