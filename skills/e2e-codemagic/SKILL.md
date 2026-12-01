---
name: e2e-codemagic
description: Add e2e (the e2e.com AI/agentic end-to-end test framework) to a mobile app and run it on Codemagic CI, for Flutter or any iOS and Android project. Use when asked to set up e2e tests, write the e2e config, or add e2e steps to codemagic.yaml.
---

# e2e on Codemagic

e2e is an npm package. The tests run on the build machine itself: a simulator on a Mac for iOS, an emulator on a Linux instance for Android. There is nothing to host. A working reference is the Beanline sample: a small Flutter app with a `codemagic.yaml` and an `e2e/` folder. Read its files before writing your own.

## 1. Add e2e to the project

Create an `e2e/` folder with its own `package.json`:

```
npm i -D e2e @e2e-dev/mobile typescript zod ai
# optional, to record agent steps with a Claude Code login instead of a key:
npm i -D @e2e-dev/acp @agentclientprotocol/claude-agent-acp
```

`e2e.config.ts` names the app and the targets:

- `mobile({ platform: 'ios', device: process.env.E2E_IOS_DEVICE })`
- `mobile({ platform: 'android', device: process.env.E2E_ANDROID_DEVICE })`
- the app's bundle id / application id
- `agents.default` with a model, for agent steps (`gateway('provider/model')` from the AI SDK, key in `AI_GATEWAY_API_KEY`)
- `workers: 1` (one simulator or emulator)

Tests import `test` from `@e2e-dev/mobile` and `expect` from `e2e`, find controls with `screen.getByTestId('...')`, and call `await agent.act('...')` for steps where a model should find its own way.

## 2. Make controls findable

`getByTestId` reads the accessibility identifier. In Flutter that is `Semantics(identifier: 'id', child: ...)`. Put one in a small helper and wrap every control a test touches. In native or React Native apps use the platform's accessibility identifier / `testID`.

## 3. Codemagic workflows

Add steps in this order. Copy the exact scripts from the sample's `codemagic.yaml`; it has been run on both platforms.

**iOS** (default Mac machine; do not set `instance_type`):
1. Boot a simulator and write its UDID to `$CM_ENV` as `E2E_IOS_DEVICE`.
2. Install dependencies (`npm ci` inside `e2e/`).
3. Build for the simulator. Flutter: `flutter build ios --simulator --debug` (Release cannot be built for the simulator).
4. `xcrun simctl bootstatus "$E2E_IOS_DEVICE" -b`, then `simctl install` the `.app`.
5. `npx e2e run --target ios --reporter list,junit ... 2>&1 | tee .e2e/run.log`, with `test_report: e2e/.e2e/junit.xml`.

**Android** (needs `instance_type: linux_x2`: the Mac machines cannot run the emulator):
1. Start the emulator in the background (`nohup emulator -avd emulator-35 -no-window -no-audio -no-boot-anim -no-snapshot -gpu swiftshader_indirect`). Before it, run `adb kill-server`, `adb keygen ~/.android/adbkey` (if the key is missing) and `adb start-server`: an adb server is already running on the machine and ignores a key created later, so the device shows `unauthorized` (tested: the key alone is not enough).
2. Build an x86_64 release APK (`flutter build apk --release --target-platform android-x64`).
3. Wait for `sys.boot_completed` in a loop of about 5 minutes that prints `adb devices` and the emulator log and fails if the device never boots, then pause about 10 seconds to let the UI settle. The first test right after boot can fail with "Field focus was refused" otherwise.
4. `adb install`, then `npx e2e run --target android ...`.

Upload `e2e/.e2e/run.log`, `junit.xml`, `report.json` and `results/**` as artifacts so a failure can be read without opening the machine.

## 4. Agent steps without a key: the replay cache

`agent.act` records what the model did into `.e2e/cache/*.json`. With the recording committed, CI replays it with no model call and no key. CI never writes to the cache by default.

- A recording belongs to the test, the instruction text, the target and the bundle id. Change any of these and it must be re-recorded.
- Record locally with a Claude Code login: `claude auth login`, then `E2E_AGENT=claude-code E2E_RECORD_CACHE=1 E2E_IOS_DEVICE=<UDID> npx e2e run --target ios tests/agent.e2e.ts` (Android with `E2E_ANDROID_DEVICE=<serial>`). Wire these two variables in `e2e.config.ts`.
- A step is only recorded when a locator `expect` follows it and passes. Ambiguous instructions can stop early: say everything the agent must do ("add one cold brew, open the cart and place the order").
- `agent.assert` and anything that reads text off the screen always need a live model. Keep replayed tests to locator checks.
- Commit the JSON after reading it. It is plain test data.
- Select the agent test only when it can run: a key is set, or a recording for that target exists (`grep -qs '"targetId": "ios"' .e2e/cache/*.json`).

## 5. Gate a release

Put the exact same e2e steps at the start of a release workflow (tag trigger), then build and publish. If a test fails the build stops and nothing after it runs. Reuse steps through YAML anchors under `definitions.steps` so the gate and the check workflows cannot drift apart.

## Pitfalls seen

- Xcode 27 with Flutter 3.44: set the iOS deployment target to 15.0 or later, and `ARCHS[sdk=iphonesimulator*] = arm64` in `ios/Flutter/Debug.xcconfig`.
- `npm ERESOLVE` on `@e2e-dev/acp`: it needs `e2e` 0.25 or later.
- Codemagic variable groups listed in a workflow must exist on the app, even when empty. Create one through the API with `POST https://codemagic.io/api/v3/apps/{app_id}/variable-groups` and the body `{"name": "e2e"}`, or in the app's settings.
- Secrets (`AI_GATEWAY_API_KEY`) belong in a variable group, marked secure. Never in the yaml or the repo.
- Use code signing identities (`ios_signing`, `android_signing`, `integrations`) for release signing, referenced by name. No keychain or keystore scripts.

## Checking the work

Validate the yaml against the schema at https://codemagic.io/codemagic-schema.json, push, run the workflow, and read the `Tests` summary. The skill `codemagic-build-loop` covers starting and watching builds through the API.
