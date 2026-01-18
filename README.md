# n8n English-Finnish Vocabulary Automation

자동화 워크플로우로 영어 교과서 이미지를 영어-핀란드어 단어쌍 구글 스프레드시트로 변환하는 프로젝트

> **🚀 다음 세션 시작 시**: [`SESSION_RESUME.md`](SESSION_RESUME.md) 파일을 먼저 읽으세요!

## 프로젝트 개요

아들의 영어 시험 준비를 돕기 위한 자동화 시스템:
1. 교과서 사진을 구글 드라이브 특정 폴더에 업로드
2. n8n이 자동으로 이미지를 감지
3. Claude Vision API로 영어-핀란드어 단어 추출
4. 구글 스프레드시트에 자동 저장

## 환경

- **n8n 서버**: 라즈베리파이 (Tailscale + MagicDNS)
- **Google Drive**: 이미지 입력 폴더
- **Google Sheets**: 단어장 출력
- **Claude Vision API**: 이미지 분석 및 번역

## 프로젝트 구조

```
.
├── README.md                          # 프로젝트 개요
├── SESSION_RESUME.md                  # ⭐ 다음 세션 시작 가이드
├── PLAN_1_N8N_AUTOMATION.md           # n8n 워크플로우 구현 플랜
├── PLAN_2_CLAUDE_DIRECTORY_SETUP.md   # .claude 설정 완료
├── GIT_SETUP.md                       # Git 초기화 및 보안 가이드
├── 1PASSWORD_SETUP.md                 # 1Password 사용 가이드
├── SETUP_SECRETS.md                   # Secrets 관리 상세 가이드
├── .env.example                       # 환경변수 템플릿
├── .gitignore                         # Git 보안 설정
├── scripts/
│   └── load-secrets.sh                # 1Password → .env 생성
├── .git-hooks/
│   └── pre-commit                     # Git 보안 체크
└── .claude/                           # Claude Code 설정
    ├── CLAUDE.md                      # 프로젝트 컨텍스트
    ├── settings.json                  # 권한 설정
    ├── agents/                        # 커스텀 에이전트
    │   ├── n8n-workflow-helper.md     # n8n 전문가
    │   └── vocabulary-processor.md    # 단어 추출 전문가
    └── skills/                        # 재사용 가능한 스킬
        ├── n8n-debug/                 # n8n 디버깅
        └── vocabulary-extract/        # 단어 추출
```

## 구현 현황

### ✅ 완료된 작업

1. **플랜 문서 작성**
   - Plan 1: n8n 워크플로우 상세 설계
   - Plan 2: .claude 디렉토리 구조 및 자동 업데이트 시스템

2. **.claude 디렉토리 구축**
   - CLAUDE.md: 프로젝트 컨텍스트 및 자기 개선 지침
   - settings.json: 권한 설정
   - 2개 커스텀 에이전트 (n8n-workflow-helper, vocabulary-processor)
   - 2개 재사용 스킬 (n8n-debug, vocabulary-extract)

### 🚧 다음 단계

1. **환경 정보 확정**
   - [ ] n8n URL 확인 및 기록
   - [ ] Google Drive 입력 폴더 ID 확정
   - [ ] Google Sheets 출력 시트 ID 확정
   - [ ] Anthropic API 키 준비

2. **Google API 설정**
   - [ ] Google Cloud Console 프로젝트 생성
   - [ ] Google Drive API 활성화
   - [ ] Google Sheets API 활성화
   - [ ] OAuth 2.0 자격 증명 생성

3. **n8n 워크플로우 구현**
   - [ ] Google Drive Trigger 노드 설정
   - [ ] 이미지 다운로드 및 Base64 변환
   - [ ] Claude Vision API 호출 설정
   - [ ] 응답 파싱 Function 노드
   - [ ] Google Sheets Append 노드

4. **테스트 및 검증**
   - [ ] 단일 이미지 테스트
   - [ ] 단어 추출 정확도 확인
   - [ ] 핀란드어 번역 품질 검증
   - [ ] 에러 핸들링 테스트

## 사용 방법

### 워크플로우가 완성되면:

1. 교과서 페이지 사진 촬영
2. Google Drive의 지정된 폴더에 업로드
3. 자동으로 처리됨 (1-2분 소요 예상)
4. Google Sheets에서 결과 확인

### 예상 출력 형식

| Date | English | Finnish (Suomi) | Example | Importance | Source |
|------|---------|-----------------|---------|------------|--------|
| 2026-01-17 | vocabulary | sanasto | Learn new vocabulary | high | page1.jpg |
| 2026-01-17 | grammar | kielioppi | English grammar rules | high | page1.jpg |

## Claude Code 활용

이 프로젝트는 Claude Code의 고급 기능을 활용합니다:

### 커스텀 에이전트
- **n8n-workflow-helper**: n8n 관련 질문이나 디버깅 시 자동 활성화
- **vocabulary-processor**: 단어 추출 프롬프트 최적화 시 사용

### 재사용 스킬
- **n8n-debug**: n8n 워크플로우 에러 디버깅 가이드
- **vocabulary-extract**: 이미지에서 단어 추출 프롬프트 템플릿

### 사용 예시

```
"n8n 워크플로우에서 Google Sheets 연결이 안 돼요"
→ n8n-workflow-helper 에이전트가 자동으로 활성화되어 디버깅 도움

"단어 추출 프롬프트를 개선하고 싶어요"
→ vocabulary-processor 에이전트가 프롬프트 최적화 지원
```

## 추후 확장 계획

1. **음성 지원**: 영어/핀란드어 발음 TTS
2. **복습 시스템**: 주기적 복습 알림
3. **퀴즈 생성**: 자동 퀴즈 워크플로우
4. **진행률 대시보드**: 학습 현황 추적

## 참고 문서

- [PLAN_1_N8N_AUTOMATION.md](PLAN_1_N8N_AUTOMATION.md) - n8n 워크플로우 상세 구현 플랜
- [PLAN_2_CLAUDE_DIRECTORY_SETUP.md](PLAN_2_CLAUDE_DIRECTORY_SETUP.md) - .claude 설정 및 업데이트 가이드
- [.claude/CLAUDE.md](.claude/CLAUDE.md) - 프로젝트 컨텍스트 및 작업 지침
- [n8n Documentation](https://docs.n8n.io)
- [Claude API Vision Guide](https://docs.anthropic.com/claude/docs/vision)

## 라이선스

개인 프로젝트 - 교육 목적

---

**시작일**: 2026-01-17
**상태**: 설계 완료, 구현 대기 중
