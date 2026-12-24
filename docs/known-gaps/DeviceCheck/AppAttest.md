<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: DeviceCheck/AppAttest

What the area leaves out. The memo is `docs/spec/DeviceCheck/AppAttest.md`. The area is what an app gets on a simulator.

## Not reachable on the target

- A device with App Attest or DeviceCheck: no key, attestation object, assertion or token is ever made, and there is no
  server side (per-device bits, attestation checking, fraud receipts).
- The entitlement `com.apple.developer.devicecheck.appattest-environment` is not read
  (https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.developer.devicecheck.appattest-environment).

## Members beside the goal

- `DCError.Code` is the C enumeration `DCErrorCode` under a type alias; its reflected name is not probed.
- `init()`, which the two classes inherit from `NSObject`: no page says whether an app may make a second service or
  device object. One made so answers as the shared one does; that is not probed.
- Review finding open, not verified against the oracle: `docs/known-gaps/DeviceCheck/AppAttest.md`:10: DCAppAttestService.generateKey(completionHandler:), attestKey(_:clientDataHash:completionHandler:), generateAssertion(_:clientDataHash:completionHandler:) and DCDevice.generateToken(completionHandler:): whether the handler, on another thread, can run before the method returns is not probed; Nashi calls it from a global queue.
