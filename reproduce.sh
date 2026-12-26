#!/bin/bash
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
interface=$(node -p "require('path').dirname(require.resolve('expo-observe-interface/package.json', {paths:['node_modules/expo-observe']}))")/ios/ExpoObserveInterface/ObserveIntegration.swift
client=node_modules/expo-observe/ios/ExpoObserve/IntegrationClient.swift
sed -n '/^public enum ObserveAttributeValue:/,/^}/p' "$interface" > "$tmp/Value.swift"
grep -q 'public enum ObserveAttributeValue' "$tmp/Value.swift"
swiftc -swift-version 6 -enable-library-evolution -emit-module -module-name ExpoObserveInterface -emit-module-path "$tmp/ExpoObserveInterface.swiftmodule" "$tmp/Value.swift"
echo 'import ExpoObserveInterface' > "$tmp/Client.swift"
sed -n '/^extension ObserveAttributeValue {/,/^}/p' "$client" >> "$tmp/Client.swift"
grep -q 'switch self' "$tmp/Client.swift"
swiftc -swift-version 6 -I "$tmp" -typecheck "$tmp/Client.swift"
