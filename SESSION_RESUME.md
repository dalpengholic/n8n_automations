# 세션 재개 가이드

**마지막 업데이트**: 2026-01-17
**다음 세션 시작 시 이 문서부터 읽으세요!**

---

## 🎯 현재까지 완료된 작업

### ✅ 완료된 것들

1. **프로젝트 구조 설정**
   - `.claude/` 디렉토리 완전 구성
   - 커스텀 에이전트 2개: `n8n-workflow-helper`, `vocabulary-processor`
   - 커스텀 스킬 2개: `n8n-debug`, `vocabulary-extract`

2. **보안 시스템 구축**
   - 1Password CLI 통합 완료
   - `.env` 파일 생성 시스템 (`scripts/load-secrets.sh`)
   - Git pre-commit hook (`.git-hooks/pre-commit`)
   - `.gitignore` 설정 완료

3. **n8n API 접근 테스트 성공**
   - 환경변수: `N8N_HOST`, `N8N_API_KEY` 설정됨
   - API URL: `https://argon-one.tail66bdb1.ts.net/api/v1`
   - 테스트: `GET /api/v1/workflows` → 200 OK

4. **문서화**
   - `PLAN_1_N8N_AUTOMATION.md`: n8n 워크플로우 구현 플랜
   - `PLAN_2_CLAUDE_DIRECTORY_SETUP.md`: .claude 설정 플랜
   - `GIT_SETUP.md`: Git 초기화 및 보안 가이드
   - `1PASSWORD_SETUP.md`: 1Password 사용 가이드
   - `README.md`: 프로젝트 전체 개요

### ⏸️ 진행 중 / 대기 중

**Plan 1 진행률: 12%** (Phase 1의 1.1만 완료)

아직 해야 할 것:
- Google Cloud Console 설정
- Anthropic API 키 발급
- Google Drive/Sheets 생성
- n8n 워크플로우 구현

---

## 🚀 다음 세션 빠른 시작 가이드

### Step 1: 환경 확인 (5분)

```bash
# 1. 프로젝트 디렉토리로 이동
cd /home/woojae/mywork-space/mywork-2601/0117_n8n_first_try_claude

# 2. 1Password 로그인
eval $(op signin)

# 3. 환경변수 로드
./scripts/load-secrets.sh
source .env

# 4. n8n 접속 테스트
curl -s -H "X-N8N-API-KEY: $N8N_API_KEY" "$N8N_API_URL/workflows"
# 출력: {"data":[],"nextCursor":null} 나오면 정상
```

### Step 2: 현재 상태 확인

```bash
# 현재 플랜 진행 상황 보기
cat PLAN_1_N8N_AUTOMATION.md | grep -A 3 "Phase 1"

# .claude 디렉토리 확인
ls -la .claude/

# 환경변수 확인
echo "N8N_HOST: $N8N_HOST"
echo "API URL: $N8N_API_URL"
```

---

## 📋 다음 작업 체크리스트 (우선순위 순)

### 우선순위 1: Google 설정 (필수)

- [ ] **Google Cloud Console 설정**
  1. https://console.cloud.google.com 접속
  2. 새 프로젝트 생성: "n8n-vocabulary-automation"
  3. Google Drive API 활성화
  4. Google Sheets API 활성화
  5. OAuth 2.0 자격 증명 생성
  6. 생성된 credentials.json 다운로드

- [ ] **1Password에 저장**
  ```bash
  # Google credentials를 1Password에 저장
  op item create \
    --category="Secure Note" \
    --title="Google API Credentials" \
    google_client_id=[클라이언트_ID] \
    google_client_secret=[클라이언트_시크릿]
  ```

- [ ] **n8n에 Google 자격 증명 추가**
  1. n8n 웹 UI 접속: `https://argon-one.tail66bdb1.ts.net`
  2. Credentials 메뉴
  3. "New Credential" → "Google OAuth2 API"
  4. Client ID, Client Secret 입력
  5. OAuth 인증 완료

### 우선순위 2: Anthropic API 키 발급

- [ ] **API 키 생성**
  1. https://console.anthropic.com 접속
  2. API Keys → "Create Key"
  3. 키 복사

- [ ] **1Password에 저장**
  ```bash
  op item create \
    --category=APICredential \
    --title="anthropic_api_key" \
    credential=[복사한_키]
  ```

- [ ] **.env 재생성**
  ```bash
  ./scripts/load-secrets.sh
  source .env
  echo "Anthropic Key: ${ANTHROPIC_API_KEY:0:10}..."
  ```

### 우선순위 3: Google Drive/Sheets 생성

- [ ] **입력 폴더 생성**
  1. Google Drive 웹 접속
  2. 새 폴더: "영어교과서_사진"
  3. URL에서 폴더 ID 복사

- [ ] **출력 시트 생성**
  1. Google Sheets 웹 접속
  2. 새 스프레드시트: "영어-핀란드어 단어장"
  3. 헤더 추가: `Date | English | Finnish | Example | Importance | Source`
  4. URL에서 시트 ID 복사

- [ ] **1Password에 저장**
  ```bash
  op item create \
    --category="Secure Note" \
    --title="n8n Vocabulary Automation Config" \
    google_drive_input_folder=[폴더_ID] \
    google_sheet_id=[시트_ID]
  ```

### 우선순위 4: n8n 워크플로우 구현

- [ ] n8n 웹 UI에서 새 워크플로우 생성
- [ ] Google Drive Trigger 노드 추가
- [ ] 상세 구현은 `PLAN_1_N8N_AUTOMATION.md` 참조

---

## 🔧 자주 사용할 명령어

### 환경 설정
```bash
# 1Password 로그인
eval $(op signin)

# 환경변수 로드
source .env

# 환경변수 확인
env | grep N8N
```

### n8n API 테스트
```bash
# Workflows 목록
curl -H "X-N8N-API-KEY: $N8N_API_KEY" \
  "$N8N_API_URL/workflows"

# 특정 workflow 조회
curl -H "X-N8N-API-KEY: $N8N_API_KEY" \
  "$N8N_API_URL/workflows/[ID]"
```

### Git 작업 (Git 초기화 후)
```bash
# 초기화 (아직 안 했음)
git init

# Pre-commit hook 설치
cp .git-hooks/pre-commit .git/hooks/pre-commit
chmod +x .git/hooks/pre-commit

# 커밋
git add .
git commit -m "Your message"
```

---

## 📁 중요 파일 위치

### 설정 파일
- `.env` - 환경변수 (gitignore됨)
- `.gitignore` - Git 무시 규칙
- `scripts/load-secrets.sh` - 1Password에서 secrets 로드

### 문서
- `PLAN_1_N8N_AUTOMATION.md` - n8n 워크플로우 구현 플랜
- `PLAN_2_CLAUDE_DIRECTORY_SETUP.md` - .claude 설정 완료
- `GIT_SETUP.md` - Git 초기화 가이드
- `1PASSWORD_SETUP.md` - 1Password 사용법

### .claude 디렉토리
- `.claude/CLAUDE.md` - 프로젝트 컨텍스트
- `.claude/agents/n8n-workflow-helper.md` - n8n 전문가
- `.claude/agents/vocabulary-processor.md` - 단어 추출 전문가
- `.claude/skills/n8n-debug/SKILL.md` - n8n 디버깅
- `.claude/skills/vocabulary-extract/SKILL.md` - 단어 추출

---

## 💡 유용한 팁

### Claude에게 물어보기
- "현재 플랜 진행 상황 알려줘" → 이 파일 참조
- "n8n 워크플로우 어떻게 만들지?" → PLAN_1 참조
- "Google API 설정 어떻게 해?" → 위 체크리스트 참조

### 1Password 사용
- 항목명은 정확히 맞춰야 함
- `n8n_automation_api_token`: n8n API 키
- `anthropic_api_key`: Claude API 키
- `n8n Vocabulary Automation Config`: Google 설정

### Git 주의사항
- 커밋 전 항상 `.env`가 staged 안 되었는지 확인
- Pre-commit hook이 자동으로 체크함
- Push 전 `GIT_SETUP.md` 체크리스트 확인

---

## 🎯 최종 목표 상기

**목표**: 교과서 사진을 찍어 구글 드라이브에 올리면, 자동으로 영어-핀란드어 단어장이 구글 시트에 생성됨

**워크플로우**:
```
사진 촬영 → Google Drive 업로드 → n8n 자동 감지
→ Claude Vision 분석 → 단어 추출 → Google Sheets 저장
```

---

## 📞 문제 발생 시

1. **1Password 접속 안 됨**
   ```bash
   op account list
   eval $(op signin)
   ```

2. **환경변수 안 보임**
   ```bash
   ./scripts/load-secrets.sh
   source .env
   ```

3. **n8n API 401 에러**
   - 1Password에서 토큰 재확인
   - `.env` 재생성

4. **Git에 .env가 보임**
   ```bash
   git rm --cached .env
   ```

---

**다음 세션 시작 시**: 이 파일을 먼저 읽고 "Step 1: 환경 확인"부터 시작하세요!

**질문할 것**: "다음 작업 체크리스트에서 어디부터 시작할까요?"
