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
  delegate that implements only the `async` form, and delivery also looks for the inferred
  selector `urlSession:didReceive:completionHandler:` (and the `task:` form).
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
  The simulator contradicts the first sentence: see U18.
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

## Unspecified: answered by the oracle

Probe names are under `conformance/probes/Foundation/URLSessionChallenges/`. Sessions had a
`nil` delegate queue.

Delivery

- U1. A custom protocol's challenge reaches the delegate, and `OperationQueue.current` there is
  not the session's `delegateQueue`. NTLM, Negotiate, client certificate and server trust go to
  the session method, and to the task method when the delegate has only that one. `Default`,
  `HTTPBasic`, `HTTPDigest`, `HTMLForm`, a string of the probe's own and a proxy space go to the
  task method only; a delegate with only the session method is not asked.
  (`deliver_both_session_methods`, `deliver_session_only_session_methods`,
  `deliver_task_only_session_methods`, `deliver_both_task_methods`,
  `deliver_session_only_task_methods`, `deliver_task_only_task_methods`)
- U2. The delegate is given another challenge instance. Its protection space is equal but another
  object; the proposed credential has the same user and password and is another object;
  `previousFailureCount`, the failure response's status and the error's domain and code are the
  protocol's, and the response is another object. `sender` is not `nil`, and neither the
  protocol's object nor of its class. Without a proposed credential it stays `nil`.
  (`given_challenge_all_fields`, `given_challenge_without_proposed`)
- A challenge with a `failureResponse` gets no sender call, and the load the protocol completes
  succeeds. This holds for `useCredential` with and without a credential,
  `performDefaultHandling` and `rejectProtectionSpace` with and without a proposed credential,
  and a delegate with no challenge method. An `error` without a response changes nothing:
  `useCredential` calls `use(_:for:)`. (`single_failure_field_use_credential`,
  `failed_attempt_other_answers`, `given_challenge_all_fields`) The sender calls under U3 to U16
  are for challenges without a failure response.

Answers to the sender. A sender call gets the protocol's challenge instance, on the thread that
ran `startLoading()` (U18).

- U3. `useCredential` with a credential calls `use(_:for:)` with a copy of it. With `nil` it calls
  `performDefaultHandling(for:)`, with or without a proposed credential.
  (`use_password_credential`, `use_nil_credential`, `session_method_answers`)
- U4. `performDefaultHandling` calls `use(_:for:)` with a copy of the proposed credential when
  there is one, and `performDefaultHandling(for:)` otherwise; the answer's credential is ignored.
  (`default_handling_with_proposed`, `default_handling_without_proposed`)
- U5. `cancelAuthenticationChallenge` calls no sender method. The task ends with
  `NSURLErrorDomain` -999 and receives no data.
  (`cancel_with_credential`, `cancel_without_credential`, `session_method_cancel`) The same
  holds for a challenge with a `failureResponse`. (`failed_attempt_other_answers`)
- U6. `rejectProtectionSpace` calls `performDefaultHandling(for:)`, also when there is a proposed
  credential. `rejectProtectionSpaceAndContinue(with:)` was never called.
  (`reject_protection_space`, `session_method_answers`; the sender without the optional methods is
  under "Ended the process")
- U7. Raw values 4 and -1 call no sender method, and the load the protocol completes succeeds.
  (`disposition_raw_four`, `disposition_raw_minus_one`)

Defaults

- U8, U9. With no delegate method for the challenge the sender gets what U4 gives: the proposed
  credential through `use(_:for:)`, or else `performDefaultHandling(for:)`. This holds with no
  session delegate, with one that has no challenge method, with only the session method for a
  task-level challenge, and for completion-handler tasks. (`no_session_delegate`,
  `delegate_without_challenge_method`, `deliver_session_only_task_methods`,
  `handler_task_without_challenge_method`)

Task delegates and forms

- U10. For a session-level challenge the order is: the task delegate's session method, the
  session delegate's session method, the task delegate's task method, the session delegate's task
  method. Other challenges use the last two. The `delegate:` argument of `data(for:delegate:)`
  is a task delegate. (`task_delegate_with_both`, `task_delegate_with_no_method`,
  `task_delegate_with_session_method`, `task_delegate_with_task_method`,
  `data_for_delegate_argument`)
- U11. The `async` forms are chosen and answered like the completion-handler forms.
  (`async_session_method_answers`, `async_task_method_answers`, `async_method_selection`)
- U12. A completion-handler task asks the delegate and answers the sender the same way.
  (`handler_task_with_challenge_method`)

Timing

- U13. While the handler is held the task stays running and the sender is not called. An answer
  from another queue calls the sender on the protocol's loading thread. (`late_answer_from_other_queue`)
- U14. A second challenge asks the delegate again, with the failure count and proposed credential
  the protocol gave it; a `useCredential` answer to the first changes neither.
  (`second_challenge_after_answer`)
- U15. After `urlProtocol(_:didCancel:)` the delegate's answer still calls the sender, and the
  delegate is not asked again. (`protocol_cancels_held_challenge`)
- U16. `task.cancel()` with a challenge unanswered completes the task with -999; neither it nor a
  later answer calls the sender. (`task_cancel_while_held`)

Queues and threads

- U17. With a delegate queue of the app's, a serial queue of its own or `OperationQueue.main`,
  the completion-handler session and task methods run on that queue. The `async` forms do not:
  neither `OperationQueue.current` is the queue nor is it the main thread. The sender is called on
  the loading thread in all of them. (`ownQueue...` and `mainQueue...` in
  `late_answer_from_other_queue`)
- U18. A protocol that calls `urlProtocol(_:didReceive:)` from a block on a global dispatch queue
  has its sender called on the thread of `startLoading()`, not on the calling thread, both while
  that thread stays taken and while it runs its run loop, and also by the default without a
  delegate method. (`queue...` in `use_password_credential`) This contradicts D5.

## Probe coverage

Two compile probes call the `async` requirements through the delegate protocols. The public runtime
probes cover delivery by method and delegate shape (U1, U9), the challenge the delegate is given
(U2; the sender is recorded by identity and by whether it is the fixture's class, not by class
name), each disposition with and without a credential on a task-level and a session-level method,
the answers that need only the required methods also with a sender that
lacks the optional methods (U3 to U7), the defaults (U8), task delegates
(U10), the `async` forms (U11), completion-handler tasks (U12), and late answers, a second
challenge and the two cancellations (U13 to U16). Two
probes vary the failure fields: `single_failure_field_use_credential` answers `useCredential`
for a challenge with only a `failureResponse` and one with only an `error`, and
`failed_attempt_other_answers` gives a challenge with both the other answers, including
`cancelAuthenticationChallenge`, and a delegate with no challenge method. The holdout samples delivery, the given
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

- A challenge with a `failureResponse` and a proposed credential, and a delegate with no
  challenge method: Nashi calls no sender method, as with every other answer for such a challenge.
- A challenge with only an `error` under answers other than `useCredential` with a credential:
  Nashi answers it as a challenge without one.
- A delegate with both forms of one method: Nashi calls the completion-handler form.
- A delegate that uses the given challenge's `sender` (D7): Nashi stops with
  `nashiUnimplemented`.
- Calling the completion handler twice (Nashi counts the first call only) or never.
- Server trust, client certificates and real TLS or HTTP authentication ([gaps](../../known-gaps/Foundation/URLSessionChallenges.md)).
