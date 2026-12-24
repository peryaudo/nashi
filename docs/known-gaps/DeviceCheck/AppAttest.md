<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: DeviceCheck/AppAttest

What the area leaves out. The memo is `docs/spec/DeviceCheck/AppAttest.md`. The area is what an app gets on a simulator.

## Not reachable on the target

- A device with App Attest or DeviceCheck: no key, attestation object, assertion or token is ever made, and there is no
  server side (per-device bits, attestation checking, fraud receipts).
- The entitlement `com.apple.developer.devicecheck.appattest-environment` is not read
  (https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.developer.devicecheck.appattest-environment).

## Members beside the goal

- `~=` between a `DCError.Code` and an error, so `catch DCError.featureUnsupported` does not compile: neither it nor
  the protocol behind it is in `api-docs/DeviceCheck.json`.
- `DCError.errorUserInfo` is not in `api-docs/DeviceCheck.json`, so it is the empty default of `CustomNSError`, also
  for an error that has a `userInfo`.
- `DCError.Code` is the C enumeration `DCErrorCode` under a type alias; its reflected name is not probed.
- `init()`, which the two classes inherit from `NSObject`: no page says whether an app may make a second service or
  device object. One made so answers as the shared one does; that is not probed.
