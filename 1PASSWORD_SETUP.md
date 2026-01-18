# 1Password에 저장할 정보 목록

이 문서는 `scripts/load-secrets.sh`가 .env 파일을 생성하기 위해 1Password에서 필요한 정보를 설명합니다.

## 필요한 1Password 항목

### 1. n8n API Token (API Credential)

**항목 이름**: `n8n_automation_api_token` ✅ 이미 저장됨
**카테고리**: API Credential

| 필드명 | 값 | 설명 |
|--------|-----|------|
| credentials | `n8n_xxxxx...` | n8n GUI에서 생성한 API Key |
| hostname | `argon-one.tail66bdb1.ts.net` | n8n 서버의 MagicDNS 주소 |
| expires | (날짜) | 토큰 만료일 (optional) |

**✅ 이미 저장 완료!**

참고: 만약 hostname이 비어있다면 1Password GUI에서 추가:
1. 1Password에서 "n8n_automation_api_token" 항목 열기
2. Edit 클릭
3. Add Field → Text → Label: `hostname`, Value: `argon-one.tail66bdb1.ts.net`
4. Save

---

### 2. Anthropic API Key (API Credential) - Optional

**항목 이름**: `anthropic_api_key` (권장) 또는 `Anthropic API Key`
**카테고리**: API Credential

| 필드명 | 값 | 설명 |
|--------|-----|------|
| credentials | `sk-ant-...` | Anthropic Console에서 생성한 API Key |

**생성 방법**:
1. https://console.anthropic.com/ 접속
2. API Keys 메뉴
3. "Create Key" 클릭
4. 생성된 키를 1Password에 저장

**1Password GUI로 저장** (권장):
1. 1Password → New Item → API Credential
2. Title: `anthropic_api_key`
3. Add Field → Password → Label: `credentials`, Value: [복사한 키]
4. Save

**1Password CLI로 저장**:
```bash
op item create \
  --category=APICredential \
  --title="anthropic_api_key" \
  --vault="Private" \
  credentials=[복사한-anthropic-api-key]
```

---

### 3. Google Drive & Sheets Config (Secure Note) - Optional

**항목 이름**: `n8n Vocabulary Automation Config`
**카테고리**: Secure Note

| 필드명 | 값 예시 | 설명 |
|--------|---------|------|
| `google_drive_input_folder` | `1a2b3c4d5e...` | 교과서 이미지 업로드 폴더 ID |
| `google_sheet_id` | `1xyz...` | 결과를 저장할 Google Sheet ID |

**각 값 확인 방법**:

#### google_drive_input_folder
1. Google Drive 웹에서 폴더 생성 (예: "영어교과서_사진")
2. 폴더 열기
3. URL에서 폴더 ID 복사
   ```
   URL: https://drive.google.com/drive/folders/1a2b3c4d5e6f7g8h9i
   폴더 ID: 1a2b3c4d5e6f7g8h9i
   ```

#### google_sheet_id
1. Google Sheets에서 새 스프레드시트 생성 (예: "영어-핀란드어 단어장")
2. URL에서 Sheet ID 복사
   ```
   URL: https://docs.google.com/spreadsheets/d/1xyz123abc456def789/edit
   시트 ID: 1xyz123abc456def789
   ```

**1Password GUI로 저장** (권장):
1. 1Password → New Item → Secure Note
2. Title: `n8n Vocabulary Automation Config`
3. 필드 추가:
   - Add Field → Text → Label: `google_drive_input_folder`, Value: `[폴더 ID]`
   - Add Field → Text → Label: `google_sheet_id`, Value: `[시트 ID]`
4. Save

**1Password CLI로 저장**:
```bash
op item create \
  --category="Secure Note" \
  --title="n8n Vocabulary Automation Config" \
  --vault="Private" \
  google_drive_input_folder=[복사한-폴더-ID] \
  google_sheet_id=[복사한-시트-ID]
```

---

## 전체 체크리스트

설정 전:
- [x] n8n 서버 접속 가능 확인
- [ ] 1Password CLI 설치 (`op --version`)
- [ ] 1Password 로그인 (`eval $(op signin)`)

1Password에 저장할 항목:
- [x] `n8n_automation_api_token` ✅ 이미 저장됨
  - [x] credentials 필드
  - [ ] hostname 필드 (있으면 좋음)
- [ ] `anthropic_api_key` (나중에 필요시)
- [ ] `n8n Vocabulary Automation Config` (나중에 필요시)
  - [ ] google_drive_input_folder
  - [ ] google_sheet_id

설정 후:
- [ ] `chmod +x scripts/load-secrets.sh` 실행
- [ ] `./scripts/load-secrets.sh` 실행
- [ ] `.env` 파일 생성 확인
- [ ] `source .env` 실행
- [ ] 연결 테스트

---

## 빠른 시작 가이드

### Step 1: n8n API Token 확인
✅ 이미 `n8n_automation_api_token`으로 저장되어 있습니다!

**hostname 필드 추가 (권장)**:
1. 1Password에서 "n8n_automation_api_token" 열기
2. Edit 클릭
3. Add Field → Text
   - Label: `hostname`
   - Value: `argon-one.tail66bdb1.ts.net`
4. Save

### Step 2: Anthropic API Key 저장 (나중에)
나중에 Claude Vision API 사용 시 필요합니다.

### Step 3: Google Drive/Sheets 정보 저장 (나중에)
워크플로우 구현 시 필요합니다.

### Step 4: .env 파일 생성
```bash
chmod +x scripts/load-secrets.sh
./scripts/load-secrets.sh
```

### Step 5: 테스트
```bash
source .env
curl -H "X-N8N-API-KEY: $N8N_API_KEY" $N8N_API_URL/workflows
```

---

## 참고: 필드명은 정확히 맞춰야 합니다

`load-secrets.sh` 스크립트는 다음 정확한 항목명과 필드명을 찾습니다:

| 1Password 항목 | 필드명 | 환경변수 | 상태 |
|----------------|--------|----------|------|
| n8n_automation_api_token | `credentials` | N8N_API_KEY | ✅ 저장됨 |
| n8n_automation_api_token | `hostname` | N8N_HOST | 확인 필요 |
| anthropic_api_key | `credentials` | ANTHROPIC_API_KEY | Optional |
| n8n Vocabulary Automation Config | `google_drive_input_folder` | GOOGLE_DRIVE_INPUT_FOLDER_ID | Optional |
| n8n Vocabulary Automation Config | `google_sheet_id` | GOOGLE_SHEET_ID | Optional |

**중요**: 항목명과 필드명이 정확히 일치해야 스크립트가 값을 찾을 수 있습니다!
