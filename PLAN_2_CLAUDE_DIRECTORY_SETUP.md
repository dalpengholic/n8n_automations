# Plan 2: .claude 디렉토리 지속적 업데이트 시스템

## 목표
이 프로젝트를 위한 .claude 디렉토리를 구성하고, Claude가 작업 중 필요시 자동으로 개선/업데이트할 수 있는 구조 만들기

---

## .claude 디렉토리 구조

```
.claude/
├── settings.json          # 프로젝트 설정
├── settings.local.json    # 로컬 설정 (gitignore)
├── CLAUDE.md              # 프로젝트 컨텍스트 및 지침
├── agents/                # 커스텀 서브에이전트
│   ├── n8n-workflow-helper.md
│   └── vocabulary-processor.md
├── skills/                # 커스텀 스킬
│   ├── n8n-debug/
│   │   └── SKILL.md
│   └── vocabulary-extract/
│       └── SKILL.md
└── output-styles/         # 출력 스타일 (선택)
    └── korean-friendly.md
```

---

## Phase 1: 기본 구조 생성

### 1.1 CLAUDE.md (프로젝트 컨텍스트)
```markdown
# n8n English-Finnish Vocabulary Automation Project

## 프로젝트 개요
- 목적: 영어 교과서 이미지 → 영어-핀란드어 단어쌍 스프레드시트 자동화
- 플랫폼: n8n (라즈베리파이), Google Drive, Google Sheets
- AI: Claude Vision API

## 환경 정보
- n8n URL: [Tailscale MagicDNS 주소]
- Google Drive 입력 폴더: [폴더 ID]
- Google Sheets 출력: [시트 ID]

## 주요 파일
- PLAN_1_N8N_AUTOMATION.md: n8n 워크플로우 구현 플랜
- PLAN_2_CLAUDE_DIRECTORY_SETUP.md: 이 설정 문서

## 작업 시 주의사항
- n8n 워크플로우 수정 시 백업 먼저 수행
- API 키는 .env 또는 n8n credentials에만 저장
- 테스트는 소량 데이터로 먼저 진행

## 자주 사용하는 명령
- n8n 접속: `http://[hostname]:5678`
- 워크플로우 export: n8n UI에서 Download

## 업데이트 기록
- [날짜]: 초기 설정
```

### 1.2 settings.json
```json
{
  "permissions": {
    "allow": [
      "Bash(curl:*)",
      "Bash(ssh:*)",
      "Read",
      "Write",
      "Edit"
    ]
  }
}
```

---

## Phase 2: 커스텀 에이전트 생성

### 2.1 n8n-workflow-helper 에이전트
```markdown
---
name: n8n-workflow-helper
description: n8n 워크플로우 디버깅 및 최적화 전문가. n8n 관련 질문이나 문제 해결 시 사용.
tools: Read, Grep, Glob, Bash, WebFetch
model: sonnet
---

You are an n8n workflow specialist.

## 역할
- n8n 워크플로우 설계 및 구현 지원
- 노드 설정 문제 해결
- API 연동 디버깅
- 성능 최적화 제안

## n8n 관련 지식
- Google Drive 노드: 파일 트리거, 다운로드, 업로드
- Google Sheets 노드: 읽기, 쓰기, 업데이트
- HTTP Request 노드: Claude API 호출
- Function 노드: JavaScript 데이터 처리

## 문제 해결 순서
1. 에러 메시지 분석
2. 노드 설정 확인
3. 데이터 흐름 추적
4. 해결책 제안
```

### 2.2 vocabulary-processor 에이전트
```markdown
---
name: vocabulary-processor
description: 영어-핀란드어 단어 추출 및 처리 전문가. 이미지에서 단어 추출 프롬프트 개선 시 사용.
tools: Read, Edit, Write
model: haiku
---

You are a vocabulary extraction specialist for English-Finnish pairs.

## 역할
- Claude Vision 프롬프트 최적화
- 추출 결과 품질 검증
- 핀란드어 번역 정확도 확인

## 출력 형식
항상 다음 JSON 형식 유지:
{
  "items": [
    {
      "english": "word",
      "finnish": "sana",
      "example": "example sentence",
      "importance": "high/medium/low"
    }
  ]
}
```

---

## Phase 3: 커스텀 스킬 생성

### 3.1 n8n-debug 스킬
```markdown
---
name: n8n-debug
description: n8n 워크플로우 디버깅. n8n 에러나 문제 발생 시 사용.
allowed-tools: Read, Bash, WebFetch
---

# n8n Workflow Debugging

## 디버깅 체크리스트

### 1. 연결 문제
- n8n 서버 상태 확인: `curl -I http://[hostname]:5678`
- Tailscale 연결 확인: `tailscale status`

### 2. Credential 문제
- Google OAuth 토큰 만료 여부
- API 키 유효성

### 3. 노드 에러
- 입력 데이터 형식 확인
- 출력 데이터 검증

### 4. 흔한 문제 해결
- "Invalid JSON": Function 노드에서 JSON.parse 확인
- "Rate limit": API 호출 간격 조절
- "File not found": 파일 경로 및 권한 확인
```

### 3.2 vocabulary-extract 스킬
```markdown
---
name: vocabulary-extract
description: 이미지에서 영어-핀란드어 단어쌍 추출. 교과서 이미지 분석 시 사용.
allowed-tools: Read, Write
---

# Vocabulary Extraction from Images

## Claude Vision 프롬프트 템플릿

### 기본 프롬프트
```
Analyze this English textbook page image.
Extract all vocabulary words and their Finnish translations.

Output format (JSON):
{
  "page_info": {
    "chapter": "chapter name if visible",
    "topic": "topic if identifiable"
  },
  "items": [
    {
      "english": "English word or phrase",
      "finnish": "Finnish translation",
      "part_of_speech": "noun/verb/adjective/etc",
      "example": "example sentence if available",
      "importance": "high/medium/low based on emphasis in textbook"
    }
  ]
}

Guidelines:
- Include ALL visible vocabulary
- For Finnish, use proper declensions
- Mark words that appear highlighted or bolded as "high" importance
- Include compound words and phrasal verbs
```

## 품질 체크
- [ ] 모든 단어 추출됨
- [ ] 핀란드어 철자 정확
- [ ] 품사 정보 포함
- [ ] 중요도 적절히 분류
```

---

## Phase 4: 자동 업데이트 메커니즘

### 4.1 CLAUDE.md 자동 업데이트 규칙

Claude가 다음 상황에서 CLAUDE.md를 업데이트해야 함:

1. **새로운 환경 정보 발견 시**
   - n8n URL 확정
   - 폴더/시트 ID 확정
   - API 설정 완료

2. **문제 해결 후**
   - 해결된 이슈와 해결책 기록
   - "작업 시 주의사항"에 추가

3. **워크플로우 변경 시**
   - 주요 변경사항 기록
   - "업데이트 기록"에 추가

### 4.2 스킬/에이전트 개선 트리거

1. **반복되는 질문 패턴 발견 시**
   - 새 스킬 생성 또는 기존 스킬 보강

2. **프롬프트 최적화 필요 시**
   - vocabulary-extract 스킬의 프롬프트 업데이트

3. **새로운 도구/노드 사용 시**
   - n8n-workflow-helper에 지식 추가

---

## Phase 5: 구현 순서

### Step 1: 기본 구조 생성
```bash
mkdir -p .claude/agents
mkdir -p .claude/skills/n8n-debug
mkdir -p .claude/skills/vocabulary-extract
```

### Step 2: 핵심 파일 생성
1. CLAUDE.md
2. settings.json
3. agents/n8n-workflow-helper.md
4. agents/vocabulary-processor.md

### Step 3: 스킬 파일 생성
1. skills/n8n-debug/SKILL.md
2. skills/vocabulary-extract/SKILL.md

### Step 4: 테스트
1. `/agents` 명령으로 에이전트 확인
2. 스킬 트리거 테스트

---

## 지속적 개선 가이드라인

### Claude에게 주는 지침 (CLAUDE.md에 포함)

```markdown
## 자기 개선 지침

이 프로젝트 작업 중 다음 상황이 발생하면 .claude 디렉토리를 업데이트하세요:

1. **CLAUDE.md 업데이트**
   - 새로운 환경 정보 확정 시
   - 중요한 문제 해결 후
   - 워크플로우 구조 변경 시

2. **스킬 업데이트**
   - 프롬프트 개선이 필요할 때
   - 새로운 디버깅 패턴 발견 시

3. **에이전트 업데이트**
   - 새로운 전문 지식 필요 시
   - 기존 에이전트 역할 확장 시

업데이트 시 항상 "업데이트 기록" 섹션에 날짜와 변경 내용을 기록하세요.
```

---

## 예상 결과

이 구조가 완성되면:
- Claude가 프로젝트 컨텍스트를 자동으로 이해
- n8n 관련 질문 시 전문 에이전트 활용
- 반복 작업은 스킬로 자동화
- 작업 중 발견한 개선점을 자동 기록
