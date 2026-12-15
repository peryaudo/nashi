<!-- SPDX-License-Identifier: Apache-2.0 -->
# Combine/URLSessionPublisher

Spec memo for `URLSession.dataTaskPublisher(for:)` (two overloads) and
`URLSession.DataTaskPublisher` (PROMPT.md §7.6 step 2; BACKLOG line `Combine/URLSessionPublisher`).
Every statement is an own-words summary of a cited page or file. Nothing is quoted.
P1 through P21 describe the questions put to the oracle. The public goldens and
the two process-ending observations record the answers below.

## Sources

Fetched 2026-12-14, one request at a time, more than one second apart. The developer.apple.com
pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`).

| Tag | Page or file |
|---|---|
| [DTP] | https://developer.apple.com/documentation/foundation/urlsession/datataskpublisher |
| [DTP-m] | its member pages `output`, `failure`, `init(request:session:)`, `request`, `session` (URLs in `api-docs/Foundation.json`) |
| [pubURL] | https://developer.apple.com/documentation/foundation/urlsession/datataskpublisher(for:)-5kiir (the `URL` overload) |
| [pubReq] | https://developer.apple.com/documentation/foundation/urlsession/datataskpublisher(for:)-61v3e (the `URLRequest` overload) |
| [Art] | https://developer.apple.com/documentation/foundation/processing-url-session-data-task-results-with-combine |
| [OSS] | https://github.com/swiftlang/swift/blob/swift-5.2-RELEASE/stdlib/public/Darwin/Foundation/Publishers+URLSession.swift |

[OSS] is Apple's official OSS: the Darwin Foundation overlay as the Swift project published it at
the tag `swift-5.2-RELEASE` (2020). It shows iOS 13-era behavior. It is not necessarily what the
pinned simulator (iOS 26.2, `oracle/ORACLE_ENV.json`) does. Where this memo says "OSS reads", it
describes that file. Every such point that a probe can observe is repeated as an Unspecified item.

`receive(subscriber:)` has no page of its own. Its entry cites [OSS], which declares it.

Related memos: `docs/spec/Foundation/URLSession.md` (sessions, tasks, completion handlers,
delegate queues, invalidation), `docs/spec/Foundation/URLProtocol.md` (the seam that answers every
load), `docs/spec/Foundation/URLResponse.md` (`URLResponse`, `HTTPURLResponse`, `URLError`),
`docs/spec/Combine/Protocols.md` (`Publisher`, `Subscriber`, `Subscription`, demand),
`docs/spec/Combine/FoundationIntegration.md` (the other publishers Foundation supplies).

## Scope

- In: the two `dataTaskPublisher(for:)` methods and the structure `URLSession.DataTaskPublisher`
  with `Output`, `Failure`, `init(request:session:)`, `request`, `session`,
  `receive(subscriber:)`, and its `Publisher` and `Sendable` conformances. That makes 11 entries in
  `api-docs/Foundation.json`.
- Placement (ADR-0180 Decision (4)): the documentation pages are under Foundation, and Nashi's
  Foundation module declares the symbols. The declarations are in
  `Sources/Foundation/CombineIntegration/DataTaskPublisher.swift`. The entries are in
  `api-docs/Foundation.json` with the area `Foundation/CombineIntegration`, like the other
  Combine publishers Foundation declares (see `docs/spec/Foundation/CombineIntegration.md`). An
  `area` value must begin with the name of its file's module (`tools/api-coverage`). The probes are
  under `Combine/URLSessionPublisher`.
- Availability: iOS 13.0, iPadOS 13.0, Mac Catalyst 13.0, macOS 10.15, tvOS 13.0, visionOS 1.0,
  watchOS 6.0 on every page. Nothing is deprecated or beta.
- Network: Nashi has no network (PROMPT.md §8 L2). Every probe of this area must answer every load
  from a `URLProtocol` subclass. That subclass is installed in the session configuration's
  `protocolClasses`, or registered with `URLProtocol.registerClass(_:)` for the shared session.
  The subclass accepts only a private scheme that no real network can resolve, as the
  URLSession memo requires.
- Out: `URLSession`'s async `bytes` API and the other publishers. Nothing new goes to
  `docs/known-gaps.md`. The existing line there that names these symbols as open is removed when
  they are implemented.

## The declarations

- `dataTaskPublisher(for:)` taking a `URL` and `dataTaskPublisher(for:)` taking a `URLRequest`
  are instance methods of `URLSession`. Both return a `URLSession.DataTaskPublisher` ([pubURL],
  [pubReq]).
- `URLSession.DataTaskPublisher` is a structure nested in `URLSession`. Its page lists
  conformance to `Publisher`, `Sendable` and `SendableMetatype` ([DTP]).
- `Output` is a type alias for the labeled tuple `(data: Data, response: URLResponse)`. `Failure`
  is a type alias for `URLError` ([DTP-m]).
- `init(request:session:)` takes a `URLRequest` and a `URLSession`, with no defaults ([DTP-m]).
- `request` (`URLRequest`) and `session` (`URLSession`) are constants (`let`) ([DTP-m]).
- `receive(subscriber:)` is generic over a `Subscriber` whose `Input` is `Output` and whose
  `Failure` is `URLError` ([OSS]).
- No page or OSS declares `Equatable`, `Hashable` or `CustomStringConvertible` for the structure.

## Documented behavior

- D1: the `URL` overload makes a publisher for a data task that loads the URL. The `URLRequest`
  overload makes one for a data task that performs the request ([pubURL], [pubReq]).
- D2: the publisher sends the data and the response when the task completes, and it ends with a
  failure when the task fails with an error ([pubURL], [pubReq], [Art]). Neither the data nor the
  response that it sends is optional ([Art]).
- D3: `request` is the request that the data task performs, and `session` is the session that
  performs it ([DTP-m]). `init(request:session:)` makes a publisher from the two ([DTP-m]).
- D4: loading starts once a downstream subscriber has demand that is not yet satisfied. A
  subscriber that attaches only makes the load start when it requests something ([Art], last
  section).
- D5: each subscription performs its own load. `retry(_:)` subscribes again, so it performs the
  task again. `share()` puts one subscription in front of many subscribers, so there is one load
  ([Art]).
- D6: the article delivers an HTTP status code that is not 200 as a value (the response). The
  example code then turns it into an error in `tryMap`, so the publisher itself does not fail on
  an HTTP status ([Art]).

## What the OSS reads

These points come from [OSS] alone. Each one a probe can observe is repeated below as P-items.

- O1: the URL overload builds `URLRequest(url:)` and passes it with the session to
  `init(request:session:)`. The request overload passes its request unchanged. `init` stores both.
- O2: `receive(subscriber:)` hands the subscriber one subscription object at once, and makes no
  task at that point.
- O3: the first `request(_:)` of the subscription makes one data task with
  `session.dataTask(with:completionHandler:)` from the stored request. Every `request(_:)` adds to
  the demand and calls `resume()` on that same task. A later request makes no new task.
- O4: `request(_:)` with demand `.none` breaks a precondition (the process ends).
- O5: in the completion handler, nothing is delivered unless the demand is above zero and the
  subscription is live. If the handler gets a response and no error, it sends one value `(data,
  response)`, using empty `Data` when the data is nil, and then `.finished`. Otherwise it sends
  `.failure` with the error if it is a `URLError`, else with `URLError(.unknown)`.
- O6: `cancel()` drops the downstream and cancels the task if one exists. After that the
  completion handler delivers nothing, so the subscriber gets no completion. A second `cancel()`
  does nothing.
- O7: the subscription's `description` is `DataTaskPublisher`. Its mirror has the children
  `task`, `downstream`, `parent`, `demand`.
- O8: the value and completion are delivered from the task's completion handler. That handler
  runs on the session's delegate queue (URLSession memo).

## Unspecified: confirm with a probe

Each item says what the probe does and which answers it must tell apart. Every probe answers its
loads from a `URLProtocol` subclass that counts its `startLoading()` and `stopLoading()` calls and
records the requests it receives.

- P1 (lazy start): a custom subscriber that keeps the subscription and requests nothing, then a
  bounded wait. Answers: `startLoading()` count 0 or 1; `session.getAllTasks` count 0 or 1.
- P2 (one value, then finished): the protocol sends a `HTTPURLResponse` (status 200, one header),
  then `n` bytes, then finishes. A sink records the events in order. Answers: the exact event list
  (one value then `.finished`, or something else); `data` bytes equal to those sent; `response` is
  an `HTTPURLResponse` with the same status, URL and header.
- P3 (empty body): the protocol sends a response and finishes without data. Answers: one value
  with `data.count` 0 then `.finished`, or another sequence.
- P4 (chunks): the protocol calls `didLoad` several times. Answers: one value whose data is the
  chunks joined, or one value per chunk.
- P5 (HTTP error status): status 404 and 500 with a body. Answers: value then `.finished`, or
  `.failure`. If it fails, which `URLError.Code`.
- P6 (URLError failure): the protocol fails with `URLError(c)` for `c` in `.timedOut`,
  `.notConnectedToInternet`, `.cannotFindHost`, `.badServerResponse`. Answers: `.failure` whose
  `code` equals `c`, or another code; whether a value comes first.
- P7 (non-URLError failure): the protocol fails with an `NSError` in a private domain with code
  42. Answers: the failure's `URLError.Code` raw value (-1 `.unknown`, 42, or another), and its
  `errorUserInfo` keys.
- P8 (non-HTTP response): the protocol sends a plain `URLResponse` (MIME type, expected length,
  encoding). Answers: the value's response is or is not an `HTTPURLResponse`; its
  `mimeType`, `expectedContentLength`, `textEncodingName`, `url`.
- P9 (cancel during the load): a protocol that does not finish until stopped. The probe cancels
  the subscription after `startLoading()`. Answers: `stopLoading()` called or not; whether the
  subscriber receives any completion (none, `.failure(.cancelled)`, or another).
- P10 (cancel before demand): cancel before any request. Answers: `startLoading()` count 0 or 1.
- P11 (repeated demand): request `.max(1)` twice, or `.max(1)` then `.unlimited`. Answers:
  `startLoading()` count 1 or 2; the number of values (1 or 2).
- P12 (request(.none)): in a process of its own, call `request(.none)` on the subscription.
  Answers: the process ends, or it goes on (and then whether a load starts). If the process ends,
  record only that, and the bounding probes that request `.max(1)`.
- P13 (one load per subscription): subscribe twice to one publisher; also `retry(2)` against a
  protocol that always fails; also `share()` with two sinks. Answers: the `startLoading()` count
  for each (2, 3 and 1 are what D5 predicts).
- P14 (request property and URL overload): the URL overload with a private-scheme URL. Answers:
  `request.url`, `httpMethod`, `cachePolicy` raw value, `timeoutInterval`, header fields, and
  whether `request == URLRequest(url:)`. Then `session === theSession`.
- P15 (request overload): a request with method `POST`, a body, a header and timeout 5. Answers:
  `publisher.request` equal to it or not; the method, header and body the protocol received
  (the body is read from `httpBody` or `httpBodyStream`, whichever is set).
- P16 (delivery thread): a session with an explicit serial `OperationQueue` as delegate queue,
  and the shared session. Answers: in `receiveValue` and `receiveCompletion`, the value of
  `OperationQueue.current === delegateQueue` and of `Thread.isMainThread`.
- P17 (delegate calls): a session with a delegate that implements the data delegate's
  `didReceive` response and data methods and the task delegate's `didCompleteWithError`. Answers:
  which of them are called and in what order, relative to the value and completion events.
- P18 (redirect): the protocol calls `wasRedirectedTo` to a second private-scheme URL that answers
  200. Answers: the value's `response.url` (the first or the second URL), and the event list.
- P19 (invalidated session): in a process of its own, call `finishTasksAndInvalidate()` and then
  subscribe and request `.max(1)`. Answers: the process ends, or there is a `.failure` (which
  code), or a value.
- P20 (descriptions): `String(describing:)` of the publisher, and of the subscription a custom
  subscriber receives. Then the subscription's `Mirror` child labels. Answers: the exact strings,
  and the labels in order (O7 predicts `DataTaskPublisher` and `task, downstream, parent,
  demand`). Swift's default description of a structure lists its stored properties, so the
  publisher's text may depend on the session's address. A probe records only whether it begins with `DataTaskPublisher(` and
  contains `request:`.
- P21 (task state): while the protocol has not yet finished, call `getAllTasks`. Answers: the
  number of tasks, the task's `state` raw value, `originalRequest?.url`. After completion, the
  number of tasks again.
- P22 (late subscriber completion): cancel exactly after the protocol finishes but before the
  sink sees an event. This race cannot be bounded. It is not to be probed; it is listed only so
  that no probe tries to.

- P23 (cancel inside value delivery): request one value from a publisher whose protocol
  delivers a successful response. Cancel synchronously inside `receive(_:)` and record the
  ordered value, return from cancellation, and any completion. This distinguishes a delivered
  `.finished` from suppression of completion or a failure.

Domains: none of the outputs is one datum per point of an open domain. Error codes pass through
(P6). A probe samples codes, and the passing through is a rule, not a table, so R68 does not apply.

## Oracle observations

Probe names below refer to the public goldens under `Combine/URLSessionPublisher`.

| Item | Recorded answer and public probe |
|---|---|
| P1 | Attachment alone produces a subscription with zero starts and zero tasks (`no_demand`). |
| P2 | The subscriber receives one value with the original bytes, HTTP status, URL and header, then finishes (`one_value`). |
| P3 | An empty body yields one zero-length value, then finishes (`empty_body`). |
| P4 | Multiple chunks yield one concatenated value, then finish (`joined_chunks`). |
| P5 | Both HTTP 404 and 500 yield a value with the body and status, then finish (`client_status`, `server_status`). |
| P6 | The four sampled URL error codes arrive unchanged as the sole event (`error_timeout`, `error_offline`, `error_host`, `error_response`). |
| P7 | The private NSError domain yields code -1 with no user-info keys (`other_error_domain`). |
| P8 | A plain response stays non-HTTP and retains its MIME type, encoding, expected length and URL (`plain_response`). |
| P9–P10 | Canceling an in-flight load stops it without downstream value or completion. Canceling before demand causes zero starts, even if positive demand follows (`cancel_in_flight`, `cancel_before_demand`, `cancel_then_request`). |
| P11–P12 | Repeated finite demand and finite followed by unlimited demand each produce one load, one value and a finish. First demand of either kind also succeeds (`repeat_finite_demand`, `repeat_unlimited_demand`, `one_demand`, `unlimited_demand`). See the process observation for zero demand. |
| P13 | Two subscriptions start twice, two retries of an always-failing load start three times, and two subscribers through share start once (`two_subscriptions`, `retry_loads`, `shared_subscription`). |
| P14–P15 | The default URL request compares equal to `URLRequest(url:)`, with GET, cache policy 0, timeout 60 and no headers. The request overload and initializer preserve the session identity and request, including the method, body and header seen by the loader (`url_properties`, `request_overload`, `direct_initializer`). |
| P16 | Both callbacks run off the main thread. Both see the supplied operation queue as current. Neither sees the shared session's delegate queue as current (`delegate_queue`, `shared_queue`). This qualifies O8 for the shared session. |
| P17 | Only the value and completion appear in the event sequence that also tracks the response, data and task completion delegate callbacks (`delegate_callbacks`). |
| P18 | A redirect yields the response URL of the second request, then finishes (`redirect_url`). |
| P19 | Attaching without demand either before or after invalidation delivers only the subscription and starts no load (`attach_before_invalidation`, `attach_after_invalidation`). See the process observation for positive demand after invalidation. |
| P20 | The publisher description starts with `DataTaskPublisher(` and includes `request:`. The subscription describes itself as `DataTaskPublisher` and its mirror labels are `task`, `downstream`, `parent`, `demand` in that order (`subscription_description`). |
| P21 | The session lists one running task with the original request URL while the protocol is waiting for the enumeration result, and zero tasks afterward (`task_state`). |
| P23 | The subscriber receives its subscription and one value, returns from synchronous cancellation inside `receive(_:)`, and then receives `.finished` (`cancel_from_value`). |

## Not probed

P22 remains outside the suite because the cancellation window cannot be selected deterministically.
The process-ending P12 and P19 calls have oracle observations without goldens. Their adjacent
non-crashing cases have goldens as listed above.

## Ended the process

Source for both observations: oracle request 001797294775437-124bb57d.

- P12: `Subscription.request(.none)` on the subscription received directly from a live
  `URLSession.DataTaskPublisher`, with no prior demand, ended the host. The observed
  precondition is that demand on that live subscription must be positive. Public boundary
  probes attach with no request and exercise `.max(1)` and `.unlimited` on a live subscription.
- P19: `Subscription.request(.max(1))` on a new `URLSession.DataTaskPublisher` subscription
  after its ephemeral session reported invalidation ended the host. The simulator reported
  that a task was created in an invalidated session. The session must still allow task creation
  when demand would start a task. Public boundary probes attach without demand immediately
  before and after invalidation, and exercise positive demand on a live session.

## Probe coverage

The public suite exercises P1–P21 and P23, with the boundary probes above covering the conditions
adjacent to the two process-ending calls.

The holdout varies inputs for successful delivery, chunk joining, HTTP status handling, URL
errors, cancellation before demand, repeated demand, retry, request forwarding, and descriptions.
Each of these behaviors also has public coverage with different inputs.

The shared-session queue probe registers its fixture for a private scheme and unregisters it
after the subscription. It observes the shared session's existing process state and cannot
recreate that singleton or set its delegate queue.
