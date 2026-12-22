<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/URLSessionChallenges

How an authentication challenge that a custom `URLProtocol` sends to its client with
`urlProtocol(_:didReceive:)` reaches the session's or the task's delegate, and how the delegate's
`URLSession.AuthChallengeDisposition` and credential answer the challenge's sender. The area has no
type of its own. Its api-docs entries belong to the areas that own the types:
[URLSession](URLSession.md) (delegates, dispositions), [URLProtocol](URLProtocol.md) (the client),
[URLCredential](URLCredential.md) (challenge, sender, credential, protection space).
Statements are in our own words. The pinned oracle is iOS 26.2.

## Sources

Fetched 2026-12-21, one page at a time, more than one second apart, as the page data of the
documentation site. All paths are under `https://developer.apple.com/documentation/foundation/`.

| Tag | Page |
|---|---|
| S-del | `urlsessiondelegate/urlsession(_:didreceive:completionhandler:)` |
| T-del | `urlsessiontaskdelegate/urlsession(_:task:didreceive:completionhandler:)` |
| P-recv | `urlprotocolclient/urlprotocol(_:didreceive:)` |
| P-canc | `urlprotocolclient/urlprotocol(_:didcancel:)` |
| Disp | `urlsession/authchallengedisposition` and the pages of its four cases |
| Sender | `urlauthenticationchallenge/sender` and the five method pages under `urlauthenticationchallengesender/` |
| Art | `handling-an-authentication-challenge` |

No WWDC session or Apple OSS was used.

## Declarations

- `URLSessionDelegate` and `URLSessionTaskDelegate` each declare the challenge method twice, as
  their pages do (S-del, T-del): with a completion handler, and `async` returning
  `(URLSession.AuthChallengeDisposition, URLCredential?)`. All four are optional.
- The completion-handler forms carry the Objective-C selectors of the pages
  (`URLSession:didReceiveChallenge:completionHandler:` and the `task:` form). The `async` forms
  keep inferred selectors, because the compiler rejects two requirements with one selector
  (ADR-0268 met the same case). So `responds(to:)` with the documented selector is false for a
  delegate that implements only the `async` form; the delivery code has to look for both.
- The sender protocol, the client requirements, the dispositions, the challenge and the
  credential were already declared.

## Documented behavior

- D1. A session-level challenge is one whose authentication method is NTLM, Negotiate, client
  certificate or server trust. It goes to the session delegate's
  `urlSession(_:didReceive:...)`. If there is no such method, it goes to the task method
  `urlSession(_:task:didReceive:...)`. [S-del, T-del]
- D2. A challenge of any other method goes only to the task method. The session-level method is
  not called for it, even if it is the only one implemented. [S-del, T-del]
- D3. A delegate answers by calling the completion handler (or returning, in the `async` form)
  with a disposition and a credential. The credential counts for `useCredential` only; the other
  three dispositions ignore it. `useCredential` allows a `nil` credential. [Disp, S-del]
- D4. `performDefaultHandling` behaves as though the delegate method did not exist.
  `cancelAuthenticationChallenge` cancels the whole request. `rejectProtectionSpace` rejects
  this challenge so that the next protection space is offered to the delegate. [Disp, Art]
- D5. The client answers the protocol on the thread that called `urlProtocol(_:didReceive:)`. It
  may add a default credential to the challenge it passes on when the protocol gave none. [P-recv]
- D6. `urlProtocol(_:didCancel:)` tells the client that a challenge was cancelled. [P-canc]
- D7. With `URLSession` the challenge's `sender` is for information only; a delegate must answer
  through the completion handler, not through the sender. [Sender]
- D8. Sender methods: `use(_:for:)` tries a credential, `continueWithoutCredential(for:)` goes on
  without one, `cancel(_:)` cancels the challenge; the optional `performDefaultHandling(for:)`
  asks for default behavior and `rejectProtectionSpaceAndContinue(with:)` rejects the space. The
  first two have no effect on a challenge that was already handled. [Sender]

The pages do not say which sender method each disposition calls. The names suggest the pairs
`useCredential`/`use(_:for:)`, `performDefaultHandling`/`performDefaultHandling(for:)`,
`cancelAuthenticationChallenge`/`cancel(_:)` and
`rejectProtectionSpace`/`rejectProtectionSpaceAndContinue(with:)`, but this is not documented and
is U3 to U7.

## Probe fixture

No network is used. A `URLProtocol` subclass in `protocolClasses` of an ephemeral configuration
accepts a private URL scheme. In `startLoading()` it makes a protection space and a challenge
whose sender is its own `NSObject` subclass and calls `client?.urlProtocol(self, didReceive:)`.
The sender records, for every method: its name, the credential (user, or nil), whether the
challenge argument is the instance the protocol made, and whether the thread is the one that made
the client call. After the first record the fixture completes the load (response, data, finish) on
that thread, and it also waits a bounded time: if no sender method runs, it records that and
completes the load anyway. The protocol's thread must be left free to run its run loop. A second
sender class without the two optional methods is needed for U6. The probe prints the delegate and
sender records and the task's final error domain and code. Public probes: at most forty, compile
probes included; grouping several inputs in one probe is fine where one input cannot hang or end
the process.

## Unspecified: confirm with a probe

Delivery

- U1. Whether the challenge of a custom protocol reaches the delegate at all, on
  `delegateQueue`, and in which of the two methods for each of the methods `Default`, `HTTPBasic`,
  `HTTPDigest`, `HTMLForm`, `NTLM`, `Negotiate`, `ClientCertificate`, `ServerTrust` and a string
  of the probe's own, and for a proxy space; with a delegate that implements both methods, only the
  session one, and only the task one (D1, D2 as observed).
- U2. What the delegate is given: the protocol's challenge instance or another one; whether
  `protectionSpace`, `proposedCredential`, `previousFailureCount` (set to 2), `failureResponse`
  and `error` equal the protocol's; the class of `sender` and whether it is the protocol's object;
  `proposedCredential` when the protocol gave none (D5).

Answers to the sender. For each, record every sender call in order, its thread, the credential,
and the task's outcome when the protocol then completes the load.

- U3. `useCredential` with a password credential (is the passed instance the delegate's one), and
  with `nil`: `use(_:for:)`, `continueWithoutCredential(for:)`, another method, or nothing.
- U4. `performDefaultHandling`, with a `nil` and with a non-`nil` credential in the answer, and
  with and without a `proposedCredential` in the protocol's challenge: which method, and whether
  the proposed credential is used.
- U5. `cancelAuthenticationChallenge`, with and without a credential: whether `cancel(_:)` or
  another method is called, the task's error (domain, code: `NSURLErrorCancelled`,
  `NSURLErrorUserCancelledAuthentication` or other), whether `stopLoading()` runs, and whether a
  load that the protocol still completes is delivered.
- U6. `rejectProtectionSpace`, with and without a credential; and U4 and U6 again with a sender
  that lacks the two optional methods: which required method is called instead, or none.
- U7. A disposition of raw value 4 or -1 (the open enum keeps it): the sender call and outcome.
  The process may end; run it alone.

Defaults

- U8. No delegate method at all, for one task-level and one session-level method: with no session
  delegate, with a delegate that implements no challenge method, and for a completion-handler task
  on such a session: the sender call, with `proposedCredential` set and unset.
- U9. A task-level challenge when the delegate has only the session method: the sender call
  (the same as U8, or not).

Task delegates and forms

- U10. A task's own `delegate` against the session delegate, for a session-level and a task-level
  method, when each implements the session method, the task method, or both: who is called.
  Also the `delegate:` argument of `data(for:delegate:)`.
- U11. The `async` forms of both methods give the same sender calls as the completion-handler
  forms for each disposition.
- U12. A completion-handler task with a session delegate that implements a challenge method: the
  method is called, and the handler's result after each answer.

Timing

- U13. An answer given later from another queue: on which thread the sender is then called (D5),
  and whether the task stays running until then.
- U14. A second challenge sent by the protocol after the first was answered (same space,
  `previousFailureCount` 1): whether the delegate is asked again, and whether a
  `useCredential` answer changes `proposedCredential` of the second.
- U15. The protocol calls `urlProtocol(_:didCancel:)` while the delegate holds the handler, and
  then the delegate answers: any sender call, any further delegate call, the task's outcome.
- U16. `task.cancel()` while a challenge is unanswered: any sender call, and whether a later
  answer calls the sender.

## Probe coverage

Two compile probes call the `async` requirements through the delegate protocols. The public runtime
probes cover delivery by method and delegate shape (U1, U9), the challenge the delegate is given
(U2; the sender is recorded by identity and by whether it is the fixture's class, not by class
name), each disposition with and without a credential on a task-level and a session-level method,
the answers that need only the required methods also with a sender that
lacks the optional methods (U3 to U7), the defaults (U8), task delegates
(U10), the `async` forms (U11), completion-handler tasks (U12), and late answers, a second
challenge and the two cancellations (U13 to U16). The holdout samples delivery, the given
challenge, the dispositions, the short sender, the defaults, task delegates, the `async` forms,
late answers and repeated challenges, cancellation and completion-handler tasks with other inputs.

## Ended the process

The first oracle run ended with an uncaught `NSInvalidArgumentException` (unrecognized selector
`performDefaultHandlingForAuthenticationChallenge:`). The receiver was the `sender` of a
challenge that a protocol had passed to its client, an `NSObject` subclass that implements only
the three required methods of `URLAuthenticationChallengeSender`. The session delegate
implemented both completion-handler methods, the space was an HTTPS `HTTPBasic` space, and the
protocol gave no proposed credential. The delegate answered `performDefaultHandling` or
`rejectProtectionSpace`, each with a `nil` credential. The precondition: when the client would
call `performDefaultHandling(for:)`, the sender has to implement it. The goldens of the full
sender show that call for both of these answers without a proposed credential, and for `useCredential` with `nil`.
`short_sender_answers_using_required_methods` records the nearest inputs that do not need it.

## Not probed

Calling the completion handler twice or never. Server trust, client certificates and real TLS or
HTTP authentication ([gaps](../../known-gaps/Foundation/URLSessionChallenges.md)).
