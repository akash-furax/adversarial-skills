# Adversarial Skills for Claude Code

A collection of adversarial analysis skills for [Claude Code](https://docs.anthropic.com/en/docs/claude-code). These skills stress-test ideas, code, and infrastructure through structured opposition, not just review.

## Skills

### `/tenth-man` — Structured Devil's Advocacy

10 autonomously-selected stakeholder personas evaluate your idea. The most negatively impacted persona is designated the 10th Man and builds a rigorous counter-case against the group consensus.

**Use when:** Evaluating product ideas, architecture decisions, business strategy, technology choices, or any decision where groupthink could hide blind spots.

**Features:**
- Socratic interview to deeply understand the idea before analysis
- 10 contextually-chosen personas (not generic archetypes)
- Multi-step analysis per persona (gut check, impact, assumptions, risks, opportunities, verdict)
- Designated 10th Man counter-case with failure scenario and historical parallels
- Codebase-grounded analysis for code/product decisions (personas read actual source files)
- `/tenth-man-exec` subskill for condensed panel review after any report (~15K tokens vs ~50K)

### `/red-blue` — Adversarial Security Engagement

Red Team attacks your codebase. Blue Team defends. Iterates in rounds until you're satisfied.

**Use when:** You want to find what static audits miss. Simulates real attackers, not checklists.

**Features:**
- Automated reconnaissance maps the full attack surface (code, infra, process)
- Red agent produces exploitable findings with proof-of-concept (not theoretical risks)
- Blue agent proposes fixes with diffs, applies with your approval
- Multi-round escalation (Round 1: OWASP basics, Round 2: logic flaws, Round 3: creative attacks)
- Quick Wins callout for 1-line fixes you can apply in 5 minutes
- Severity calibration (CRITICAL/HIGH require direct exploitability, not just best-practice violations)
- Optional handoff to `/cso` for formal audit tracking

## Install

### Quick Install (symlink)

```bash
# Clone the repo
git clone https://github.com/YOUR_USERNAME/adversarial-skills.git ~/.claude/skills/adversarial-skills

# Symlink each skill into Claude's skills directory
ln -sf ~/.claude/skills/adversarial-skills/tenth-man ~/.claude/skills/tenth-man
ln -sf ~/.claude/skills/adversarial-skills/red-blue ~/.claude/skills/red-blue
```

### Manual Install (copy)

```bash
# Clone anywhere
git clone https://github.com/YOUR_USERNAME/adversarial-skills.git

# Copy skills to Claude's skills directory
cp -r adversarial-skills/tenth-man ~/.claude/skills/tenth-man
cp -r adversarial-skills/red-blue ~/.claude/skills/red-blue
```

### One-liner

```bash
git clone https://github.com/YOUR_USERNAME/adversarial-skills.git /tmp/adv-skills && cp -r /tmp/adv-skills/tenth-man /tmp/adv-skills/red-blue ~/.claude/skills/ && rm -rf /tmp/adv-skills
```

After installing, restart Claude Code or run `/reload-plugins`.

## Usage

```
# Devil's advocacy on an idea
/tenth-man

# Quick panel review after any report
/tenth-man-exec

# Adversarial security engagement
/red-blue
```

## How They Work Together

```
/tenth-man                          /red-blue
    |                                   |
    v                                   v
"Should we build X?"            "Is X secure?"
    |                                   |
    v                                   v
10 personas evaluate             Red attacks codebase
    |                                   |
    v                                   v
10th Man dissents               Blue patches + hardens
    |                                   |
    v                                   v
Decision with eyes open         Hardened codebase
                    \               /
                     v             v
                  /tenth-man-exec
                  (quick panel review
                   on any output)
```

**Typical workflow:**
1. `/tenth-man` to stress-test the product decision
2. Build the feature
3. `/red-blue` to attack the implementation
4. `/tenth-man-exec` to get a quick panel review on the security report

## Requirements

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code) CLI or Desktop App
- Works with Claude Opus, Sonnet, and Haiku (Opus recommended for deepest analysis)

## Process Limits

Both skills respect the 4-process limit (3 subagents + 1 orchestrator). Persona analyses and Red/Blue agents run in waves, not all at once.

## License

MIT
