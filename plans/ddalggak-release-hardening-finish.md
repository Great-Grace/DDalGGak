# DDalGGak Release Hardening Finish

## TL;DR
> Summary:      Finish the existing SwiftPM macOS app as a menu-bar-first, simple black, local-only DDalGGak utility with terminal-repeatable packaging and GitHub draft-release readiness.
> Deliverables:
> - Menu-bar-first app behavior and packaged `LSUIElement` invariants
> - Persisted profile/enabled settings wired into the coordinator
> - Expanded smoke/performance diagnostics and black UI render evidence
> - Terminal release helper, hardened CI/security checks, and updated docs
> - End-to-end evidence for tests, package, codesign, smoke, UI render, and release dry-run
> Effort:       Medium
> Risk:         Medium - TCC permissions and absent local `.git`/remote prevent proving a real GitHub publish inside this workspace; the plan makes dry-run deployability agent-verifiable and keeps actual tag push as a terminal command.

## Scope
### Must have
- Preserve the current SwiftPM target shape: `DDalGGakCore`, `DDalGGakMac`, executable `DDalGGak`, `DDalGGakCoreTests`, and `DDalGGakMacTests` in `Package.swift:10-51`.
- Preserve the current menu-bar-first app entry: `DDalGGakApp` uses `MenuBarExtra` with `.menuBarExtraStyle(.window)` in `Sources/DDalGGakApp/DDalGGakApp.swift:17-24`.
- Preserve packaged agent-app behavior: `Scripts/package_app.sh:60-63` writes `LSMinimumSystemVersion` and `LSUIElement=true`.
- Wire `DDalGGakSettings` and `JSONSettingsStore` from `Sources/DDalGGakCore/DDalGGakSettings.swift:3-45` into `DDalGGakCoordinator`, whose current `selectedProfileID` and `isEnabled` are in-memory only at `Sources/DDalGGakApp/DDalGGakCoordinator.swift:7-10`.
- Keep the simple black UI direction already present in `Sources/DDalGGakApp/ContentView.swift:22-52` and `Sources/DDalGGakApp/QAWindowCommand.swift:26-33`, while removing avoidable decoration and proving the render is dark and readable.
- Keep all runtime behavior local-only and privacy-bounded according to `SECURITY.md:7-22`, `Docs/Privacy.md:5-32`, and the scanner in `Scripts/security_check.sh:60-70`.
- Keep terminal packaging and release automation aligned with `Scripts/package_app.sh:37-84` and `.github/workflows/release.yml:30-92`.

### Must NOT have (guardrails, anti-slop, scope boundaries)
- Do not add network calls, telemetry, update checks, remote sound downloads, third-party packages, or secrets access.
- Do not store typed characters, text derived from keystrokes, keypress histories, screenshots, active-window titles, or per-key event logs.
- Do not claim Developer ID signing, notarization, Gatekeeper-friendly public distribution, App Store distribution, or TestFlight is complete.
- Do not require a human to grant Accessibility or Input Monitoring permission for tests or QA to pass.
- Do not replace the current SwiftPM structure with an Xcode project.
- Do not revert live workspace changes that already made `DDalGGakApp` menu-bar-only or added `LSUIElement` to the packaging script.

## Verification strategy
> Zero human intervention - all verification is agent-executed.
- Test decision: TDD + XCTest and shell-based integration checks. Each implementation task captures RED evidence before the fix and GREEN evidence after.
- QA policy: every task has agent-executed scenarios
- Evidence: `evidence/task-<N>-<slug>.<ext>`

## Execution strategy
### Parallel execution waves
> Target 5-8 tasks per wave. <3 per wave (except final) = under-splitting.
> Extract shared dependencies as Wave-1 tasks to maximize parallelism.

Wave 1 (no dependencies):
- Task 1: Wire persisted coordinator settings
- Task 2: Lock menu-bar and packaged agent-app invariants
- Task 3: Simplify and verify black menu-bar control surface
- Task 4: Expand smoke and performance diagnostics
- Task 5: Add terminal GitHub release helper and dry-run checks

Wave 2 (after Wave 1):
- Task 6: depends [2, 5]
- Task 7: depends [1, 2, 3, 4, 5, 6]
- Task 8: depends [1, 2, 3, 4, 5, 6, 7]

Critical path: Task 1 -> Task 4 -> Task 7 -> Task 8

### Dependency matrix
| Task | Depends on | Blocks | Can parallelize with |
|------|------------|--------|----------------------|
| 1    | none       | 7, 8   | 2, 3, 4, 5           |
| 2    | none       | 6, 7, 8| 1, 3, 4, 5           |
| 3    | none       | 7, 8   | 1, 2, 4, 5           |
| 4    | none       | 7, 8   | 1, 2, 3, 5           |
| 5    | none       | 6, 7, 8| 1, 2, 3, 4           |
| 6    | 2, 5       | 7, 8   | none                 |
| 7    | 1, 2, 3, 4, 5, 6 | 8 | none          |
| 8    | 1, 2, 3, 4, 5, 6, 7 | final | none    |

## Todos
> Implementation + Test = ONE task. Never separate.
> Every task MUST have: References + Acceptance Criteria + QA Scenarios + Commit.

- [ ] 1. Wire persisted coordinator settings

  What to do: Add dependency injection to `DDalGGakCoordinator` so tests can provide a temporary `SettingsStoring`, fake permission client, fake monitor factory, and fake player. On init, load `DDalGGakSettings`; on `selectedProfileID` or `isEnabled` changes, save settings without writing key events. If settings are missing, corrupt, or reference an unknown profile, fall back to `DDalGGakSettings.defaultValue` and `SoundProfileCatalog.resolve`. Add focused XCTest coverage for load, save-on-toggle, save-on-profile-change, corrupt fallback, and invalid profile fallback.
  Must NOT do: Do not persist key codes, timestamps, typed text, latency samples, or permission prompts. Do not make the app start monitoring merely because settings loaded `isEnabled=true`.

  Parallelization: Can parallel: YES | Wave 1 | Blocks: [7, 8] | Blocked by: []

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `Sources/DDalGGakApp/DDalGGakCoordinator.swift:5` - coordinator is `@MainActor` and owns observable app state.
  - Pattern:  `Sources/DDalGGakApp/DDalGGakCoordinator.swift:7-10` - `selectedProfileID` and `isEnabled` are currently only in-memory.
  - API/Type: `Sources/DDalGGakCore/DDalGGakSettings.swift:3-7` - settings model and default value to load/save.
  - API/Type: `Sources/DDalGGakCore/DDalGGakSettings.swift:15-45` - `SettingsStoring` and `JSONSettingsStore` contract.
  - API/Type: `Sources/DDalGGakCore/SoundProfileCatalog.swift:57-59` - unknown profile IDs resolve to the default built-in profile.
  - Test:     `Tests/DDalGGakCoreTests/SettingsStoreTests.swift:4-48` - existing Given/When/Then XCTest style and temporary file helper pattern.

  Acceptance criteria (agent-executable only):
  - [ ] `swift test --filter DDalGGakCoordinatorSettingsTests 2>&1 | tee evidence/task-1-settings-red.txt` fails before implementation for missing persistence behavior.
  - [ ] `swift test --filter DDalGGakCoordinatorSettingsTests 2>&1 | tee evidence/task-1-settings-green.txt` exits 0 after implementation.
  - [ ] `swift test 2>&1 | tee evidence/task-1-swift-test.txt` exits 0.
  - [ ] `bash -lc 'if rg -n "(typed|character|keyCode|timestamp|latency)" --glob "*.json" evidence/task-1-* > evidence/task-1-privacy-audit.txt; then cat evidence/task-1-privacy-audit.txt; exit 1; fi; printf "no key payload fields\n" > evidence/task-1-privacy-audit.txt'` exits 0.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: settings round-trip through coordinator
    Tool:     bash
    Steps:    swift test --filter DDalGGakCoordinatorSettingsTests/testGivenProfileAndEnabledChangesWhenCoordinatorSavesThenReloadedCoordinatorRestoresThem 2>&1 | tee evidence/task-1-roundtrip.txt
    Expected: Exit 0 and the test asserts selectedProfileID plus isEnabled survive a new coordinator instance.
    Evidence: evidence/task-1-roundtrip.txt

  Scenario: corrupt settings fail closed to defaults
    Tool:     bash
    Steps:    swift test --filter DDalGGakCoordinatorSettingsTests/testGivenCorruptSettingsWhenCoordinatorLoadsThenUsesDefaultSettings 2>&1 | tee evidence/task-1-corrupt.txt
    Expected: Exit 0 and the test asserts profile `blue`, enabled `true`, no crash, and no monitor start.
    Evidence: evidence/task-1-corrupt.txt
  ```

  Commit: YES | Message: `feat(settings): persist menu bar preferences` | Files: [`Sources/DDalGGakApp/DDalGGakCoordinator.swift`, `Sources/DDalGGakCore/DDalGGakSettings.swift`, `Tests/DDalGGakCoreTests`, `Tests/DDalGGakMacTests`]

- [ ] 2. Lock menu-bar and packaged agent-app invariants

  What to do: Make normal launch menu-bar-only and keep QA/smoke as explicit command modes. Keep `MenuBarExtra` in window style, no normal `WindowGroup`, no Dock presence in packaged app, and `LSUIElement=true` in generated `Info.plist`. Add shell checks or tests that fail if `WindowGroup` returns to `DDalGGakApp.swift`, if `.menuBarExtraStyle(.window)` is removed, or if packaging omits `LSUIElement`.
  Must NOT do: Do not remove `--qa-window`; it is the deterministic GUI evidence path. Do not use `NSStatusItem` unless SwiftUI `MenuBarExtra` cannot satisfy the checks.

  Parallelization: Can parallel: YES | Wave 1 | Blocks: [6, 7, 8] | Blocked by: []

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `Sources/DDalGGakApp/DDalGGakApp.swift:8-14` - smoke and QA modes intentionally exit before normal app scenes.
  - Pattern:  `Sources/DDalGGakApp/DDalGGakApp.swift:17-24` - current normal UI is a `MenuBarExtra` with window style.
  - Pattern:  `Scripts/package_app.sh:40-70` - `Info.plist` is generated by the package script, not checked in as source.
  - Pattern:  `Scripts/package_app.sh:60-63` - generated plist already includes `LSUIElement=true`.
  - External: `https://developer.apple.com/documentation/swiftui/menubarextra` - SwiftUI API for menu-bar extras.
  - External: `https://developer.apple.com/documentation/bundleresources/information-property-list/lsuielement` - Apple plist key for agent apps that do not appear in the Dock.

  Acceptance criteria (agent-executable only):
  - [ ] `bash -lc 'if rg -n "WindowGroup" Sources/DDalGGakApp/DDalGGakApp.swift > evidence/task-2-no-windowgroup.txt; then cat evidence/task-2-no-windowgroup.txt; exit 1; fi; printf "WindowGroup absent\n" > evidence/task-2-no-windowgroup.txt'` exits 0.
  - [ ] `rg -n "MenuBarExtra|menuBarExtraStyle\\(\\.window\\)" Sources/DDalGGakApp/DDalGGakApp.swift | tee evidence/task-2-menubar-source.txt` exits 0.
  - [ ] `bash Scripts/package_app.sh 2>&1 | tee evidence/task-2-package.txt` exits 0.
  - [ ] `plutil -extract LSUIElement raw dist/DDalGGak.app/Contents/Info.plist | tee evidence/task-2-lsuielement.txt` outputs `1`.
  - [ ] `codesign --verify --deep --strict dist/DDalGGak.app 2>&1 | tee evidence/task-2-codesign.txt` exits 0.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: packaged app is a menu-bar agent
    Tool:     bash
    Steps:    bash Scripts/package_app.sh 2>&1 | tee evidence/task-2-package.txt && plutil -extract LSUIElement raw dist/DDalGGak.app/Contents/Info.plist | tee evidence/task-2-lsuielement.txt
    Expected: Exit 0 and LSUIElement output is exactly 1.
    Evidence: evidence/task-2-lsuielement.txt

  Scenario: normal SwiftUI scene has no main window
    Tool:     bash
    Steps:    bash -lc 'set -o pipefail; rg -n "MenuBarExtra" Sources/DDalGGakApp/DDalGGakApp.swift > evidence/task-2-scene-audit.txt; if rg -n "WindowGroup" Sources/DDalGGakApp/DDalGGakApp.swift >> evidence/task-2-scene-audit.txt; then cat evidence/task-2-scene-audit.txt; exit 1; fi; cat evidence/task-2-scene-audit.txt'
    Expected: Exit 0 with MenuBarExtra present and WindowGroup absent.
    Evidence: evidence/task-2-scene-audit.txt
  ```

  Commit: YES | Message: `fix(app): enforce menu bar agent launch` | Files: [`Sources/DDalGGakApp/DDalGGakApp.swift`, `Scripts/package_app.sh`, `Tests`, `Scripts`]

- [ ] 3. Simplify and verify black menu-bar control surface

  What to do: Keep the UI compact and black, but remove avoidable decorative complexity from `ContentView`: prefer flat black surfaces, restrained borders, icon buttons, stable 340-380 pt width, and no large gradients or shadow-heavy card styling. Preserve the controls users need: enabled toggle, profile choices, listen, pause, refresh permission, quit, status, and selected profile. Update `QAWindowCommand` so `--qa-window --qa-render-path` captures the same dark menu-bar panel with deterministic dimensions. Add a lightweight image validation script that checks the PNG exists and has dark dominant pixels; do not require human screenshot review.
  Must NOT do: Do not add a landing page, marketing copy, nested cards, animated visual effects, or a one-hue purple/blue theme. Do not hide permission status.

  Parallelization: Can parallel: YES | Wave 1 | Blocks: [7, 8] | Blocked by: []

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `Sources/DDalGGakApp/ContentView.swift:8-21` - current compact panel structure and width.
  - Pattern:  `Sources/DDalGGakApp/ContentView.swift:22-52` - current dark gradient background to simplify into a flatter black treatment.
  - Pattern:  `Sources/DDalGGakApp/ContentView.swift:105-136` - current listen, pause, and quit controls.
  - Pattern:  `Sources/DDalGGakApp/ContentView.swift:139-169` - permission status must remain visible.
  - Pattern:  `Sources/DDalGGakApp/QAWindowCommand.swift:17-33` - QA render window wraps `ContentView` in a dark host.
  - Test:     future `Scripts/verify_dark_render.sh` - shell helper that inspects generated PNG metadata/pixels using `sips` and a tiny Swift or shell check.

  Acceptance criteria (agent-executable only):
  - [ ] `swift build 2>&1 | tee evidence/task-3-build.txt` exits 0.
  - [ ] `.build/debug/DDalGGak --qa-window --qa-render-path evidence/task-3-render.png 2>&1 | tee evidence/task-3-render.txt` exits 0.
  - [ ] `bash Scripts/verify_dark_render.sh evidence/task-3-render.png 2>&1 | tee evidence/task-3-dark-render.txt` exits 0 and reports a dark dominant background.
  - [ ] `bash Scripts/verify_ui_simplicity.sh 2>&1 | tee evidence/task-3-ui-audit.txt` exits 0.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: dark panel renders deterministically
    Tool:     bash
    Steps:    swift build && .build/debug/DDalGGak --qa-window --qa-render-path evidence/task-3-render.png 2>&1 | tee evidence/task-3-render.txt && bash Scripts/verify_dark_render.sh evidence/task-3-render.png
    Expected: Exit 0, PNG exists, dimensions are stable, and dark-pixel validation passes.
    Evidence: evidence/task-3-render.png

  Scenario: required controls remain present
    Tool:     bash
    Steps:    rg -n "Keyboard sounds|Listen|pause.fill|power|Refresh permission|statusText|selectedProfile" Sources/DDalGGakApp/ContentView.swift | tee evidence/task-3-controls.txt
    Expected: Exit 0 and all required control/status strings or symbols are present.
    Evidence: evidence/task-3-controls.txt
  ```

  Commit: YES | Message: `style(app): simplify black menu bar panel` | Files: [`Sources/DDalGGakApp/ContentView.swift`, `Sources/DDalGGakApp/QAWindowCommand.swift`, `Scripts/verify_dark_render.sh`, `Scripts/verify_ui_simplicity.sh`, `Tests`]

- [ ] 4. Expand smoke and performance diagnostics

  What to do: Extend `SmokeCommand` from one synthetic key to repeatable multi-event diagnostics while keeping the current single-key flags backward compatible. Add `--simulate-key-count`, `--startup-log`, and deterministic latency output. Report aggregate values only: selected profile, sample count, p95 schedule latency, startup/audio warm duration if measured, and denied-permission status when requested. Optimize practical hot paths if tests expose avoidable overhead: keep buffers prebuilt in `AVAudioEngineKeySoundPlayer`, avoid profile lookup churn if simple caching is justified, and ensure repeated smoke events do not allocate per-key logs.
  Must NOT do: Do not add per-key event logs, typed character fields, background network checks, or OS-permission prompts in smoke mode.

  Parallelization: Can parallel: YES | Wave 1 | Blocks: [7, 8] | Blocked by: []

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `Sources/DDalGGakApp/SmokeCommand.swift:4-39` - current smoke command parses `--smoke`, `--profile`, `--simulate-key`, and `--latency-log`.
  - API/Type: `Sources/DDalGGakCore/KeySoundEngine.swift:39-51` - event handling returns schedule latency and selected profile.
  - API/Type: `Sources/DDalGGakCore/LatencySummary.swift:3-22` - current aggregate latency summary shape.
  - Pattern:  `Sources/DDalGGakMac/AVAudioEngineKeySoundPlayer.swift:22-41` - buffers and player nodes are prepared during initialization.
  - Test:     `Tests/DDalGGakCoreTests/LatencySummaryTests.swift:4-16` - p95 aggregate testing pattern.
  - Test:     `Tests/DDalGGakCoreTests/KeySoundEngineTests.swift:4-34` - accepted/rejected event test style.

  Acceptance criteria (agent-executable only):
  - [ ] `swift test --filter SmokeCommandTests 2>&1 | tee evidence/task-4-smoke-red.txt` fails before implementation for missing multi-event flags.
  - [ ] `swift test --filter SmokeCommandTests 2>&1 | tee evidence/task-4-smoke-green.txt` exits 0 after implementation.
  - [ ] `swift build 2>&1 | tee evidence/task-4-build.txt` exits 0.
  - [ ] `.build/debug/DDalGGak --smoke --profile blue --simulate-key-count 100 --latency-log evidence/task-4-latency.json --startup-log evidence/task-4-startup.json 2>&1 | tee evidence/task-4-smoke.txt` exits 0.
  - [ ] `bash -lc 'rg -n "\"sampleCount\"[[:space:]]*:[[:space:]]*100|\"selectedProfile\"[[:space:]]*:[[:space:]]*\"blue\"" evidence/task-4-latency.json | tee evidence/task-4-json-fields.txt'` exits 0.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: 100-event smoke stays under latency budget
    Tool:     bash
    Steps:    .build/debug/DDalGGak --smoke --profile blue --simulate-key-count 100 --latency-log evidence/task-4-latency.json 2>&1 | tee evidence/task-4-smoke.txt
    Expected: Exit 0; latency JSON has sampleCount 100 and p95ScheduleMs <= 20.
    Evidence: evidence/task-4-latency.json

  Scenario: smoke output contains no key payload
    Tool:     bash
    Steps:    bash -lc 'if rg -n "(keyCode|character|text|timestamp|events)" evidence/task-4-latency.json evidence/task-4-smoke.txt > evidence/task-4-smoke-privacy.txt; then cat evidence/task-4-smoke-privacy.txt; exit 1; fi; printf "no key payload fields\n" > evidence/task-4-smoke-privacy.txt'
    Expected: Exit 0; only aggregate profile/count/latency/startup fields are emitted.
    Evidence: evidence/task-4-smoke-privacy.txt
  ```

  Commit: YES | Message: `test(smoke): add aggregate performance diagnostics` | Files: [`Sources/DDalGGakApp/SmokeCommand.swift`, `Sources/DDalGGakCore/LatencySummary.swift`, `Sources/DDalGGakMac/AVAudioEngineKeySoundPlayer.swift`, `Tests`]

- [ ] 5. Add terminal GitHub release helper and dry-run checks

  What to do: Add `Scripts/release_github.sh` as the single terminal entry point for local release preparation. It must support `--version vX.Y.Z`, `--dry-run`, and `--skip-push`. In dry-run, it validates semver tag shape, checks required tools (`swift`, `rg`, `codesign`, `ditto`, `shasum`, `gh` only for non-dry-run publish), runs `swift test`, `Scripts/security_check.sh`, `Scripts/package_app.sh`, `codesign --verify`, packaged smoke, and checksum validation. For real mode, it must require an existing git repository, clean worktree, configured remote, and explicit tag push command. Because this workspace currently is not a git repository, dry-run must pass without pretending a tag was pushed; real mode must fail with a clear `release_github: git repository required` message.
  Must NOT do: Do not embed tokens, read repository secrets, create a GitHub Release directly from local script, or bypass `.github/workflows/release.yml`. The helper prepares and pushes tags; the workflow creates the draft release.

  Parallelization: Can parallel: YES | Wave 1 | Blocks: [6, 7, 8] | Blocked by: []

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `README.md:30-43` - current documented release flow is tag-driven.
  - Pattern:  `.github/workflows/release.yml:45-92` - tags matching `v*.*.*` create draft GitHub Releases.
  - Pattern:  `Scripts/package_app.sh:17-30` - existing semver/build/bundle validation style.
  - Pattern:  `Scripts/package_app.sh:78-84` - package script prints artifact paths.
  - Pattern:  `Docs/GitHubRelease.md:36-49` - current release procedure and verification commands.
  - External: `https://cli.github.com/manual/gh_release_create` - GitHub CLI command used by workflow for release creation.

  Acceptance criteria (agent-executable only):
  - [ ] `bash Scripts/release_github.sh --version v0.1.0 --dry-run 2>&1 | tee evidence/task-5-release-dry-run.txt` exits 0.
  - [ ] `bash Scripts/release_github.sh --version 0.1.0 --dry-run 2>&1 | tee evidence/task-5-release-invalid.txt` exits non-zero and prints `release_github: version must look like vX.Y.Z`.
  - [ ] `bash Scripts/release_github.sh --version v0.1.0 2>&1 | tee evidence/task-5-release-no-git.txt` exits non-zero in this workspace and prints `release_github: git repository required`.
  - [ ] `bash -lc 'if rg -n "(GH_TOKEN|GITHUB_TOKEN|secrets\\.|gh release create)" Scripts/release_github.sh > evidence/task-5-no-token.txt; then cat evidence/task-5-no-token.txt; exit 1; fi; printf "no token or release creation in helper\n" > evidence/task-5-no-token.txt'` exits 0.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: release dry-run proves terminal deployability gates
    Tool:     bash
    Steps:    bash Scripts/release_github.sh --version v0.1.0 --dry-run 2>&1 | tee evidence/task-5-release-dry-run.txt
    Expected: Exit 0 and evidence contains swift test, security_check, package_app, codesign verify, smoke, and checksum verification.
    Evidence: evidence/task-5-release-dry-run.txt

  Scenario: real release refuses missing git repo
    Tool:     bash
    Steps:    bash Scripts/release_github.sh --version v0.1.0 2>&1 | tee evidence/task-5-release-no-git.txt
    Expected: Non-zero exit and exact message `release_github: git repository required`.
    Evidence: evidence/task-5-release-no-git.txt
  ```

  Commit: YES | Message: `build(release): add terminal release dry run` | Files: [`Scripts/release_github.sh`, `README.md`, `Docs/GitHubRelease.md`, `Tests`]

- [ ] 6. Harden security checks and workflow invariants

  What to do: Update `Scripts/security_check.sh` and `.github/workflows/release.yml` so security checks enforce the current release-hardening invariants: no runtime network APIs, no forbidden privacy plist keys, `NSInputMonitoringUsageDescription`, `LSUIElement`, ad-hoc signing, SHA256SUMS, release helper presence, no `pull_request_target`, no `secrets.`, least-privilege permissions, checkout credential persistence disabled, packaged smoke with multi-event flag, and draft release only on semver tags. Keep the allowlist for GitHub Actions narrow.
  Must NOT do: Do not add secrets to CI. Do not make release jobs run on pull requests. Do not remove the packaged smoke test.

  Parallelization: Can parallel: NO | Wave 2 | Blocks: [7, 8] | Blocked by: [2, 5]

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `Scripts/security_check.sh:60-70` - current runtime network and privacy scanner.
  - Pattern:  `Scripts/security_check.sh:72-91` - current release artifact and workflow order checks.
  - Pattern:  `.github/workflows/release.yml:11-13` - default workflow permissions are read-only.
  - Pattern:  `.github/workflows/release.yml:30-43` - verify job runs tests, security, package, codesign, and smoke.
  - Pattern:  `.github/workflows/release.yml:51-92` - release job gets `contents: write` only for tag releases and creates a draft.
  - Pattern:  `Scripts/package_app.sh:60-65` - plist keys to enforce.

  Acceptance criteria (agent-executable only):
  - [ ] `Scripts/security_check.sh 2>&1 | tee evidence/task-6-security.txt` exits 0.
  - [ ] `rg -n "LSUIElement|Scripts/release_github.sh|simulate-key-count|contents: write|persist-credentials: false|--draft" Scripts/security_check.sh .github/workflows/release.yml | tee evidence/task-6-invariants.txt` exits 0.
  - [ ] `bash -lc 'if rg -n "(pull_request_target|secrets\\.)" .github/workflows/release.yml > evidence/task-6-workflow-deny.txt; then cat evidence/task-6-workflow-deny.txt; exit 1; fi; rg -n "contents: write" .github/workflows/release.yml | tee evidence/task-6-contents-write.txt'` exits 0.
  - [ ] `bash Scripts/release_github.sh --version v0.1.0 --dry-run 2>&1 | tee evidence/task-6-release-dry-run.txt` exits 0.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: security scanner accepts intended release surface
    Tool:     bash
    Steps:    Scripts/security_check.sh 2>&1 | tee evidence/task-6-security.txt
    Expected: Exit 0 and output contains `security_check: passed`.
    Evidence: evidence/task-6-security.txt

  Scenario: workflow stays draft-release only
    Tool:     bash
    Steps:    rg -n "if: startsWith\\(github.ref, 'refs/tags/v'\\)|gh release create|--draft|permissions:|contents: write" .github/workflows/release.yml | tee evidence/task-6-workflow.txt
    Expected: Exit 0 and release creation remains tag-gated, draft-only, and limited to contents: write in release job.
    Evidence: evidence/task-6-workflow.txt
  ```

  Commit: YES | Message: `ci(release): harden draft release checks` | Files: [`Scripts/security_check.sh`, `.github/workflows/release.yml`, `Scripts/release_github.sh`]

- [ ] 7. Finalize docs for actual shipped behavior

  What to do: Update `README.md`, `Docs/GitHubRelease.md`, `Docs/Distribution.md`, `Docs/Privacy.md`, and add `Docs/QA.md` if absent. Document the exact local commands, menu-bar-only behavior, black control surface, settings persistence, smoke/performance evidence, dry-run release helper, tag-driven GitHub workflow, and Apple distribution boundary. State that ad-hoc artifacts are pre-distribution and not notarized. Include official Apple references for `MenuBarExtra`, `LSUIElement`, Developer ID, and notarization.
  Must NOT do: Do not claim actual GitHub publication was completed from this non-git workspace. Do not claim Developer ID signing/notarization is complete.

  Parallelization: Can parallel: NO | Wave 2 | Blocks: [8] | Blocked by: [1, 2, 3, 4, 5, 6]

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `README.md:5-11` - current local development command block.
  - Pattern:  `README.md:30-45` - current tag-driven GitHub release overview.
  - Pattern:  `Docs/GitHubRelease.md:5-10` - current artifact list.
  - Pattern:  `Docs/GitHubRelease.md:30-49` - current ad-hoc signing and release procedure.
  - Pattern:  `Docs/Distribution.md:5-13` - current Developer ID boundary.
  - Pattern:  `Docs/Privacy.md:5-32` - current local-only and no typed-character rules.
  - External: `https://developer.apple.com/documentation/swiftui/menubarextra` - menu-bar extra API.
  - External: `https://developer.apple.com/documentation/bundleresources/information-property-list/lsuielement` - agent app plist key.
  - External: `https://developer.apple.com/support/developer-id/` - Developer ID requirements.
  - External: `https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution` - notarization requirements and `notarytool` boundary.

  Acceptance criteria (agent-executable only):
  - [ ] `rg -n "MenuBarExtra|LSUIElement|menu-bar|black|settings|release_github|dry-run|Developer ID|notarized|SHA256SUMS|100% local" README.md Docs | tee evidence/task-7-docs-grep.txt` exits 0.
  - [ ] `bash -lc 'if rg -n "(notarized production release|Gatekeeper-friendly public release complete|GitHub release published from this workspace)" README.md Docs > evidence/task-7-no-false-claims.txt; then cat evidence/task-7-no-false-claims.txt; exit 1; fi; printf "no false release claims\n" > evidence/task-7-no-false-claims.txt'` exits 0.
  - [ ] `Scripts/security_check.sh 2>&1 | tee evidence/task-7-security.txt` exits 0.
  - [ ] `bash Scripts/release_github.sh --version v0.1.0 --dry-run 2>&1 | tee evidence/task-7-release-dry-run.txt` exits 0.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: docs expose exact terminal path
    Tool:     bash
    Steps:    rg -n "swift test|Scripts/security_check.sh|Scripts/package_app.sh|Scripts/release_github.sh --version v0.1.0 --dry-run|git tag v0.1.0|git push origin v0.1.0" README.md Docs/GitHubRelease.md Docs/QA.md | tee evidence/task-7-terminal-docs.txt
    Expected: Exit 0 and docs include exact local verification plus real tag-push commands.
    Evidence: evidence/task-7-terminal-docs.txt

  Scenario: docs preserve distribution boundary
    Tool:     bash
    Steps:    rg -n "ad-hoc|pre-distribution|not notarized|Developer ID|Apple Developer Program|notarytool" Docs/Distribution.md Docs/GitHubRelease.md | tee evidence/task-7-distribution-boundary.txt
    Expected: Exit 0 and docs clearly separate local artifacts from future paid Developer ID/notarized releases.
    Evidence: evidence/task-7-distribution-boundary.txt
  ```

  Commit: YES | Message: `docs(release): document menu bar deployment path` | Files: [`README.md`, `Docs/GitHubRelease.md`, `Docs/Distribution.md`, `Docs/Privacy.md`, `Docs/QA.md`]

- [ ] 8. Capture end-to-end finish evidence

  What to do: Run the full finish gate after Tasks 1-7. Create `evidence/` if absent. Execute tests, security check, release dry-run, package, plist validation, codesign verification, packaged smoke with 100 events, dark UI render, dark render validation, checksum validation, and a source scope audit. If OS-level app automation is available, launch the packaged app and capture a menu-bar/window screenshot; otherwise use the deterministic `--qa-window` render as the required GUI artifact and record the automation limitation.
  Must NOT do: Do not leave `DDalGGak` running. Do not require TCC permission grants. Do not publish a GitHub release from this non-git workspace.

  Parallelization: Can parallel: NO | Wave 2 | Blocks: [final] | Blocked by: [1, 2, 3, 4, 5, 6, 7]

  References (executor has NO interview context - be exhaustive):
  - Pattern:  `.omo/ulw-loop/brief.md:1` - current objective requires GitHub-terminal deployable, optimized, black menu-bar-first, local-only, and QA-proven behavior.
  - Pattern:  `Scripts/package_app.sh:37-84` - package artifact command and outputs.
  - Pattern:  `.github/workflows/release.yml:30-92` - CI/release gate to mirror locally.
  - Pattern:  `Sources/DDalGGakApp/QAWindowCommand.swift:37-48` - deterministic render exits after screenshot capture.
  - Pattern:  `SECURITY.md:24-35` - release security rules.
  - Test:     all `Tests/DDalGGakCoreTests/*.swift` and `Tests/DDalGGakMacTests/*.swift` - full test suite.

  Acceptance criteria (agent-executable only):
  - [ ] `swift test 2>&1 | tee evidence/task-8-swift-test.txt` exits 0.
  - [ ] `Scripts/security_check.sh 2>&1 | tee evidence/task-8-security.txt` exits 0.
  - [ ] `bash Scripts/release_github.sh --version v0.1.0 --dry-run 2>&1 | tee evidence/task-8-release-dry-run.txt` exits 0.
  - [ ] `bash Scripts/package_app.sh 2>&1 | tee evidence/task-8-package.txt` exits 0.
  - [ ] `plutil -lint dist/DDalGGak.app/Contents/Info.plist 2>&1 | tee evidence/task-8-plutil.txt` exits 0.
  - [ ] `codesign --verify --deep --strict dist/DDalGGak.app 2>&1 | tee evidence/task-8-codesign.txt` exits 0.
  - [ ] `dist/DDalGGak.app/Contents/MacOS/DDalGGak --smoke --profile blue --simulate-key-count 100 --latency-log evidence/task-8-latency.json 2>&1 | tee evidence/task-8-smoke.txt` exits 0.
  - [ ] `dist/DDalGGak.app/Contents/MacOS/DDalGGak --qa-window --qa-render-path evidence/task-8-render.png 2>&1 | tee evidence/task-8-render.txt` exits 0.
  - [ ] `bash Scripts/verify_dark_render.sh evidence/task-8-render.png 2>&1 | tee evidence/task-8-dark-render.txt` exits 0.
  - [ ] `bash -lc 'if rg -n "(URLSession|NSURLConnection|NWConnection|Network\\.|CFNetwork|typed characters.*write|notarized production release|pull_request_target|secrets\\.)" Package.swift Sources Tests Scripts README.md Docs .github/workflows > evidence/task-8-scope-audit.txt; then cat evidence/task-8-scope-audit.txt; exit 1; fi; printf "scope audit passed\n" > evidence/task-8-scope-audit.txt'` exits 0.

  QA scenarios (MANDATORY - task incomplete without these):
  ```
  Scenario: full local release gate passes
    Tool:     bash
    Steps:    bash Scripts/release_github.sh --version v0.1.0 --dry-run 2>&1 | tee evidence/task-8-release-dry-run.txt
    Expected: Exit 0 and evidence shows tests, security scan, package, codesign, smoke, and checksum verification.
    Evidence: evidence/task-8-release-dry-run.txt

  Scenario: packaged UI render is black and readable
    Tool:     bash
    Steps:    dist/DDalGGak.app/Contents/MacOS/DDalGGak --qa-window --qa-render-path evidence/task-8-render.png 2>&1 | tee evidence/task-8-render.txt && bash Scripts/verify_dark_render.sh evidence/task-8-render.png 2>&1 | tee evidence/task-8-dark-render.txt
    Expected: Exit 0, PNG exists, dark validation passes, and render command terminates the app.
    Evidence: evidence/task-8-render.png
  ```

  Commit: YES | Message: `chore(release): capture finish gate evidence` | Files: [`evidence`, `README.md`, `Docs/QA.md`]

## Final verification wave (MANDATORY - after all implementation tasks)
> Runs in PARALLEL. ALL must APPROVE. Surface results to the caller and wait for an explicit "okay" before declaring complete.
- [ ] F1. Plan compliance audit - every task done, every acceptance criterion met
- [ ] F2. Code quality review - diagnostics clean, idioms match, no dead code
- [ ] F3. Real manual QA - every QA scenario executed with evidence captured
- [ ] F4. Scope fidelity - nothing extra shipped beyond Must-Have, nothing Must-NOT-Have introduced

## Commit strategy
- One logical change per commit. Conventional Commits (`<type>(<scope>): <subject>` body + footer).
- Atomic: every commit builds and passes tests on its own.
- No "WIP" / "fix typo squash later" commits on the final branch - clean up before merge.
- If `.git` is still absent, initialize or connect the repository before task commits; do not pretend GitHub publication happened without a remote.
- Reference the plan file path in the final commit footer: `Plan: plans/keycap-release-hardening-finish.md`.

## Success criteria
- All Must-Have shipped; all QA scenarios pass with captured evidence; F1-F4 approved; commit history clean.
- The packaged app is menu-bar-only via `MenuBarExtra` and `LSUIElement=true`.
- Settings persist without storing keypress payloads.
- `swift test`, `Scripts/security_check.sh`, `Scripts/package_app.sh`, `codesign --verify`, packaged 100-event smoke, dark UI render validation, and release dry-run all pass.
- GitHub deployment is terminal-ready through tag push and the draft-release workflow, with real publication deferred until a git remote exists.
