# Test an Expo app in GitHub Actions

Mobile teams can copy [one workflow](.github/workflows/ci.yml) to test iOS and Android from Linux. Both jobs tap **Continue**, wait for **Success** and upload a screenshot.

The iOS job needs a DeviceRouter account with cloud builds enabled. Otherwise, build a simulator `.app` on a macOS runner, download it into the Linux job and pass its path to `agent-device install`.

## Run it in your fork

1. Fork this repo, enable Actions and protect `main`.
2. In **Settings → Environments**, create `devicerouter` and restrict deployments to `main`. Add a [DeviceRouter key](https://router.agent-device.dev/app/keys) as the environment secret `DEVICE_ROUTER_KEY`.
3. Choose **Actions → Mobile CI → Run workflow** on `main`. Download **ios** and **android** under **Artifacts**.

## Use your own app

Copy the workflow into `.github/workflows/`. Adjust the build steps, replace `dev.example.smoke` with your app ID and change the button and expected text. The iOS job uses a cloud Release build. Android builds a release APK with Expo and Gradle. Neither needs Metro.

The [Action](https://github.com/callstack/agent-device-action#readme) releases devices when each job ends. Each device has a five-minute, $0.50 limit. The iOS build has its own $0.50 limit. GitHub runner charges are separate.
