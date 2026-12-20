# Playbook: build an app from a spec

This file tells an AI assistant **how** to build an app from this repository's iOS template. [spec.md](spec.md), in the same folder, says **what** to build. Nothing here is about one particular app: to build another one, copy this file to a new folder and write a new `spec.md` next to it.

## 1. Ground rules

1. **The spec decides what the app does.** The template decides how the code is organized. A linked design decides how it looks. If they disagree, follow them in that order and report it.
2. **Write only in this playbook's folder.** The template and everything else in the repository are read-only. If the template seems wrong or lacks something, solve it in the app's own code and report it. Only temporary files go elsewhere, outside the repository: workers' copies of the app (section 6.1), saved design frames (section 3) and build output.
3. **Build only what the spec asks for.** No extra features, and no debug menus, test switches or sample errors in the app. Tests use fakes instead.
4. **Build from the template and its guides,** not from other example apps in this repository.
5. **Never invent a result.** Report a test as passing only if you ran it.
6. Do not commit, push or install anything unless the user asks.

## 2. Roles and models

- **Orchestrator:** the AI the user gave this playbook to. It plans, starts workers, checks their work and reports. It writes no app code itself; a problem goes back to the worker that owns the file.
- **Worker:** a sub-agent that builds one chunk. It starts with no memory of the conversation, so its prompt must tell it what to read.

If the tool cannot start sub-agents, build the chunks yourself, one at a time, in the plan's order.

| Tier | Claude model | Use it for |
|---|---|---|
| Large | Opus | Navigation, shared design, concurrency, review |
| Medium | Sonnet | Ordinary screens, services and tests |
| Small | Haiku | Short, fully specified writing |

With another AI tool, use its closest model for each tier.

## 3. Prepare

1. Read `spec.md` completely.
2. Read the repository's `README.md` ("For AI assistants"), then `BasicTemplate/Doc/AI_INTEGRATION_GUIDE.md` and `AI_ARCHITECTURE_AND_STANDARDS.md`. Read `COORDINATOR_GUIDE.md` and the code in `BasicTemplate/Core/` and `BasicTemplate/Coordinator/` before planning navigation.
3. If the spec links to a design, save every frame the spec lists as an image, once, in a folder outside the repository, and look at each one. Name each file after its screen. You and the workers use these files from then on, because design tools can limit how often they are called. If the images are scaled, note the factor in the plan. If you cannot get a frame, stop and tell the user.
4. Check that every file the spec refers to exists.
5. List the installed simulators: `xcrun simctl list devices available`. Refer to a simulator by ID, because names can repeat.
6. If `plan.md` already exists, do not start over: continue from its status column (section 4.2).

## 4. Plan

### 4.1 Ask first

If something in the spec is missing, contradictory or impossible, ask the user, all questions at once. Settle small things yourself and list them in the plan as assumptions.

### 4.2 Write `plan.md`

Keep it to about two pages. It has numbered sections:

1. **Assumptions** and anything the template does not offer that the app needs, with how you will solve it.
2. **Design:** the screens and who navigates to what, the services and shared data, and the shared look (colors, reusable views).
3. **Contracts:** the exact names and shapes of everything that one chunk defines and another uses. Workers build to these.
4. **Chunks:** a table with number, what it builds, the requirements it covers, the files it owns, wave, model tier, effort and status (`todo`, `done`).
5. **Coverage:** every requirement number in the spec, with the chunk that builds it and how it is checked (unit test, UI test, screenshot or reading the code).

### 4.3 Rules for chunks

1. **Waves:** chunks in the same wave run at the same time. The project must build and all its tests must pass at the end of every wave.
2. **One owner per file.** Two chunks in the same wave never own the same file. Put shared files, such as the main coordinator and the dependency registration, in one chunk per wave.
3. **Wave 1 is one chunk:** project setup (section 5).
4. Put what others depend on in a wave before the screens: models, services, shared look, the navigation structure and every view that more than one screen uses, such as a card or a row. To find those views, list the parts of each screen while planning.
5. A chunk includes the unit tests for its code, in its own test file.
6. Prefer fewer, larger chunks. A small app needs about six to ten.

### 4.4 Stop for approval

Show the user a short summary of the plan and wait. **Build nothing before the user approves.** If they ask for changes, update `plan.md` and ask again.

## 5. Project setup (always chunk 1)

1. Copy `BasicTemplate.xcodeproj`, `BasicTemplate/` without `Doc/`, `Config/`, `Unit Tests/`, `UI Tests/` and `LICENSE` from the repository root into the app's folder. Skip `xcuserdata/`.
2. Rename `BasicTemplate`, `com.example.basictemplate` and `Basic Template` to the spec's names everywhere: project, targets, scheme, folders, bundle IDs, `@testable import`, file headers and the logger's fallback name. The test targets' bundle IDs end in `.tests` and `.uitests`.
3. Keep the copyright and `SPDX-License-Identifier` lines on every file copied or adapted from the template.
4. Apply the spec's device, orientation and appearance settings.
5. The template has optional parts. If the app will not use one, remove it with its tests and its registration in the container: debug flags (`flagDefault`), `LoadState` and `AppError`, `AppDataStore`, `UserDefaultsService` with `UserDefaultKeys`.
6. The project uses synchronized folders, so new files join their target without editing the project file.

Done when the renamed app builds, its tests pass, and a search for the old names finds nothing. The template's placeholder setting and Home text go when the first real screen replaces them.

## 6. Build

### 6.1 For each wave

1. If the wave has more than one chunk, make a fresh copy of the app's folder for each worker, outside the repository. Workers that share one folder break each other's builds. A single worker can use the app's folder itself.
2. Start one worker per chunk with the prompt in 6.2, on the planned model tier and effort.
3. When a worker reports, compare its copy with the app's folder and read the changes. Check them against its requirements, the contracts and the template's rules.
4. Send problems back to that worker, saying exactly what is wrong.
5. When a chunk is accepted, copy only the files it owns into the app's folder, and delete there any owned file that the worker removed.
6. When the whole wave is copied back, run the full test suite yourself in the app's folder. Delete the workers' copies once it passes.
7. Update the status in `plan.md`, tell the user in one or two lines, and start the next wave.

If a chunk fails three times, stop and ask the user.

### 6.2 Prompt for a worker

```text
You are building chunk <number> of <path to plan.md> in this repository.
Read: the plan; sections 1 and 7 of <path to playbook.md>; the requirements your chunk covers in
<path to spec.md>; and the template's README.md ("For AI assistants") and
BasicTemplate/Doc/AI_ARCHITECTURE_AND_STANDARDS.md. <For a screen: the paths of its
saved design frames. Do not open the design tool.>
Work in: <path to this worker's copy, or the app's folder>.
Edit only the files your chunk owns. Build exactly to the contracts. If a contract is wrong or you
need a change elsewhere, say so in your report instead of making it.
Simulator ID: <id>. Derived data path: <path>.
Report: files changed, requirements covered, test command and exact counts, warnings, assumptions,
and anything in the spec, plan or template that was unclear or wrong.
```

## 7. Building and testing

1. Give every worker its own simulator and derived data path. With too few simulators, workers only build, and the orchestrator runs their tests.
2. Run tests with parallel testing off and save the result:

   ```bash
   xcodebuild test -project <App>.xcodeproj -scheme <App> -destination 'platform=iOS Simulator,id=<id>' -derivedDataPath <path> -resultBundlePath <new path>.xcresult -parallel-testing-enabled NO
   xcrun xcresulttool get test-results summary --path <path>.xcresult
   ```

   Take the counts from the second command. The "Executed N tests" line of the first leaves out Swift Testing tests.
3. Fix every compiler warning in the app's code, including ones that come from the template.
4. Tests do not use the network, the real clock or the app's saved data. Pass in a fake, a fixed date or a separate store.
5. Give controls stable accessibility identifiers, and use those in UI tests, not positions or visible text.
6. UI tests set the orientation and do not depend on data left by earlier runs. Solve this in the tests, for example with unique names, not with a switch in the app. The template's launch tests can leave a simulator in landscape.
7. Leave no build, test or waiting command running when you finish.

## 8. Final check

The orchestrator does this itself:

1. Run the whole suite from a clean build, on a simulator no worker used, and build the Release configuration. There must be no compiler warnings.
2. Go through the coverage table in `plan.md`. Every requirement needs code and the check that was planned for it.
3. Run the app and take a screenshot of every screen. Compare each with its design frame and fix clear differences.
4. Search for leftovers: the template's names, mentions of the repository's example folders (`Example_`) in the code, placeholders, `print(`, unfinished notes and unused files.
5. Check with `git status` that nothing outside this playbook's folder changed.

## 9. Report

Keep it short. Give:

1. Whether the app is done, with the test counts and the device used.
2. Any requirement that is not met or could not be checked, by number.
3. Assumptions and choices the user may want to change.
4. Each chunk's model, effort and number of times it was sent back.
5. What was unclear, wrong or missing in this playbook, the spec and the template.
