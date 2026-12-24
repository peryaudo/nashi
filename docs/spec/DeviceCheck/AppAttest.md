<!-- SPDX-License-Identifier: Apache-2.0 -->
# DeviceCheck/AppAttest

Spec memo for `DCAppAttestService`, `DCDevice` and `DCError`: what an app gets on a simulator, where no key can be made and
no token had. No golden exists yet, so nothing below is an oracle answer.

## Sources

Read 2026-12-23, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
`D` stands for `https://developer.apple.com/documentation/devicecheck`, `S` for `D/dcappattestservice`,
`V` for `D/dcdevice`, `E` for `D/dcerror-swift.struct`.

| Tag | Page |
|---|---|
| [module] | D |
| [service] | S |
| [shared] | S/shared |
| [att-supported] | S/issupported |
| [key] | S/generatekey(completionhandler:) |
| [attest] | S/attestkey(_:clientdatahash:completionhandler:) |
| [assert] | S/generateassertion(_:clientdatahash:completionhandler:) |
| [device] | V |
| [current] | V/current |
| [dev-supported] | V/issupported |
| [token] | V/generatetoken(completionhandler:) |
| [integrity] | D/establishing-your-app-s-integrity |
| [preparing] | D/preparing-to-use-the-app-attest-service |
| [domain] | D/dcerrordomain |
| [error] | E, with `errordomain`, `code-swift.property`, `errorcode`, `userinfo`, `init(_:userinfo:)` and the five accessors |
| [code] | E/code, with `init(rawvalue:)` and two of its cases |

## Surface

- `DCAppAttestService` and `DCDevice` are `NSObject` subclasses, each with one shared object: the class properties
  `shared` [shared] and `current` [current]. Both have `isSupported: Bool`.
- The service makes a key and gives its identifier [key], has Apple certify that key with a hash of client data [attest],
  and signs a hash with it [assert]. The device object makes a token [token].
- Each of the four operations has a completion-handler form and an `async throws` form [key] [attest] [assert] [token].
  The handler is `@Sendable` and receives an optional value and an optional `any Error`; [key], [attest] and [assert]
  say the error is a `DCError` and is `nil` on success.
- Errors are `DCError` values in the domain `DCErrorDomain` [error] [domain] with five codes: `unknownSystemFailure`,
  `featureUnsupported`, `invalidInput`, `invalidKey`, `serverUnavailable` [code]. `DCError` has a static accessor for each.

## Documented behavior

- App Attest must be checked with `isSupported` before use, and a device can lack it [att-supported] [integrity].
  [att-supported] gives false for a Mac, including iOS apps on Apple silicon. It says nothing of a simulator.
- `featureUnsupported` means that DeviceCheck is not available on this device [code] [error].
- `invalidInput` is for data not formatted correctly; `invalidKey` for a failed use of the key; `serverUnavailable` for
  not reaching Apple's service during attestation; `unknownSystemFailure` for another failure, such as of token
  generation [code] [error].
- The hash given to attestation and assertion should be at least 16 bytes long [attest] [assert]. No page says what a
  shorter one gives.
- Token generation fails for an app that is not tied to a developer account [token].

## What the item requires

On the target `DCAppAttestService.shared.isSupported` and `DCDevice.current.isSupported` are false, and each asynchronous
operation ends with the error the oracle records (BACKLOG.md). No network, key or token is involved. The probes are at
most 20.

## Raw values of the codes

No page gives the number behind a code. The domain is the five cases, and it must be recorded whole: `rawValue` of each of
the five, together with the string of `DCErrorDomain`. A probe that records only the code an operation ends with leaves
the other four unknown.

## Unspecified: confirm with a probe

- U1. `isSupported` of each of the two objects on the simulator: true or false, each recorded on its own.
- U2. For each of the four operations, in its `async` form: whether it returns or throws; of a thrown error the dynamic
  type, whether `error is DCError`, `(error as NSError).domain` and `.code`, the set of `userInfo` keys and
  `localizedDescription`. The four can differ, so each needs its own record.
- U3. For the completion-handler form: whether the handler is called at all; before or after the call returns; on the main
  thread or another; whether the value is `nil`; and whether the error equals that of the `async` form.
- U4. Whether the arguments of attestation and assertion matter: the same record for an empty key identifier with an empty
  hash, and for a non-empty unknown identifier with a 32-byte hash, tells `featureUnsupported` whatever is passed from
  `invalidInput` or `invalidKey` for bad input.
- U5. Whether two reads of `shared`, and two of `current`, give the identical object (`===`).
- U6. `DCError.Code.rawValue` of all five (see above); `DCError.errorDomain` against `DCErrorDomain`; what
  `DCError.Code(rawValue:)` gives for a number none of the five has.
- U7. Of a `DCError` made by `DCError(code)`: its `errorCode`, the keys of its `userInfo`, `==` with another of the same
  code, and the domain and code of it cast to `NSError`. And whether `NSError(domain: DCErrorDomain, code: n)` casts to
  `DCError` with `as?`.
- U8. Whether a main-actor function of a Swift 6 app may call the `async` forms on `shared` and `current` without a
  diagnostic. A compile probe tells: it compiles, or it names a sendability error.

## Probes

The probes are under `conformance/probes/DeviceCheck/AppAttest/`, at most 20 of them (the item's limit), so the compile
probes group symbols. For U3 a completion-handler probe records whether the handler ran inside the call on the calling
thread. Whether a handler on another thread runs before or after the call returns depends on scheduling and is not recorded.
No probe changes process-wide state.
