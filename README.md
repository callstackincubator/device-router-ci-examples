# DeviceRouter CI examples

Build a tiny native app, then run a smoke test from Linux. The [shared script](scripts/test.sh) installs the app, opens `dev.example.smoke`, waits for **Continue**, taps it and requires **Success** within ten seconds. Both CI files default to build only. A build passing says nothing about the device test.

Use this when simulator queues slow your team down. If you already have spare local capacity, keep it and compare total time and cost before switching. iOS still needs Xcode for the build.

```sh
git clone https://github.com/callstackincubator/device-router-ci-examples.git
cd device-router-ci-examples
```

## GitHub Actions

1. Fork the repo into a trusted account, enable Actions and restrict updates to `main` to trusted maintainers.
2. Open **Actions → Mobile CI → Run workflow** on `main`. Leave `hosted` unchecked. Download the Android APK and zipped simulator app from the run summary.
3. For device tests, create a `devicerouter` environment in **Settings → Environments**. Limit deployments to the `main` branch. Add a dedicated, limited [DeviceRouter API key](https://router.agent-device.dev/app/keys) as the environment secret `AGENT_DEVICE_CLOUD_API_KEY`. Require review if others can dispatch workflows.
4. Run [Mobile CI](.github/workflows/ci.yml) again with `hosted` checked. Two Linux jobs run in parallel. Your account needs two concurrent sessions. To run one platform, narrow the smoke job matrix.

## GitLab CI

Import this repository into a trusted project. Protect the default branch, restrict pipeline access and disable pipeline variable overrides. Use a Linux amd64 Docker runner for Android and the test job. For iOS, enable the GitLab hosted macOS runner or adapt the tag and image in [.gitlab-ci.yml](.gitlab-ci.yml) for your Apple Silicon runner with Xcode.

Under **Build → Pipelines → New pipeline**, select the protected default branch and choose `android` or `ios`. Leave `hosted` false for a build. To test, add `AGENT_DEVICE_CLOUD_API_KEY` in **Settings → CI/CD → Variables** with environment scope `devicerouter`. Use a dedicated limited key, masked and hidden, protected, with expansion off. Run again with `hosted` true. Each pipeline tests one platform.

## Run the same steps yourself

```sh
# Android on Linux with JDK 17, zip and ANDROID_HOME set
sdkmanager 'platforms;android-35' 'build-tools;35.0.0'
./scripts/build-android.sh  # build/Smoke.apk

# iOS on macOS with Xcode
./scripts/build-ios.sh      # build/Smoke.app.zip (arm64 simulator)
```

Copy the relevant output to the same path on a trusted Linux runner with Node 22.12+, npm, unzip and GNU coreutils. For Android, put the Android SDK platform-tools directory on PATH so the test job can run `adb`. Inject the key through your secret manager. Run one of the last two commands per device.

```sh
npm ci --ignore-scripts
./scripts/test.sh android
./scripts/test.sh ios
```

## Cost and cleanup

Each session requests at most **5 minutes and $0.50**. The GitHub pair is capped at $1 and one GitLab test at $0.50, plus any CI runner charges. Retries create fresh sessions. Check the disconnect output and [DeviceRouter](https://router.agent-device.dev/app/sessions) before retrying.

The script attempts to disconnect on success, error or a handled interruption. A hard runner shutdown can bypass cleanup. If the runner is still available, run `./node_modules/.bin/agent-device disconnect --session <name>` with the name printed at startup. Otherwise check the session in the dashboard. Revoke the key and delete the CI secret when finished.

Failure screenshots and accessibility snapshots are best effort after launch. Artifacts expire after one day. Public CI logs and artifacts may expose app content. Use only sample data, keep credentials out of pipeline inputs and never run untrusted code with the key. To adapt the example, replace the binary, app ID, button label and expected text together.
