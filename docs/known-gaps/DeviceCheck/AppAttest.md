<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: DeviceCheck/AppAttest

What the area leaves out. The memo is `docs/spec/DeviceCheck/AppAttest.md`. The area is what an app gets on a simulator.

## Not reachable on the target

- A device with App Attest or DeviceCheck: no key, attestation object, assertion or token is ever made, and there is no
  server side (per-device bits, attestation checking, fraud receipts).
- The entitlement `com.apple.developer.devicecheck.appattest-environment` is not read
  (https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.developer.devicecheck.appattest-environment).

## Members beside the goal

- `DCError.init(_:userInfo:)` and `DCError.Code.init(rawValue:)` are not needed for an operation's error. Where the
  implementation does not take them on, they stay traps with their names.
- `DCError`'s cast from an `NSError` that the app builds itself, unless the oracle's record of an operation needs it.
- `init()`, which the two classes inherit from `NSObject`: no page says whether an app may make a second service or
  device object, and nothing here defines what such an object answers.
