# expo-observe Swift 6 compiler reproduction

On macOS with Swift 6 (tested with Apple Swift 6.4.4) and pnpm 12.30.1:

    pnpm install --frozen-lockfile
    bash reproduce.sh

Expected: successful type checking. Actual: Swift rejects the switch in ObserveAttributeValue.anyValue.

The script extracts the enum and extension from the installed, unmodified npm packages. It builds the interface as a separate module with library evolution enabled to simulate a resilient module boundary. This isolates the compiler diagnostic without requiring EAS, signing or a full iOS build. It does not establish how EAS built the interface.

To verify the workaround, add these lines after the bool branch in the extracted extension's source in node_modules/expo-observe/ios/ExpoObserve/IntegrationClient.swift and rerun the script:

    @unknown default:
      return String(describing: self)
