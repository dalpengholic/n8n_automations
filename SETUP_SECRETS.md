# Secrets Management with 1Password

이 프로젝트는 1Password CLI를 사용하여 안전하게 secrets를 관리합니다.

## 사전 준비

### 1Password CLI 설치 확인
```bash
op --version
```

설치되지 않았다면: https://1password.com/downloads/command-line/

### 1Password 로그인
```bash
# 첫 로그인
op signin

# 이후 세션 유지
eval $(op signin)
```

## 1Password에 Secrets 저장

### 1. n8n API Key 저장

1Password에서 새 항목 생성:
- **Type**: API Credential
- **Title**: n8n API Key
- **Fields**:
  - `username`: n8n-api
  - `credential`: [your-n8n-api-key]
  - `notesPlain`: n8n automation server API key

또는 CLI로 생성:
```bash
op item create \
  --category=APICredential \
  --title="n8n API Key" \
  --vault="Private" \
  username=n8n-api \
  credential=[your-api-key]
```

### 2. Anthropic API Key 저장

```bash
op item create \
  --category=APICredential \
  --title="Anthropic API Key" \
  --vault="Private" \
  username=anthropic-api \
  credential=[your-anthropic-api-key]
```

### 3. Google Drive/Sheets 정보 저장

```bash
op item create \
  --category=SecureNote \
  --title="n8n Vocabulary Automation Config" \
  --vault="Private" \
  n8n_host=[your-host].ts.net \
  google_drive_input_folder=[folder-id] \
  google_sheet_id=[sheet-id]
```

## .env 파일 생성

### Option 1: 1Password CLI로 직접 생성

```bash
#!/bin/bash
# scripts/load-secrets.sh

# 1Password에서 값 가져오기
N8N_API_KEY=$(op item get "n8n API Key" --fields credential)
ANTHROPIC_API_KEY=$(op item get "Anthropic API Key" --fields credential)
N8N_HOST=$(op item get "n8n Vocabulary Automation Config" --fields n8n_host)
GOOGLE_DRIVE_INPUT_FOLDER_ID=$(op item get "n8n Vocabulary Automation Config" --fields google_drive_input_folder)
GOOGLE_SHEET_ID=$(op item get "n8n Vocabulary Automation Config" --fields google_sheet_id)

# .env 파일 생성
cat > .env <<EOF
# Auto-generated from 1Password - DO NOT COMMIT
# Generated at: $(date)

N8N_HOST=${N8N_HOST}
N8N_PORT=5678
N8N_API_KEY=${N8N_API_KEY}

GOOGLE_DRIVE_INPUT_FOLDER_ID=${GOOGLE_DRIVE_INPUT_FOLDER_ID}
GOOGLE_SHEET_ID=${GOOGLE_SHEET_ID}
GOOGLE_SHEET_NAME=Sheet1

ANTHROPIC_API_KEY=${ANTHROPIC_API_KEY}
EOF

chmod 600 .env
echo "✅ .env file created successfully"
```

### Option 2: 1Password Secret References

`.env` 파일에 직접 1Password reference 사용:

```bash
# .env
N8N_API_KEY=op://Private/n8n API Key/credential
ANTHROPIC_API_KEY=op://Private/Anthropic API Key/credential
N8N_HOST=op://Private/n8n Vocabulary Automation Config/n8n_host
```

그 다음 실행 시:
```bash
op run -- your-command
```

## 환경변수 사용

### Python에서
```python
import os
from dotenv import load_dotenv

load_dotenv()

n8n_api_key = os.getenv('N8N_API_KEY')
n8n_host = os.getenv('N8N_HOST')
```

### Bash에서
```bash
source .env

curl -H "X-N8N-API-KEY: $N8N_API_KEY" \
  http://${N8N_HOST}:${N8N_PORT}/api/v1/workflows
```

### 1Password CLI로 직접 실행
```bash
# .env 파일 없이 직접 실행
op run --env-file=.env -- curl -H "X-N8N-API-KEY: \$N8N_API_KEY" \
  http://\${N8N_HOST}:\${N8N_PORT}/api/v1/workflows
```

## 보안 체크리스트

- [x] `.env` 파일이 `.gitignore`에 포함됨
- [x] `.env.example`은 실제 값 없이 템플릿만 포함
- [ ] 1Password에 모든 secrets 저장 완료
- [ ] `.env` 파일 권한: `chmod 600 .env`
- [ ] 실제 코드나 문서에 secrets 하드코딩 안 함

## 추천 워크플로우

### 초기 설정 (한 번만)
1. 1Password에 모든 secrets 저장
2. `scripts/load-secrets.sh` 실행하여 `.env` 생성
3. `.env` 파일 확인

### 일상 사용
```bash
# 매번 secrets 로드
source .env

# 또는 1Password CLI 사용
op run --env-file=.env -- your-command
```

### 팀원 온보딩
1. `.env.example` 복사
2. 1Password에서 "n8n Vocabulary Automation" vault 공유
3. `scripts/load-secrets.sh` 실행

## 문제 해결

### "op: command not found"
```bash
# 1Password CLI 설치
# macOS
brew install --cask 1password-cli

# Linux
curl -sS https://downloads.1password.com/linux/keys/1password.asc | \
  sudo gpg --dearmor --output /usr/share/keyrings/1password-archive-keyring.gpg
```

### "Authentication required"
```bash
eval $(op signin)
```

### ".env 파일이 생성되지 않음"
```bash
# 1Password 항목 이름 확인
op item list

# 정확한 이름으로 다시 시도
op item get "정확한 항목 이름"
```

## 참고 자료

- [1Password CLI Documentation](https://developer.1password.com/docs/cli/)
- [Secret References](https://developer.1password.com/docs/cli/secrets-reference-syntax)
- [Environment Variables](https://developer.1password.com/docs/cli/secrets-environment-variables)
