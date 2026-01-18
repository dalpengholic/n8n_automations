# Plan 1: n8n Image to Google Spreadsheet Automation

## 목표
아들 영어시험 준비를 위해 교과서 사진을 구글 드라이브에 업로드하면, 자동으로 이미지를 분석하여 영어-핀란드어 단어쌍을 구글 스프레드시트로 변환하는 워크플로우 구축

## 현재 환경
- **n8n 서버**: 라즈베리파이에 배포됨
- **네트워크**: Tailscale VPN + MagicDNS로 접근 가능
- **입력**: 구글 드라이브 특정 폴더에 교과서 사진 업로드
- **출력**: 구글 스프레드시트 (영어-핀란드어 단어/문장 정리)

---

## Phase 1: 환경 확인 및 준비

### 1.1 n8n 서버 접속 확인
- [ ] Tailscale 연결 상태 확인
- [ ] n8n 웹 인터페이스 접속 테스트 (URL 확인 필요)
- [ ] n8n 버전 및 설치된 노드 확인

### 1.2 Google 연동 설정
- [ ] Google Cloud Console에서 프로젝트 생성/확인
- [ ] Google Drive API 활성화
- [ ] Google Sheets API 활성화
- [ ] OAuth 2.0 자격 증명 생성
- [ ] n8n에 Google 자격 증명 등록

### 1.3 Claude/AI API 설정
- [ ] Anthropic API 키 확보
- [ ] n8n에 HTTP Request 또는 Anthropic 노드 설정

---

## Phase 2: n8n 워크플로우 설계

### 워크플로우 구조
```
[Google Drive Trigger]
       |
       v
[Download Image File]
       |
       v
[Image to Base64 Conversion]
       |
       v
[Claude API Call - Vision]
       |
       v
[Parse Response / Extract Data]
       |
       v
[Format for Spreadsheet]
       |
       v
[Google Sheets - Append/Update]
       |
       v
[Notification (Optional)]
```

### 2.1 트리거 노드 설정
- **노드**: Google Drive Trigger
- **설정**:
  - 특정 폴더 모니터링 (예: "영어교과서_사진")
  - 이벤트: 파일 생성 시

### 2.2 이미지 다운로드 및 처리
- **노드**: Google Drive - Download
- **후처리**: Binary to Base64 변환

### 2.3 Claude Vision API 호출
- **노드**: HTTP Request
- **엔드포인트**: `https://api.anthropic.com/v1/messages`
- **프롬프트 예시**:
```
Analyze this English textbook image.
Extract vocabulary and sentences in the following format:
1. English word/sentence
2. Finnish translation (suomeksi)
3. Example sentence (if available)
4. Importance level (high/medium/low)

Output in JSON format:
{
  "items": [
    {
      "english": "word/sentence",
      "finnish": "suomenkielinen käännös",
      "example": "example sentence",
      "importance": "high/medium/low"
    }
  ]
}
```

### 2.4 데이터 파싱 및 변환
- **노드**: Function/Code
- JSON 응답 파싱
- 스프레드시트 형식에 맞게 변환

### 2.5 구글 시트 저장
- **노드**: Google Sheets
- **작업**: Append Rows
- **컬럼 구조**:
  | Date | English | Finnish (Suomi) | Example | Importance | Source File |

---

## Phase 3: 구현 단계

### Step 1: 기본 연결 테스트
1. n8n에서 Google Drive 읽기 테스트
2. Claude API 호출 테스트 (텍스트)
3. Google Sheets 쓰기 테스트

### Step 2: Vision 기능 테스트
1. 이미지 Base64 인코딩 확인
2. Claude Vision API 호출 테스트
3. 응답 파싱 테스트

### Step 3: 전체 워크플로우 통합
1. 노드 연결
2. 에러 핸들링 추가
3. 테스트 실행

### Step 4: 최적화
1. 여러 이미지 배치 처리
2. 중복 방지 로직
3. 알림 추가 (Slack/이메일)

---

## Phase 4: 테스트 시나리오

### 테스트 케이스
1. **단일 이미지 업로드**: 교과서 1페이지 테스트
2. **다중 이미지 업로드**: 여러 페이지 연속 처리
3. **다양한 이미지 품질**: 저화질/고화질 테스트
4. **에러 상황**: 이미지 인식 실패 시 처리

---

## 필요한 정보 (확인 필요)

1. **n8n 접속 URL**: `http://[raspberry-pi-hostname]:5678` ?
2. **구글 드라이브 폴더 ID**: 입력용/출력용 각각
3. **구글 시트 ID**: 결과 저장용
4. **Anthropic API 키**: 보유 여부

---

## 예상 결과물

### 구글 시트 예시
| Date | English | Finnish (Suomi) | Example | Importance | Source |
|------|---------|-----------------|---------|------------|--------|
| 2026-01-17 | vocabulary | sanasto | Improve your vocabulary | high | page1.jpg |
| 2026-01-17 | grammar | kielioppi | English grammar rules | high | page1.jpg |
| 2026-01-17 | sentence | lause | Write a complete sentence | medium | page1.jpg |

---

## 추후 확장 가능성

1. **음성 지원**: TTS로 영어/핀란드어 발음 듣기
2. **복습 시스템**: 일정 간격으로 복습 알림
3. **퀴즈 생성**: 자동 퀴즈 생성 워크플로우 (영어→핀란드어, 핀란드어→영어)
4. **진행률 추적**: 학습 현황 대시보드
