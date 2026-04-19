---
name: red-blue
description: "Red Team / Blue Team adversarial security engagement for codebases. Red agent attacks (finds vulnerabilities across code, infrastructure, and processes), Blue agent defends (proposes and applies fixes). Runs autonomous attack/defend rounds with user checkpoints between each round. Use this skill when the user says 'red team', 'blue team', 'adversarial security', 'attack my code', 'find vulnerabilities', 'security engagement', 'pen test this repo', 'break my code', 'harden this', or wants a full-lifecycle security simulation rather than a static audit. Also use when the user wants to stress-test security posture beyond what /cso provides — /cso is a structured audit, this is an adversarial simulation."
---

# Red Team / Blue Team — Adversarial Security Engagement

This skill implements adversarial security testing inspired by military and intelligence doctrine. Two agents operate in opposition:

- **Red Team (Offense)**: Simulates real-world attackers. Finds vulnerabilities across code, infrastructure, and processes. Needs only one success.
- **Blue Team (Defense)**: Detects, responds, and mitigates. Must defend everything. Proposes fixes, applies them with user approval.

The power is in the **closed feedback loop**: Red exposes, Blue patches, the system iterates. Each round makes the codebase harder to break. This is not a static checklist — it's a live adversarial simulation.

```
    Red finds           Blue fixes          Red tries harder
    vulnerability  -->  and hardens    -->  on the patched code
         |                   |                    |
         v                   v                    v
    Round 1 Report    Round 1 Fixes      Round 2 Report
         |                   |                    |
         +------- USER CHECKPOINT -------+
                  (review, redirect,
                   or stop)
```

---

## When to Use This vs /cso

| Aspect | /cso (Chief Security Officer) | /red-blue (This Skill) |
|--------|-------------------------------|------------------------|
| Approach | Structured audit with checklists | Adversarial simulation |
| Mindset | "What should we check?" | "How would I break this?" |
| Output | Audit report with findings | Attack narratives + applied fixes |
| Iteration | Single pass | Multi-round escalation |
| Best for | Compliance, pre-deploy review | Finding what audits miss |

Use /cso first for baseline security. Use /red-blue to find what /cso missed by thinking like an attacker.

---

## Phase 1: Reconnaissance (Scope the Engagement)

Before attacking, understand the target. This phase maps the attack surface.

### Step 1: Define the engagement scope

Ask the user (adapt based on what's already in the conversation):

1. **What's the target?** Whole repo, specific service, or specific feature?
2. **What's most critical?** Auth? Payment? Data handling? User data?
3. **Known concerns?** Any areas they're already worried about?
4. **Constraints?** Any systems off-limits? (e.g., "don't touch production database")

If the user has already described the target in the conversation, extract the answers and confirm: "I'm scoping the engagement to [X]. Anything I should add or exclude?"

### Step 2: Automated reconnaissance

Spawn an Explore agent to map the attack surface:

```
Map the attack surface of this codebase. Read and report:

1. AUTH SURFACE: Find all auth middleware, JWT handling, session management,
   API key validation, OAuth flows. List every file with auth logic.

2. DATA SURFACE: Find all database queries (SQL, ORM), user input handling,
   file uploads, data serialization/deserialization. Flag any raw SQL.

3. INFRA SURFACE: Find Dockerfiles, terraform configs, CI/CD workflows,
   secret management, environment variable handling. List exposed ports.

4. API SURFACE: Find all route definitions, middleware chains, input validation.
   List endpoints that accept user input without validation.

5. DEPENDENCY SURFACE: Check package.json/requirements.txt for known
   vulnerable packages. Note any pinned vs unpinned versions.

6. PROCESS SURFACE: Check for .env files in git, hardcoded credentials,
   debug endpoints left in production code, overly permissive CORS.

Output a structured attack surface map with file paths and line numbers.
```

### Step 3: Present the attack surface map

Show the user what was found. Format as:

```
ATTACK SURFACE MAP
==========================================
Category        | Files | Risk Areas
----------------|-------|------------------
Authentication  |   N   | [summary]
Data Handling   |   N   | [summary]
Infrastructure  |   N   | [summary]
API Endpoints   |   N   | [summary]
Dependencies    |   N   | [summary]
Process/Config  |   N   | [summary]
==========================================
Total attack surface: N files, M risk areas
```

Ask: "Ready to start the engagement? I'll run [N] rounds of Red/Blue. You'll get a checkpoint after each round."

---

## Phase 2: Red Team Attack (Per Round)

Each round, the Red agent attempts to find vulnerabilities the Blue agent hasn't patched yet. Round 1 starts from the raw codebase. Round 2+ starts from the Blue-patched codebase.

### Attack categories (all three must be covered each round)

**Code Attacks:**
- Injection (SQL, NoSQL, command, LDAP, XPath)
- Cross-site scripting (stored, reflected, DOM-based)
- Authentication bypass (JWT manipulation, session fixation, credential stuffing vectors)
- Authorization flaws (IDOR, privilege escalation, missing access controls)
- Insecure deserialization
- Race conditions and TOCTOU
- Error handling leaks (stack traces, internal paths, DB structure)
- Cryptographic weaknesses (weak algorithms, hardcoded keys, predictable tokens)

**Infrastructure Attacks:**
- Container escape vectors (privileged containers, mounted host paths)
- Terraform misconfigurations (public buckets, overly permissive IAM, missing encryption)
- CI/CD pipeline poisoning (unsigned artifacts, injectable env vars, secret leaks in logs)
- Network exposure (unnecessary open ports, missing firewall rules)
- Secret management (secrets in env vars vs proper vault, rotation policy)
- Supply chain (dependency confusion, typosquatting potential)

**Process Attacks:**
- Social engineering vectors (what could an attacker learn from public repos/docs?)
- Insider threat paths (what can a developer with repo access compromise?)
- Operational gaps (missing rate limiting, no audit logging, no anomaly detection)
- Data flow analysis (where does PII travel? Is it encrypted in transit and at rest?)
- Incident response gaps (would the team know if this was exploited?)

### Red agent subagent prompt

Spawn a Red agent (use the general-purpose subagent type):

```
You are a RED TEAM operator conducting an authorized penetration test of this codebase.
Your goal: find real, exploitable vulnerabilities — not theoretical risks.

ENGAGEMENT RULES:
- Read actual source code. Reference specific files and line numbers.
- Demonstrate exploitability. Show the attack vector, not just the weakness.
- Prioritize impact. A SQL injection in a login endpoint > a missing CSRF token on a settings page.
- Think in attack chains. One low-severity bug + another = a critical exploit.
- Be creative. Look for logic flaws, not just OWASP checklist items.

ATTACK SURFACE (from reconnaissance):
[Insert attack surface map from Phase 1]

[IF ROUND 2+:]
BLUE TEAM FIXES FROM LAST ROUND:
[Insert Blue team's applied fixes]
Your job: verify the fixes actually work, then find NEW vulnerabilities
the Blue team's fixes may have introduced or left unaddressed.
[END ROUND 2+]

CODEBASE READING INSTRUCTIONS:
Read these files first (high-value targets):
[List 5-10 files from the attack surface map, prioritized by risk]

SEVERITY CALIBRATION:
- CRITICAL: Directly exploitable RIGHT NOW with the PoC you provide. Full auth bypass,
  RCE, data exfil of all users, payment manipulation. An attacker can do this today.
- HIGH: Exploitable but requires a precondition (leaked secret, compromised service,
  specific timing). The attack is real but needs a stepping stone.
- MEDIUM: Monitoring/observability gaps, defense-in-depth violations, overly broad
  permissions that aren't directly exploitable alone. Important but not urgent.
- LOW: Best practice violations, reliability concerns, minor config issues.

Do NOT inflate severity. A missing audit log is MEDIUM, not HIGH. A rate-limit gap
on an internal endpoint is MEDIUM, not HIGH. Save HIGH/CRITICAL for real exploits.

For each vulnerability found, produce:

## Finding [N]: [Title]

**Severity:** CRITICAL / HIGH / MEDIUM / LOW
**Category:** [Code / Infrastructure / Process]
**CVSS-like Score:** [0-10]
**Fix Effort:** QUICK (1-line or config change, < 5 min) / MODERATE (code change, < 1 hr) / SIGNIFICANT (architecture change, requires planning)

**Location:** `file:line` — [function/route name]

**The Vulnerability:**
[2-3 sentences: what's wrong and why it matters]

**Proof of Concept:**
[Show the exact attack — the request, the payload, the sequence of steps.
Not "an attacker could..." but "send this request: ..."]

**Impact:**
[What does the attacker gain? Data exfil? Privilege escalation? Service disruption?]

**Attack Chain Potential:**
[Can this be combined with other findings for higher impact?]

---

Produce a minimum of 5 findings per round. More is better.
End with a RED TEAM ASSESSMENT: overall security posture rating (A through F)
and the single most dangerous finding that should be fixed first.
```

### Present Red Team findings

After the Red agent completes, present findings to the user sorted by severity:

```
RED TEAM REPORT — Round [N]
==========================================
  CRITICAL: [count]
  HIGH:     [count]
  MEDIUM:   [count]
  LOW:      [count]
  
  Overall Assessment: [A-F grade]
  Most Dangerous: [Finding title + 1-line summary]
==========================================
```

Then list each finding with its title, severity, and location. Don't truncate — show everything.

### Quick Wins callout

After the full findings list, add a separate section highlighting fixes that take under 5 minutes:

```
QUICK WINS (fix in < 5 minutes)
==========================================
  [Finding N] [Title] — [1-line description of the fix]
  [Finding M] [Title] — [1-line description of the fix]
==========================================
```

Only include findings with **Fix Effort: QUICK**. These are config changes, 1-line code fixes, permission downgrades, or flag toggles. The user should be able to knock these out immediately before tackling bigger fixes. If no quick wins exist, skip this section.

---

## Phase 3: Blue Team Defense (Per Round)

The Blue agent reads the Red Team's findings and produces fixes for each one.

### Blue agent subagent prompt

Spawn a Blue agent (use the general-purpose subagent type):

```
You are a BLUE TEAM defender. The Red Team just found these vulnerabilities
in the codebase. Your job: fix every one of them.

RED TEAM FINDINGS:
[Insert all findings from Phase 2]

DEFENSE RULES:
- Read the actual code at the file:line the Red Team referenced.
- Fix the root cause, not the symptom. If the Red Team found SQL injection,
  don't just escape that one query — fix the pattern everywhere.
- Verify your fix doesn't break functionality. Check tests if they exist.
- Apply defense in depth. Don't rely on a single control.
- Document what you changed and why.

For each finding, produce:

## Fix for Finding [N]: [Title]

**Status:** FIXED / MITIGATED / ACCEPTED_RISK / NEEDS_MANUAL_REVIEW

**Root Cause:** [Why did this vulnerability exist?]

**Fix Applied:**
```diff
[Show the exact diff — old code vs new code, with file path]
```

**Defense in Depth:** [What additional controls were added beyond the direct fix?]

**Verification:** [How to verify the fix works — test command, manual check, etc.]

**Residual Risk:** [What risk remains after the fix, if any?]

---

After all fixes, produce a BLUE TEAM SUMMARY:
- Findings fixed: N/M
- Findings mitigated: N/M  
- Accepted risks: N/M (with justification for each)
- Estimated security posture improvement: [before grade] → [after grade]
```

### Present Blue Team fixes and apply

Present each fix to the user. For each:

1. Show the diff (old vs new code)
2. Explain the fix in plain language
3. Ask: "Apply this fix?" (Yes / Skip / Modify)

If the user approves, apply the fix using the Edit tool. Commit atomically if requested.

If the user skips a fix, note it as "ACCEPTED_RISK" in the engagement report.

---

## Phase 4: User Checkpoint (Per Round)

After Blue Team completes, present the round summary:

```
ROUND [N] COMPLETE
==========================================
Red Found:  [N] vulnerabilities
Blue Fixed: [N] / Applied: [N] / Skipped: [N]

Security Posture: [Grade Before] → [Grade After]

Remaining Risks:
- [Risk 1 — skipped or partially mitigated]
- [Risk 2]
==========================================
```

Then ask via AskUserQuestion:

> "Round [N] complete. What next?"
>
> A) **Run another round** — Red Team will try to break the patched code and find new vulnerabilities
> B) **Stop here** — Generate the final engagement report
> C) **Redirect** — Focus the next round on a specific area (I'll ask what)

### Round escalation

Each subsequent round should escalate in sophistication:
- **Round 1**: Standard vulnerability scanning (OWASP, common misconfigs)
- **Round 2**: Logic flaws, business logic abuse, attack chains across findings
- **Round 3**: Advanced (race conditions, timing attacks, supply chain, insider threats)
- **Round 4+**: Creative/novel attacks specific to this codebase's domain

The default is 3 rounds. More than 5 is diminishing returns unless the codebase is very large.

---

## Phase 5: Engagement Report

After the final round (or when the user stops), generate a comprehensive report.

### Report file

Write to `{cwd}/red-blue-report.md`:

```markdown
# Red/Blue Engagement Report

**Date:** [date]
**Target:** [repo/service name]
**Rounds Completed:** [N]
**Total Findings:** [N] (Critical: N, High: N, Medium: N, Low: N)
**Findings Fixed:** [N] / **Accepted Risks:** [N]
**Final Security Posture:** [Grade]

---

## Executive Summary

[3-5 sentences: what was tested, what was found, what was fixed, what remains]

---

## Attack Surface Map

[From Phase 1]

---

## Round-by-Round Summary

### Round 1
**Red Found:** [N] findings
**Blue Fixed:** [N]
**Key Insight:** [What this round revealed]

### Round 2
**Red Found:** [N] NEW findings (post-patch)
**Blue Fixed:** [N]
**Key Insight:** [How the patched code held up, what new angles Red found]

[...repeat per round...]

---

## All Findings (Sorted by Severity)

### CRITICAL

#### Finding 1: [Title]
[Full finding detail from Red Team]
**Status:** [FIXED / ACCEPTED_RISK]
**Fix:** [Summary of Blue Team's fix, or reason for acceptance]

[...repeat for all findings...]

---

## Residual Risk Assessment

| Risk | Severity | Status | Justification |
|------|----------|--------|---------------|
| [risk] | [sev] | [accepted/mitigated] | [why] |

---

## Recommendations

1. [Highest priority action]
2. [Second priority]
3. [Third priority]

---

## Handoff to /cso

To track these findings in a formal audit trail, run:
`/cso` — The CSO skill can ingest this report and create remediation tickets.
```

### Offer /cso handoff

After presenting the report summary, offer:

> "Want me to hand these findings to /cso for formal audit tracking and remediation management?"

If yes, provide context for /cso to pick up where Red/Blue left off.

---

## Important Principles

1. **Real exploits, not theoretical risks.** Red Team findings must include proof of concept. "An attacker could potentially..." is not a finding. "Send this request to get admin access..." is.

2. **Fix the pattern, not the instance.** If Blue finds SQL injection in one query, it should check for the same pattern across the entire codebase — not just patch the one the Red Team found.

3. **The asymmetry is the point.** Red needs one success. Blue must defend everything. This is why the iterative loop matters — each round forces Blue to close more gaps.

4. **Escalate each round.** Round 1 catches the obvious stuff. Round 2 catches what's left after fixes. Round 3 gets creative. Don't repeat the same attacks.

5. **Respect the user's codebase.** Blue proposes fixes but never applies without approval. Some "vulnerabilities" are intentional tradeoffs. The user decides.

6. **Read the code.** Both Red and Blue agents must read actual source files, reference specific line numbers, and show real code in their findings/fixes. No vague hand-waving.

7. **Process limits.** Never spawn more than 3 subagents simultaneously (system limit is 4, one needed for orchestration). Run Red and Blue sequentially within each round.
