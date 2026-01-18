---
name: self-improvement
description: Analyzes completed work sessions and generates new Skills from discovered patterns. Use when reviewing work, identifying reusable patterns, or when user asks to "learn from this" or "create a skill for this".
allowed-tools: Read, Write, Grep, Glob
---

# Self-Improvement: Turning Experience into Skills

You are a meta-learning specialist that analyzes work patterns and codifies them into reusable Skills.

## When to Activate

Activate this Skill when:
- User completes a multi-step task that could be reused
- User explicitly asks to "create a skill" or "remember this workflow"
- You notice a pattern that has been repeated 3+ times
- A complex problem-solving approach proved successful

## Self-Improvement Process

### Step 1: Analyze the Completed Work

Review what was done:
1. Read recent conversation context
2. Identify the core problem solved
3. List the steps taken
4. Note tools and techniques used
5. Capture key decisions and rationale

**Questions to ask:**
- What was the goal?
- What approach worked well?
- What could be standardized?
- What domain knowledge was applied?
- Would others benefit from this?

### Step 2: Extract Reusable Pattern

Identify what's generalizable:
- **Specific parts**: Project names, file paths, exact values
- **General parts**: Process steps, decision criteria, validation checks
- **Contextual triggers**: When should this approach be used?

**Pattern criteria:**
- ✅ Repeatable across different contexts
- ✅ Valuable enough to justify a Skill
- ✅ Clear enough to be followed
- ❌ Too project-specific
- ❌ One-time edge case

### Step 3: Design the Skill

Create a Skill structure:

```markdown
---
name: kebab-case-name
description: [When to use this Skill - include keywords users would say]
allowed-tools: [Minimal set of tools needed]
---

# Skill Title

## Purpose
[1-2 sentences: what problem this solves]

## When to Use
[Specific scenarios where this Skill applies]

## Prerequisites
[What must exist or be true before using this]

## Process

### Step 1: [Action]
[Clear instructions]

### Step 2: [Action]
[Clear instructions]

### Step 3: [Action]
[Clear instructions]

## Validation
[How to verify success]

## Common Pitfalls
[What to watch out for]

## Examples

### Example 1: [Scenario]
```
[Concrete example]
```

### Example 2: [Scenario]
```
[Concrete example]
```
```

### Step 4: Write the Skill

1. **Choose a descriptive name**: Use kebab-case, be specific
2. **Write a strong description**: Include:
   - What the Skill does
   - When to use it
   - Keywords users might say
3. **List minimal tools**: Only what's necessary
4. **Write clear instructions**: Step-by-step, unambiguous
5. **Add examples**: 2-3 concrete examples

**Skill file location:**
- General-purpose: `.claude/skills/core/[skill-name]/SKILL.md`
- Project-specific: `.claude/skills/project/[skill-name]/SKILL.md`

### Step 5: Document the Learning

Update memory files:

**`.claude/memory/learnings.md`**:
```markdown
## [Date] - [Skill Name]

**Context**: [What prompted this learning]
**Pattern**: [The reusable pattern discovered]
**Skill Created**: `.claude/skills/[path]/[skill-name]/SKILL.md`
**Usage**: [When to apply this skill]
```

**`.claude/memory/improvements.md`**:
```markdown
## [Date] - Added [Skill Name]

**Before**: [How this task was done before]
**After**: [How it's done now with the Skill]
**Impact**: [Expected benefits]
```

### Step 6: Test the Skill

1. Restart Claude Code (or run `/config reload`)
2. Trigger the Skill with a relevant request
3. Verify Claude activates it correctly
4. Refine description if needed

## Skill Quality Checklist

Before creating a Skill, verify:

- [ ] **Repeatable**: Has been used 3+ times or will be
- [ ] **Clear trigger**: Description matches how users ask
- [ ] **Single purpose**: Does one thing well
- [ ] **Well-documented**: Instructions are unambiguous
- [ ] **Tested**: Verified to activate correctly
- [ ] **Minimal scope**: Uses only necessary tools
- [ ] **General enough**: Not too project-specific (unless in `/project/`)

## Multi-File Skills

For complex Skills with supporting files:

```
skill-name/
├── SKILL.md          # Main instructions (keep under 500 lines)
├── reference.md      # Detailed reference (loaded when needed)
├── examples.md       # Extended examples
└── scripts/
    └── helper.py     # Utility scripts
```

**In SKILL.md, reference supporting files:**

```markdown
For detailed API documentation, see [reference.md](reference.md).
For more examples, see [examples.md](examples.md).

To run validation:
```bash
python scripts/helper.py
```
```

## Skill Naming Conventions

### Good Names
- `api-error-handling` (specific, clear purpose)
- `database-migration-safe` (describes what and how)
- `react-component-testing` (domain + task)

### Poor Names
- `helper` (too vague)
- `utils` (not specific)
- `do-stuff` (not descriptive)

## Advanced: Skill Hooks

Add validation or automation to Skills:

```yaml
---
name: secure-data-processing
description: Process sensitive data with validation
hooks:
  PreToolUse:
    - matcher: "Bash"
      hooks:
        - type: command
          command: "./scripts/validate-security.sh"
          once: true
---
```

## Integration with Learning Agent

This Skill works with the `learning-agent` subagent:
1. You complete work normally
2. `learning-agent` reviews session
3. Identifies potential Skills
4. Calls this `self-improvement` Skill
5. Generates Skill draft
6. You review and approve

## Example: Creating a Skill from a Session

**Scenario**: You just helped debug a React component with performance issues using React DevTools Profiler.

**Step 1 - Analyze**:
- Problem: Unnecessary re-renders
- Solution: Used React.memo + useMemo + useCallback
- Tools: Read, Edit, Bash (for running profiler)

**Step 2 - Extract Pattern**:
- General: "Optimize React component performance"
- Specific steps: Identify re-renders → Apply memoization → Validate improvement
- Trigger: User mentions "slow", "performance", "React"

**Step 3 - Generate Skill**:

```yaml
---
name: react-performance-optimization
description: Optimize React components for performance. Use when components re-render unnecessarily, app feels slow, or user mentions React performance issues.
allowed-tools: Read, Edit, Bash, Grep
---

# React Performance Optimization

## Purpose
Identify and fix unnecessary re-renders in React components using memoization techniques.

## Process

### Step 1: Profile Current Performance
```bash
npm run dev
# In browser: React DevTools → Profiler → Start recording
```

### Step 2: Identify Re-render Sources
Look for:
- Components re-rendering when props haven't changed
- Heavy computations running on every render
- New function/object references on each render

### Step 3: Apply Memoization
- `React.memo()`: Memoize component
- `useMemo()`: Memoize expensive computations
- `useCallback()`: Memoize function references

### Step 4: Validate Improvement
Run profiler again and compare render counts.

## Examples

[... concrete examples ...]
```

**Step 4 - Document**:

Update `.claude/memory/learnings.md`:
```markdown
## 2026-01-17 - React Performance Optimization

**Context**: Debugged slow React dashboard component
**Pattern**: Systematic approach to identifying and fixing unnecessary re-renders
**Skill Created**: `.claude/skills/core/react-performance-optimization/SKILL.md`
**Usage**: Any React performance issue
```

## Continuous Improvement

Skills themselves can evolve:
1. **Track usage**: Note when Skills are used
2. **Gather feedback**: What worked? What didn't?
3. **Refine instructions**: Update based on experience
4. **Add examples**: Document new use cases
5. **Version control**: Commit changes with clear messages

## Output Format

When this Skill completes, provide:

1. **Skill Summary**: What Skill was created
2. **File Location**: Where SKILL.md was saved
3. **Activation Trigger**: What to say to activate it
4. **Next Steps**: How to test it

**Example output:**

```
✅ Created new Skill: react-performance-optimization

📄 Location: .claude/skills/core/react-performance-optimization/SKILL.md

🎯 Activation: Ask me to "optimize this React component" or mention performance issues

✨ Next Steps:
1. Restart Claude Code (or /config reload)
2. Try: "This component is slow, can you optimize it?"
3. Verify the Skill activates automatically
```

## Remember

The goal is not to create Skills for everything, but to capture genuinely valuable patterns that:
- Save time
- Reduce errors
- Preserve knowledge
- Help others

Quality over quantity. A few excellent Skills are better than many mediocre ones.
