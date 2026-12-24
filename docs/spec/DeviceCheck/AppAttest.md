<!-- SPDX-License-Identifier: Apache-2.0 -->
# DeviceCheck/AppAttest

Spec memo for `DCAppAttestService`, `DCDevice` and `DCError`: what an app gets on a simulator, where no key can be made and
no token had. What the simulator answers is under "Oracle answers"; the rest is from the documentation.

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

## Oracle answers

Probes are named under `conformance/probes/DeviceCheck/AppAttest/`.

- U1. `isSupported` is false for both objects (`simulator_support_flags`).
- U2. Each of the four `async` forms throws an `NSError` (the dynamic type) for which `error is DCError` is true, in the
  domain `com.apple.devicecheck.error` with code 1, `featureUnsupported`, no `userInfo` keys and the description "The
  operation couldn’t be completed. (com.apple.devicecheck.error error 1.)" (`generate_key_async`, `attest_key_async`,
  `generate_assertion_async`, `generate_token_async`). A second token request ends like the first
  (`repeated_token_requests`).
- U3. Each handler is called once, not inside the call on the calling thread and not on the main thread, with a `nil`
  value and the same error as the `async` form (`generate_key_handler`, `attest_key_handler`,
  `generate_assertion_handler`, `generate_token_handler`).
- U4. Attestation and assertion end the same for an empty identifier with an empty hash and for an unknown identifier
  with a 32-byte hash (`attest_key_async`, `generate_assertion_async`).
- U5. `shared` and `current` each give the identical object on two reads (`shared_objects_identity`).
- U6. The codes are 0 `unknownSystemFailure`, 1 `featureUnsupported`, 2 `invalidInput`, 3 `invalidKey`, 4
  `serverUnavailable`; `DCErrorDomain` and `DCError.errorDomain` are `com.apple.devicecheck.error`
  (`error_code_numbers`). `DCError.Code(rawValue:)` keeps -1, 5 and 6 (`error_code_from_number`).
- U7. `DCError(.featureUnsupported)` has `errorCode` 1 and no `userInfo` keys, equals another of its code and not one
  of another code, and casts to an `NSError` of the domain and code. A `userInfo` entry is kept through the cast and
  makes the value unequal to one without it (`error_made_from_code`). An `NSError` of the domain casts to `DCError`,
  also with code 99, whose `code.rawValue` is 99; one of another domain does not (`error_cast_from_nserror`).
  For an `NSError` with code 3 and a `userInfo` entry, `error_cast_from_nserror` also records the code and `userInfo`
  of the `DCError`, and `==` with the `DCError` made from the same code with and without that entry; no golden holds
  these yet.
- U8. A main-actor function may call the four `async` forms (`compile_main_actor_calls`).
- `errorUserInfo` (documented at `E/erroruserinfo`) has the keys and values of `userInfo`
  (`error_made_from_code`).
- `catch DCError.featureUnsupported` matches the error of token generation and `catch DCError.invalidKey` does not
  (`generate_token_async`). The operator behind it is `_ErrorCodeProtocol`'s of Apple's Foundation overlay
  (https://github.com/swiftlang/swift, tag swift-5.4-RELEASE, `stdlib/public/Darwin/Foundation/NSError.swift`).

## Not probed

- Whether a completion handler can run before its method returns: its thread, and whether it ran inside the call, are
  what is recorded. Nashi calls it from a global queue. A probe that holds the calling thread inside the call and then
  asks whether the handler ran would tell.

## Probes

The probes are under `conformance/probes/DeviceCheck/AppAttest/`, at most 20 of them (the item's limit), so the compile
probes group symbols. For U3 a completion-handler probe records whether the handler ran inside the call on the calling
thread. Whether a handler on another thread runs before or after the call returns depends on scheduling and is not recorded.
No probe changes process-wide state.
