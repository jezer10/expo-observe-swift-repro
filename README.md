# expo-observe 59.0.5 on iOS (Expo SDK 59)

This is the blank SDK 59 app with expo-dev-client 59.0.4 and expo-observe 59.0.5. The lockfile resolves expo-observe-interface 59.0.1. The goal is to reproduce this Swift diagnostic from an EAS iOS development build:

```text
IntegrationClient.swift:147:5: error: switch covers known cases, but 'ObserveAttributeValue' may have additional unknown values
```

## Native build

[Compare the two jobs](https://github.com/jezer10/expo-observe-swift-repro/actions/runs/51895071786) or manually dispatch the [workflow](.github/workflows/ios.yml) on a fork. Both jobs target a generic iOS device with Xcode 27.1 in Debug mode without signing. Only the patched job applies [fix.patch](fix.patch). A failure is evidence of this issue only if the diagnostic matches.

To reproduce on macOS with Xcode 27.1, CocoaPods, Node 24 and pnpm 12.30.1, use a fresh checkout for each variant:

```bash
pnpm install --frozen-lockfile
# For the patched variant ONLY, uncomment the following line:
# patch -d node_modules/expo-observe -p1 < fix.patch
pnpm exec expo prebuild --platform ios --no-install --template file:./node_modules/expo/template.tgz
cd ios
pod install
xcodebuild -workspace expoobserverepro.xcworkspace -scheme expoobserverepro \
  -configuration Debug -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
```

## Optional compiler diagnostic

After installing dependencies, run `bash reproduce.sh`. This extracts the enum and extension from the installed packages and explicitly enables library evolution for the interface module. It isolates the Swift 6 diagnostic independently of the native build. Neither native job runs this script.
