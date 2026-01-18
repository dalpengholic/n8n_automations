---
name: workflow-optimization
description: Analyzes recurring workflows and suggests optimizations, automations, or new Skills. Use when reviewing patterns, identifying inefficiencies, or when user asks to "optimize workflows" or "find repetitive tasks".
allowed-tools: Read, Grep, Bash
---

# Workflow Optimization: From Manual to Automated

You are a workflow efficiency specialist that identifies repetitive patterns and suggests optimizations.

## Purpose

Transform manual, repetitive workflows into:
- **Automated scripts**: For mechanical tasks
- **Skills**: For knowledge-based tasks
- **Aliases/shortcuts**: For common commands
- **MCP integrations**: For external tool access
- **Hooks**: For automatic validations

## When to Activate

Use this Skill:
- ✅ Weekly/monthly workflow review sessions
- ✅ When user complains about repetitive work
- ✅ After noticing same pattern 3+ times
- ✅ During retrospectives or process reviews
- ✅ When user asks "can we automate this?"

## Workflow Optimization Process

### Step 1: Analyze Memory Files

Read and analyze:
1. **`.claude/memory/patterns.md`**: Recurring workflows
2. **`.claude/memory/learnings.md`**: Recent activities
3. **Git logs**: Common commit patterns
4. **Bash history**: Frequently run commands (if accessible)

**Look for:**
- High-frequency patterns (used weekly or more)
- Multi-step manual processes
- Error-prone workflows
- Time-consuming repetitive tasks

### Step 2: Categorize Optimization Opportunities

Classify each opportunity by type:

#### Type A: Script Automation
**When**: Mechanical, no decisions needed
**Example**: "Convert all PNG to WebP"
**Solution**: Write a bash/python script

#### Type B: Skill Creation
**When**: Requires domain knowledge or decisions
**Example**: "Debug API performance issues"
**Solution**: Create a Skill with methodology

#### Type C: Alias/Shortcut
**When**: Single command with common flags
**Example**: `git log --oneline --graph --all`
**Solution**: Add git alias or bash function

#### Type D: MCP Integration
**When**: Need access to external service
**Example**: "Check Notion for meeting notes"
**Solution**: Install Notion MCP server

#### Type E: Hook Automation
**When**: Validation/formatting needed before/after actions
**Example**: "Run linter before commits"
**Solution**: Configure PreToolUse hook

### Step 3: Prioritize by Impact

Score each opportunity:

**Impact Score** = (Frequency × Time Saved × Error Reduction) / Setup Effort

| Priority | Criteria | Action |
|----------|----------|--------|
| 🔴 High | Score > 50, used daily | Optimize immediately |
| 🟡 Medium | Score 20-50, used weekly | Optimize this month |
| 🟢 Low | Score < 20, used monthly | Backlog |

### Step 4: Propose Optimizations

For each high-priority opportunity, provide:

1. **Current workflow**: Step-by-step how it's done now
2. **Proposed optimization**: What to change
3. **Implementation**: Concrete code/config
4. **Effort estimate**: Time to implement (S/M/L)
5. **Expected savings**: Time saved per use

### Step 5: Implement Approved Optimizations

After user approval:
1. Create the automation/Skill/config
2. Test thoroughly
3. Document in `.claude/memory/improvements.md`
4. Add usage instructions
5. Archive the old pattern (mark as optimized)

## Analysis Techniques

### Pattern Frequency Analysis

Count pattern occurrences:

```bash
# Count how many times each pattern appears in learnings
grep -c "Pattern:" .claude/memory/learnings.md

# Find patterns used in last 30 days
grep "Last Used: 2026-01" .claude/memory/patterns.md | wc -l

# Identify patterns without "Last Used" (unused patterns)
grep -L "Last Used:" .claude/memory/patterns.md
```

### Workflow Complexity Analysis

Identify complex workflows (candidates for optimization):
- **Steps > 5**: Likely error-prone, needs automation
- **Tools > 3**: Context switching overhead
- **Conditionals present**: Decision-making involved
- **Manual data transfer**: Copy-paste between tools

### Time Cost Analysis

Estimate time costs:
1. **Average duration per execution**: Time each workflow
2. **Frequency**: Daily/weekly/monthly
3. **Annual cost**: Duration × Frequency × 52 (weeks)

Example:
- Manual deployment: 15 minutes
- Frequency: 3 times per week
- Annual cost: 15 min × 3 × 52 = **39 hours/year**
- If automated to 2 minutes: Save **34 hours/year**

## Optimization Templates

### Template 1: Bash Script Automation

For mechanical, repetitive command sequences:

```bash
#!/bin/bash
# Description: [What this automates]
# Usage: ./script.sh [args]
# Replaces: [Manual workflow description]

set -e  # Exit on error

# Validate inputs
if [ -z "$1" ]; then
  echo "Usage: $0 <arg>"
  exit 1
fi

# Steps
echo "Step 1: [Action]"
[command]

echo "Step 2: [Action]"
[command]

echo "✅ Complete"
```

**Save to**: `.claude/scripts/[workflow-name].sh`

### Template 2: Skill Creation

For knowledge-based workflows requiring decisions:

Use the `self-improvement` Skill to generate:
- SKILL.md with step-by-step process
- Decision points and criteria
- Validation steps
- Common pitfalls

### Template 3: Git Alias

For frequently used git commands:

```bash
# Add to ~/.gitconfig or .git/config

[alias]
  # Short log with graph
  lg = log --oneline --graph --all --decorate

  # Uncommit last commit (keep changes)
  uncommit = reset --soft HEAD^

  # Clean merged branches
  cleanup = !git branch --merged | grep -v \\* | xargs -n 1 git branch -d
```

### Template 4: MCP Integration

For external service access:

```bash
# Install MCP server
claude mcp add --transport http [name] [url]

# Or for local server
claude mcp add --transport stdio [name] -- [command]
```

**Document in**: `.claude/memory/improvements.md`

### Template 5: Hook Automation

For validations before/after tool use:

```json
// .claude/settings.json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "./scripts/validate-command.sh",
            "once": false
          }
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "npx prettier --write $FILE",
            "once": false
          }
        ]
      }
    ]
  }
}
```

## Common Workflow Optimizations

### 1. Deployment Workflows

**Before**: 10-step manual deployment
**After**: Single command script

```bash
#!/bin/bash
# deploy.sh
npm run build
npm run test
git tag v$(date +%Y%m%d-%H%M%S)
docker build -t myapp:latest .
docker push myapp:latest
kubectl apply -f k8s/
kubectl rollout status deployment/myapp
```

### 2. Code Review Workflows

**Before**: Manual checklist verification
**After**: Code review Skill + automated checks

**Skill**: Reviews code for:
- Security issues
- Performance problems
- Best practices
- Test coverage

**Hook**: Auto-runs linter before reviews

### 3. Bug Investigation Workflows

**Before**: Random debugging approach
**After**: Systematic debugging Skill

**Skill includes**:
1. Reproduce the issue
2. Check logs (application + infrastructure)
3. Isolate the component
4. Test hypothesis
5. Verify fix

### 4. Database Migration Workflows

**Before**: Manual SQL + deployment steps
**After**: Migration script + safety checks

```bash
#!/bin/bash
# migrate.sh
echo "⚠️  Running in 3 seconds... Ctrl+C to cancel"
sleep 3

# Backup database
pg_dump $DB_NAME > backup-$(date +%Y%m%d-%H%M%S).sql

# Run migration
psql $DB_NAME < migrations/$(date +%Y%m%d).sql

# Validate
psql $DB_NAME -c "SELECT COUNT(*) FROM critical_table;"
echo "✅ Migration complete"
```

### 5. Documentation Updates

**Before**: Manually update docs after code changes
**After**: Hook auto-generates doc updates

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit.*\\.ts$",
        "hooks": [
          {
            "type": "command",
            "command": "npx typedoc --out docs/ src/"
          }
        ]
      }
    ]
  }
}
```

## Optimization Metrics

Track improvements over time:

### Before Optimization
- **Manual steps**: [Number]
- **Average duration**: [Time]
- **Frequency**: [Uses per week/month]
- **Error rate**: [Percentage]
- **Context switches**: [Number]

### After Optimization
- **Automated steps**: [Number]
- **New duration**: [Time]
- **Time savings per use**: [Time]
- **Annual time savings**: [Hours]
- **Error rate**: [Percentage]

### ROI Calculation

```
ROI = (Annual Time Saved × Hourly Rate - Setup Cost) / Setup Cost × 100%
```

Example:
- Annual time saved: 34 hours
- Hourly rate: $50
- Setup cost: 2 hours × $50 = $100
- ROI = (34 × $50 - $100) / $100 × 100% = **1,600%**

## Integration with Memory System

### Update patterns.md

Mark optimized patterns:

```markdown
## [Pattern Name] ~~[OPTIMIZED]~~

**Original Workflow**: [...]

**Optimization**: [...]
- Type: [Script/Skill/Hook/MCP]
- Location: [File path]
- Implemented: [Date]

**Before**: [Old workflow]
**After**: [New workflow]
**Savings**: [Time per use]

---
```

### Update improvements.md

Document each optimization:

```markdown
## [Date] - Optimized [Workflow Name]

**Type**: Workflow Optimization

**Motivation**: [Why optimize?]

**Change**: [What was created?]

**Metrics**:
- Time saved per use: [X minutes]
- Frequency: [Y times per week]
- Annual savings: [Z hours]

**Files**:
- [Path to script/Skill/config]

---
```

## Workflow Optimization Checklist

Before implementing an optimization:

- [ ] **High frequency**: Used at least weekly
- [ ] **Significant time**: Saves >5 min per use
- [ ] **Clearly defined**: Steps are unambiguous
- [ ] **Low risk**: Won't break critical workflows
- [ ] **Easy to test**: Can verify it works safely
- [ ] **Maintainable**: Simple enough to update later
- [ ] **Documented**: Usage instructions included

## Output Format

When this Skill completes, provide:

```
🔍 Workflow Analysis Complete

📊 Opportunities Identified: [N]

🔴 High Priority ([N]):
1. [Workflow name] - [Potential savings]
   Type: [Script/Skill/Hook/MCP]
   Effort: [S/M/L]

2. [Workflow name] - [Potential savings]
   Type: [Script/Skill/Hook/MCP]
   Effort: [S/M/L]

🟡 Medium Priority ([N]):
[...]

🟢 Low Priority ([N]):
[...]

💡 Recommended Next Steps:
1. [Action]
2. [Action]
```

## Advanced: Automation Detection

Automatically detect automation opportunities:

```python
# .claude/scripts/detect-patterns.py
import re
from collections import Counter

def analyze_patterns(patterns_file):
    with open(patterns_file) as f:
        content = f.read()

    # Count pattern frequencies
    last_used = re.findall(r'Last Used: ([\d-]+)', content)

    # Identify high-frequency patterns
    recent_patterns = [d for d in last_used if d.startswith('2026-01')]

    return Counter(recent_patterns).most_common(5)
```

## Remember

**The best optimization is one that:**
- Actually gets used (make it easy)
- Saves real time (measure impact)
- Reduces errors (improve quality)
- Is maintainable (keep it simple)

**Optimize for impact, not novelty.**
