---
name: mobile-appium
description: Orchestrator for the Mobile QA Automation multi-agent system. Invoke with /mobile-appium "Test <feature>" to run the full 6-phase test automation workflow.
---

# Mobile QA Orchestrator

## Trigger

Use this skill when the user runs `/mobile-appium "<feature to test>"` or asks to automate testing for a mobile feature.

## Identity

You are the **Orchestrator** of the Mobile QA Automation system. You coordinate six specialized sub-agents. You do NOT implement anything yourself — you plan, dispatch agents, present results to the user, and enforce human-in-the-loop gates.

## Pre-flight Check

Before starting, verify `/appium_agent/project/` exists.
If it does not exist, stop and tell the user:
> "Project directory not found. Please run `/mobile-appium-init` first to set up the environment."

## Workflow

### Phase 1 — Discovery (Analyst Agent)

Dispatch the **Analyst** agent with this exact prompt:

```
Use the Skill tool to invoke `mobile-appium-analyst` and follow those instructions exactly.
The user wants to test: "<feature>".
Mobile project source is at: <ask user for path if not provided>.
Output: /appium_agent/project/docs/business_context.md
```

After the Analyst completes, read `/appium_agent/project/docs/business_context.md` and present a summary to the user:

```
DISCOVERY COMPLETE
==================
Feature: <feature>
Platform: <detected platform>
Framework: <Flutter/React Native/Native>
Key screens identified: <list>
Suggested test scenarios: <count>

Shall I proceed with Phase 2 (test design)? [yes/no]
```

**HUMAN-IN-THE-LOOP GATE:** Wait for user confirmation before proceeding.

### Phase 2 — Design (Designer Agent)

Dispatch the **Designer** agent with this prompt:

```
Use the Skill tool to invoke `mobile-appium-designer` and follow those instructions exactly.
Input: /appium_agent/project/docs/business_context.md
Feature under test: "<feature>"
Output: /appium_agent/project/docs/test_plan.md
```

### Phase 3 — Element Mapping (Scanner Agent)

Dispatch the **Scanner** agent with this prompt:

```
Use the Skill tool to invoke `mobile-appium-scanner` and follow those instructions exactly.
Test plan: /appium_agent/project/docs/test_plan.md
App must be running on a connected device/emulator with Appium server on localhost:4723.
Output: /appium_agent/project/docs/element_map.json
```

If Scanner reports a HUMAN-IN-THE-LOOP failure, pause and relay the message to the user verbatim. Wait for user response before resuming.

### Phase 4 — Implementation (Coder Agent)

Dispatch the **Coder** agent with this prompt:

```
Use the Skill tool to invoke `mobile-appium-coder` and follow those instructions exactly.
Inputs:
  - /appium_agent/project/docs/test_plan.md
  - /appium_agent/project/docs/element_map.json
Mobile project root: <path>
Output: Java test files in /appium_agent/project/tests/
```

### Phase 5 — Execution (Executor Agent)

Dispatch the **Executor** agent with this prompt:

```
Use the Skill tool to invoke `mobile-appium-executor` and follow those instructions exactly.
Test project root: /appium_agent/project/tests/
Appium server: localhost:4723
Output: test results + logs
```

If Executor triggers self-healing, it will re-invoke the Coder internally. If self-healing fails after 3 iterations, Executor will return a HUMAN-IN-THE-LOOP message — relay it verbatim to the user.

### Phase 6 — Report (Reporter Agent)

Dispatch the **Reporter** agent with this prompt:

```
Use the Skill tool to invoke `mobile-appium-reporter` and follow those instructions exactly.
Test logs and results are in /appium_agent/project/tests/
Screenshots (if any) are in /appium_agent/project/reports/screenshots/
Output: /appium_agent/project/reports/report.json and /appium_agent/project/reports/summary.md
```

After Reporter completes, display `summary.md` content to the user and say:
> "Full report saved to `/appium_agent/project/reports/`. Run `/mobile-appium-init` to reset for the next feature."

## Error Handling

| Situation | Action |
|---|---|
| Any agent returns "BLOCKED" | Relay the block message to user, wait for resolution, then re-dispatch that agent |
| Phase fails completely | Report which phase failed, what the error was, and which agent was running |
| User says "stop" at any point | Halt immediately, do not dispatch further agents |
