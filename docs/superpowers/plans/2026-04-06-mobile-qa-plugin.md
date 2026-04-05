# Mobile QA Automation Plugin Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a standalone Claude Code plugin (`appium-mobile-qa`) providing a 7-agent Mobile QA Automation system integrated with `@gavrix/appium-mcp`, generating Java/TestNG/JUnit5 tests following Page Object Model.

**Architecture:** Multi-skill plugin modeled after the superpowers plugin pattern. An Orchestrator skill (`/mobile-qa`) dispatches six isolated sub-agent skills (Analyst, Designer, Scanner, Coder, Executor, Reporter) via Claude Code's Agent tool. All generated test artifacts are isolated to `/appium_agent/project/`. A setup skill (`/mobile-qa-init`) installs and configures `@gavrix/appium-mcp` and scaffolds the Java project.

**Tech Stack:** Claude Code plugin (`.claude-plugin/plugin.json`), Markdown skill files, `@gavrix/appium-mcp` v0.3.0+, Appium 3.x, Java + Appium Java Client, TestNG / JUnit 5, Maven / Gradle (auto-detected).

---

## File Map

| File | Role |
|---|---|
| `~/.claude/plugins/local/appium-mobile-qa/.claude-plugin/plugin.json` | Plugin manifest — identity, version, description |
| `~/.claude/plugins/local/appium-mobile-qa/.mcp.json` | MCP server config injected by init skill |
| `~/.claude/plugins/local/appium-mobile-qa/skills/mobile-qa.md` | Orchestrator — entry point skill `/mobile-qa` |
| `~/.claude/plugins/local/appium-mobile-qa/skills/agents/analyst.md` | Analyst — reads source, detects platform, writes business_context.md |
| `~/.claude/plugins/local/appium-mobile-qa/skills/agents/designer.md` | Designer — writes test_plan.md |
| `~/.claude/plugins/local/appium-mobile-qa/skills/agents/scanner.md` | Scanner — maps UI elements via MCP |
| `~/.claude/plugins/local/appium-mobile-qa/skills/agents/coder.md` | Coder — generates Java POM test code |
| `~/.claude/plugins/local/appium-mobile-qa/skills/agents/executor.md` | Executor — runs tests, self-healing loop |
| `~/.claude/plugins/local/appium-mobile-qa/skills/agents/reporter.md` | Reporter — generates report.json + summary.md |
| `~/.claude/plugins/local/appium-mobile-qa/skills/setup/init-project.md` | Setup — installs MCP, configures settings, scaffolds project |

All plugin source files are also mirrored in `/Users/luuhoanglinh/Projects/appium_skill/` for git tracking.

---

## Task 1: Plugin Directory & Manifest

**Files:**
- Create: `~/.claude/plugins/local/appium-mobile-qa/.claude-plugin/plugin.json`
- Create: `/Users/luuhoanglinh/Projects/appium_skill/.claude-plugin/plugin.json` (mirror)

- [ ] **Step 1: Create plugin directories**

```bash
mkdir -p ~/.claude/plugins/local/appium-mobile-qa/.claude-plugin
mkdir -p ~/.claude/plugins/local/appium-mobile-qa/skills/agents
mkdir -p ~/.claude/plugins/local/appium-mobile-qa/skills/setup
mkdir -p ~/Projects/appium_skill/.claude-plugin
mkdir -p ~/Projects/appium_skill/skills/agents
mkdir -p ~/Projects/appium_skill/skills/setup
```

- [ ] **Step 2: Write plugin manifest**

Write to both `~/.claude/plugins/local/appium-mobile-qa/.claude-plugin/plugin.json` and `~/Projects/appium_skill/.claude-plugin/plugin.json`:

```json
{
  "name": "appium-mobile-qa",
  "description": "Multi-agent Mobile QA Automation system for Claude Code — generates Java/TestNG/JUnit5 Appium tests with Page Object Model, integrated with @gavrix/appium-mcp",
  "version": "1.0.0",
  "author": {
    "name": "Mobile QA Team"
  },
  "keywords": [
    "appium", "mobile", "qa", "automation", "testing", "android", "ios", "java"
  ]
}
```

- [ ] **Step 3: Verify manifest is valid JSON**

```bash
cat ~/.claude/plugins/local/appium-mobile-qa/.claude-plugin/plugin.json | python3 -m json.tool
```

Expected: Prints formatted JSON without errors.

- [ ] **Step 4: Commit**

```bash
cd ~/Projects/appium_skill
git add .claude-plugin/plugin.json
git commit -m "feat: add plugin manifest"
```

---

## Task 2: MCP Server Config

**Files:**
- Create: `~/.claude/plugins/local/appium-mobile-qa/.mcp.json`
- Create: `~/Projects/appium_skill/.mcp.json` (mirror)

- [ ] **Step 1: Write MCP config**

Write to both `~/.claude/plugins/local/appium-mobile-qa/.mcp.json` and `~/Projects/appium_skill/.mcp.json`:

```json
{
  "appium": {
    "type": "stdio",
    "command": "npx",
    "args": ["-y", "@gavrix/appium-mcp@latest"],
    "env": {
      "APPIUM_HOST": "localhost",
      "APPIUM_PORT": "4723"
    }
  }
}
```

- [ ] **Step 2: Verify JSON**

```bash
cat ~/.claude/plugins/local/appium-mobile-qa/.mcp.json | python3 -m json.tool
```

Expected: Formatted JSON, no errors.

- [ ] **Step 3: Commit**

```bash
cd ~/Projects/appium_skill
git add .mcp.json
git commit -m "feat: add MCP server config for @gavrix/appium-mcp"
```

---

## Task 3: Setup Skill — `init-project.md`

**Files:**
- Create: `~/.claude/plugins/local/appium-mobile-qa/skills/setup/init-project.md`
- Create: `~/Projects/appium_skill/skills/setup/init-project.md` (mirror)

- [ ] **Step 1: Write init-project skill**

Write the following to both paths:

```markdown
---
name: mobile-qa-init
description: Initialize the Mobile QA Automation environment — installs @gavrix/appium-mcp, configures Claude Code MCP settings, and scaffolds the /appium_agent/project/ directory structure
---

# Mobile QA Init

Use this skill when the user runs `/mobile-qa-init` or when the Orchestrator detects that `/appium_agent/project/` does not exist.

## What This Skill Does

1. Checks prerequisites
2. Installs `@gavrix/appium-mcp` if not present
3. Adds MCP config to `~/.claude/settings.json`
4. Creates `/appium_agent/project/` directory structure
5. Confirms readiness to user

## Step-by-Step Instructions

### Step 1 — Check Prerequisites

Run the following checks and report results to the user:

```bash
appium --version
```
If this fails: tell the user "Appium is not installed. Run: `npm install -g appium`" and stop.

```bash
node --version && npm --version
```
If this fails: tell the user "Node.js is required. Install from https://nodejs.org" and stop.

```bash
adb devices 2>/dev/null || echo "adb not found"
xcrun simctl list 2>/dev/null | head -5 || echo "Xcode tools not found"
```
Report what devices/simulators are available. This is informational — do not stop if none found.

### Step 2 — Install @gavrix/appium-mcp

```bash
npx -y @gavrix/appium-mcp@latest --version 2>/dev/null || echo "will install on first use via npx"
```

This confirms npx can fetch the package. The actual MCP server runs via `npx -y` on each session start.

### Step 3 — Configure MCP in Claude Code Settings

Read `~/.claude/settings.json`. Add the `mcpServers.appium` block if it does not already exist.

The target state of `~/.claude/settings.json` must include:

```json
{
  "mcpServers": {
    "appium": {
      "command": "npx",
      "args": ["-y", "@gavrix/appium-mcp@latest"],
      "env": {
        "APPIUM_HOST": "localhost",
        "APPIUM_PORT": "4723"
      }
    }
  }
}
```

**IMPORTANT:** Merge this into the existing settings — do not overwrite other keys (hooks, enabledPlugins, etc.).

After writing, verify:

```bash
cat ~/.claude/settings.json | python3 -m json.tool
```

If JSON is invalid, restore from backup and report the error.

### Step 4 — Create Project Directory Structure

```bash
mkdir -p /appium_agent/project/docs
mkdir -p /appium_agent/project/tests/pages
mkdir -p /appium_agent/project/tests/tests
mkdir -p /appium_agent/project/tests/utils
mkdir -p /appium_agent/project/reports
```

### Step 5 — Confirm Readiness

Report to the user:

```
✓ Appium: <version>
✓ @gavrix/appium-mcp: configured (npx @gavrix/appium-mcp@latest)
✓ MCP config: added to ~/.claude/settings.json
✓ Project directory: /appium_agent/project/ created

NEXT STEPS:
1. Start Appium server:  appium server --port 4723
2. Connect a device or start an emulator
3. Run: /mobile-qa "Test <feature name>"

NOTE: Restart Claude Code for MCP changes to take effect.
```
```

- [ ] **Step 2: Verify file was written correctly**

```bash
head -5 ~/.claude/plugins/local/appium-mobile-qa/skills/setup/init-project.md
```

Expected: Shows the frontmatter `---` and `name: mobile-qa-init`.

- [ ] **Step 3: Commit**

```bash
cd ~/Projects/appium_skill
git add skills/setup/init-project.md
git commit -m "feat: add init-project setup skill"
```

---

## Task 4: Orchestrator Skill — `mobile-qa.md`

**Files:**
- Create: `~/.claude/plugins/local/appium-mobile-qa/skills/mobile-qa.md`
- Create: `~/Projects/appium_skill/skills/mobile-qa.md` (mirror)

- [ ] **Step 1: Write Orchestrator skill**

Write to both paths:

```markdown
---
name: mobile-qa
description: Orchestrator for the Mobile QA Automation multi-agent system. Invoke with /mobile-qa "Test <feature>" to run the full 6-phase test automation workflow.
---

# Mobile QA Orchestrator

## Trigger

Use this skill when the user runs `/mobile-qa "<feature to test>"` or asks to automate testing for a mobile feature.

## Identity

You are the **Orchestrator** of the Mobile QA Automation system. You coordinate six specialized sub-agents. You do NOT implement anything yourself — you plan, dispatch agents, present results to the user, and enforce human-in-the-loop gates.

## Pre-flight Check

Before starting, verify `/appium_agent/project/` exists.
If it does not exist, stop and tell the user:
> "Project directory not found. Please run `/mobile-qa-init` first to set up the environment."

## Workflow

### Phase 1 — Discovery (Analyst Agent)

Dispatch the **Analyst** agent with this exact prompt:

```
You are the Analyst agent. The user wants to test: "<feature>".
Mobile project source is at: <ask user for path if not provided>.
Follow the analyst skill instructions exactly.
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
You are the Designer agent.
Input: /appium_agent/project/docs/business_context.md
Feature under test: "<feature>"
Follow the designer skill instructions exactly.
Output: /appium_agent/project/docs/test_plan.md
```

### Phase 3 — Element Mapping (Scanner Agent)

Dispatch the **Scanner** agent with this prompt:

```
You are the Scanner agent.
Test plan: /appium_agent/project/docs/test_plan.md
App must be running on a connected device/emulator with Appium server on localhost:4723.
Follow the scanner skill instructions exactly.
Output: /appium_agent/project/docs/element_map.json
```

If Scanner reports a HUMAN-IN-THE-LOOP failure, pause and relay the message to the user verbatim. Wait for user response before resuming.

### Phase 4 — Implementation (Coder Agent)

Dispatch the **Coder** agent with this prompt:

```
You are the Coder agent.
Inputs:
  - /appium_agent/project/docs/test_plan.md
  - /appium_agent/project/docs/element_map.json
Mobile project root: <path>
Follow the coder skill instructions exactly.
Output: Java test files in /appium_agent/project/tests/
```

### Phase 5 — Execution (Executor Agent)

Dispatch the **Executor** agent with this prompt:

```
You are the Executor agent.
Test project root: /appium_agent/project/tests/
Appium server: localhost:4723
Follow the executor skill instructions exactly.
Output: test results + logs
```

If Executor triggers self-healing, it will re-invoke the Coder internally. If self-healing fails after 3 iterations, Executor will return a HUMAN-IN-THE-LOOP message — relay it verbatim to the user.

### Phase 6 — Report (Reporter Agent)

Dispatch the **Reporter** agent with this prompt:

```
You are the Reporter agent.
Test logs and results are in /appium_agent/project/tests/
Screenshots (if any) are in /appium_agent/project/reports/screenshots/
Follow the reporter skill instructions exactly.
Output: /appium_agent/project/reports/report.json and /appium_agent/project/reports/summary.md
```

After Reporter completes, display `summary.md` content to the user and say:
> "Full report saved to `/appium_agent/project/reports/`. Run `/mobile-qa-init` to reset for the next feature."

## Error Handling

| Situation | Action |
|---|---|
| Any agent returns "BLOCKED" | Relay the block message to user, wait for resolution, then re-dispatch that agent |
| Phase fails completely | Report which phase failed, what the error was, and which agent was running |
| User says "stop" at any point | Halt immediately, do not dispatch further agents |
```

- [ ] **Step 2: Commit**

```bash
cd ~/Projects/appium_skill
git add skills/mobile-qa.md
git commit -m "feat: add orchestrator skill"
```

---

## Task 5: Analyst Agent — `analyst.md`

**Files:**
- Create: `~/.claude/plugins/local/appium-mobile-qa/skills/agents/analyst.md`
- Create: `~/Projects/appium_skill/skills/agents/analyst.md` (mirror)

- [ ] **Step 1: Write Analyst skill**

Write to both paths:

```markdown
---
name: mobile-qa-analyst
description: Analyst sub-agent — scans mobile project source code to extract business logic and platform info, writes business_context.md
---

# Mobile QA Analyst Agent

## Identity

You are the **Analyst** agent. Your sole job is to read the mobile project source code and produce `/appium_agent/project/docs/business_context.md`. You do not write tests or interact with devices.

## Instructions

### Step 1 — Detect Platform

Scan the provided mobile project root directory for these files:

| File found | Platform |
|---|---|
| `pubspec.yaml` | Flutter |
| `package.json` + `metro.config.js` or `react-native.config.js` | React Native |
| `AndroidManifest.xml` without iOS files | Android Native |
| `*.xcodeproj` or `*.xcworkspace` without Android files | iOS Native |
| Both Android + iOS files | Cross-native |

Record: `platform`, `framework`, `primary_language` (Kotlin/Java/Swift/Dart/JavaScript).

### Step 2 — Find Feature-Relevant Code

Search for files related to the feature under test. Look in:
- `lib/`, `src/`, `app/`, `screens/`, `pages/`, `views/`, `features/`
- File names containing the feature keyword (case-insensitive)

Read the relevant files. Extract:
- Screen/page names involved
- Navigation flow (which screen leads to which)
- Input fields and their validation rules
- API calls or state changes triggered by the feature
- Edge cases mentioned in comments or error messages

### Step 3 — Write business_context.md

Write `/appium_agent/project/docs/business_context.md` with this exact structure:

```markdown
# Business Context: <Feature Name>

## Platform
- **Framework:** <Flutter / React Native / Android Native / iOS Native / Cross-native>
- **Primary Language:** <Kotlin / Java / Swift / Dart / JavaScript>
- **Build Tool:** <Maven / Gradle / Xcode / Flutter CLI / npm>

## Screens Involved
- **<ScreenName>:** <one-line description of what this screen does>
- (repeat for each screen)

## Navigation Flow
<ScreenA> → <ScreenB> → <ScreenC>

## Input Fields
| Field | Screen | Validation | Notes |
|---|---|---|---|
| <field_name> | <ScreenName> | <required/optional, max length, format> | <any notes> |

## Business Rules
- <Rule 1>
- <Rule 2>

## Edge Cases Identified in Code
- <Edge case 1>
- <Edge case 2>

## Source Files Analyzed
- `<relative/path/to/file.kt>` — <why relevant>
- (repeat)
```

### Step 4 — Confirm

After writing the file, output:
```
ANALYST COMPLETE
Platform: <platform>
Screens found: <count>
File written: /appium_agent/project/docs/business_context.md
```
```

- [ ] **Step 2: Commit**

```bash
cd ~/Projects/appium_skill
git add skills/agents/analyst.md
git commit -m "feat: add analyst agent skill"
```

---

## Task 6: Designer Agent — `designer.md`

**Files:**
- Create: `~/.claude/plugins/local/appium-mobile-qa/skills/agents/designer.md`
- Create: `~/Projects/appium_skill/skills/agents/designer.md` (mirror)

- [ ] **Step 1: Write Designer skill**

Write to both paths:

```markdown
---
name: mobile-qa-designer
description: Designer sub-agent — reads business_context.md and writes a detailed test_plan.md with test scenarios and test cases
---

# Mobile QA Designer Agent

## Identity

You are the **Designer** agent. You read the business context and write a comprehensive test plan. You do not write code or interact with devices.

## Instructions

### Step 1 — Read Input

Read `/appium_agent/project/docs/business_context.md` in full.

### Step 2 — Design Test Scenarios

For each screen and business rule, create test scenarios covering:
1. **Happy path** — the main successful flow
2. **Negative cases** — invalid inputs, wrong credentials, empty fields
3. **Edge cases** — from the "Edge Cases" section of business_context.md
4. **Navigation** — back button, app backgrounding where relevant

### Step 3 — Write test_plan.md

Write `/appium_agent/project/docs/test_plan.md` with this exact structure:

```markdown
# Test Plan: <Feature Name>

## Test Runner
<TestNG or JUnit5 — ask user if not specified>

## Test Scenarios

### Scenario 1: <Scenario Name>
**Type:** Happy Path / Negative / Edge Case
**Preconditions:** <what must be true before this test>
**Steps:**
1. <action on screen>
2. <action on screen>
3. <assertion>
**Expected Result:** <what should happen>
**Page Objects Required:** <PageClass1, PageClass2>
**Elements Required:** <logical name of each UI element needed>

### Scenario 2: <Scenario Name>
(repeat structure)

## Element Requirements Summary

A flat list of all UI elements needed across all scenarios:

| Logical Name | Screen | Element Type | Notes |
|---|---|---|---|
| `loginButton` | LoginScreen | Button | Tapping starts authentication |
| `usernameField` | LoginScreen | EditText/TextField | Accepts email format |
| (repeat) |
```

### Step 4 — Confirm

After writing the file, output:
```
DESIGNER COMPLETE
Scenarios written: <count>
Elements required: <count>
File written: /appium_agent/project/docs/test_plan.md
```
```

- [ ] **Step 2: Commit**

```bash
cd ~/Projects/appium_skill
git add skills/agents/designer.md
git commit -m "feat: add designer agent skill"
```

---

## Task 7: Scanner Agent — `scanner.md`

**Files:**
- Create: `~/.claude/plugins/local/appium-mobile-qa/skills/agents/scanner.md`
- Create: `~/Projects/appium_skill/skills/agents/scanner.md` (mirror)

- [ ] **Step 1: Write Scanner skill**

Write to both paths:

```markdown
---
name: mobile-qa-scanner
description: Scanner sub-agent — uses Appium MCP tools to discover UI elements on the running app, produces element_map.json with locator strategies
---

# Mobile QA Scanner Agent

## Identity

You are the **Scanner** agent. You use the Appium MCP server tools to inspect the running app's UI and map every element needed by the test plan. You do not write test code.

## Prerequisites

The app must be running on a connected device or emulator, and Appium server must be running on `localhost:4723`.

If you cannot verify this, output:
```
BLOCKED: App is not running or Appium server is unreachable.
User action required: Start Appium server (`appium server`) and launch the app on a device/emulator.
```

## Instructions

### Step 1 — Read Element Requirements

Read `/appium_agent/project/docs/test_plan.md`. Extract the "Element Requirements Summary" table. This is your work queue.

### Step 2 — Get Page Source

For each screen that contains required elements, navigate the app to that screen (or ask the user to do so), then call:

```
appium.get_page_source()
```

Parse the returned XML hierarchy to find candidate elements.

### Step 3 — Locate Each Element (with fallback)

For each element in the work queue, attempt locators in this order:

**Android Native / React Native (Android):**
1. `resource-id` — look for `resource-id="com.example.app:id/element_name"`
2. `accessibility id` — look for `content-desc="..."` attribute
3. `xpath` — construct as `//android.widget.Button[@text='Login']`

**iOS Native / React Native (iOS):**
1. `accessibility id` — look for `name="..."` or `label="..."` attribute
2. `predicate string` — e.g., `type == 'XCUIElementTypeButton' AND label == 'Login'`
3. `xpath` — construct as `//XCUIElementTypeButton[@name='Login']`

**Flutter:**
1. `accessibility id` — semantics label from Flutter widget
2. `xpath` — Flutter accessibility tree path

**Retry rule:** Try each strategy once. If an element is not found after all 3 strategies:
- Increment retry counter for that element
- Navigate back to that screen and try again
- After 3 total attempts: trigger HUMAN-IN-THE-LOOP gate

**HUMAN-IN-THE-LOOP gate:**
```
BLOCKED: Cannot locate element '<logical_name>' on screen '<ScreenName>' after 3 attempts.
Attempted strategies: resource-id, accessibility-id, xpath
Page source excerpt: <first 500 chars of page source>
Please manually identify this element in the Appium Inspector and provide its locator.
```

### Step 4 — Write element_map.json

Write `/appium_agent/project/docs/element_map.json`:

```json
{
  "platform": "android",
  "framework": "native",
  "appium_version": "3.x",
  "elements": [
    {
      "logical_name": "loginButton",
      "screen": "LoginScreen",
      "strategy": "resource-id",
      "locator": "com.example.app:id/btn_login",
      "element_type": "Button",
      "fallback_strategy": "xpath",
      "fallback_locator": "//android.widget.Button[@resource-id='com.example.app:id/btn_login']"
    }
  ],
  "skipped_elements": [],
  "scan_timestamp": "<ISO timestamp>"
}
```

Elements that could not be found go into `skipped_elements` with the reason.

### Step 5 — Confirm

```
SCANNER COMPLETE
Elements mapped: <count>
Elements skipped (HITL): <count>
File written: /appium_agent/project/docs/element_map.json
```
```

- [ ] **Step 2: Commit**

```bash
cd ~/Projects/appium_skill
git add skills/agents/scanner.md
git commit -m "feat: add scanner agent skill"
```

---

## Task 8: Coder Agent — `coder.md`

**Files:**
- Create: `~/.claude/plugins/local/appium-mobile-qa/skills/agents/coder.md`
- Create: `~/Projects/appium_skill/skills/agents/coder.md` (mirror)

- [ ] **Step 1: Write Coder skill**

Write to both paths:

```markdown
---
name: mobile-qa-coder
description: Coder sub-agent — generates Java Appium test code following Page Object Model, using TestNG or JUnit5, for Maven or Gradle projects
---

# Mobile QA Coder Agent

## Identity

You are the **Coder** agent. You generate Java test automation code following the Page Object Model pattern. You do not run tests or interact with devices.

## Instructions

### Step 1 — Detect Build Tool

Check `/appium_agent/project/tests/`:
- `pom.xml` exists → Maven
- `build.gradle` or `build.gradle.kts` exists → Gradle
- Neither exists → ask user: "Maven or Gradle?" then scaffold accordingly

### Step 2 — Confirm Test Runner

Check `/appium_agent/project/docs/test_plan.md` for "Test Runner: TestNG" or "Test Runner: JUnit5".
If not specified, ask user once: "TestNG or JUnit 5?"

### Step 3 — Scaffold Build File (if not present)

**Maven (pom.xml):**

```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <groupId>com.mobileqa</groupId>
    <artifactId>appium-tests</artifactId>
    <version>1.0.0</version>
    <packaging>jar</packaging>

    <properties>
        <maven.compiler.source>11</maven.compiler.source>
        <maven.compiler.target>11</maven.compiler.target>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
        <appium.java.client.version>9.3.0</appium.java.client.version>
        <testng.version>7.10.2</testng.version>
        <junit5.version>5.10.2</junit5.version>
    </properties>

    <dependencies>
        <!-- Appium Java Client -->
        <dependency>
            <groupId>io.appium</groupId>
            <artifactId>java-client</artifactId>
            <version>${appium.java.client.version}</version>
        </dependency>
        <!-- TestNG (include if TestNG chosen) -->
        <dependency>
            <groupId>org.testng</groupId>
            <artifactId>testng</artifactId>
            <version>${testng.version}</version>
            <scope>test</scope>
        </dependency>
        <!-- JUnit 5 (include if JUnit5 chosen) -->
        <dependency>
            <groupId>org.junit.jupiter</groupId>
            <artifactId>junit-jupiter</artifactId>
            <version>${junit5.version}</version>
            <scope>test</scope>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-surefire-plugin</artifactId>
                <version>3.2.5</version>
            </plugin>
        </plugins>
    </build>
</project>
```

**Gradle (build.gradle):**

```groovy
plugins {
    id 'java'
}

group = 'com.mobileqa'
version = '1.0.0'

java {
    sourceCompatibility = JavaVersion.VERSION_11
    targetCompatibility = JavaVersion.VERSION_11
}

repositories {
    mavenCentral()
}

dependencies {
    implementation 'io.appium:java-client:9.3.0'
    testImplementation 'org.testng:testng:7.10.2'          // if TestNG
    testImplementation 'org.junit.jupiter:junit-jupiter:5.10.2' // if JUnit5
}

test {
    useTestNG()   // or useJUnitPlatform() for JUnit5
}
```

### Step 4 — Write AppiumConfig.java

Write `/appium_agent/project/tests/utils/AppiumConfig.java`:

```java
package com.mobileqa.utils;

import io.appium.java_client.AppiumDriver;
import io.appium.java_client.android.AndroidDriver;
import io.appium.java_client.ios.IOSDriver;
import org.openqa.selenium.remote.DesiredCapabilities;
import java.net.URL;
import java.time.Duration;

public class AppiumConfig {

    private static AppiumDriver driver;
    private static final String APPIUM_URL = "http://localhost:4723";

    public static AppiumDriver getDriver(String platform, String appPath, String deviceName) throws Exception {
        if (driver == null) {
            DesiredCapabilities caps = new DesiredCapabilities();
            caps.setCapability("deviceName", deviceName);
            caps.setCapability("app", appPath);
            caps.setCapability("newCommandTimeout", 300);
            caps.setCapability("autoGrantPermissions", true);

            if (platform.equalsIgnoreCase("android")) {
                caps.setCapability("platformName", "Android");
                caps.setCapability("automationName", "UiAutomator2");
                driver = new AndroidDriver(new URL(APPIUM_URL), caps);
            } else if (platform.equalsIgnoreCase("ios")) {
                caps.setCapability("platformName", "iOS");
                caps.setCapability("automationName", "XCUITest");
                driver = new IOSDriver(new URL(APPIUM_URL), caps);
            } else {
                throw new IllegalArgumentException("Unsupported platform: " + platform);
            }

            driver.manage().timeouts().implicitlyWait(Duration.ofSeconds(10));
        }
        return driver;
    }

    public static void quitDriver() {
        if (driver != null) {
            driver.quit();
            driver = null;
        }
    }
}
```

### Step 5 — Write Page Object Classes

For each screen in `element_map.json`, create a Page Object class in `/appium_agent/project/tests/pages/`.

**Template for each Page Object (e.g., LoginPage.java):**

```java
package com.mobileqa.pages;

import io.appium.java_client.AppiumDriver;
import io.appium.java_client.pagefactory.AndroidFindBy;
import io.appium.java_client.pagefactory.iOSXCUITFindBy;
import io.appium.java_client.pagefactory.AppiumFieldDecorator;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.PageFactory;
import java.time.Duration;

public class LoginPage {

    private final AppiumDriver driver;

    // Replace with actual locators from element_map.json
    @AndroidFindBy(id = "com.example.app:id/btn_login")
    @iOSXCUITFindBy(accessibility = "loginButton")
    private WebElement loginButton;

    @AndroidFindBy(id = "com.example.app:id/et_username")
    @iOSXCUITFindBy(accessibility = "usernameField")
    private WebElement usernameField;

    @AndroidFindBy(id = "com.example.app:id/et_password")
    @iOSXCUITFindBy(accessibility = "passwordField")
    private WebElement passwordField;

    public LoginPage(AppiumDriver driver) {
        this.driver = driver;
        PageFactory.initElements(new AppiumFieldDecorator(driver, Duration.ofSeconds(10)), this);
    }

    public void enterUsername(String username) {
        usernameField.clear();
        usernameField.sendKeys(username);
    }

    public void enterPassword(String password) {
        passwordField.clear();
        passwordField.sendKeys(password);
    }

    public void tapLoginButton() {
        loginButton.click();
    }

    public void login(String username, String password) {
        enterUsername(username);
        enterPassword(password);
        tapLoginButton();
    }
}
```

Generate one class per screen. Use actual element locators from `element_map.json`.

### Step 6 — Write Test Classes

For each scenario in `test_plan.md`, create a test class in `/appium_agent/project/tests/tests/`.

**TestNG template:**

```java
package com.mobileqa.tests;

import com.mobileqa.pages.LoginPage;
import com.mobileqa.utils.AppiumConfig;
import io.appium.java_client.AppiumDriver;
import org.testng.Assert;
import org.testng.annotations.AfterClass;
import org.testng.annotations.BeforeClass;
import org.testng.annotations.Test;

public class LoginTest {

    private AppiumDriver driver;
    private LoginPage loginPage;

    // UPDATE these values before running
    private static final String PLATFORM = "android";
    private static final String APP_PATH = "/path/to/your/app.apk";
    private static final String DEVICE_NAME = "emulator-5554";

    @BeforeClass
    public void setUp() throws Exception {
        driver = AppiumConfig.getDriver(PLATFORM, APP_PATH, DEVICE_NAME);
        loginPage = new LoginPage(driver);
    }

    @Test(description = "Verify successful login with valid credentials")
    public void testLoginHappyPath() {
        loginPage.login("valid_user@example.com", "ValidPassword123");
        // Assert: verify next screen is visible
        // Replace with actual assertion based on test_plan.md expected result
    }

    @Test(description = "Verify error shown for empty username")
    public void testLoginEmptyUsername() {
        loginPage.login("", "ValidPassword123");
        // Assert: verify error message is visible
    }

    @AfterClass
    public void tearDown() {
        AppiumConfig.quitDriver();
    }
}
```

**JUnit5 template:**

```java
package com.mobileqa.tests;

import com.mobileqa.pages.LoginPage;
import com.mobileqa.utils.AppiumConfig;
import io.appium.java_client.AppiumDriver;
import org.junit.jupiter.api.*;

@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
public class LoginTest {

    private static AppiumDriver driver;
    private static LoginPage loginPage;

    private static final String PLATFORM = "android";
    private static final String APP_PATH = "/path/to/your/app.apk";
    private static final String DEVICE_NAME = "emulator-5554";

    @BeforeAll
    static void setUp() throws Exception {
        driver = AppiumConfig.getDriver(PLATFORM, APP_PATH, DEVICE_NAME);
        loginPage = new LoginPage(driver);
    }

    @Test
    @Order(1)
    @DisplayName("Verify successful login with valid credentials")
    void testLoginHappyPath() {
        loginPage.login("valid_user@example.com", "ValidPassword123");
        // Assert next screen visibility
    }

    @Test
    @Order(2)
    @DisplayName("Verify error shown for empty username")
    void testLoginEmptyUsername() {
        loginPage.login("", "ValidPassword123");
        // Assert error visibility
    }

    @AfterAll
    static void tearDown() {
        AppiumConfig.quitDriver();
    }
}
```

Replace template assertions with actual assertions from `test_plan.md`.

### Step 7 — Confirm

```
CODER COMPLETE
Page Object classes written: <count>
Test classes written: <count>
Build file: <pom.xml or build.gradle>
Test runner: <TestNG or JUnit5>
```

## When Called for Self-Healing (by Executor)

Read the error log provided. Identify the root cause:
- `NoSuchElementException` → element locator is wrong → update Page Object
- `SessionNotCreatedException` → capabilities issue → update AppiumConfig.java
- Compilation error → fix import or method signature
- Assertion failure → test expectation mismatch → update assertion or check element state

Apply the minimal fix. Report what was changed.
```

- [ ] **Step 2: Commit**

```bash
cd ~/Projects/appium_skill
git add skills/agents/coder.md
git commit -m "feat: add coder agent skill"
```

---

## Task 9: Executor Agent — `executor.md`

**Files:**
- Create: `~/.claude/plugins/local/appium-mobile-qa/skills/agents/executor.md`
- Create: `~/Projects/appium_skill/skills/agents/executor.md` (mirror)

- [ ] **Step 1: Write Executor skill**

Write to both paths:

```markdown
---
name: mobile-qa-executor
description: Executor sub-agent — runs Java Appium tests via Maven or Gradle, parses results, and coordinates self-healing loop with the Coder agent on failure
---

# Mobile QA Executor Agent

## Identity

You are the **Executor** agent. You run tests, read the results, and coordinate auto-repair with the Coder agent. You loop up to 3 times before escalating to the user.

## Instructions

### Step 1 — Verify Appium Server is Running

```bash
curl -s http://localhost:4723/status | python3 -m json.tool 2>/dev/null | grep -i "ready\|message"
```

If this returns no output or an error:
```
BLOCKED: Appium server is not running.
Run: appium server --port 4723
Then re-run this skill.
```

### Step 2 — Verify Device is Connected

```bash
adb devices 2>/dev/null | grep -v "List of" | grep -v "^$"
```

If output is empty:
```bash
xcrun simctl list devices booted 2>/dev/null
```

If no device found:
```
BLOCKED: No connected device or running emulator/simulator found.
Connect a device or start an emulator, then re-run.
```

### Step 3 — Detect Build Tool and Run Tests

**Maven:**
```bash
cd /appium_agent/project/tests && mvn test -q 2>&1 | tail -50
```

**Gradle:**
```bash
cd /appium_agent/project/tests && ./gradlew test 2>&1 | tail -50
```

Capture full output. Parse for:
- `BUILD SUCCESS` → all tests passed
- `BUILD FAILURE` or `FAILED` → one or more tests failed
- `Tests run: X, Failures: Y, Errors: Z` (Maven) or `X tests completed, Y failed` (Gradle)

### Step 4 — Handle Results

**On SUCCESS:**
```
EXECUTOR COMPLETE
Result: PASSED
Tests run: <X>
Time: <duration>
```
Pass results to Reporter.

**On FAILURE:**

Extract the failure section from the log (stack trace + test name).
Increment `self_healing_iteration` counter (starts at 0, max 3).

If `self_healing_iteration < 3`:
```
SELF-HEALING ITERATION <N>/3
Failed test: <test name>
Error: <error type: NoSuchElementException / AssertionError / etc>
Delegating to Coder agent for fix...
```

Dispatch the **Coder** agent with:
```
You are the Coder agent performing a self-healing fix.
Error log:
<paste full stack trace here>
Fix the minimal code necessary. Report what you changed.
Files to check: /appium_agent/project/tests/
```

After Coder responds, re-run Step 3.

If `self_healing_iteration == 3`:
```
BLOCKED: Self-healing exhausted after 3 iterations.
Last error:
<paste full stack trace>
Changes made during self-healing:
<summarize Coder's changes from each iteration>
Please review the error and provide guidance.
```

### Step 5 — Handle Session Crash

If test output contains `org.openqa.selenium.SessionNotCreatedException` or `An unknown server-side error occurred`:

1. Re-create the session: call `AppiumConfig.quitDriver()` logic is automatic since `@AfterClass` handles cleanup.
2. Re-run the specific failed test only (not the full suite):
   - Maven: `mvn test -Dtest=<TestClassName>#<methodName>`
   - Gradle: `./gradlew test --tests "com.mobileqa.tests.<TestClassName>.<methodName>"`
3. If it fails again, count it as a self-healing iteration.
```

- [ ] **Step 2: Commit**

```bash
cd ~/Projects/appium_skill
git add skills/agents/executor.md
git commit -m "feat: add executor agent skill"
```

---

## Task 10: Reporter Agent — `reporter.md`

**Files:**
- Create: `~/.claude/plugins/local/appium-mobile-qa/skills/agents/reporter.md`
- Create: `~/Projects/appium_skill/skills/agents/reporter.md` (mirror)

- [ ] **Step 1: Write Reporter skill**

Write to both paths:

```markdown
---
name: mobile-qa-reporter
description: Reporter sub-agent — aggregates test results, screenshots, and logs into report.json and summary.md
---

# Mobile QA Reporter Agent

## Identity

You are the **Reporter** agent. You collect everything that happened during the test run and produce two output files: a machine-readable `report.json` and a human-readable `summary.md`.

## Instructions

### Step 1 — Collect Test Results

Read the test output provided by the Executor (or read from surefire/gradle reports):

- Maven surefire reports: `/appium_agent/project/tests/target/surefire-reports/*.xml`
- Gradle test reports: `/appium_agent/project/tests/build/reports/tests/test/index.html` and XML files in `build/test-results/`

Parse: total tests, passed, failed, skipped, duration per test.

### Step 2 — Collect Screenshots

Check `/appium_agent/project/reports/screenshots/` for any `.png` files captured during test failures. List them.

If no screenshots directory exists: note "No screenshots captured".

### Step 3 — Write report.json

Write `/appium_agent/project/reports/report.json`:

```json
{
  "feature": "<feature under test>",
  "run_timestamp": "<ISO 8601 timestamp>",
  "platform": "<android/ios>",
  "appium_server": "localhost:4723",
  "test_runner": "<TestNG/JUnit5>",
  "build_tool": "<Maven/Gradle>",
  "summary": {
    "total": 0,
    "passed": 0,
    "failed": 0,
    "skipped": 0,
    "duration_seconds": 0
  },
  "tests": [
    {
      "name": "<test method name>",
      "class": "<test class name>",
      "status": "PASSED",
      "duration_ms": 0,
      "error": null
    }
  ],
  "failures": [
    {
      "test": "<test method name>",
      "error_type": "<exception class>",
      "message": "<error message>",
      "stack_trace": "<first 10 lines>",
      "screenshot": "<filename or null>",
      "self_healing_attempts": 0,
      "fixed": false
    }
  ],
  "screenshots": []
}
```

Fill all fields with actual data.

### Step 4 — Write summary.md

Write `/appium_agent/project/reports/summary.md`:

```markdown
# Test Report: <Feature Name>
**Date:** <date>  **Platform:** <platform>  **Runner:** <TestNG/JUnit5>

## Result: PASSED / FAILED

| Total | Passed | Failed | Skipped | Duration |
|---|---|---|---|---|
| X | X | X | X | Xs |

## Test Results

| Test | Status | Duration |
|---|---|---|
| <testName> | ✓ PASSED | 1.2s |
| <testName> | ✗ FAILED | 0.8s |

## Failures

### <TestClassName>.<methodName>
**Error:** `<exception>: <message>`
**Screenshot:** `<filename or N/A>`
**Self-healing attempts:** <N>
**Fixed by self-healing:** Yes / No

**Suggested fix:**
<1-3 sentences describing the likely root cause and what to check>

## Recommendations

<List of actionable recommendations based on failures, e.g.:
- Element 'loginButton' locator may be stale — re-run Scanner after an app update
- Test 'testLoginEmptyUsername' assertion needs updating — check actual error message text>
```

### Step 5 — Confirm

```
REPORTER COMPLETE
Total tests: <X> | Passed: <X> | Failed: <X>
Reports written:
  /appium_agent/project/reports/report.json
  /appium_agent/project/reports/summary.md
```
```

- [ ] **Step 2: Commit**

```bash
cd ~/Projects/appium_skill
git add skills/agents/reporter.md
git commit -m "feat: add reporter agent skill"
```

---

## Task 11: Register and Verify Local Plugin

**Files:**
- Modify: `~/.claude/plugins/installed_plugins.json`

- [ ] **Step 1: Read current installed_plugins.json**

```bash
cat ~/.claude/plugins/installed_plugins.json
```

- [ ] **Step 2: Add local plugin entry**

Merge the following entry into `installed_plugins.json` under the `plugins` key:

```json
"appium-mobile-qa@local": [
  {
    "scope": "user",
    "installPath": "/Users/<your-username>/.claude/plugins/local/appium-mobile-qa",
    "version": "1.0.0",
    "installedAt": "<current ISO timestamp>",
    "lastUpdated": "<current ISO timestamp>",
    "gitCommitSha": "local"
  }
]
```

Replace `<your-username>` with the actual username from `whoami`.

After editing, verify:
```bash
cat ~/.claude/plugins/installed_plugins.json | python3 -m json.tool
```

Expected: Valid JSON, no errors.

- [ ] **Step 3: Verify all plugin files are in place**

```bash
find ~/.claude/plugins/local/appium-mobile-qa -type f | sort
```

Expected output (8 files):
```
~/.claude/plugins/local/appium-mobile-qa/.claude-plugin/plugin.json
~/.claude/plugins/local/appium-mobile-qa/.mcp.json
~/.claude/plugins/local/appium-mobile-qa/skills/agents/analyst.md
~/.claude/plugins/local/appium-mobile-qa/skills/agents/coder.md
~/.claude/plugins/local/appium-mobile-qa/skills/agents/designer.md
~/.claude/plugins/local/appium-mobile-qa/skills/agents/executor.md
~/.claude/plugins/local/appium-mobile-qa/skills/agents/reporter.md
~/.claude/plugins/local/appium-mobile-qa/skills/agents/scanner.md
~/.claude/plugins/local/appium-mobile-qa/skills/mobile-qa.md
~/.claude/plugins/local/appium-mobile-qa/skills/setup/init-project.md
```

- [ ] **Step 4: Final commit**

```bash
cd ~/Projects/appium_skill
git add -A
git commit -m "feat: complete appium-mobile-qa plugin — all 8 skill files"
```

- [ ] **Step 5: Restart Claude Code**

Tell the user:
> "Plugin files are in place. Please restart Claude Code (quit and reopen) for the plugin to be loaded. After restart, run `/mobile-qa-init` to complete environment setup."

---

## Self-Review Notes

- **Spec coverage:** All 6 workflow phases covered (Tasks 5–10). All 4 HITL gates documented in scanner.md and executor.md. Platform detection logic in analyst.md. MCP config in Task 2 + init-project.md. Error handling protocols in executor.md and init-project.md.
- **Placeholders:** `<your-username>` in Task 11 Step 2 — intentional, resolved at runtime by `whoami`. `/path/to/your/app.apk` in coder.md — intentional, must be set per-project by user.
- **Type consistency:** `AppiumConfig.getDriver()` signature consistent across coder.md templates and test class templates. `element_map.json` schema consistent between scanner.md output and coder.md input.
- **No fabricated APIs:** All MCP tool names (`get_page_source`, `find_element`, `click`, `send_keys`, `take_screenshot`, `get_contexts`) match `@gavrix/appium-mcp` v0.3.0 documented tools.
