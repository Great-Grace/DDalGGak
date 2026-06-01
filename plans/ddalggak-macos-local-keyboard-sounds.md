# DDalGGak macOS Local Keyboard Sounds

## TL;DR
> Summary:      Build a native SwiftPM macOS menu-bar utility that plays selected built-in keyboard switch sounds on privacy-safe global keypress observation, fully locally.
> Deliverables: SwiftPM package and tests; core/adapters architecture; local generated sound profiles; macOS input/audio adapters; SwiftUI/AppKit UI; deterministic diagnostics; `.app` packaging; Apple paid-account distribution notes.
> Effort:       Large
> Risk:         Medium - macOS TCC permissions and Developer ID distribution cannot be bypassed; the plan must verify permission-denied behavior and stop at pre-distribution without paid credentials.

## Scope
### Must have
- Preserve and finish the existing partial scaffold: `Package.swift` already exists with macOS 13, `DDalGGakCore`, `DDalGGakApp`, and `DDalGGakCoreTests` (`Package.swift:1`, `Package.swift:7`, `Package.swift:20`).
- Add a `DDalGGakMac` target for macOS-only adapters while keeping `DDalGGakCore` free of AppKit, SwiftUI, AVFoundation, CoreGraphics, and Foundation networking APIs.
- Keep the final package SwiftPM-first and native macOS: SwiftUI/AppKit UI, CoreGraphics event tap or equivalent global key observation, and AVFoundation audio playback.
- Provide built-in, local-only sound profiles matching the current tests unless deliberately revised by a TDD task: `Brown Switch`, `Blue Switch`, and `Deep Clack` (`Tests/DDalGGakCoreTests/SoundProfileCatalogTests.swift:13`).
- Play sounds on physical key-down events and modifier-down transitions; ignore key-up and auto-repeat by default, matching the current ULW edge criterion (`.omo/ulw-loop/019e7eda-8587-7f41-bb7e-2de2f084a00e/goals.json:25`).
- Never persist typed characters or event text. Persist only selected profile, enabled state, and non-sensitive aggregate diagnostics.
- Prewarm audio resources before key events: no file decoding, graph construction, or profile synthesis on the event hot path.
- Include a deterministic diagnostics/smoke mode that simulates key events and emits JSON evidence without requiring Input Monitoring permission.
- Include real macOS permission UX for Input Monitoring/Accessibility states and a denied-permission path that is useful and testable.
- Produce a local `.app` and `.zip` package without paid Apple Developer credentials.
- Document that public outside-Mac-App-Store distribution requires paid Apple Developer Program or Enterprise Program membership, Developer ID signing, hardened runtime, and notarization.
- Capture evidence under `.omo/ulw-loop/evidence/`, matching the active ULW objective (`.omo/ulw-loop/019e7eda-8587-7f41-bb7e-2de2f084a00e/goals.json:46`).

### Must NOT have (guardrails, anti-slop, scope boundaries)
- Do not add network calls, cloud services, telemetry upload, update checks, remote sound downloads, or third-party package dependencies.
- Do not log, display, serialize, or persist typed characters, Unicode scalars, key names derived from text, or full key histories.
- Do not implement Windows behavior in this milestone; only keep interfaces portable enough for a later Windows adapter.
- Do not require paid Developer ID credentials for build, test, smoke, or local package acceptance.
- Do not claim notarization, Gatekeeper-friendly public distribution, TestFlight, Mac App Store distribution, or Sparkle-style updates are complete.
- Do not use UI tests or QA steps that require a human to grant macOS privacy permission. If TCC permission is absent, the required binary result is a correct denied-permission state.
- Do not enable App Sandbox unless a separate task proves global input observation still works with the chosen entitlement set.
- Do not replace existing user/worker files casually. Existing tests in `Tests/DDalGGakCoreTests/` are prior workspace changes and must be preserved or intentionally updated under TDD.

## Verification strategy
> Zero human intervention - all verification is agent-executed.
- Test decision: TDD + XCTest through SwiftPM. Every implementation task writes/updates tests first and captures a failing RED transcript before implementation, then captures a GREEN transcript after implementation.
- QA policy: every task has agent-executed scenarios. macOS GUI checks use computer-use/OS-level automation or deterministic smoke mode; real TCC grant is not assumed.
- Evidence: `evidence/task-<N>-<slug>.<ext>`. Store actual files under `.omo/ulw-loop/evidence/` and mirror or symlink to `evidence/` if the executor keeps a top-level evidence directory.
- Core gates used across tasks:
  - `swift test`
  - `swift build -c release`
  - `bash Scripts/package_app.sh`
  - `bash Scripts/qa_smoke.sh --profile blue --simulate-key-count 12 --latency-log .omo/ulw-loop/evidence/c001-latency.json`
  - `bash -lc '! rg -n "(URLSession|NSURLConnection|NWConnection|Network\\.|CFNetwork|https?://)" Package.swift Sources Tests'`

## Execution strategy
### Parallel execution waves
> Target 5-8 tasks per wave. <3 per wave (except final) = under-splitting.
> Extract shared dependencies as Wave-1 tasks to maximize parallelism.

Wave 1 (no dependencies):
- Task 1: Align scaffold, git, package targets, and evidence directories with the live workspace
- Task 2: Write architecture and privacy contracts
- Task 3: Write Apple distribution boundary docs
- Task 4: Add deterministic QA/evidence harness contract
- Task 5: Normalize existing TDD tests and naming decisions

Wave 2 (after Wave 1):
- Task 6: depends [1, 5]
- Task 7: depends [1, 5, 6]
- Task 8: depends [1, 2, 6]
- Task 9: depends [1, 2, 6]
- Task 10: depends [1, 4, 6, 8]

Wave 3 (after Wave 2):
- Task 11: depends [1, 2, 7, 8]
- Task 12: depends [1, 2, 8, 9]
- Task 13: depends [1, 2, 3, 6, 9]
- Task 14: depends [1, 6, 8, 9, 11, 12, 13]
- Task 15: depends [4, 10, 14]

Wave 4 (after Wave 3):
- Task 16: depends [3, 14, 15]
- Task 17: depends [10, 14, 16]
- Task 18: depends [2, 3, 15, 16, 17]

Critical path: Task 1 -> Task 6 -> Task 8 -> Task 11 -> Task 14 -> Task 16 -> Task 17 -> Task 18

### Dependency matrix
| Task | Depends on | Blocks | Can parallelize with |
|------|------------|--------|----------------------|
| 1    | none       | 6, 7, 8, 9, 10, 11, 12, 13, 14, 16 | 2, 3, 4, 5 |
| 2    | none       | 8, 9, 11, 12, 13, 18 | 1, 3, 4, 5 |
| 3    | none       | 13, 16, 18 | 1, 2, 4, 5 |
| 4    | none       | 10, 15, 17 | 1, 2, 3, 5 |
| 5    | none       | 6, 7 | 1, 2, 3, 4 |
| 6    | 1, 5       | 7, 8, 9, 10, 13, 14 | 3, 4 |
| 7    | 1, 5, 6    | 11 | 8, 9, 10 |
| 8    | 1, 2, 6    | 10, 11, 12, 14 | 7, 9 |
| 9    | 1, 2, 6    | 12, 13, 14 | 7, 8, 10 |
| 10   | 1, 4, 6, 8 | 15, 17 | 7, 9 |
| 11   | 1, 2, 7, 8 | 14 | 12, 13 |
| 12   | 1, 2, 8, 9 | 14 | 11, 13 |
| 13   | 1, 2, 3, 6, 9 | 14 | 11, 12 |
| 14   | 1, 6, 8, 9, 11, 12, 13 | 15, 16, 17 | none |
| 15   | 4, 10, 14 | 16, 18 | none |
| 16   | 3, 14, 15 | 17, 18 | none |
| 17   | 10, 14, 16 | 18 | none |
| 18   | 2, 3, 15, 16, 17 | final | none |

## Todos
> Implementation + Test = ONE task. Never separate.
> Every task MUST have: References + Acceptance Criteria + QA Scenarios + Commit.

- [ ] 1. Align scaffold, git, package targets, and evidence directories

  What to do: Treat the current workspace as partially scaffolded, not empty. Initialize a git repository if absent. Update `Package.swift` to keep `.macOS(.v13)`, keep `DDalGGakCore`, keep executable product `DDalGGak`, add a `DDalGGakMac` library target, add `DDalGGakMacTests`, and add a `DDalGGakDiagnostics` executable target for smoke/diagnostics. Create only empty or minimal compile-safe entry files needed for targets, plus `.gitignore`, `Docs/`, `Scripts/`, `Resources/`, `evidence/`, and `.omo/ulw-loop/evidence/`. Do not implement feature behavior beyond compile-safe placeholders.
  Must NOT do: Do not delete existing tests. Do not change deployment target to macOS 14. Do not add external package dependencies.

  Parallelization: Can parallel: YES | Wave 1 | Blocks: [6, 7, 8, 9, 10, 11, 12, 13, 14, 16] | Blocked by: []

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `Package.swift:1` - current Swift tools version is 6.3.
  - Pattern:  `Package.swift:7` - current deployment target is macOS 13; keep it because `MenuBarExtra` is available on macOS 13 and this avoids an unexplained target bump.
  - Pattern:  `Package.swift:20` - current targets exist but lack `DDalGGakMac`, diagnostics, and mac adapter tests.
  - Pattern:  `.omo/drafts/keycap.md:17` - original research said no source/test conventions, but the live workspace now has partial tests; preserve live files.
  - Test:     `Tests/DDalGGakCoreTests/SoundProfileCatalogTests.swift:4` - existing XCTest style to preserve.
  - External: `https://docs.swift.org/package-manager/PackageDescription/PackageDescription.html` - SwiftPM package target/product API.

  Acceptance criteria (agent-executable only):
  - [ ] `git rev-parse --is-inside-work-tree` exits 0 after initialization.
  - [ ] `swift package describe > .omo/ulw-loop/evidence/task-1-scaffold-describe.txt` exits 0 and lists `DDalGGakCore`, `DDalGGakMac`, `DDalGGak`, `DDalGGakDiagnostics`, `DDalGGakCoreTests`, and `DDalGGakMacTests`.
  - [ ] `bash -lc 'test -d Sources/DDalGGakCore && test -d Sources/DDalGGakMac && test -d Sources/DDalGGakApp && test -d Sources/DDalGGakDiagnostics && test -d Tests/DDalGGakCoreTests && test -d Tests/DDalGGakMacTests && test -d Docs && test -d Scripts && test -d .omo/ulw-loop/evidence'` exits 0.
  - [ ] RED/GREEN evidence files exist: `.omo/ulw-loop/evidence/task-1-scaffold-red.txt` and `.omo/ulw-loop/evidence/task-1-scaffold-green.txt`.

  QA scenarios (MANDATORY - task incomplete without these):
  > Name the exact tool AND its exact invocation - not "verify it works". Browser use: use Chrome to drive the page; if Chrome is not available, download and use agent-browser (https://github.com/vercel-labs/agent-browser). Computer use: OS-level GUI automation for a non-browser desktop app.
  ```
  Scenario: package graph is valid
    Tool:     bash
    Steps:    swift package describe | tee .omo/ulw-loop/evidence/task-1-scaffold.txt
    Expected: Exit 0 and evidence contains DDalGGakMac and DDalGGakDiagnostics.
    Evidence: evidence/task-1-scaffold.txt

  Scenario: no source tree was accidentally removed
    Tool:     bash
    Steps:    bash -lc 'test -f Tests/DDalGGakCoreTests/SoundProfileCatalogTests.swift && test -f Tests/DDalGGakCoreTests/SoundProfileRenderingTests.swift && test -f Tests/DDalGGakCoreTests/KeyPressRoutingTests.swift'
    Expected: Exit 0.
    Evidence: evidence/task-1-scaffold-preserve.txt
  ```

  Commit: YES | Message: `chore(scaffold): align swiftpm package targets` | Files: [`Package.swift`, `.gitignore`, `Sources/DDalGGakCore`, `Sources/DDalGGakMac`, `Sources/DDalGGakApp`, `Sources/DDalGGakDiagnostics`, `Tests/DDalGGakMacTests`, `Docs`, `Scripts`, `evidence`]

- [ ] 2. Write architecture and privacy contracts

  What to do: Add `Docs/Architecture.md` and `Docs/Privacy.md`. Document the module boundary: `DDalGGakCore` owns profiles, settings, key event policy, router, and protocols; `DDalGGakMac` owns CoreGraphics, AVFoundation, AppKit/System Settings helpers, and UserDefaults/file adapters; `DDalGGakApp` owns SwiftUI/AppKit composition; `DDalGGakDiagnostics` owns deterministic smoke mode. Document that `DDalGGakCore` must not import AppKit, SwiftUI, AVFoundation, CoreGraphics, Network, or Foundation networking APIs. Document that no typed text, Unicode, or key history is stored.
  Must NOT do: Do not write feature source code in this task except doc-test helpers if needed. Do not describe Windows as implemented.

  Parallelization: Can parallel: YES | Wave 1 | Blocks: [8, 9, 11, 12, 13, 18] | Blocked by: []

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `.omo/drafts/keycap.md:13` - native SwiftPM plus AppKit/SwiftUI/AVFoundation/CoreGraphics is the chosen platform stack.
  - Pattern:  `.omo/drafts/keycap.md:14` - platform-independent core plus macOS adapters is a confirmed technical decision.
  - Pattern:  `.omo/ulw-loop/brief.md:15` - implementation must be transparent, local-only, and avoid storing typed characters.
  - API/Type: future `Sources/DDalGGakCore/Ports.swift` - protocols to document before implementation.
  - External: `https://developer.apple.com/documentation/coregraphics/quartz_event_services` - official event tap family.
  - External: `https://developer.apple.com/documentation/avfaudio/avaudioengine` - official AVAudioEngine API family.

  Acceptance criteria (agent-executable only):
  - [ ] `bash -lc 'test -f Docs/Architecture.md && test -f Docs/Privacy.md'` exits 0.
  - [ ] `rg -n "DDalGGakCore|DDalGGakMac|DDalGGakApp|DDalGGakDiagnostics|typed characters|local-only" Docs/Architecture.md Docs/Privacy.md | tee .omo/ulw-loop/evidence/task-2-docs-grep.txt` exits 0.
  - [ ] `bash -lc '! rg -n "(URLSession|NWConnection|NSURLConnection|CFNetwork|remote sound|telemetry upload)" Docs/Architecture.md Docs/Privacy.md'` exits 0.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: architecture guardrails are present
    Tool:     bash
    Steps:    rg -n "Core must not import|Mac adapters|future Windows|diagnostics" Docs/Architecture.md | tee .omo/ulw-loop/evidence/task-2-architecture.txt
    Expected: Exit 0 and all four phrases are present.
    Evidence: evidence/task-2-architecture.txt

  Scenario: privacy doc forbids typed text storage
    Tool:     bash
    Steps:    rg -n "Do not store typed characters|Do not persist key history|selected profile|enabled state" Docs/Privacy.md | tee .omo/ulw-loop/evidence/task-2-privacy.txt
    Expected: Exit 0 and all required privacy rules are present.
    Evidence: evidence/task-2-privacy.txt
  ```

  Commit: YES | Message: `docs(architecture): define local core and mac adapters` | Files: [`Docs/Architecture.md`, `Docs/Privacy.md`]

- [ ] 3. Write Apple distribution boundary docs

  What to do: Add `Docs/Distribution.md`. State the exact milestone boundary: local development, local `.app`, ad-hoc/local signing, and pre-distribution package are in scope; public Developer ID/notarized distribution is not complete without paid Apple Developer Program or Apple Developer Enterprise Program membership. Include current Apple links for membership comparison, Developer ID, signing for Gatekeeper, and notarization. Include commands a future paid-account release would run, but label them "not executed in this milestone".
  Must NOT do: Do not claim notarization was performed. Do not require paid credentials in acceptance.

  Parallelization: Can parallel: YES | Wave 1 | Blocks: [13, 16, 18] | Blocked by: []

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `.omo/drafts/keycap.md:7` - user requested investigation into paid Apple Developer account avoidance.
  - Pattern:  `.omo/drafts/keycap.md:19` - prior research found Developer ID outside Mac App Store requires membership, certificate, and notarization.
  - Pattern:  `.omo/ulw-loop/brief.md:27` - free account supports local development/self-running workflows.
  - Pattern:  `.omo/ulw-loop/brief.md:28` - public outside-store distribution requires Developer ID signing and notarization.
  - External: `https://developer.apple.com/programs/` - Apple Developer Program overview.
  - External: `https://developer.apple.com/support/compare-memberships/` - free account vs paid membership capability comparison.
  - External: `https://developer.apple.com/support/developer-id/` - Developer ID distribution requirements.
  - External: `https://developer.apple.com/developer-id/` - Developer ID signing and Gatekeeper flow.
  - External: `https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution` - notarization requirements.

  Acceptance criteria (agent-executable only):
  - [ ] `bash -lc 'test -f Docs/Distribution.md'` exits 0.
  - [ ] `rg -n "Developer ID|notarization|hardened runtime|Apple Developer Program|paid|pre-distribution|not executed" Docs/Distribution.md | tee .omo/ulw-loop/evidence/task-3-distribution-grep.txt` exits 0.
  - [ ] `bash -lc '! rg -n "notarization complete|public release ready|Gatekeeper-friendly release complete" Docs/Distribution.md'` exits 0.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: paid-account boundary is explicit
    Tool:     bash
    Steps:    rg -n "paid Apple Developer Program|Developer ID certificate|notarization.*not executed|pre-distribution" Docs/Distribution.md | tee .omo/ulw-loop/evidence/task-3-paid-boundary.txt
    Expected: Exit 0 and each boundary phrase appears.
    Evidence: evidence/task-3-paid-boundary.txt

  Scenario: official Apple sources are cited
    Tool:     bash
    Steps:    rg -n "developer.apple.com/(programs|support/compare-memberships|support/developer-id|developer-id|documentation/security/notarizing-macos-software-before-distribution)" Docs/Distribution.md | tee .omo/ulw-loop/evidence/task-3-apple-links.txt
    Expected: Exit 0 with at least four official Apple URLs.
    Evidence: evidence/task-3-apple-links.txt
  ```

  Commit: YES | Message: `docs(distribution): document developer id paid boundary` | Files: [`Docs/Distribution.md`]

- [ ] 4. Add deterministic QA and evidence harness contract

  What to do: Add `Docs/QA.md` and placeholder executable shell scripts `Scripts/qa_smoke.sh`, `Scripts/qa_privacy_audit.sh`, and `Scripts/qa_gui_launch.sh`. The scripts may initially print "not implemented" and exit non-zero until their owning tasks implement them, but their options and evidence paths must be documented now. Define the final smoke command contract: `--profile`, `--simulate-key-count`, `--latency-log`, `--event-log`, and `--deny-permission-mode`.
  Must NOT do: Do not rely on human-granted Input Monitoring permission for deterministic QA. Do not make scripts pass before behavior exists.

  Parallelization: Can parallel: YES | Wave 1 | Blocks: [10, 15, 17] | Blocked by: []

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `.omo/ulw-loop/019e7eda-8587-7f41-bb7e-2de2f084a00e/goals.json:17` - happy-path evidence requires tests, package, smoke mode, latency JSON, app launch, and screenshot.
  - Pattern:  `.omo/ulw-loop/019e7eda-8587-7f41-bb7e-2de2f084a00e/goals.json:25` - edge/privacy evidence requires corrupted settings, denied permission, ignored key-up/autorepeat, modifier down, and no typed-character payload.
  - Pattern:  `.omo/ulw-loop/019e7eda-8587-7f41-bb7e-2de2f084a00e/goals.json:33` - regression evidence requires build, package, codesign verify, and distribution docs.
  - API/Type: future `Sources/DDalGGakDiagnostics` - CLI target that implements the documented contract.

  Acceptance criteria (agent-executable only):
  - [ ] `bash -lc 'test -x Scripts/qa_smoke.sh && test -x Scripts/qa_privacy_audit.sh && test -x Scripts/qa_gui_launch.sh && test -f Docs/QA.md'` exits 0.
  - [ ] `rg -n -- "--profile|--simulate-key-count|--latency-log|--event-log|--deny-permission-mode" Docs/QA.md Scripts/qa_smoke.sh | tee .omo/ulw-loop/evidence/task-4-contract.txt` exits 0.
  - [ ] `bash -lc 'Scripts/qa_smoke.sh --help > .omo/ulw-loop/evidence/task-4-help.txt || true; rg -n "--simulate-key-count" .omo/ulw-loop/evidence/task-4-help.txt'` exits 0.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: QA contract is discoverable
    Tool:     bash
    Steps:    Scripts/qa_smoke.sh --help | tee .omo/ulw-loop/evidence/task-4-smoke-help.txt || true
    Expected: Evidence contains --profile, --simulate-key-count, and --latency-log.
    Evidence: evidence/task-4-smoke-help.txt

  Scenario: incomplete QA scripts do not falsely pass
    Tool:     bash
    Steps:    bash -lc 'if Scripts/qa_smoke.sh --profile blue --simulate-key-count 1 --latency-log /tmp/keycap.json; then exit 1; else exit 0; fi'
    Expected: Exit 0 until Task 10 implements diagnostics behavior.
    Evidence: evidence/task-4-incomplete-script.txt
  ```

  Commit: YES | Message: `test(qa): define deterministic smoke harness` | Files: [`Docs/QA.md`, `Scripts/qa_smoke.sh`, `Scripts/qa_privacy_audit.sh`, `Scripts/qa_gui_launch.sh`]

- [ ] 5. Normalize existing TDD tests and naming decisions

  What to do: Reconcile the existing tests with final scope before implementing source. Keep `Brown Switch`, `Blue Switch`, and `Deep Clack` as the required first built-in profiles unless there is a deliberate test update in this task. Expand tests to name the final key policy: key-down and modifier-down play, key-up and auto-repeat do not, typed-character payloads do not exist. Capture RED output before creating production types.
  Must NOT do: Do not make source changes in this task beyond minimal compile placeholders already owned by Task 1. Do not leave tests expecting profile names that docs contradict.

  Parallelization: Can parallel: YES | Wave 1 | Blocks: [6, 7] | Blocked by: []

  References (executor has NO interview context - be exhaustive):
  - Test:     `Tests/DDalGGakCoreTests/SoundProfileCatalogTests.swift:5` - existing catalog test.
  - Test:     `Tests/DDalGGakCoreTests/SoundProfileRenderingTests.swift:5` - existing waveform rendering test with sample count expectation.
  - Test:     `Tests/DDalGGakCoreTests/KeyPressRoutingTests.swift:5` - existing key press policy test.
  - Pattern:  `.omo/ulw-loop/019e7eda-8587-7f41-bb7e-2de2f084a00e/goals.json:25` - edge/privacy criterion requires autorepeat ignored and no typed-character payload.

  Acceptance criteria (agent-executable only):
  - [ ] `swift test --filter DDalGGakCoreTests > .omo/ulw-loop/evidence/task-5-tests-red.txt` fails before production implementation with missing core types or intentionally failing assertions.
  - [ ] `rg -n "Brown Switch|Blue Switch|Deep Clack|autorepeat|keyUp|modifier|typed" Tests/DDalGGakCoreTests | tee .omo/ulw-loop/evidence/task-5-test-names.txt` exits 0.
  - [ ] No test asserts on captured character strings: `bash -lc '! rg -n "character|String\\(|typedText|unicode" Tests/DDalGGakCoreTests || rg -n "no typed|typed-character" Tests/DDalGGakCoreTests'` exits 0.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: RED tests prove missing behavior before source
    Tool:     bash
    Steps:    swift test --filter DDalGGakCoreTests > .omo/ulw-loop/evidence/task-5-red.txt 2>&1
    Expected: Exit non-zero and evidence includes missing DDalGGakCore symbols or failing final-scope assertions.
    Evidence: evidence/task-5-red.txt

  Scenario: final naming is consistent across tests and docs
    Tool:     bash
    Steps:    rg -n "Brown Switch|Blue Switch|Deep Clack" Tests Docs | tee .omo/ulw-loop/evidence/task-5-naming.txt
    Expected: Exit 0 and no contradictory profile set such as Blue Click/Brown Tactile is present.
    Evidence: evidence/task-5-naming.txt
  ```

  Commit: YES | Message: `test(core): lock profile and key policy expectations` | Files: [`Tests/DDalGGakCoreTests`, `Docs/Architecture.md`, `Docs/QA.md`]

- [ ] 6. Implement core domain models, settings, and ports

  What to do: In `DDalGGakCore`, implement value types and protocols only: `SoundProfile`, `SoundProfileCatalog`, `RenderedWaveform`, `KeyPressEvent`, `KeyPressPhase`, `KeyPressTriggerPolicy`, `KeySoundPlaying`, `KeyEventObserving`, `SettingsStore`, `DDalGGakSettings`, and `Clock` or timing abstractions needed for diagnostics. Implement settings defaults and corrupted-settings fallback through a testable store abstraction. Keep all platform APIs out of `DDalGGakCore`.
  Must NOT do: Do not import AppKit, SwiftUI, AVFoundation, CoreGraphics, Network, or Foundation networking APIs in `Sources/DDalGGakCore`.

  Parallelization: Can parallel: YES | Wave 2 | Blocks: [7, 8, 9, 10, 13, 14] | Blocked by: [1, 5]

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `Docs/Architecture.md` - task 2 module boundary contract.
  - Test:     `Tests/DDalGGakCoreTests/SoundProfileCatalogTests.swift:7` - expected `SoundProfileCatalog.builtIn` usage.
  - Test:     `Tests/DDalGGakCoreTests/SoundProfileRenderingTests.swift:10` - expected `renderWaveform(sampleRate:)` usage.
  - Test:     `Tests/DDalGGakCoreTests/KeyPressRoutingTests.swift:7` - expected `KeyPressEvent(timestamp:phase:)` usage.
  - API/Type: future `Sources/DDalGGakCore/SoundProfile.swift` - profile identity and rendering parameters.
  - API/Type: future `Sources/DDalGGakCore/Settings.swift` - persisted settings contract.

  Acceptance criteria (agent-executable only):
  - [ ] `swift test --filter DDalGGakCoreTests | tee .omo/ulw-loop/evidence/task-6-core-green.txt` exits 0.
  - [ ] `bash -lc '! rg -n "import (AppKit|SwiftUI|AVFoundation|CoreGraphics|Network)" Sources/DDalGGakCore'` exits 0.
  - [ ] `bash -lc '! rg -n "(URLSession|NSURLConnection|NWConnection|CFNetwork)" Sources/DDalGGakCore Tests/DDalGGakCoreTests'` exits 0.
  - [ ] RED/GREEN evidence files exist: `.omo/ulw-loop/evidence/task-6-core-red.txt` and `.omo/ulw-loop/evidence/task-6-core-green.txt`.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: core tests pass with platform-free imports
    Tool:     bash
    Steps:    swift test --filter DDalGGakCoreTests | tee .omo/ulw-loop/evidence/task-6-core-tests.txt
    Expected: Exit 0.
    Evidence: evidence/task-6-core-tests.txt

  Scenario: accidental platform/network import is absent
    Tool:     bash
    Steps:    bash -lc '! rg -n "import (AppKit|SwiftUI|AVFoundation|CoreGraphics|Network)|URLSession|NWConnection|CFNetwork" Sources/DDalGGakCore'
    Expected: Exit 0.
    Evidence: evidence/task-6-core-import-audit.txt
  ```

  Commit: YES | Message: `feat(core): add profile settings and port contracts` | Files: [`Sources/DDalGGakCore`, `Tests/DDalGGakCoreTests`]

- [ ] 7. Implement built-in local sound profile rendering

  What to do: Implement deterministic procedural waveform generation for `Brown Switch`, `Blue Switch`, and `Deep Clack`. Use short mono PCM buffers at 44.1 kHz by default, normalized to avoid clipping. Keep generation deterministic and local; no bundled remote assets, no network fetch, no runtime file download. Preserve or intentionally update the existing `3_528` sample expectation for `Blue Switch` at 44.1 kHz after deciding profile duration in tests.
  Must NOT do: Do not add large binary assets, remote asset fetches, or third-party DSP packages.

  Parallelization: Can parallel: YES | Wave 2 | Blocks: [11] | Blocked by: [1, 5, 6]

  References (executor has NO interview context - be exhaustive):
  - Test:     `Tests/DDalGGakCoreTests/SoundProfileCatalogTests.swift:13` - required built-in names.
  - Test:     `Tests/DDalGGakCoreTests/SoundProfileRenderingTests.swift:13` - current waveform sample-rate assertion.
  - Test:     `Tests/DDalGGakCoreTests/SoundProfileRenderingTests.swift:14` - current sample-count assertion.
  - Pattern:  `.omo/drafts/keycap.md:5` - 100% local operation.
  - Pattern:  `.omo/drafts/keycap.md:6` - keypress-to-sound latency must feel simultaneous.

  Acceptance criteria (agent-executable only):
  - [ ] `swift test --filter SoundProfile | tee .omo/ulw-loop/evidence/task-7-profiles-green.txt` exits 0.
  - [ ] Tests assert each built-in waveform has non-zero samples, finite sample values, peak absolute amplitude `<= 1.0`, and deterministic output for repeated renders.
  - [ ] `bash -lc '! find . -path "./.build" -prune -o -type f \\( -name "*.wav" -o -name "*.aiff" -o -name "*.mp3" -o -name "*.caf" \\) -print | rg .'` exits 0 unless the task explicitly switches to checked-in generated assets and documents why.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: waveform rendering is deterministic
    Tool:     bash
    Steps:    swift test --filter SoundProfileRenderingTests | tee .omo/ulw-loop/evidence/task-7-rendering.txt
    Expected: Exit 0 and tests cover sample count, finite samples, amplitude, and repeated-render equality.
    Evidence: evidence/task-7-rendering.txt

  Scenario: no remote or binary sound dependency was introduced
    Tool:     bash
    Steps:    bash -lc '! rg -n "(http|URLSession|download|remote|S3|cdn)" Sources Tests Package.swift'
    Expected: Exit 0.
    Evidence: evidence/task-7-local-assets.txt
  ```

  Commit: YES | Message: `feat(core): render built in switch profiles locally` | Files: [`Sources/DDalGGakCore`, `Tests/DDalGGakCoreTests`]

- [ ] 8. Implement privacy-safe key event policy and routing

  What to do: Implement key event policy and router in `DDalGGakCore`. Represent events by timestamp, phase, key code category if needed, modifier identity if needed, and repeat flag; never text. The router accepts an event, checks enabled/settings/profile, applies policy, and calls `KeySoundPlaying.play(profileID:at:)` or equivalent. Include aggregate timing hooks for diagnostics without event text. Tests must cover normal key-down, modifier-down, key-up ignored, auto-repeat ignored, disabled state, unknown profile fallback, and no typed-character API.
  Must NOT do: Do not expose APIs that accept typed strings. Do not do audio or CoreGraphics work in core.

  Parallelization: Can parallel: YES | Wave 2 | Blocks: [10, 11, 12, 14] | Blocked by: [1, 2, 6]

  References (executor has NO interview context - be exhaustive):
  - Test:     `Tests/DDalGGakCoreTests/KeyPressRoutingTests.swift:5` - existing routing test pattern.
  - Pattern:  `.omo/ulw-loop/019e7eda-8587-7f41-bb7e-2de2f084a00e/goals.json:25` - edge/privacy behavior to satisfy.
  - API/Type: future `Sources/DDalGGakCore/KeyPressEvent.swift` - privacy-safe event shape.
  - API/Type: future `Sources/DDalGGakCore/KeyPressRouter.swift` - event-to-sound orchestration.

  Acceptance criteria (agent-executable only):
  - [ ] `swift test --filter KeyPress | tee .omo/ulw-loop/evidence/task-8-key-router-green.txt` exits 0.
  - [ ] `bash -lc '! rg -n "(typedText|characters|unicodeScalars|NSEvent\\.characters|String\\(describing:.*key)" Sources/DDalGGakCore Tests/DDalGGakCoreTests'` exits 0.
  - [ ] Tests prove `keyUp` and `autoRepeat` do not call the fake sound player.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: accepted key events trigger exactly one play call
    Tool:     bash
    Steps:    swift test --filter KeyPressRoutingTests | tee .omo/ulw-loop/evidence/task-8-routing.txt
    Expected: Exit 0 and evidence includes tests for key-down and modifier-down.
    Evidence: evidence/task-8-routing.txt

  Scenario: rejected/privacy-sensitive events do not leak text
    Tool:     bash
    Steps:    bash -lc 'swift test --filter KeyPressRoutingTests > .omo/ulw-loop/evidence/task-8-rejected.txt && ! rg -n "typedText|characters|unicode|hello|password" Sources/DDalGGakCore Tests/DDalGGakCoreTests'
    Expected: Exit 0.
    Evidence: evidence/task-8-rejected.txt
  ```

  Commit: YES | Message: `feat(core): route privacy safe key events` | Files: [`Sources/DDalGGakCore`, `Tests/DDalGGakCoreTests`]

- [ ] 9. Implement settings persistence and permission model contracts

  What to do: Implement core settings serialization contracts and macOS adapter-facing permission state types. Settings include selected profile ID, enabled flag, optional repeat policy flag if tests require it, and diagnostics opt-in for local logs only. Add a macOS `UserDefaults` or JSON file adapter in `DDalGGakMac` with atomic/corruption-safe fallback. Add permission state types for `.unknown`, `.granted`, `.denied`, `.needsRestart`, and `.notDetermined` if supported by implementation. Tests must not trigger real TCC prompts.
  Must NOT do: Do not store individual key events, key codes history, or typed strings. Do not call TCC prompt APIs in unit tests.

  Parallelization: Can parallel: YES | Wave 2 | Blocks: [12, 13, 14] | Blocked by: [1, 2, 6]

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `.omo/ulw-loop/brief.md:15` - permission UX must be transparent and avoid typed characters.
  - Pattern:  `.omo/ulw-loop/019e7eda-8587-7f41-bb7e-2de2f084a00e/goals.json:25` - denied permission and corrupted settings fallback are required.
  - API/Type: future `Sources/DDalGGakCore/Settings.swift` - settings model.
  - API/Type: future `Sources/DDalGGakMac/MacSettingsStore.swift` - macOS persistence adapter.
  - External: `https://developer.apple.com/documentation/applicationservices/1459186-axisprocesstrustedwithoptions` - Accessibility trust API if used.
  - External: `https://support.apple.com/guide/security/controlling-app-access-to-files-secc01781f46/web` - Apple user data/access control security guidance; if URL redirects, cite the current Apple Support page used.

  Acceptance criteria (agent-executable only):
  - [ ] `swift test --filter Settings | tee .omo/ulw-loop/evidence/task-9-settings-green.txt` exits 0.
  - [ ] `swift test --filter Permission | tee .omo/ulw-loop/evidence/task-9-permission-green.txt` exits 0.
  - [ ] `bash -lc '! rg -n "(keyHistory|keyCodes\\]|typedText|characters|unicode)" Sources Tests'` exits 0.
  - [ ] Tests cover corrupt settings data falling back to defaults without crashing.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: corrupt settings recover to defaults
    Tool:     bash
    Steps:    swift test --filter Settings | tee .omo/ulw-loop/evidence/task-9-corrupt-settings.txt
    Expected: Exit 0 and test names include corrupt or malformed settings fallback.
    Evidence: evidence/task-9-corrupt-settings.txt

  Scenario: denied permission state is testable without TCC prompt
    Tool:     bash
    Steps:    swift test --filter Permission | tee .omo/ulw-loop/evidence/task-9-permission-denied.txt
    Expected: Exit 0 and tests use fake permission provider, not real prompts.
    Evidence: evidence/task-9-permission-denied.txt
  ```

  Commit: YES | Message: `feat(settings): persist local preferences safely` | Files: [`Sources/DDalGGakCore`, `Sources/DDalGGakMac`, `Tests/DDalGGakCoreTests`, `Tests/DDalGGakMacTests`]

- [ ] 10. Implement diagnostics executable and smoke scripts

  What to do: Implement `DDalGGakDiagnostics` and the scripts from Task 4. Diagnostics must support deterministic simulation: select profile, simulate N key events through the same core router, use a fake or real audio backend selectable by flag, write latency JSON, write event-count JSON with no typed text, and exit with binary status. `Scripts/qa_smoke.sh` must call diagnostics and validate JSON. `Scripts/qa_privacy_audit.sh` must run source scans for network and typed-text persistence.
  Must NOT do: Do not require GUI, Input Monitoring permission, or real audio hardware for default smoke mode.

  Parallelization: Can parallel: YES | Wave 2 | Blocks: [15, 17] | Blocked by: [1, 4, 6, 8]

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `Docs/QA.md` - task 4 command contract.
  - Pattern:  `.omo/ulw-loop/019e7eda-8587-7f41-bb7e-2de2f084a00e/goals.json:17` - happy-path latency JSON and selected profile evidence.
  - API/Type: future `Sources/DDalGGakDiagnostics/main.swift` - diagnostics executable entry.
  - API/Type: future `Sources/DDalGGakCore/KeyPressRouter.swift` - same router used by app and diagnostics.

  Acceptance criteria (agent-executable only):
  - [ ] `swift run DDalGGakDiagnostics --profile blue --simulate-key-count 12 --latency-log .omo/ulw-loop/evidence/task-10-latency.json --event-log .omo/ulw-loop/evidence/task-10-events.json | tee .omo/ulw-loop/evidence/task-10-diagnostics.txt` exits 0.
  - [ ] `Scripts/qa_smoke.sh --profile blue --simulate-key-count 12 --latency-log .omo/ulw-loop/evidence/task-10-script-latency.json | tee .omo/ulw-loop/evidence/task-10-smoke.txt` exits 0.
  - [ ] `rg -n '"selectedProfile"|"simulatedKeyCount"|"p95ScheduleMs"' .omo/ulw-loop/evidence/task-10-latency.json .omo/ulw-loop/evidence/task-10-events.json` exits 0.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: simulated blue profile smoke succeeds
    Tool:     bash
    Steps:    Scripts/qa_smoke.sh --profile blue --simulate-key-count 12 --latency-log .omo/ulw-loop/evidence/task-10-blue-latency.json | tee .omo/ulw-loop/evidence/task-10-blue-smoke.txt
    Expected: Exit 0; latency JSON reports selectedProfile=blue and simulatedKeyCount=12.
    Evidence: evidence/task-10-blue-smoke.txt

  Scenario: invalid profile fails gracefully
    Tool:     bash
    Steps:    bash -lc 'if swift run DDalGGakDiagnostics --profile invalid --simulate-key-count 1 --latency-log .omo/ulw-loop/evidence/task-10-invalid.json > .omo/ulw-loop/evidence/task-10-invalid.txt 2>&1; then exit 1; else rg -n "Unknown profile" .omo/ulw-loop/evidence/task-10-invalid.txt; fi'
    Expected: Exit 0 and evidence contains Unknown profile.
    Evidence: evidence/task-10-invalid.txt
  ```

  Commit: YES | Message: `test(diagnostics): add deterministic keycap smoke mode` | Files: [`Sources/DDalGGakDiagnostics`, `Scripts/qa_smoke.sh`, `Scripts/qa_privacy_audit.sh`, `Docs/QA.md`]

- [ ] 11. Implement AVFoundation low-latency audio adapter

  What to do: In `DDalGGakMac`, implement `AVFoundationSoundPlayer` behind a core protocol. Pre-render or convert each built-in waveform into `AVAudioPCMBuffer` at startup, create and attach a small pool of `AVAudioPlayerNode`s for overlapping keypresses, connect nodes to a single `AVAudioEngine`, call `prepare()` and `start()` before monitoring begins, and make the hot path only select a buffer/player and schedule playback. Surface audio failure states to app status. Tests use fake engine/player drivers; do not require speakers for unit tests.
  Must NOT do: Do not decode files, allocate large buffers, start the engine, or build the graph inside the key event callback. Do not make real audio output required for `swift test`.

  Parallelization: Can parallel: YES | Wave 3 | Blocks: [14] | Blocked by: [1, 2, 7, 8]

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `.omo/drafts/keycap.md:6` - latency must feel simultaneous.
  - API/Type: future `Sources/DDalGGakCore/KeySoundPlaying.swift` - core audio port.
  - API/Type: future `Sources/DDalGGakMac/AVFoundationSoundPlayer.swift` - macOS audio adapter.
  - Test:     future `Tests/DDalGGakMacTests/AVFoundationSoundPlayerTests.swift` - fake driver tests.
  - External: `https://developer.apple.com/documentation/avfaudio/avaudioengine` - real-time audio graph.
  - External: `https://developer.apple.com/documentation/avfaudio/avaudioengine/prepare()` - preallocate resources before responsive output.
  - External: `https://developer.apple.com/documentation/avfaudio/avaudioplayernode` - player node API.
  - External: `https://developer.apple.com/documentation/avfaudio/avaudioplayernode/schedulebuffer(_:at:options:completionhandler:)` - buffer scheduling.

  Acceptance criteria (agent-executable only):
  - [ ] `swift test --filter DDalGGakMacTests | tee .omo/ulw-loop/evidence/task-11-audio-green.txt` exits 0.
  - [ ] Tests prove `prepare/start/preload` happens before the first fake key event and no fake engine construction occurs during `play`.
  - [ ] `swift run DDalGGakDiagnostics --profile blue --simulate-key-count 50 --audio-backend fake --latency-log .omo/ulw-loop/evidence/task-11-latency.json | tee .omo/ulw-loop/evidence/task-11-diagnostics.txt` exits 0 and reports `p95ScheduleMs <= 20`.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: prewarmed fake audio schedules within latency budget
    Tool:     bash
    Steps:    swift run DDalGGakDiagnostics --profile blue --simulate-key-count 50 --audio-backend fake --latency-log .omo/ulw-loop/evidence/task-11-audio-latency.json | tee .omo/ulw-loop/evidence/task-11-audio-smoke.txt
    Expected: Exit 0 and JSON reports p95ScheduleMs <= 20.
    Evidence: evidence/task-11-audio-smoke.txt

  Scenario: audio start failure surfaces status
    Tool:     bash
    Steps:    swift test --filter AudioFailure | tee .omo/ulw-loop/evidence/task-11-audio-failure.txt
    Expected: Exit 0 and tests assert a user-visible audioUnavailable state.
    Evidence: evidence/task-11-audio-failure.txt
  ```

  Commit: YES | Message: `feat(mac): prewarm avfoundation key sound player` | Files: [`Sources/DDalGGakMac`, `Tests/DDalGGakMacTests`, `Sources/DDalGGakDiagnostics`]

- [ ] 12. Implement CoreGraphics input adapter and permission provider

  What to do: In `DDalGGakMac`, implement a listen-only global key observer using CoreGraphics event tap at session scope where possible, filtering key-down and flags-changed transitions into core `KeyPressEvent`s. Include adapter lifecycle: start, stop, tap disabled callback, secure-input/permission failure status if detectable, and restart attempt. Implement permission provider using SDK-available CoreGraphics listen-event APIs and/or Accessibility trust APIs. The app must never read `NSEvent.characters` or text from CG events.
  Must NOT do: Do not mutate or suppress user input. Do not request root. Do not store raw CGEvent references beyond callback scope.

  Parallelization: Can parallel: YES | Wave 3 | Blocks: [14] | Blocked by: [1, 2, 8, 9]

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `.omo/ulw-loop/brief.md:15` - global monitoring needs user-granted privacy path and must avoid typed characters.
  - API/Type: future `Sources/DDalGGakMac/CGEventTapKeyObserver.swift` - macOS input adapter.
  - API/Type: future `Sources/DDalGGakMac/MacInputPermissionProvider.swift` - permission state adapter.
  - External: `https://developer.apple.com/documentation/coregraphics/quartz_event_services` - event tap overview.
  - External: `https://developer.apple.com/documentation/coregraphics/cgevent/tapcreate(tap:place:options:eventsofinterest:callback:userinfo:)` - event tap creation.
  - External: `https://developer.apple.com/documentation/appkit/nsevent/addglobalmonitorforevents(matching:handler:)` - fallback/global monitor reference and accessibility caveat.
  - External: `https://developer.apple.com/documentation/applicationservices/1459186-axisprocesstrustedwithoptions` - accessibility trust prompt/check.

  Acceptance criteria (agent-executable only):
  - [ ] `swift test --filter DDalGGakMacTests | tee .omo/ulw-loop/evidence/task-12-input-green.txt` exits 0.
  - [ ] Tests use fake event tap driver to prove keyDown becomes a core event, keyUp is ignored, auto-repeat is ignored, and disabled tap emits an inactive status.
  - [ ] `bash -lc '! rg -n "(characters|unicodeScalars|keyboardInputSource|CGEventKeyboardGetUnicodeString)" Sources/DDalGGakMac Sources/DDalGGakCore Tests'` exits 0 unless the only match is a test asserting absence.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: fake event tap emits privacy-safe events
    Tool:     bash
    Steps:    swift test --filter EventTap | tee .omo/ulw-loop/evidence/task-12-eventtap.txt
    Expected: Exit 0 and tests cover keyDown, keyUp ignored, autoRepeat ignored, and tap disabled.
    Evidence: evidence/task-12-eventtap.txt

  Scenario: permission denied path is deterministic
    Tool:     bash
    Steps:    swift run DDalGGakDiagnostics --deny-permission-mode --simulate-key-count 1 --event-log .omo/ulw-loop/evidence/task-12-denied.json | tee .omo/ulw-loop/evidence/task-12-denied.txt
    Expected: Exit 0 and JSON/status reports permissionDenied without attempting real TCC automation.
    Evidence: evidence/task-12-denied.txt
  ```

  Commit: YES | Message: `feat(mac): observe global key events safely` | Files: [`Sources/DDalGGakMac`, `Tests/DDalGGakMacTests`, `Sources/DDalGGakDiagnostics`]

- [ ] 13. Implement SwiftUI/AppKit menu-bar UI and view models

  What to do: Implement a macOS menu-bar utility UI. Use SwiftUI for the settings/status surface and AppKit where needed for status item/app activation. UI must expose enabled toggle, profile picker with built-in names, current permission state, audio/input status, local-only privacy text, permission guidance button, diagnostics status, and Quit. View models must be unit-testable without launching the app. Permission guidance opens the correct System Settings pane when possible and falls back to written instructions from `Docs/Privacy.md`.
  Must NOT do: Do not add a marketing landing page, remote content, login item, updater, or decorative UI unrelated to the utility workflow.

  Parallelization: Can parallel: YES | Wave 3 | Blocks: [14] | Blocked by: [1, 2, 3, 6, 9]

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `.omo/drafts/keycap.md:23` - default product shape is native macOS menu/window utility.
  - Pattern:  `.omo/drafts/keycap.md:26` - profile selection UI, permission UX, tests, packaging, and docs are in scope.
  - API/Type: future `Sources/DDalGGakApp/DDalGGakApp.swift` - app entry.
  - API/Type: future `Sources/DDalGGakApp/AppViewModel.swift` - testable UI state.
  - External: `https://developer.apple.com/documentation/swiftui/menubarextra` - SwiftUI menu-bar surface on macOS 13+.
  - External: `https://developer.apple.com/documentation/appkit/nsstatusitem` - AppKit status item if SwiftUI-only approach is insufficient.

  Acceptance criteria (agent-executable only):
  - [ ] `swift test --filter AppViewModel | tee .omo/ulw-loop/evidence/task-13-viewmodel-green.txt` exits 0.
  - [ ] `swift build | tee .omo/ulw-loop/evidence/task-13-build.txt` exits 0.
  - [ ] Tests prove profile picker state changes selected profile, enabled toggle updates settings, denied permission displays guidance, and audio unavailable displays status.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: UI view model changes profile and enabled state
    Tool:     bash
    Steps:    swift test --filter AppViewModel | tee .omo/ulw-loop/evidence/task-13-viewmodel.txt
    Expected: Exit 0 and tests cover profile selection, enabled toggle, permission denied, and audio unavailable.
    Evidence: evidence/task-13-viewmodel.txt

  Scenario: app builds without launching GUI
    Tool:     bash
    Steps:    swift build | tee .omo/ulw-loop/evidence/task-13-build.txt
    Expected: Exit 0.
    Evidence: evidence/task-13-build.txt
  ```

  Commit: YES | Message: `feat(app): add menu bar settings interface` | Files: [`Sources/DDalGGakApp`, `Tests/DDalGGakCoreTests`, `Tests/DDalGGakMacTests`]

- [ ] 14. Wire app lifecycle, adapters, and status reporting

  What to do: Compose `DDalGGakApp`, `DDalGGakCore`, and `DDalGGakMac`. On launch, load settings, build the audio player, prewarm audio, evaluate permission state, and start the input observer only when enabled and permission is granted. Route input events through the core router. Surface states: ready, permission required, input monitor inactive, audio unavailable, diagnostics/smoke active. Ensure shutdown stops event taps and audio engine. Add dependency injection so diagnostics and tests can use fakes.
  Must NOT do: Do not start global monitoring before permission status is known. Do not hide failures in logs only.

  Parallelization: Can parallel: NO | Wave 3 | Blocks: [15, 16, 17] | Blocked by: [1, 6, 8, 9, 11, 12, 13]

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `.omo/ulw-loop/019e7eda-8587-7f41-bb7e-2de2f084a00e/brief.md:1` - one app must combine profile selection, global key observation, local sound, permission UX, and final review.
  - API/Type: future `Sources/DDalGGakApp/AppComposition.swift` - dependency graph.
  - API/Type: future `Sources/DDalGGakMac/AVFoundationSoundPlayer.swift` - audio adapter.
  - API/Type: future `Sources/DDalGGakMac/CGEventTapKeyObserver.swift` - input adapter.
  - Test:     future `Tests/DDalGGakMacTests/AppLifecycleTests.swift` - fake adapter lifecycle tests.

  Acceptance criteria (agent-executable only):
  - [ ] `swift test --filter AppLifecycle | tee .omo/ulw-loop/evidence/task-14-lifecycle-green.txt` exits 0.
  - [ ] `swift run DDalGGakDiagnostics --profile blue --simulate-key-count 12 --latency-log .omo/ulw-loop/evidence/task-14-latency.json | tee .omo/ulw-loop/evidence/task-14-smoke.txt` exits 0.
  - [ ] Diagnostics JSON reports selected profile `blue`, simulated count `12`, and `p95ScheduleMs <= 20`.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: app lifecycle starts fakes in correct order
    Tool:     bash
    Steps:    swift test --filter AppLifecycle | tee .omo/ulw-loop/evidence/task-14-lifecycle.txt
    Expected: Exit 0 and tests prove settings load, audio prewarm, permission check, observer start, and shutdown order.
    Evidence: evidence/task-14-lifecycle.txt

  Scenario: denied permission does not start input observer
    Tool:     bash
    Steps:    swift run DDalGGakDiagnostics --deny-permission-mode --simulate-key-count 12 --event-log .omo/ulw-loop/evidence/task-14-denied.json | tee .omo/ulw-loop/evidence/task-14-denied.txt
    Expected: Exit 0 and evidence reports permissionDenied plus observerStarted=false.
    Evidence: evidence/task-14-denied.txt
  ```

  Commit: YES | Message: `feat(app): compose key monitoring and sound playback` | Files: [`Sources/DDalGGakApp`, `Sources/DDalGGakMac`, `Sources/DDalGGakDiagnostics`, `Tests/DDalGGakMacTests`]

- [ ] 15. Add performance, privacy, and local-only instrumentation

  What to do: Add aggregate diagnostics for schedule latency and event counts. Record only local, aggregate, non-sensitive values. Implement `Scripts/qa_privacy_audit.sh` to scan source/tests/package/docs for forbidden networking and typed-text capture patterns, allowing official Apple URLs only in docs. Add latency-budget tests around fake scheduling and diagnostics JSON validation.
  Must NOT do: Do not write per-key logs. Do not include key codes in latency JSON unless the value is a synthetic diagnostic counter explicitly documented as non-production.

  Parallelization: Can parallel: NO | Wave 3 | Blocks: [16, 18] | Blocked by: [4, 10, 14]

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `.omo/drafts/keycap.md:5` - local-only operation.
  - Pattern:  `.omo/drafts/keycap.md:6` - perceived-simultaneous latency.
  - Pattern:  `.omo/ulw-loop/brief.md:15` - avoid storing typed characters.
  - API/Type: future `Sources/DDalGGakCore/Diagnostics.swift` - aggregate diagnostics model.
  - API/Type: `Scripts/qa_privacy_audit.sh` - audit script started in Task 4 and implemented in Task 10.

  Acceptance criteria (agent-executable only):
  - [ ] `Scripts/qa_privacy_audit.sh | tee .omo/ulw-loop/evidence/task-15-privacy-audit.txt` exits 0.
  - [ ] `swift run DDalGGakDiagnostics --profile blue --simulate-key-count 100 --latency-log .omo/ulw-loop/evidence/task-15-latency.json | tee .omo/ulw-loop/evidence/task-15-latency.txt` exits 0 and reports `p95ScheduleMs <= 20`.
  - [ ] `bash -lc '! rg -n "(URLSession|NSURLConnection|NWConnection|Network\\.|CFNetwork)" Package.swift Sources Tests'` exits 0.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: latency budget holds in deterministic smoke
    Tool:     bash
    Steps:    swift run DDalGGakDiagnostics --profile blue --simulate-key-count 100 --latency-log .omo/ulw-loop/evidence/task-15-latency.json | tee .omo/ulw-loop/evidence/task-15-latency.txt
    Expected: Exit 0 and JSON reports p95ScheduleMs <= 20.
    Evidence: evidence/task-15-latency.txt

  Scenario: privacy audit rejects forbidden APIs
    Tool:     bash
    Steps:    Scripts/qa_privacy_audit.sh | tee .omo/ulw-loop/evidence/task-15-privacy.txt
    Expected: Exit 0; no networking or typed-character capture patterns appear in Package.swift, Sources, or Tests.
    Evidence: evidence/task-15-privacy.txt
  ```

  Commit: YES | Message: `test(privacy): audit local only diagnostics` | Files: [`Sources/DDalGGakCore`, `Sources/DDalGGakDiagnostics`, `Scripts/qa_privacy_audit.sh`, `Tests`]

- [ ] 16. Implement local app packaging and pre-distribution artifact

  What to do: Implement `Scripts/package_app.sh`. It must run release build, create `dist/DDalGGak.app/Contents/MacOS/DDalGGak`, create `Info.plist`, copy any resources needed by the executable, set `CFBundleIdentifier` such as `app.keycap.local`, set display name/version, ad-hoc sign with `codesign --force --deep --sign -` when no identity is provided, verify the signature, and create `dist/DDalGGak.zip`. It must not require paid Developer ID identities. Document optional paid identity variables but keep them inactive by default.
  Must NOT do: Do not call `notarytool`, `stapler`, App Store Connect, or Developer ID signing unless an explicit future release task with paid credentials is created.

  Parallelization: Can parallel: NO | Wave 4 | Blocks: [17, 18] | Blocked by: [3, 14, 15]

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `.omo/drafts/keycap.md:7` - build to pre-distribution if paid account is required.
  - Pattern:  `.omo/drafts/keycap.md:27` - Mac App Store submission and paid Developer ID signing/notarization execution are excluded.
  - Pattern:  `.omo/ulw-loop/019e7eda-8587-7f41-bb7e-2de2f084a00e/goals.json:33` - regression criterion requires build, package, `codesign --verify`, and distribution docs.
  - API/Type: `Scripts/package_app.sh` - packaging script.
  - External: `https://developer.apple.com/developer-id/` - future paid Developer ID signing flow.
  - External: `https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution` - future paid notarization flow.

  Acceptance criteria (agent-executable only):
  - [ ] `bash Scripts/package_app.sh | tee .omo/ulw-loop/evidence/task-16-package.txt` exits 0.
  - [ ] `bash -lc 'test -d dist/DDalGGak.app && test -x dist/DDalGGak.app/Contents/MacOS/DDalGGak && test -f dist/DDalGGak.app/Contents/Info.plist && test -f dist/DDalGGak.zip'` exits 0.
  - [ ] `plutil -lint dist/DDalGGak.app/Contents/Info.plist | tee .omo/ulw-loop/evidence/task-16-plutil.txt` exits 0.
  - [ ] `codesign --verify --deep --strict dist/DDalGGak.app | tee .omo/ulw-loop/evidence/task-16-codesign.txt` exits 0.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: local app bundle packages without paid identity
    Tool:     bash
    Steps:    bash Scripts/package_app.sh | tee .omo/ulw-loop/evidence/task-16-package.txt
    Expected: Exit 0 and dist/DDalGGak.app plus dist/DDalGGak.zip exist.
    Evidence: evidence/task-16-package.txt

  Scenario: notarization is not attempted in this milestone
    Tool:     bash
    Steps:    bash -lc '! rg -n "(notarytool|stapler|Developer ID Application)" Scripts/package_app.sh .omo/ulw-loop/evidence/task-16-package.txt'
    Expected: Exit 0; paid release commands are documented only in Docs/Distribution.md.
    Evidence: evidence/task-16-no-notary.txt
  ```

  Commit: YES | Message: `build(package): create local mac app artifact` | Files: [`Scripts/package_app.sh`, `dist/.gitignore`, `Docs/Distribution.md`]

- [ ] 17. Execute manual QA channels and end-to-end smoke

  What to do: Implement and run `Scripts/qa_gui_launch.sh`. Run full Swift tests, package, deterministic smoke, denied-permission smoke, privacy audit, launch packaged app, capture process evidence, capture screenshot, and clean up the app process. If Input Monitoring permission is not present, the real global keypress subscenario must pass by showing permission-required state, not by pretending monitoring worked. If permission is present, additionally post or type synthetic key events and verify the app event/play counters advance.
  Must NOT do: Do not require the user to click System Settings. Do not leave app processes running.

  Parallelization: Can parallel: NO | Wave 4 | Blocks: [18] | Blocked by: [10, 14, 16]

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `.omo/ulw-loop/019e7eda-8587-7f41-bb7e-2de2f084a00e/goals.json:17` - C001 happy-path evidence.
  - Pattern:  `.omo/ulw-loop/019e7eda-8587-7f41-bb7e-2de2f084a00e/goals.json:25` - C002 edge/privacy evidence.
  - Pattern:  `.omo/ulw-loop/019e7eda-8587-7f41-bb7e-2de2f084a00e/goals.json:33` - C003 regression/distribution evidence.
  - API/Type: `Scripts/qa_gui_launch.sh` - OS-level GUI launch/screenshot helper.
  - API/Type: `Scripts/qa_smoke.sh` - deterministic smoke helper.

  Acceptance criteria (agent-executable only):
  - [ ] `swift test | tee .omo/ulw-loop/evidence/task-17-swift-test.txt` exits 0.
  - [ ] `bash Scripts/package_app.sh | tee .omo/ulw-loop/evidence/task-17-package.txt` exits 0.
  - [ ] `Scripts/qa_smoke.sh --profile blue --simulate-key-count 12 --latency-log .omo/ulw-loop/evidence/c001-latency.json | tee .omo/ulw-loop/evidence/c001-happy.txt` exits 0.
  - [ ] `Scripts/qa_gui_launch.sh --app dist/DDalGGak.app --screenshot .omo/ulw-loop/evidence/c001-app-screenshot.png --process-log .omo/ulw-loop/evidence/task-17-process.txt | tee .omo/ulw-loop/evidence/task-17-gui.txt` exits 0.
  - [ ] `bash -lc 'test -s .omo/ulw-loop/evidence/c001-app-screenshot.png && test -s .omo/ulw-loop/evidence/c001-latency.json'` exits 0.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: packaged app launches and screenshot is captured
    Tool:     computer-use
    Steps:    Open dist/DDalGGak.app; wait for DDalGGak menu/status UI; capture screenshot to .omo/ulw-loop/evidence/c001-app-screenshot.png; quit DDalGGak.
    Expected: App process launches, visible UI shows DDalGGak status/profile controls or permission-required state, screenshot file exists, process is cleaned up.
    Evidence: evidence/task-17-gui.png

  Scenario: no-permission environment fails gracefully
    Tool:     bash
    Steps:    swift run DDalGGakDiagnostics --deny-permission-mode --simulate-key-count 12 --event-log .omo/ulw-loop/evidence/c002-denied.json | tee .omo/ulw-loop/evidence/c002-edge-privacy.txt
    Expected: Exit 0; evidence reports permissionDenied, observerStarted=false, no typed-character fields, and no crash.
    Evidence: evidence/task-17-denied.txt
  ```

  Commit: YES | Message: `test(qa): capture end to end app evidence` | Files: [`Scripts/qa_gui_launch.sh`, `.omo/ulw-loop/evidence`, `Docs/QA.md`]

- [ ] 18. Finalize docs, audit scope, and clean execution handoff

  What to do: Finalize `README.md`, `Docs/Architecture.md`, `Docs/Privacy.md`, `Docs/Distribution.md`, and `Docs/QA.md` so they reflect the actual shipped behavior. Include local build/test/package commands, permission behavior, what data is stored, how to run smoke mode, how to interpret TCC-denied QA, and paid Developer ID/notarization steps that were not executed. Ensure all previous evidence files are referenced in a final summary. Run a final source scan for scope creep and no-network claims.
  Must NOT do: Do not add new features. Do not mark notarization/public distribution complete.

  Parallelization: Can parallel: NO | Wave 4 | Blocks: [final] | Blocked by: [2, 3, 15, 16, 17]

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `.omo/drafts/keycap.md:25` - original include/exclude scope.
  - Pattern:  `.omo/ulw-loop/brief.md:26` - distribution conclusion to validate in docs.
  - Pattern:  `.omo/ulw-loop/019e7eda-8587-7f41-bb7e-2de2f084a00e/goals.json:17` - happy evidence path.
  - Pattern:  `.omo/ulw-loop/019e7eda-8587-7f41-bb7e-2de2f084a00e/goals.json:25` - edge/privacy evidence path.
  - Pattern:  `.omo/ulw-loop/019e7eda-8587-7f41-bb7e-2de2f084a00e/goals.json:33` - regression/distribution evidence path.
  - External: `https://developer.apple.com/support/developer-id/` - final distribution docs source.
  - External: `https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution` - final notarization docs source.

  Acceptance criteria (agent-executable only):
  - [ ] `rg -n "swift test|Scripts/package_app.sh|Scripts/qa_smoke.sh|Input Monitoring|Developer ID|notarization|pre-distribution|local-only" README.md Docs | tee .omo/ulw-loop/evidence/task-18-docs-grep.txt` exits 0.
  - [ ] `Scripts/qa_privacy_audit.sh | tee .omo/ulw-loop/evidence/task-18-privacy-audit.txt` exits 0.
  - [ ] `bash -lc 'test -s .omo/ulw-loop/evidence/c001-happy.txt && test -s .omo/ulw-loop/evidence/c002-edge-privacy.txt && test -s .omo/ulw-loop/evidence/c003-regression-distribution.txt'` exits 0.
  - [ ] `git status --short | tee .omo/ulw-loop/evidence/task-18-git-status.txt` shows only intended tracked changes before final commit, or the final summary names any untracked generated artifacts intentionally ignored.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: final docs match shipped commands
    Tool:     bash
    Steps:    rg -n "swift test|swift build -c release|Scripts/package_app.sh|Scripts/qa_smoke.sh" README.md Docs | tee .omo/ulw-loop/evidence/task-18-doc-commands.txt
    Expected: Exit 0 and docs include exact commands that were executed.
    Evidence: evidence/task-18-doc-commands.txt

  Scenario: scope creep audit remains clean
    Tool:     bash
    Steps:    bash -lc '! rg -n "(Sparkle|auto-update|login item|Windows implementation|URLSession|NWConnection|notarization complete|Mac App Store)" README.md Docs Package.swift Sources Tests Scripts'
    Expected: Exit 0; no out-of-scope feature or false distribution claim is present.
    Evidence: evidence/task-18-scope-audit.txt
  ```

  Commit: YES | Message: `docs(readme): finalize local build and distribution handoff` | Files: [`README.md`, `Docs`, `.omo/ulw-loop/evidence`]

## Final verification wave (MANDATORY - after all implementation tasks)
> Runs in PARALLEL. ALL must APPROVE. Surface results to the caller and wait for an explicit "okay" before declaring complete.
- [ ] F1. Plan compliance audit - every task done, every acceptance criterion met
- [ ] F2. Code quality review - diagnostics clean, idioms match, no dead code
- [ ] F3. Real manual QA - every QA scenario executed with evidence captured
- [ ] F4. Scope fidelity - nothing extra shipped beyond Must-Have, nothing Must-NOT-Have introduced

## Commit strategy
- One logical change per commit. Conventional Commits (`<type>(<scope>): <subject>` body + footer).
- Atomic: every commit builds and passes tests on its own after the task reaches GREEN. For RED commits, include the failing test in the same task commit only after the implementation also passes.
- No "WIP" / "fix typo squash later" commits on the final branch - clean up before merge.
- The workspace is not currently a git repository; Task 1 initializes it before task commits.
- Reference the plan file path in the final commit footer: `Plan: plans/keycap-macos-local-keyboard-sounds.md`.

## Success criteria
- All Must-Have shipped; all QA scenarios pass with captured evidence; F1-F4 approved; commit history clean.
- `swift test`, `swift build -c release`, `bash Scripts/package_app.sh`, deterministic smoke, privacy audit, and GUI launch QA all pass.
- C001 happy path is satisfied: selected `blue` profile schedules sounds for 12 simulated key events with `p95ScheduleMs <= 20`, package exists, and app screenshot evidence exists.
- C002 edge/privacy path is satisfied: corrupted settings fallback, denied permission state, ignored key-up, ignored auto-repeat, modifier-down accepted, and no typed-character payload are verified.
- C003 regression/distribution path is satisfied: release build, package, `codesign --verify`, and docs prove local-only pre-distribution plus paid Developer ID/notarization boundary.
