# Mobile QA Automation Plugin — Design Spec
**Date:** 2026-04-06
**Status:** Approved

## Overview

A standalone Claude Code plugin (`appium-mobile-qa`) that provides a multi-agent Mobile QA Automation system, deeply integrated with Appium MCP Server. Modeled after the superpowers plugin architecture — multiple skill files, each representing an isolated agent role, coordinated by an Orchestrator.

---

## 1. Plugin Identity

- **Name:** `appium-mobile-qa`
- **Namespace:** `appium-mobile-qa@local`
- **Entry skill:** `/mobile-qa`
- **Install path:** `~/.claude/plugins/local/appium-mobile-qa/`
- **Distribution:** Local first → Git repo (GitHub) for team sharing

---

## 2. Plugin File Structure

```
appium-mobile-qa/
├── plugin.json                    # Plugin manifest, skill registry
├── .mcp.json                      # @gavrix/appium-mcp auto-config
└── skills/
    ├── mobile-qa.md               # Orchestrator — entry point
    ├── agents/
    │   ├── analyst.md             # Reads source code, extracts business logic
    │   ├── designer.md            # Writes test_plan.md and test cases
    │   ├── scanner.md             # Uses MCP tools to map UI elements
    │   ├── coder.md               # Generates Java test code (POM pattern)
    │   ├── executor.md            # Runs tests, handles logs, self-healing loop
    │   └── reporter.md            # Aggregates results, screenshots, summary
    └── setup/
        └── init-project.md        # Scaffolds Java project structure
```

---

## 3. Agent Roles

| Agent | Trigger | Input | Output |
|---|---|---|---|
| **Orchestrator** | `/mobile-qa "Test X"` | User request | Plan + dispatches sub-agents |
| **Analyst** | Phase 1 | Mobile source dir | `docs/business_context.md` |
| **Designer** | Phase 2 | `business_context.md` | `docs/test_plan.md` |
| **Scanner** | Phase 3 | App running on device | `docs/element_map.json` |
| **Coder** | Phase 4 | `test_plan.md` + `element_map.json` | Java test files |
| **Executor** | Phase 5 | Test files | Pass/Fail + logs |
| **Reporter** | Phase 6 | Logs + screenshots | `reports/report.json`, `reports/summary.md` |

---

## 4. Workflow & Data Flow

### Phase 1 — Discovery
- Orchestrator receives user request: `/mobile-qa "Test login feature"`
- Dispatches **Analyst** agent to scan the mobile source directory
- Analyst detects platform (Flutter / React Native / Android Native / iOS Native / Cross-native)
- Analyst writes `business_context.md`
- **Human-in-the-loop gate:** Orchestrator presents plan summary, waits for user confirmation before proceeding

### Phase 2 — Design
- **Designer** reads `business_context.md`
- Writes detailed test scenarios and test cases to `docs/test_plan.md`

### Phase 3 — Element Mapping
- **Scanner** activates Appium MCP (`@gavrix/appium-mcp`)
- Calls `get_page_source` → parses UI hierarchy
- Locates elements using fallback strategy:
  1. `resource-id` (Android Native)
  2. `accessibility-id` (iOS, Flutter, React Native)
  3. `xpath` (last resort)
- Retries up to 3 times per element; on failure → **Human-in-the-loop gate**
- Writes `docs/element_map.json`

### Phase 4 — Implementation
- **Coder** reads `test_plan.md` + `element_map.json`
- Detects build tool: `pom.xml` → Maven, `build.gradle` → Gradle, neither → asks user
- Asks user once to choose test runner: TestNG or JUnit 5
- Generates Java test code following Page Object Model (POM)
- All output to `/appium_agent/project/tests/`

### Phase 5 — Execution & Self-Healing Loop
- **Executor** runs: `mvn test` or `gradle test`
- Parses output: PASSED / FAILED
- On FAILED: sends log back to **Coder** for auto-fix
- Loop maximum: 3 iterations; on 3rd failure → **Human-in-the-loop gate**

### Phase 6 — Final Report
- **Reporter** collects logs and screenshots (via `take_screenshot` MCP tool on failure)
- Writes `reports/report.json` and `reports/summary.md`

---

## 5. Project Output Isolation

All generated files are strictly contained within `/appium_agent/project/`:

```
/appium_agent/project/
├── docs/
│   ├── business_context.md
│   ├── test_plan.md
│   └── element_map.json
├── tests/
│   ├── pages/                  # Page Object classes (e.g. LoginPage.java)
│   ├── tests/                  # Test classes (e.g. LoginTest.java)
│   ├── utils/
│   │   └── AppiumConfig.java   # Driver setup, capabilities
│   └── pom.xml / build.gradle
└── reports/
    ├── report.json
    └── summary.md
```

**Hard rule:** Plugin must never write outside this path. Source code of the mobile project is read-only.

---

## 6. Technical Stack

- **Language:** Java
- **Test runners:** TestNG and JUnit 5 (user selects at project init)
- **Build tool:** Auto-detect (`pom.xml` → Maven, `build.gradle` → Gradle, else ask)
- **Appium client:** `io.appium:java-client` (latest stable)
- **MCP server:** `@gavrix/appium-mcp` v0.3.0+
- **Platform support:** Android + iOS (both)

---

## 7. MCP Integration

### Auto-configuration
The `init-project` skill injects the following into `~/.claude/settings.json`:

```json
{
  "mcpServers": {
    "appium": {
      "command": "npx",
      "args": ["-y", "@gavrix/appium-mcp"],
      "env": {
        "APPIUM_HOST": "localhost",
        "APPIUM_PORT": "4723"
      }
    }
  }
}
```

### MCP Tools Used by Scanner

| Tool | Purpose |
|---|---|
| `get_page_source` | Fetch XML UI hierarchy |
| `find_element` | Locate element by strategy |
| `click` | Tap element |
| `send_keys` | Enter text |
| `take_screenshot` | Capture screen on failure |
| `get_contexts` | Detect WebView vs Native (hybrid apps) |

---

## 8. Platform Detection Logic

```
Analyst scans source directory:
  pubspec.yaml present?           → Flutter  → FlutterFinder / accessibility-id
  package.json + metro config?    → React Native → accessibility-id preferred
  AndroidManifest.xml only?       → Android Native → resource-id preferred
  .xcodeproj only?                → iOS Native → accessibility-id / predicate string
  Both Android + iOS native?      → Cross-native → generate 2 capabilities profiles
```

---

## 9. Human-in-the-Loop Gates

| Gate | Trigger | Action |
|---|---|---|
| Post-Discovery | Orchestrator presents plan | User must confirm before Phase 2 starts |
| Element Not Found | Scanner fails 3 times on same element | Pause, describe element, ask user to locate manually |
| Manual Auth Required | OTP / captcha / biometric needed | Pause, instruct user to complete auth, resume |
| Self-Healing Exhausted | Executor/Coder loop fails 3 times | Pause, show error log, ask user for guidance |

---

## 10. Error Handling Protocols

| Scenario | Protocol |
|---|---|
| Appium server not running | Executor displays: "Run `appium server` to start Appium", stops cleanly |
| Session crash mid-test | Executor recreates session, retries current test case once |
| `@gavrix/appium-mcp` unreachable | Scanner fallback: `adb shell uiautomator dump` (Android) or `idb` (iOS) via Bash |
| No device/emulator found | List connected devices (`adb devices` / `xcrun simctl list`), ask user to select |
| Build tool not detected | Ask user: Maven or Gradle? Scaffold accordingly |
| Test file compilation error | Coder reads compiler output, fixes import/class issues, retries |

---

## 11. Distribution Plan

1. **Phase 1 (Local):** Develop and test in `~/.claude/plugins/local/appium-mobile-qa/`
2. **Phase 2 (Git):** Package as GitHub repo, installable via:
   ```
   claude plugin install github:<username>/appium-mobile-qa-plugin
   ```
3. **Plugin manifest** (`plugin.json`) follows Claude Code plugin spec, identical structure to superpowers
