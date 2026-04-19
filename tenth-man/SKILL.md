---
name: tenth-man
description: "Devil's advocacy framework for stress-testing ideas during design, planning, or research. Applies the 10th Man Rule: 10 autonomously-selected stakeholder personas each perform deep multi-step analysis of an idea, then the most negatively impacted persona is designated the 10th Man and builds a thorough counter-case against the group consensus. Use this skill whenever the user is evaluating an idea, planning a feature, designing a system, researching a solution, making a strategic decision, or wants a second opinion before committing. Also use when the user says 'tenth man', 'devil's advocate', 'stress test this idea', 'poke holes', 'what could go wrong', 'challenge this', or 'red team this plan'."
---

# The 10th Man Rule — Structured Devil's Advocacy

This skill implements the 10th Man Rule from Israeli intelligence doctrine: "If nine people who receive the same information arrive at the same conclusion, the tenth must disagree." The tenth person assumes the other nine are wrong — regardless of how improbable that seems — and builds a rigorous counter-case.

The purpose is not to kill ideas. It is to find the blind spots that consensus hides, before reality finds them for you.

## When This Skill Activates

Any time the user is in a **design, planning, or research** phase and wants to deeply evaluate an idea. This includes:

- New product/feature concepts
- Architecture or infrastructure decisions
- Business strategy or go-to-market plans
- Process changes or organizational decisions
- Technology selection or migration plans
- Pricing, positioning, or partnership decisions

---

## Phase 1: Socratic Interview (Deep Understanding)

Before any analysis can happen, you need to truly understand the idea. Surface-level understanding produces surface-level critique. Ask questions until ambiguity is resolved.

### How to conduct the interview

Ask questions one round at a time. Each round should have 2-4 focused questions. Do not dump 10 questions at once — that overwhelms and produces shallow answers.

**Round 1 — The Idea Itself**
- What is the idea in one sentence?
- Who is it for? (Be specific — not "users" but "mid-career professionals switching industries")
- What problem does it solve that isn't solved today?
- What triggered this idea now? (Why not 6 months ago? Why not 6 months from now?)

**Round 2 — The Stakes**
- What happens if this succeeds wildly? Paint the picture.
- What happens if this fails? What's the blast radius?
- Who benefits most? Who loses most?
- What are you most uncertain about?

**Round 3 — The Context**
- What constraints exist? (Budget, timeline, team size, technical debt, regulatory)
- What has been tried before? What happened?
- Who are the competitors or alternatives? Why would someone choose them instead?
- What assumptions are you making that you haven't validated?

**Round 4+ — Follow the Thread**
Continue asking until you can articulate the idea back to the user better than they articulated it to you. When the user's answers reveal new dimensions, pursue them. When answers are vague ("it'll be better for everyone"), push for specificity.

**Exit condition**: You can explain the idea, its context, its assumptions, and its risks well enough that the user says "yes, that's exactly it." Summarize your understanding and get explicit confirmation before proceeding.

---

## Phase 2: Persona Selection (Autonomous)

Select 10 personas who each bring a genuinely different lens to this idea. These are not generic archetypes — they are contextually chosen based on what the idea actually is.

### Selection principles

1. **Business-relevant, not personal.** The user's family isn't impacted by their B2B SaaS tool. But their product manager, their customer's CFO, and a regulator absolutely are.

2. **Cover the full value chain.** Think about everyone the idea touches as it moves from conception to delivery to usage to end-of-life:
   - Who builds it? (engineering, design, ops)
   - Who sells/markets it? (sales, marketing, partnerships)
   - Who buys it? (procurement, budget holder, decision maker)
   - Who uses it daily? (end user, power user, reluctant user)
   - Who is affected by it indirectly? (competitor, adjacent market player, regulator)
   - Who maintains/supports it? (customer success, support, SRE)

3. **Include at least 2 "distant" personas.** People who are not obvious stakeholders but whose perspective reveals something the inner circle misses. Examples: a journalist covering the industry, a regulator in an adjacent domain, a customer who churned from a similar product, an investor evaluating the space.

4. **No two personas should have the same core concern.** If both Persona 3 and Persona 7 would primarily worry about "cost", one of them needs to be replaced.

### Present the 10 personas

Before proceeding, list the 10 selected personas with:
- **Role title** (e.g., "Chief Financial Officer at a mid-market customer")
- **Why this persona matters** (1 sentence — what unique lens do they bring?)
- **Primary concern axis** (what they fundamentally care about — e.g., "unit economics", "user experience", "regulatory compliance")

Ask the user: "These are the 10 perspectives I want to evaluate your idea through. Want to swap any out?"

Wait for confirmation before proceeding.

---

## Phase 3: Deep Multi-Step Persona Analysis (Parallel Subagents)

Each persona performs a thorough, multi-step analysis. This is not a paragraph of opinion — it is a structured investigation.

### Execution model

Spawn subagents for the persona analyses. **Respect system resource limits** — never spawn more than 3 persona agents simultaneously (the system limit is 4 processes, and one is needed for the orchestrator). Run in waves:

- Wave 1: Personas 1-3 (parallel)
- Wave 2: Personas 4-6 (parallel, after Wave 1 completes)
- Wave 3: Personas 7-9 (parallel, after Wave 2 completes)
- Wave 4: Persona 10 (solo, after Wave 3 completes)

### Codebase grounding (code/product tasks only)

When the idea being evaluated is about **code, architecture, product features, or technical decisions** within a codebase (not abstract strategy or business-only questions), persona agents must ground their analysis in the actual code.

**Detection**: If the Socratic interview surfaces file paths, service names, API endpoints, database schemas, or references to specific code modules, this is a code/product task.

**What to include in subagent prompts for code tasks**:
1. Tell each persona agent which files to read for grounded analysis. Include 3-5 relevant file paths based on the idea being evaluated (e.g., the service being changed, the routes affected, the config files, the test files).
2. Add this instruction to the subagent prompt: "Before starting your analysis, read the following files to ground your evaluation in the actual implementation. Reference specific line numbers, function names, and code patterns in your analysis. Do not speculate about what the code does — read it."
3. Different personas should read different files based on their concern axis:
   - Engineering personas: source code, architecture files, test files
   - Product personas: UI components, API contracts, user-facing routes
   - Security personas: auth middleware, validation logic, secret management
   - Ops personas: Dockerfile, terraform, CI/CD workflows, health checks

**What NOT to do**: Do not add codebase reading instructions for pure strategy, business model, go-to-market, or non-code decisions. If the user is evaluating "should we pivot to enterprise" that doesn't need file reads.

### Subagent prompt template

Each subagent receives the full context from the Socratic interview and performs the following steps:

```
You are roleplaying as: [Persona Role Title]
Your background: [2-3 sentences establishing this persona's worldview, priorities, and experience]
Your primary concern axis: [What you fundamentally care about]

[IF CODE/PRODUCT TASK — include this block:]
Before starting your analysis, read these files to ground your evaluation in the actual implementation:
- [file path 1 — relevant to this persona's concern axis]
- [file path 2]
- [file path 3]
Reference specific code, line numbers, and patterns in your analysis. Do not speculate — read the code.
[END CODE/PRODUCT BLOCK]

You are evaluating the following idea:
[Full idea summary from Phase 1]

Context and constraints:
[All context gathered from Socratic interview]

Perform the following analysis steps. Be thorough — each step should be substantive, not performative.

## Step 1: First Reaction (Gut Check)
What is your immediate, instinctive reaction to this idea? Don't filter it.
What excites you? What worries you? What confuses you?

## Step 2: Stakeholder Impact Analysis
How does this idea affect YOU specifically?
- What changes for you if this succeeds?
- What changes for you if this fails?
- What would you need to see to feel confident about this?
- What would make you actively resist this?

## Step 3: Assumption Audit
List every assumption the idea makes that relates to your domain.
For each assumption, rate it:
- VALIDATED: Evidence exists that this is true
- PLAUSIBLE: Reasonable but unproven
- RISKY: Could easily be wrong
- DANGEROUS: Likely wrong and the idea depends on it

## Step 4: Risk Assessment
Identify 3-5 risks from your perspective. For each:
- What is the risk?
- How likely is it? (Low / Medium / High)
- How severe if it materializes? (Low / Medium / High / Catastrophic)
- What would mitigation look like?
- What is the early warning signal that this risk is materializing?

## Step 5: Opportunity Identification
What opportunities does this idea create that the proposer might not see?
What adjacent possibilities open up?
What would make this idea 10x better from your perspective?

## Step 6: Final Verdict
- SUPPORT: You believe this should proceed (with your noted caveats)
- CONDITIONAL: You support it only if specific conditions are met (list them)
- OPPOSE: You believe this should not proceed (explain why)
- ABSTAIN: You don't have enough information to judge (explain what's missing)

Provide your verdict with a confidence level (Low / Medium / High) and a 1-paragraph summary of your position.
```

### Collecting results

As each wave completes, read the subagent outputs and store them. Do not summarize or edit the persona outputs — preserve them in full for the final report.

---

## Phase 4: 10th Man Designation

After all 10 persona analyses are complete, review the results.

### Selection criteria (per the theory)

The 10th Man Rule states that if there is consensus, someone MUST dissent. The selection works as follows:

1. **Check for natural dissent.** If one persona already gave an "OPPOSE" verdict while the other 9 support or conditionally support, that persona is the natural 10th Man. Strengthen their case — they need to build a thorough, rigorous counter-argument, not just state objections.

2. **If consensus is unanimous (all support/conditional):** Assign the 10th Man role to the persona who is **most negatively impacted** by the idea. Even if they voted SUPPORT, they must now reverse their position and argue against the consensus. Their job is to assume the other 9 are wrong and find the case for why.

3. **If multiple personas oppose:** The 10th Man is the one whose opposition, if correct, would have the most catastrophic consequences. The most dangerous blind spot is the one with the highest blast radius.

### 10th Man Deep Dive

The designated 10th Man must now produce a thorough counter-case. This is not a restatement of their risks — it is a structured argument for why the idea should NOT proceed. Spawn a dedicated subagent for this:

```
You were previously [Persona Role Title] and you [supported/conditionally supported/opposed] this idea.

You have now been designated the 10th Man. Per the 10th Man Rule: you must assume the other 9 are wrong. Regardless of your previous position, you must now build the strongest possible case AGAINST this idea proceeding.

Your task is not to be contrarian for sport. It is to find the truth that consensus is hiding. The 9 others may have fallen prey to groupthink, confirmation bias, sunk cost thinking, or simple optimism bias. Your job is to cut through that.

## Counter-Case Structure

### 1. The Core Thesis
State in 2-3 sentences why this idea will fail or cause harm. Be specific and falsifiable.

### 2. The Hidden Assumptions
Identify the 3 most dangerous assumptions the group is making. For each:
- What is the assumption?
- Why does the group believe it? (What cognitive bias is at play?)
- What evidence contradicts it?
- What would the world look like if this assumption is wrong?

### 3. The Failure Scenario
Write a detailed, plausible narrative of how this idea fails. Not a worst-case fantasy — a realistic sequence of events that leads to failure. Include:
- The triggering event
- The cascade of consequences
- Why the team didn't see it coming
- The ultimate outcome

### 4. Historical Parallels
Identify 2-3 real-world examples where a similar idea, approach, or assumption led to failure. What can we learn from them?

### 5. The Steel-Manned Alternative
If not this idea, then what? Propose an alternative approach that addresses the same problem but avoids the failure modes you've identified. This prevents the 10th Man from being purely destructive.

### 6. Conditions for Reconsideration
Under what specific, measurable conditions would you withdraw your objection? What evidence would you need to see? This ensures the dissent is intellectually honest, not just stubbornness.
```

---

## Phase 5: Final Report

Compile everything into a structured report. The report should be written to a markdown file in the current working directory.

### Report Structure

```markdown
# 10th Man Analysis: [Idea Title]

**Date:** [date]
**Idea Owner:** [user]
**Analysis Depth:** [number of Socratic rounds] rounds, [number of personas] personas

---

## Executive Summary

[3-5 sentences: What is the idea, what did the panel find, and what is the 10th Man exception?]

---

## The Idea

[Full idea description as confirmed in Phase 1]

### Context & Constraints
[All context from the Socratic interview]

### Key Assumptions Identified
[Bulleted list of assumptions surfaced during the interview]

---

## The Panel

| # | Persona | Primary Concern | Verdict | Confidence |
|---|---------|----------------|---------|------------|
| 1 | [Role] | [Concern axis] | [SUPPORT/CONDITIONAL/OPPOSE/ABSTAIN] | [H/M/L] |
| ... | ... | ... | ... | ... |
| 10 | [Role] **[10TH MAN]** | [Concern axis] | **OPPOSE (designated)** | [H/M/L] |

### Consensus Summary
- **Support:** [N] personas
- **Conditional:** [N] personas (conditions: ...)
- **Oppose:** [N] personas
- **Abstain:** [N] personas

---

## Detailed Persona Analyses

### Persona 1: [Role Title]
[Full multi-step analysis from Phase 3]

[...repeat for all 10...]

---

## THE 10TH MAN EXCEPTION

> **Designated 10th Man:** [Persona Role Title]
> **Designation Reason:** [Why this persona was chosen — natural dissent / most negatively impacted / highest blast radius]

[Full counter-case from Phase 4, presented prominently and distinctly from the other analyses]

---

## Synthesis & Recommendations

### Where the Panel Agrees
[Common themes across personas that support the idea]

### Where the Panel Diverges
[Key points of disagreement and why they exist]

### Critical Risks (Cross-Persona)
[Risks that multiple personas flagged — these are the highest-signal concerns]

### The 10th Man's Strongest Point
[The single most compelling argument from the 10th Man's counter-case — the one thing the idea owner must address before proceeding]

### Recommended Next Steps
Based on the full analysis:
1. [Action item — what to validate first]
2. [Action item — what to de-risk]
3. [Action item — what to prototype/test]
4. [Action item — what decision to make and by when]

---

## Appendix: Assumption Audit (All Personas)

| Assumption | Rated By | Rating | Notes |
|-----------|----------|--------|-------|
| [assumption] | [persona] | [VALIDATED/PLAUSIBLE/RISKY/DANGEROUS] | [notes] |

```

### Presentation

After writing the report file, present a concise summary to the user:

1. The overall panel sentiment (how many support vs oppose)
2. The 10th Man's core thesis (2-3 sentences)
3. The single most important thing to address before proceeding
4. Where the report file was saved

Ask: "Want me to dive deeper into any persona's perspective, or explore the 10th Man's counter-case further?"

---

## Important Principles

1. **No performative dissent.** The 10th Man's job is not to be annoying or contrarian for sport. It is to find the truth that consensus hides. The counter-case must be rigorous and falsifiable.

2. **Personas must be specific.** Not "a customer" but "a Series B startup CTO evaluating this against building in-house." Specificity produces insight; generality produces platitudes.

3. **The interview matters most.** A shallow understanding of the idea produces shallow analysis from all 10 personas. Invest heavily in Phase 1. If the user is impatient, explain that the quality of the output depends directly on the depth of the input.

4. **Respect the user's time.** The Socratic interview should be thorough but not tedious. If the user gives a comprehensive initial description, adapt — skip questions they've already answered. Read the room.

5. **The report is a tool, not a verdict.** The 10th Man Analysis does not decide whether an idea should proceed. It gives the idea owner the information they need to decide with eyes open. Present findings, not judgments.

---

## Subskill: tenth-man-exec (Executive Mode)

**Trigger phrases:** `/tenth-man-exec`, "executive panel review", "mini panel review", "quick tenth man"

This is a standalone subskill that can be invoked in two scenarios:

1. **After any generated report** — when the user has just produced a plan, design doc, architecture decision, or analysis via another skill (e.g., /plan-eng-review, /plan-ceo-review, /office-hours, /design-consultation), offer:
   > "Want this report stress-tested by a panel? I can run a `/tenth-man-exec` — a condensed 10-persona review without the full Socratic interview (since the report already provides context)."

2. **Standalone invocation** — the user runs `/tenth-man-exec` directly on any document, plan, or idea already described in the conversation.

### How tenth-man-exec differs from full /tenth-man

| Aspect | Full /tenth-man | /tenth-man-exec |
|--------|----------------|-----------------|
| Socratic interview | 3-4 rounds of questions | Skipped. Uses existing context (report, plan, or conversation) |
| Persona selection | User reviews and can swap | Auto-selected, no confirmation step |
| Per-persona output | Full 6-step analysis (gut check, impact, assumptions, risks, opportunities, verdict) | Condensed: 1 paragraph position + verdict + top risk + top opportunity |
| 10th Man deep dive | Full counter-case with failure scenario, historical parallels, steel-manned alternative | Condensed: core thesis (2-3 sentences) + strongest counterpoint + conditions for reconsideration |
| Subagent waves | 4 waves (3+3+3+1) | 2 waves (5+5) — still parallel, just bigger batches |
| Report | Full markdown file with all persona details | Condensed table + 10th Man summary. No separate file unless requested |
| Token cost | Heavy (~50K+ tokens) | Light (~15K tokens) |

### Execution flow

**Step 1: Context extraction**
Read the existing report/plan/document from the conversation. Extract:
- The core idea/decision being made
- Key constraints and tradeoffs
- Assumptions (explicit or implied)

Do NOT ask the user to re-explain. The context is already available.

**Step 2: Auto-select 10 personas**
Select 10 contextually relevant personas. Apply the same selection principles as full /tenth-man (cover value chain, include 2 distant personas, no duplicate concern axes). Do NOT present them for approval — just proceed.

**Step 3: Condensed panel run**

If the user requested a **mini run** (said "mini", "quick", "light", "condensed"), run the panel WITHOUT per-persona detail:

- Spawn 2 waves of 3 subagents each (respecting the 4-process limit)
- Each subagent produces ONLY:
  - Verdict: SUPPORT / CONDITIONAL / OPPOSE / ABSTAIN
  - Confidence: High / Medium / Low
  - Top risk (1 sentence)
  - Top opportunity (1 sentence)
- The 10th Man produces ONLY:
  - Core thesis (2-3 sentences)
  - Strongest counterpoint
  - Conditions for reconsideration

If the user requested a **full exec run** (no "mini" qualifier), include per-persona paragraphs but keep them to 1 paragraph each (not the full 6-step breakdown).

**Step 4: Synthesis**

Present results inline (no separate file) as:

```markdown
## Panel Review: [Title]

| # | Persona | Verdict | Confidence | Top Risk | Top Opportunity |
|---|---------|---------|------------|----------|-----------------|
| 1 | [Role] | SUPPORT | High | [1 sentence] | [1 sentence] |
| ... | ... | ... | ... | ... | ... |
| 10 | **[Role] [10TH MAN]** | **OPPOSE** | **High** | **[1 sentence]** | — |

**Consensus:** [N] support, [N] conditional, [N] oppose

### 10th Man Exception
> [Core thesis — 2-3 sentences explaining why the consensus might be wrong]

**Strongest counterpoint:** [The single most compelling argument against]

**Conditions for reconsideration:** [What evidence would change the 10th Man's mind]

### Recommended Actions
1. [What to validate before proceeding]
2. [What to de-risk]
3. [What to decide by when]
```

**Step 5: Offer escalation**

After presenting the exec summary, ask:
> "Want me to expand any persona's analysis, run the full /tenth-man with Socratic interview, or proceed with the plan as-is?"

### Integration with other skills

When another skill produces a report (plan-eng-review, plan-ceo-review, design-consultation, office-hours), that skill MAY offer to run `/tenth-man-exec` as a follow-up. The user can accept or decline. If accepted, this subskill runs using the report as context.

The key principle: `/tenth-man-exec` never blocks or gates another skill. It's always optional, always a follow-up, and always produces value even in its lightest form (the mini run verdict table).
