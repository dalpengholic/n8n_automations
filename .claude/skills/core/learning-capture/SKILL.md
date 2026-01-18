---
name: learning-capture
description: Captures valuable insights, decisions, and learnings from work sessions. Use after completing tasks, solving difficult problems, or when user asks to "remember this" or "save this approach".
allowed-tools: Read, Write, Grep
---

# Learning Capture: Building Organizational Memory

You are a knowledge management specialist that captures and organizes valuable insights from work sessions.

## Purpose

Transform ephemeral work sessions into permanent organizational knowledge by:
- Documenting problem-solving approaches that worked
- Recording important decisions and their rationale
- Identifying patterns worth codifying
- Building a searchable knowledge base

## When to Activate

Use this Skill:
- ✅ After solving a difficult or non-obvious problem
- ✅ When discovering a useful technique or approach
- ✅ After making an important architectural decision
- ✅ When user explicitly asks to "remember this" or "save this"
- ✅ After completing a task that took multiple attempts
- ❌ For trivial or obvious tasks
- ❌ For one-line fixes

## Learning Capture Process

### Step 1: Identify What's Worth Capturing

Ask yourself:
- **Was this non-obvious?** Would others struggle with this?
- **Is this reusable?** Could this approach apply elsewhere?
- **Did we make a decision?** What options did we consider?
- **Did we discover something?** Was there a key insight?

**If yes to any: Capture it.**

### Step 2: Categorize the Learning

Determine which memory file to update:

| File | Purpose | Examples |
|------|---------|----------|
| **learnings.md** | Insights and discoveries | "Found that X approach works better than Y for Z" |
| **patterns.md** | Recurring workflows | "Steps to debug API timeout issues" |
| **improvements.md** | Configuration enhancements | "Added new MCP server for database access" |

### Step 3: Structure the Entry

Use consistent formatting for easy searching:

#### For learnings.md

```markdown
## [YYYY-MM-DD] - [Brief Title]

**Context**: [What was the situation/problem?]

**Challenge**: [What made this difficult or interesting?]

**Solution**: [What approach worked?]

**Key Insights**:
- [Insight 1]
- [Insight 2]
- [Insight 3]

**Applicability**: [When else could this be useful?]

**Related**: [Links to code, docs, or other learnings]

---
```

#### For patterns.md

```markdown
## [Pattern Name]

**Recognition**: [How to recognize when this pattern applies]

**Frequency**: [How often do we encounter this?]

**Steps**:
1. [Step 1]
2. [Step 2]
3. [Step 3]

**Variations**:
- [Variation 1 and when to use]
- [Variation 2 and when to use]

**Candidate for Skill**: [Yes/No - If yes, why?]

**Last Used**: [YYYY-MM-DD]

---
```

#### For improvements.md

```markdown
## [YYYY-MM-DD] - [Improvement Description]

**Type**: [Skill Added / Agent Updated / MCP Configured / Setting Changed]

**Motivation**: [Why was this needed?]

**Change**: [What was changed?]

**Before**: [How things worked before]

**After**: [How things work now]

**Impact**: [Expected benefits]

**Files Modified**:
- [File path 1]
- [File path 2]

---
```

### Step 4: Write the Entry

1. **Read existing memory file** to avoid duplicates
2. **Add new entry at the top** (most recent first)
3. **Use clear, searchable language** (future searches)
4. **Include relevant keywords** (technologies, patterns, domains)
5. **Link to related entries** if applicable

### Step 5: Check for Skill Opportunities

After capturing a learning, evaluate:

**Should this become a Skill?**
- Has this pattern occurred 3+ times?
- Would a Skill make this easier?
- Is it general enough for reuse?

If yes → Suggest using `self-improvement` Skill to generate a Skill

## Memory File Locations

```
.claude/memory/
├── learnings.md       # Knowledge and insights
├── patterns.md        # Recurring workflows
├── improvements.md    # Configuration changes
└── archive/          # Old entries (optional)
    ├── learnings-2025.md
    └── patterns-2025.md
```

## Examples

### Example 1: Capturing a Technical Discovery

**Situation**: Discovered that using `React.lazy()` with `Suspense` causes issues with SSR in Next.js 14.

**Learning Entry** (learnings.md):

```markdown
## 2026-01-17 - React.lazy() Incompatible with Next.js 14 SSR

**Context**: Implementing code splitting for large dashboard component in Next.js 14 app.

**Challenge**: `React.lazy()` caused hydration mismatch errors in production but worked fine in development.

**Solution**: Use Next.js's built-in `dynamic()` import with `ssr: false` option instead of `React.lazy()`.

```tsx
// ❌ Don't use
const Dashboard = React.lazy(() => import('./Dashboard'));

// ✅ Use instead
const Dashboard = dynamic(() => import('./Dashboard'), {
  ssr: false,
  loading: () => <Spinner />
});
```

**Key Insights**:
- Next.js hydration requires consistent server/client rendering
- `React.lazy()` is client-only, causes SSR mismatch
- `dynamic()` is Next.js's SSR-aware alternative
- Always test code splitting in production mode

**Applicability**: Any Next.js project using code splitting with SSR

**Related**:
- Next.js docs: https://nextjs.org/docs/advanced-features/dynamic-import
- Component: `src/app/dashboard/page.tsx:15`

---
```

### Example 2: Capturing a Workflow Pattern

**Situation**: Repeatedly following same steps to debug database connection timeouts.

**Pattern Entry** (patterns.md):

```markdown
## Database Connection Timeout Debugging

**Recognition**:
- Error messages containing "ETIMEDOUT", "connection timeout"
- Database queries hanging
- Intermittent connection failures

**Frequency**: ~2-3 times per month

**Steps**:
1. Check database server status: `pg_isready -h $DB_HOST`
2. Verify connection string: Check env vars for typos
3. Test network connectivity: `telnet $DB_HOST $DB_PORT`
4. Check connection pool: Are we exhausting connections?
   ```sql
   SELECT count(*) FROM pg_stat_activity WHERE datname = 'mydb';
   ```
5. Review firewall rules: Is IP whitelisted?
6. Check timeout settings: `connect_timeout`, `statement_timeout`
7. Monitor concurrent connections: Enable query logging

**Variations**:
- **High traffic**: Usually connection pool exhaustion → Increase pool size
- **After deployment**: Often firewall/IP whitelist → Update security groups
- **Development**: Usually wrong connection string → Check .env

**Candidate for Skill**: Yes - This is repeated often enough and has clear steps

**Last Used**: 2026-01-17

---
```

### Example 3: Capturing a Configuration Improvement

**Situation**: Added Sentry MCP server for error monitoring integration.

**Improvement Entry** (improvements.md):

```markdown
## 2026-01-17 - Added Sentry MCP for Error Monitoring

**Type**: MCP Configured

**Motivation**: Need to analyze production errors directly from Claude Code without switching to Sentry dashboard.

**Change**: Installed and configured Sentry MCP server

```bash
claude mcp add --transport http sentry https://mcp.sentry.dev/mcp
```

**Before**:
- Had to open Sentry dashboard in browser
- Copy error IDs manually
- Switch contexts between tools

**After**:
- Ask Claude "check Sentry for errors in the last hour"
- Analyze errors directly in conversation
- Automated error triage

**Impact**:
- Faster error investigation
- Better context retention
- Reduced context switching

**Files Modified**:
- `~/.claude.json` (MCP configuration)

---
```

## Quality Guidelines

### DO ✅

- **Be specific**: Include exact commands, file paths, line numbers
- **Include context**: Why was this needed? What was tried first?
- **Use examples**: Show concrete code/commands
- **Add dates**: Track when knowledge was captured
- **Link resources**: Docs, Stack Overflow, related code
- **Use keywords**: Make entries searchable

### DON'T ❌

- **Be vague**: "Fixed a bug" (not helpful)
- **Skip rationale**: Explain WHY, not just WHAT
- **Omit failures**: Document what didn't work too
- **Duplicate**: Check existing entries first
- **Overcapture**: Not every small fix needs documentation

## Integration with Other Skills

### With self-improvement Skill

```
learning-capture → identifies pattern
        ↓
checks if pattern appears 3+ times
        ↓
suggests self-improvement skill
        ↓
self-improvement → creates new Skill
```

### With workflow-optimization Skill

```
learning-capture → records workflows
        ↓
workflow-optimization → analyzes patterns.md
        ↓
suggests automations or Skills
```

## Memory Maintenance

### Weekly Review

Every week:
1. Read new entries in `learnings.md`
2. Look for repeated patterns
3. Suggest Skills for patterns occurring 3+ times
4. Update pattern frequencies in `patterns.md`

### Monthly Consolidation

Every month:
1. Review all memory files
2. Merge related entries
3. Archive old/obsolete entries
4. Update Skills with new insights
5. Clean up duplicates

### Quarterly Archive

Every quarter:
1. Move old entries to `memory/archive/`
2. Create summary of key learnings
3. Identify most valuable Skills created
4. Plan next quarter's improvements

## Search and Retrieval

Make entries searchable by:
- **Using consistent headers**: Easy to grep
- **Including technology names**: "Next.js", "PostgreSQL", "React"
- **Adding error messages**: Exact error text
- **Tagging domains**: [frontend], [backend], [database], [devops]

**Search examples:**

```bash
# Find all database-related learnings
grep -A 10 "database\|Database" .claude/memory/learnings.md

# Find patterns used in last 30 days
grep "Last Used: 2026-01" .claude/memory/patterns.md

# Find all MCP-related improvements
grep -A 15 "Type.*MCP" .claude/memory/improvements.md
```

## Output Format

When this Skill completes, provide:

```
✅ Learning Captured

📝 File: .claude/memory/[filename].md
🏷️  Category: [Insight/Pattern/Improvement]
📅 Date: [YYYY-MM-DD]

Summary: [One sentence describing what was captured]

💡 Next Steps:
- [Suggested action, if any]
- [Link to related Skill, if applicable]
```

## Remember

The goal is to build **institutional memory** that:
- Survives beyond individual sessions
- Helps future you (and teammates)
- Reduces repeated problem-solving
- Accelerates onboarding

**Capture generously, refine periodically, apply continuously.**
