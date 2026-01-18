# Git 설정 가이드

이 문서는 프로젝트를 Git으로 관리하기 전 필수 보안 설정을 안내합니다.

## 사전 준비 (Git 초기화 전)

### 1. .gitignore 확인
✅ 이미 생성되어 있습니다: `.gitignore`

주요 무시 패턴:
- `.env`, `.env.local` - 환경변수 파일
- `*-credentials.json` - 인증 정보
- `.claude/settings.local.json` - 로컬 설정

### 2. Pre-commit Hook 설치 준비
✅ 이미 생성되어 있습니다: `.git-hooks/pre-commit`

이 hook은 다음을 자동으로 체크합니다:
- `.env` 파일 커밋 방지
- API 키, 토큰 등 secrets 탐지
- credentials 파일 커밋 방지
- .gitignore 적용 확인

## Git 초기화 및 설정

### Step 1: Git 저장소 초기화

```bash
git init
```

### Step 2: Pre-commit Hook 설치

```bash
# Hook 스크립트 복사
cp .git-hooks/pre-commit .git/hooks/pre-commit

# 실행 권한 부여
chmod +x .git/hooks/pre-commit

# 테스트
.git/hooks/pre-commit
```

### Step 3: 초기 커밋 생성

```bash
# 현재 상태 확인
git status

# .env 파일이 목록에 없는지 확인!
# 만약 보인다면 .gitignore가 제대로 작동하지 않는 것

# 모든 파일 staging
git add .

# Pre-commit hook이 자동 실행됨
git commit -m "Initial commit: n8n vocabulary automation project

- Project setup with .claude directory
- 1Password integration for secrets management
- Security configurations and git hooks
- Documentation and setup guides

Co-Authored-By: Claude Sonnet 4.5 <noreply@anthropic.com>"
```

### Step 4: GitHub 원격 저장소 연결 (선택사항)

```bash
# GitHub에서 새 저장소 생성 후

# 원격 저장소 추가
git remote add origin https://github.com/[username]/[repo-name].git

# 첫 푸시 전 마지막 확인
git log --patch | grep -iE "(api[_-]?key|password|token|secret)" || echo "✅ No secrets found"

# 첫 푸시
git push -u origin main
```

## 보안 체크리스트

### 매 커밋 전 (자동 실행됨)
- [ ] Pre-commit hook이 실행되어 검사 통과
- [ ] .env 파일이 staged files에 없음
- [ ] Secrets가 코드에 포함되지 않음

### 첫 푸시 전 (수동 확인)
```bash
# 1. .env 파일 확인
ls -la .env
# 파일이 존재하지만 git status에는 안 보여야 함

# 2. Git 추적 파일 확인
git ls-files | grep -E "\.env$|credential|secret"
# 아무것도 출력되지 않아야 정상

# 3. 전체 히스토리 스캔
git log --all --full-history --source --pretty=format: --name-only | sort -u | grep -iE "(\.env|secret|credential)"
# 아무것도 출력되지 않아야 정상

# 4. 최종 확인
echo "✅ Safe to push if all checks above passed"
```

### 푸시 후 (GitHub에서 확인)
- [ ] GitHub 저장소에 .env 파일이 없는지 확인
- [ ] README에 실제 API 키나 토큰이 없는지 확인
- [ ] Settings → Secrets에 민감 정보 추가 (CI/CD 사용 시)

## 문제 해결

### ".env 파일이 git status에 보여요!"

```bash
# .gitignore 확인
cat .gitignore | grep "\.env"

# Git 캐시에서 제거
git rm --cached .env

# 다시 확인
git status
```

### "이미 .env를 커밋해버렸어요!"

**즉시 조치:**
```bash
# 마지막 커밋 취소 (아직 푸시 안 했다면)
git reset HEAD~1

# .env 제거
git rm --cached .env

# 다시 커밋
git commit -m "Remove .env file from tracking"
```

**이미 푸시했다면:**
1. GitHub에서 해당 저장소 삭제
2. 1Password에서 모든 API 키/토큰 재생성
3. 새 저장소로 다시 시작

### "Pre-commit hook이 실행 안 돼요!"

```bash
# Hook 파일 존재 확인
ls -la .git/hooks/pre-commit

# 실행 권한 확인
chmod +x .git/hooks/pre-commit

# 수동 테스트
.git/hooks/pre-commit
```

## Git 설정 권장사항

### Global Config

```bash
# 사용자 정보 설정
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"

# 기본 브랜치명
git config --global init.defaultBranch main

# 자동 CRLF 변환 (Windows)
git config --global core.autocrlf true
```

### .gitattributes (선택사항)

프로젝트 루트에 `.gitattributes` 생성:
```
# Auto detect text files and perform LF normalization
* text=auto

# Shell scripts should use LF
*.sh text eol=lf
```

## 참고 자료

- [GitHub Secrets 관리](https://docs.github.com/en/actions/security-guides/encrypted-secrets)
- [Git Hooks 문서](https://git-scm.com/book/en/v2/Customizing-Git-Git-Hooks)
- [.gitignore 템플릿](https://github.com/github/gitignore)

---

**중요**: Git으로 관리를 시작하기 전에 이 문서의 모든 단계를 완료하세요!
