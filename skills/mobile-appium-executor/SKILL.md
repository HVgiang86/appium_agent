---
name: mobile-appium-executor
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

If output is empty, check for iOS:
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
cd /appium_agent/project/tests && mvn test 2>&1 | tail -80
```

**Gradle:**
```bash
cd /appium_agent/project/tests && ./gradlew test 2>&1 | tail -80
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

Dispatch the **Coder** agent with this prompt:
```
Use the Skill tool to invoke `mobile-appium-coder` and follow those instructions exactly.
You are performing a self-healing fix.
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
<summarize Coder changes from each iteration>
Please review the error and provide guidance.
```

### Step 5 — Handle Session Crash

If test output contains `org.openqa.selenium.SessionNotCreatedException` or `An unknown server-side error occurred`:

1. The `@AfterClass` / `@AfterAll` teardown will have already called `AppiumConfig.quitDriver()`.
2. Re-run the specific failed test only (not the full suite):
   - Maven: `mvn test -Dtest=<TestClassName>#<methodName> 2>&1 | tail -50`
   - Gradle: `./gradlew test --tests "com.mobileqa.tests.<TestClassName>.<methodName>" 2>&1 | tail -50`
3. If it fails again, count it as a self-healing iteration.
