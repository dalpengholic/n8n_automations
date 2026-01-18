# GitHub CLI Reference

Complete reference for GitHub CLI (`gh`) commands and workflows.

---

## Installation

```bash
# macOS
brew install gh

# Ubuntu/Debian
sudo apt install gh

# Verify installation
gh --version
```

---

## Authentication

### Login

```bash
# Interactive login
gh auth login

# Login with specific preferences
gh auth login --web --git-protocol ssh

# Login with token from stdin
echo $GITHUB_TOKEN | gh auth login --with-token

# Login to GitHub Enterprise
gh auth login --hostname github.enterprise.com
```

### Authentication Status

```bash
# Check login status
gh auth status

# List authenticated accounts
gh auth status --show-token

# Switch accounts
gh auth switch
```

### Logout

```bash
# Logout from GitHub.com
gh auth logout

# Logout from specific hostname
gh auth logout --hostname github.enterprise.com
```

---

## Repository Operations

### Create Repository

```bash
# Create repo (interactive)
gh repo create

# Create public repo
gh repo create REPO_NAME --public

# Create private repo
gh repo create REPO_NAME --private

# Create and clone
gh repo create REPO_NAME --private --clone

# Create from current directory and push
gh repo create REPO_NAME --private --source=. --remote=origin --push

# Create with description and README
gh repo create REPO_NAME --private \
  --description "Repository description" \
  --add-readme
```

### Clone Repository

```bash
# Clone repo
gh repo clone OWNER/REPO

# Clone to specific directory
gh repo clone OWNER/REPO target-dir

# Clone with HTTPS instead of SSH
gh repo clone OWNER/REPO -- --protocol https
```

### List Repositories

```bash
# List your repos
gh repo list

# List organization repos
gh repo list ORG_NAME

# Limit results
gh repo list --limit 50

# Filter by visibility
gh repo list --visibility public
gh repo list --visibility private

# Filter by language
gh repo list --language python

# Include archived repos
gh repo list --archived
```

### View Repository

```bash
# View repo in browser
gh repo view

# View specific repo
gh repo view OWNER/REPO

# View in terminal
gh repo view OWNER/REPO --web=false

# View README
gh repo view OWNER/REPO --readme
```

### Fork Repository

```bash
# Fork repo
gh repo fork OWNER/REPO

# Fork and clone
gh repo fork OWNER/REPO --clone

# Fork to organization
gh repo fork OWNER/REPO --org ORG_NAME
```

### Delete Repository

```bash
# Delete repo (interactive confirmation)
gh repo delete OWNER/REPO

# Delete without confirmation
gh repo delete OWNER/REPO --yes
```

---

## Pull Request Operations

### Create PR

```bash
# Create PR (interactive)
gh pr create

# Create with title and body
gh pr create --title "PR Title" --body "Description"

# Create from heredoc
gh pr create --title "Add feature" --body "$(cat <<'EOF'
## Summary
Added new feature X

## Test plan
- [ ] Unit tests pass
- [ ] Integration tests pass
EOF
)"

# Create draft PR
gh pr create --draft --title "WIP: Feature"

# Create and assign reviewers
gh pr create --title "Fix bug" --reviewer user1,user2

# Set base branch
gh pr create --base develop --title "Feature"

# Fill in from commit messages
gh pr create --fill
```

### List PRs

```bash
# List PRs for current repo
gh pr list

# List all PRs (including closed)
gh pr list --state all

# Filter by author
gh pr list --author USERNAME

# Filter by label
gh pr list --label bug,enhancement

# Limit results
gh pr list --limit 20
```

### View PR

```bash
# View PR in browser
gh pr view 123 --web

# View PR in terminal
gh pr view 123

# View PR diff
gh pr diff 123

# View PR checks
gh pr checks 123
```

### Review PR

```bash
# Start interactive review
gh pr review 123

# Approve PR
gh pr review 123 --approve

# Request changes
gh pr review 123 --request-changes --body "Please fix X"

# Comment on PR
gh pr review 123 --comment --body "Looks good overall"
```

### Merge PR

```bash
# Merge PR (interactive)
gh pr merge 123

# Merge with specific strategy
gh pr merge 123 --merge      # Create merge commit
gh pr merge 123 --squash     # Squash and merge
gh pr merge 123 --rebase     # Rebase and merge

# Auto-merge (merge when checks pass)
gh pr merge 123 --auto --squash

# Delete branch after merge
gh pr merge 123 --delete-branch
```

### Checkout PR

```bash
# Checkout PR locally
gh pr checkout 123

# Checkout by branch name
gh pr checkout feature-branch
```

### Close/Reopen PR

```bash
# Close PR
gh pr close 123

# Reopen PR
gh pr reopen 123
```

### Edit PR

```bash
# Edit PR title
gh pr edit 123 --title "New title"

# Edit PR body
gh pr edit 123 --body "Updated description"

# Add reviewers
gh pr edit 123 --add-reviewer user1,user2

# Add labels
gh pr edit 123 --add-label bug,priority-high

# Add to project
gh pr edit 123 --add-project "Project Name"
```

---

## Issue Operations

### Create Issue

```bash
# Create issue (interactive)
gh issue create

# Create with title and body
gh issue create --title "Bug: X" --body "Description"

# Create and assign
gh issue create --title "Task" --assignee USERNAME

# Create with labels
gh issue create --title "Bug" --label bug,critical
```

### List Issues

```bash
# List open issues
gh issue list

# List all issues
gh issue list --state all

# Filter by author
gh issue list --author USERNAME

# Filter by assignee
gh issue list --assignee USERNAME

# Filter by label
gh issue list --label bug
```

### View Issue

```bash
# View in browser
gh issue view 456 --web

# View in terminal
gh issue view 456

# View comments
gh issue view 456 --comments
```

### Close/Reopen Issue

```bash
# Close issue
gh issue close 456

# Close with comment
gh issue close 456 --comment "Fixed in #123"

# Reopen issue
gh issue reopen 456
```

### Comment on Issue

```bash
# Add comment
gh issue comment 456 --body "Additional info"

# Edit comment
gh issue comment 456 --edit-last
```

---

## Workflow Operations

### List Workflows

```bash
# List workflows
gh workflow list

# List all workflow runs
gh run list

# Filter by workflow
gh run list --workflow "CI"

# Filter by status
gh run list --status failure
```

### View Workflow Run

```bash
# View latest run
gh run view

# View specific run
gh run view 12345

# View logs
gh run view 12345 --log

# View failed jobs
gh run view 12345 --log-failed
```

### Trigger Workflow

```bash
# Trigger workflow
gh workflow run "Workflow Name"

# Trigger with inputs
gh workflow run "Deploy" --field environment=production

# Trigger on specific branch
gh workflow run "CI" --ref develop
```

### Re-run Workflow

```bash
# Re-run workflow
gh run rerun 12345

# Re-run failed jobs only
gh run rerun 12345 --failed
```

### Watch Workflow

```bash
# Watch workflow run
gh run watch 12345

# Watch and show job logs
gh run watch 12345 --exit-status
```

---

## Release Operations

### Create Release

```bash
# Create release (interactive)
gh release create v1.0.0

# Create with notes
gh release create v1.0.0 --notes "Release notes here"

# Create from notes file
gh release create v1.0.0 --notes-file CHANGELOG.md

# Create with assets
gh release create v1.0.0 dist/*.zip

# Create draft release
gh release create v1.0.0 --draft

# Create pre-release
gh release create v1.0.0-beta --prerelease
```

### List Releases

```bash
# List releases
gh release list

# Limit results
gh release list --limit 10
```

### View Release

```bash
# View latest release
gh release view

# View specific release
gh release view v1.0.0

# Open in browser
gh release view v1.0.0 --web
```

### Download Release Assets

```bash
# Download all assets
gh release download v1.0.0

# Download specific asset
gh release download v1.0.0 --pattern "*.zip"

# Download to directory
gh release download v1.0.0 --dir downloads/
```

### Delete Release

```bash
# Delete release
gh release delete v1.0.0

# Delete without confirmation
gh release delete v1.0.0 --yes
```

---

## Gist Operations

### Create Gist

```bash
# Create gist from file
gh gist create file.txt

# Create public gist
gh gist create file.txt --public

# Create with description
gh gist create file.txt --desc "Description here"

# Create from stdin
echo "content" | gh gist create -
```

### List Gists

```bash
# List your gists
gh gist list

# Limit results
gh gist list --limit 20
```

### View Gist

```bash
# View gist
gh gist view GIST_ID

# Open in browser
gh gist view GIST_ID --web
```

---

## API Operations

### Make API Calls

```bash
# GET request
gh api repos/OWNER/REPO

# POST request
gh api repos/OWNER/REPO/issues \
  --field title="Issue title" \
  --field body="Issue body"

# Use jq to format output
gh api repos/OWNER/REPO | jq '.full_name'

# Paginate results
gh api --paginate repos/OWNER/REPO/issues
```

### Common API Endpoints

```bash
# List repo collaborators
gh api repos/OWNER/REPO/collaborators

# Get PR details
gh api repos/OWNER/REPO/pulls/123

# List PR comments
gh api repos/OWNER/REPO/pulls/123/comments

# Get workflow runs
gh api repos/OWNER/REPO/actions/runs
```

---

## Common Workflows

### Complete New Repo Setup

```bash
# From existing directory
cd my-project
git init
git add .
git commit -m "Initial commit"
gh repo create my-repo --private --source=. --remote=origin --push
```

### Create PR from Feature Branch

```bash
# Create branch and make changes
git checkout -b feature-branch
# ... make changes ...
git add .
git commit -m "Add feature"
git push -u origin feature-branch

# Create PR
gh pr create --title "Add feature X" --body "Description" --reviewer teammate
```

### Review and Merge PR

```bash
# List PRs
gh pr list

# Check out PR
gh pr checkout 123

# Test changes
npm test

# Approve and merge
gh pr review 123 --approve
gh pr merge 123 --squash --delete-branch
```

### Check CI Status

```bash
# View recent workflow runs
gh run list --limit 5

# Watch current workflow
gh run watch

# View failed logs
gh run view --log-failed
```

---

## Configuration

### View Config

```bash
# Show all config
gh config list

# Get specific config value
gh config get git_protocol
```

### Set Config

```bash
# Set preferred editor
gh config set editor vim

# Set git protocol
gh config set git_protocol ssh

# Set default browser
gh config set browser firefox
```

---

## Aliases

### Create Aliases

```bash
# Create alias
gh alias set co "pr checkout"
gh alias set pv "pr view"

# Use alias
gh co 123  # Same as: gh pr checkout 123
```

### List Aliases

```bash
# List all aliases
gh alias list
```

---

## Tips & Best Practices

### Efficiency
- Use `gh pr create --fill` to auto-fill from commits
- Use `gh pr checkout` to quickly test PRs
- Use `gh run watch` to monitor CI in real-time
- Create aliases for frequently used commands

### CI/CD Integration
- Use `gh auth login --with-token` in scripts
- Use `GITHUB_TOKEN` environment variable in actions
- Use `gh api` for custom automation

### Security
- Use fine-grained PATs instead of classic tokens
- Set minimal scopes required for your use case
- Rotate tokens regularly
- Use `gh secret` commands to manage repo secrets

---

## Troubleshooting

### Authentication Issues

```bash
# Check auth status
gh auth status

# Refresh authentication
gh auth logout
gh auth login

# Check token scopes
gh auth status --show-token
```

### SSH vs HTTPS

```bash
# Check current protocol
gh config get git_protocol

# Switch to SSH
gh config set git_protocol ssh

# Switch to HTTPS
gh config set git_protocol https
```

---

## Related Resources

- [Official gh CLI Docs](https://cli.github.com/manual/)
- [gh CLI on GitHub](https://github.com/cli/cli)
- [GitHub REST API](https://docs.github.com/en/rest)
