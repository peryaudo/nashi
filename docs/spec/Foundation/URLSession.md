<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/URLSession

This is the spec memo for the area `Foundation/URLSession` (PROMPT.md §7.6 step 2). It covers
`URLSession`, `URLSessionConfiguration`, the task classes (`URLSessionTask`, `URLSessionDataTask`,
`URLSessionUploadTask`, `URLSessionDownloadTask`), the delegate protocols (`URLSessionDelegate`,
`URLSessionTaskDelegate`, `URLSessionDataDelegate`, `URLSessionDownloadDelegate`) and the
enumerations those signatures use. It also gives the task semantics of the four `URLCache`
overloads that take a `URLSessionDataTask`; the URLCache memo owns their entries.
Everything below is written in our own words. Pages are cited by URL and not quoted. The pinned oracle is
iOS 26.2 (`oracle/ORACLE_ENV.json`).

Nashi has no network access (PROMPT.md §8, L2 `URLSession`). Sessions launched with
`nashi run --fixtures` use the exclusive fixture transport described in
[NetworkStub](../NashiHost/NetworkStub.md). Otherwise every load in this area, on the
simulator and on the target, is answered by a `URLProtocol` subclass. The subclass is listed in
`URLSessionConfiguration.protocolClasses` or registered with `URLProtocol.registerClass(_:)` for
the shared session. The URLProtocol memo ([URLProtocol.md](URLProtocol.md)) specifies that seam.
A probe must never name a host that a real network could resolve. It uses a scheme of its own
that only its protocol class accepts.

## Sources

Fetched 2026-12-14, one page at a time, at least 1.2 s apart, as the page data the documentation
site renders (`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`).

| Tag | Source |
|---|---|
| D-session | https://developer.apple.com/documentation/foundation/urlsession |
| D-config | https://developer.apple.com/documentation/foundation/urlsessionconfiguration |
| D-task | https://developer.apple.com/documentation/foundation/urlsessiontask |
| D-data | https://developer.apple.com/documentation/foundation/urlsessiondatatask |
| D-upload | https://developer.apple.com/documentation/foundation/urlsessionuploadtask |
| D-download | https://developer.apple.com/documentation/foundation/urlsessiondownloadtask |
| D-state | https://developer.apple.com/documentation/foundation/urlsessiontask/state-swift.enum and its case pages |
| D-prio | https://developer.apple.com/documentation/foundation/url-session-task-priority and the pages `urlsessiontask/defaultpriority`, `lowpriority`, `highpriority`, `priority` |
| D-sdel | https://developer.apple.com/documentation/foundation/urlsessiondelegate |
| D-tdel | https://developer.apple.com/documentation/foundation/urlsessiontaskdelegate |
| D-ddel | https://developer.apple.com/documentation/foundation/urlsessiondatadelegate |
| D-dldel | https://developer.apple.com/documentation/foundation/urlsessiondownloaddelegate |
| D-resp | https://developer.apple.com/documentation/foundation/urlsession/responsedisposition and its case pages |
| D-auth | https://developer.apple.com/documentation/foundation/urlsession/authchallengedisposition and its case pages |
| D-delay | https://developer.apple.com/documentation/foundation/urlsession/delayedrequestdisposition and its case pages |
| D-member | The member pages under the pages above. Their exact URLs are the `url` fields of the area's entries in `api-docs/Foundation.json`. |

No WWDC session or Apple OSS was used. swift-corelibs-foundation has a `URLSession`, but it does
not claim to match Darwin, so this memo takes nothing from it.

### Oracle coverage

The first simulator run recorded goldens for this area. The process-ending observation below
comes from oracle request `001797287429849-cdb2d320`. The current goldens record the
repaired redirect-decline and task-cache fixtures and the pre-invalidation boundary fixture.

Public probes exercise raw enum domains, configuration defaults and copies, task creation,
enumeration and lifecycle, completion handlers, async transfers, delegate delivery, invalidation,
response dispositions, redirects, request and response metadata, and task-based cache lookups.
Each load uses a fixture URL with a private scheme. The shared-session loading probe registers
its fixture class for the duration of the probe. The public delegate probes record callback
order within each delegate and use bounded waits. The compile probes cover the memo's
api-docs entries.

The holdout set samples configuration identity and copying, task defaults and priority,
enumeration and cancellation, delegated response delivery and queue use, completion and async
transfers, invalidation, redirect handling, and protocol-side upload inspection. See
`conformance/holdout/`.

## Scope

Declared under `Sources/Foundation/URLSession/` and listed in `api-docs/Foundation.json` with
area `Foundation/URLSession`. The type entries of `URLSession` and `URLSessionTask` move out of
`Foundation/TypeIndex` into this area.

- `URLSession`: `shared`, `init(configuration:)`, `init(configuration:delegate:delegateQueue:)`,
  `configuration`, `delegate`, `delegateQueue`, `sessionDescription`; the four `dataTask`, seven
  `uploadTask` and six `downloadTask` factories; `finishTasksAndInvalidate()`,
  `invalidateAndCancel()`, `flush(completionHandler:)` and `flush()`,
  `reset(completionHandler:)` and `reset()`, `getTasksWithCompletionHandler(_:)` and `tasks`,
  `getAllTasks(completionHandler:)` and `allTasks`; the `async` transfers `data(for:)`,
  `data(from:)`, `data(for:delegate:)`, `data(from:delegate:)`, `upload(for:from:)`,
  `upload(for:fromFile:)`, the two `upload` forms with `delegate:`, and `download(for:delegate:)`,
  `download(from:delegate:)`, `download(resumeFrom:delegate:)`. The nested enums
  `ResponseDisposition`, `AuthChallengeDisposition` and `DelayedRequestDisposition` are in scope.
  D-session lists these conformances: `CVarArg`, `CustomDebugStringConvertible`,
  `CustomStringConvertible`, `Equatable`, `Hashable`, `NSObjectProtocol`, `Sendable` and
  `SendableMetatype`.
- `URLSessionConfiguration`: `default`, `ephemeral`, `background(withIdentifier:)` and the
  properties listed in api-docs. D-config adds `NSCopying` to the NSObject set.
- `URLSessionTask`: `cancel()`, `resume()`, `suspend()`, `state`, `State`, `priority` and the
  three priority constants, the six byte counts, `currentRequest`, `originalRequest`, `response`,
  `taskDescription`, `taskIdentifier`, `error`, `prefersIncrementalDelivery`, `delegate`,
  `earliestBeginDate`, and the global `NSURLSessionTransferSizeUnknown`. The three subclasses are
  in scope too; the upload and download tasks add `cancel(byProducingResumeData:)` and
  `cancelByProducingResumeData()`. Every task class lists `NSCopying` and `Sendable` with the
  NSObject set.
- The four delegate protocols with every requirement D-sdel, D-tdel, D-ddel and D-dldel list,
  except those named under "Not in this area".
  Only `urlSession(_:downloadTask:didFinishDownloadingTo:)` is required. Every other requirement
  is optional.
- `URLCredential` and `URLAuthenticationChallenge`, which the challenge requirements name, belong
  to [Foundation/URLCredential](URLCredential.md).
- The `URLCache` overloads `storeCachedResponse(_:for:)`, `getCachedResponse(for:completionHandler:)`,
  `cachedResponse(for:)` and `removeCachedResponse(for:)` that take a `URLSessionDataTask`
  (area `Foundation/URLCache`; their compile probes are already in that area).

### Declaration choices

- Each delegate requirement that has an `async` alternative on its page is declared once, in the
  completion-handler form. On the simulator a conforming type may implement either form. Whether
  Nashi accepts and calls an `async` implementation is a known gap (`docs/known-gaps.md`). The two
  authentication challenge requirements are the exception: both forms are declared
  ([URLSessionChallenges.md](URLSessionChallenges.md)).
- The open enumerations preserve the case values and unnamed integers recorded in U1.

### Not in this area (recorded in `docs/known-gaps.md`)

`bytes(for:delegate:)`, `bytes(from:delegate:)` and `URLSession.AsyncBytes`; stream and
WebSocket tasks, their factories and delegates, and `urlSession(_:dataTask:didBecome:)` for a
stream task; `URLSessionTaskMetrics` and `urlSession(_:task:didFinishCollecting:)`;
`URLSessionConfiguration.urlCredentialStorage`, because `URLCredentialStorage` is
not declared; the TLS-version, multipath and `proxyConfigurations` properties; the deprecated
members (`init()`, `new()`, `backgroundSessionConfiguration(_:)`,
`shouldUseExtendedBackgroundIdleMode`, `httpShouldUsePipelining`, `streamTask(with:)`); and the
Combine publisher (BACKLOG `Combine/URLSessionPublisher`).

## Documented behavior

S = session, T = task, C = configuration. Each item cites its page.

### Sessions

- S1 `shared` is a singleton. It has no delegate. It uses the shared `URLCache`, the shared
  `HTTPCookieStorage` and the protocol classes registered with `URLProtocol.registerClass(_:)`,
  and it behaves like a default configuration. Calls to `finishTasksAndInvalidate()` or
  `invalidateAndCancel()` on it do nothing. [D-member `shared`, `finishtasksandinvalidate()`,
  `invalidateandcancel()`]
- S2 `init(configuration:)` is the same as the three-argument initializer with a nil delegate and
  a nil queue. [D-member]
- S3 With a nil `delegateQueue`, the session makes its own serial `OperationQueue`. Every delegate
  call and every completion handler of the session runs on `delegateQueue`. Neither the delegate
  nor the queue can change after creation. The session holds the delegate strongly until it is
  invalidated. [D-member `init(configuration:delegate:delegatequeue:)`, `delegate`,
  `delegatequeue`]
- S4 The session keeps a copy of the configuration it was given. Later changes to the original
  object, or to the object `configuration` returns, do not affect the session. [D-member
  `configuration`]
- S5 When an app copies a session or a task, it gets the same object back. Copying a
  configuration makes an independent new object. [D-session, "Foundation copying behavior"]
- S6 `finishTasksAndInvalidate()` returns at once. Existing tasks run to their end and new tasks
  cannot be made. After the last task's last delegate call, the delegate receives
  `urlSession(_:didBecomeInvalidWithError:)` with a nil error. The session then drops its
  delegate. `invalidateAndCancel()` cancels every outstanding task and invalidates the session.
  It sends `didBecomeInvalidWithError` at once. [D-member, D-sdel]
- S7 `getTasksWithCompletionHandler(_:)` passes the tasks made in the session, without those
  that have finished, failed or been cancelled. Its handler, and the handlers of `flush` and
  `reset`, run on the delegate queue. [D-member]
- S8 `sessionDescription` starts as nil, and the session ignores its value. [D-member]
- S9 The session API is thread-safe. When a delegate method calls a completion handler, the work
  is scheduled on the correct delegate queue. [D-session, "Thread safety"]

### Configurations

- C1 Each read of `default` gives a configuration that later reads do not share. Changing it
  changes no other configuration and no session. [D-member `default`]
- C2 Documented initial values of a default configuration: `allowsCellularAccess` true,
  `httpShouldSetCookies` true, `httpCookieAcceptPolicy` `.onlyFromMainDocumentDomain`,
  `httpMaximumConnectionsPerHost` 6, `timeoutIntervalForRequest` 60,
  `timeoutIntervalForResource` seven days, `requestCachePolicy` `.useProtocolCachePolicy`,
  `isDiscretionary` false, `sessionSendsLaunchEvents` true, `connectionProxyDictionary` nil,
  `urlCache` the shared cache, and `httpCookieStorage` the shared storage. The pages of
  `httpAdditionalHeaders` and `protocolClasses` call the default "an empty array". [D-member]
- C3 For an ephemeral configuration, `urlCache` and `httpCookieStorage` are private in-memory
  objects. For a background configuration, `urlCache` is nil. `identifier` is set only by
  `background(withIdentifier:)`. [D-member `urlcache`, `httpcookiestorage`, `identifier`]
- C4 `httpAdditionalHeaders` are added to every request of the session. A header that the
  request also sets keeps the request's value. [D-member]
- C5 Before handling a request, a session tries its built-in protocols first and then the classes
  in `protocolClasses`. It uses the first class whose `canInit(with:)` returns true. Custom
  protocol classes cannot be used with background sessions. [D-member `protocolclasses`]

### Tasks

- T1 A new task starts suspended. `resume()` starts it. While a task is suspended it sends no
  traffic and is not subject to timeouts. [D-member `resume()`, `suspend()`, D-state]
- T2 `cancel()` returns at once and marks the task as cancelled. The task delegate then receives
  `urlSession(_:task:didCompleteWithError:)` with an error in `NSURLErrorDomain` whose code is
  `NSURLErrorCancelled`. A suspended task can be cancelled. Some delegate messages may arrive
  before the cancellation takes effect. [D-member `cancel()`]
- T3 States: `running` means the session is servicing the task. `suspended` means the app
  suspended it. `canceling` means it received `cancel()`; `didCompleteWithError` may still be
  pending. `completed` means it ended without being cancelled. [D-state]
- T4 `error` is nil while the task is active and after a successful transfer. [D-member]
- T5 `taskIdentifier` is unique within its session only. [D-member]
- T6 `priority` lies in 0.0...1.0. The default is `defaultPriority`, documented as 0.5.
  `lowPriority` lies above 0 and below the default; `highPriority` lies above the default and
  below 1.0. [D-prio]
- T7 `countOfBytesExpectedToReceive` comes from the response's `Content-Length`. Without that
  header it is `NSURLSessionTransferSizeUnknown`. `countOfBytesExpectedToSend` is the length of a
  body that is data, a file or an explicit `Content-Length`. Otherwise it is
  `NSURLSessionTransferSizeUnknown`, documented as -1, when a stream or body was given, and 0
  when no body was given. `countOfBytesSent` counts only body bytes. [D-member]
- T8 `originalRequest` and `currentRequest` are the same unless a redirect happened. [D-member]
- T9 `prefersIncrementalDelivery` defaults to true. It defaults to false for tasks that report to
  a completion handler and for download tasks. [D-member]
- T10 A task's own `delegate` receives each message before the session delegate. [D-member
  `urlsessiontask/delegate`]
- T11 `earliestBeginDate` has an effect only in background sessions. [D-member]

### Completion handlers and the order of delegate calls

- O1 A task made with a completion handler does not deliver the response and data delegate
  messages; authentication challenges still go to the delegate. On success the handler receives
  the data (or file URL) and a nil error. On failure the data is nil and the error is set. The
  response is passed whenever one was received. [D-member `datatask(with:completionhandler:)`]
- O2 Documented order for a data task with a delegate: `didSendBodyData` (zero or more times,
  while a body uploads), then `dataTask:didReceive:completionHandler:` with the response, then
  `dataTask:didReceive:` with the data (one or more times, each with only the new bytes), then
  `willCacheResponse` when the protocol chose to cache, then `task:didCompleteWithError:`.
  [D-data, D-ddel]
- O3 Without `dataTask:didReceive:completionHandler:`, the task continues as if `.allow` was
  passed. `.cancel` acts like `cancel()`. `.becomeDownload` is followed by
  `dataTask:didBecome:` with the new download task; the original data task gets no further
  messages. [D-ddel, D-resp]
- O4 Download task: `didWriteData` (periodically), then `didFinishDownloadingTo` with a
  temporary file URL that is valid only until that method returns, then
  `task:didCompleteWithError:`. [D-download, D-dldel]
- O5 Upload task: `didSendBodyData` while the body uploads, then the data-task sequence.
  `uploadTask(withStreamedRequest:)` asks the delegate for its body through
  `task:needNewBodyStream:`. [D-upload, D-tdel]
- O6 The `async` forms create and resume a task internally. The call returns the whole body
  (or file URL) with the response once the transfer completes. The `delegate:` argument
  receives the task-level callbacks. [D-member `data(for:delegate:)`, `data(for:)`]
- O7 Session-level challenges (NTLM, Negotiate, client certificate, server trust) go to
  `urlSession(_:didReceive:completionHandler:)` when the delegate implements it, and to the task
  method otherwise. Every other challenge goes only to the task method. [D-sdel, D-tdel]

## Oracle answers

Every item describes its fixture and cites the public observations below. Unless an item says otherwise, the inputs are a
`URLProtocol` subclass in `protocolClasses` of an ephemeral configuration. It answers a fixed
custom-scheme URL with a fixed `HTTPURLResponse` and body, delivered through
`URLProtocolClient` from `startLoading()`. A probe waits for callbacks with a bounded semaphore
or run-loop wait and prints what it observed in the order observed.

- U1 Raw values of every case of `ResponseDisposition`, `AuthChallengeDisposition`,
  `DelayedRequestDisposition` and `URLSessionTask.State`, and what `init(rawValue:)` returns
  for -1 and for one past the last case. The domains are small and no rule generates them, so
  record each whole: every case's raw value.
- U2 The exact `Float` values of `lowPriority` and `highPriority`, the value of
  `defaultPriority`, and `NSURLSessionTransferSizeUnknown`. Also: what `priority` reads back
  after it is set to 1.5 or -0.5 (clamped, stored, or the process ends; run in isolation).
- U3 Initial values of the configuration properties the pages leave open, read from `default`,
  `ephemeral` and `background(withIdentifier: "x")`: `waitsForConnectivity`,
  `allowsExpensiveNetworkAccess`, `allowsConstrainedNetworkAccess`,
  `allowsUltraConstrainedNetworkAccess`, `networkServiceType`, `sharedContainerIdentifier`,
  `usesClassicLoadingMode`, `enablesEarlyData`, `requiresDNSSECValidation`, and `identifier`
  for the non-background kinds. Also check the C2 values on all three kinds.
- U4 Whether `httpAdditionalHeaders` and `protocolClasses` of a fresh `default` read as nil, as
  empty, or as a non-empty list of system classes. If the list is non-empty, record its count and
  each element's `NSStringFromClass`.
- U5 Object identity: `default === default`, `ephemeral === ephemeral`; whether
  `session.configuration` is the passed object, and whether two reads return the same object;
  whether `config.copy()` gives a new object that keeps every property. Also whether
  `task.copy() as AnyObject === task` and `session.copy` behave as S5 says.
- U6 The shared session: what its `configuration` reports for the properties of U3 and C2 and
  `protocolClasses`; whether `delegate` is nil; whether `delegateQueue` is the same object on two
  reads; its `maxConcurrentOperationCount`; whether it is `OperationQueue.main`.
- U7 With `delegateQueue: nil`: `maxConcurrentOperationCount` of the created queue, and whether
  `OperationQueue.current === session.delegateQueue` inside each delegate call and completion
  handler. Also whether the main thread runs any of them. Repeat with a caller-supplied queue.
- U8 State sequence. Read `state` right after creation, after `resume()`, inside each delegate
  call, inside the completion handler, and after completion. Cases: a successful task, a task
  cancelled before `resume()`, a task cancelled while the protocol has not yet answered, and a
  task suspended before `resume()`. Settles whether a cancelled task ends in `.canceling` or
  `.completed`, and what `suspend()` does to a task that has not started.
- U9 `taskIdentifier`: the values of the first three tasks of a new session, and of the first task
  of a second session (start value, step, whether sessions share a counter). Also whether the
  shared session's identifiers continue after a configured session's.
- U10 The cancellation error: its type (`URLError` or `NSError`), `code` (-999 expected from T2's
  constant), and the `userInfo` keys present, by key name only, sorted. Record also
  `localizedDescription` for the `en` locale, and `task.error` after completion.
- U11 Exact delegate order for a data task whose delegate implements every `URLSessionDataDelegate`
  and `URLSessionTaskDelegate` method. Variants: body delivered by one `didLoad` versus three,
  `cacheStoragePolicy` `.allowed` versus `.notAllowed`, `urlCache` nil versus present. It settles
  whether `urlSession(_:didCreateTask:)` comes first and when it comes, whether the `didReceive`
  data calls map one-to-one to the protocol's `didLoad` calls, and when `willCacheResponse`
  occurs.
- U12 For a completion-handler task in a session with a delegate: which delegate methods run
  (`didCreateTask`, `didCompleteWithError`, `didReceive` response or data), and whether the
  completion handler runs before or after `didCompleteWithError`.
- U13 Task delegate versus session delegate when both implement the same method: whether only the
  task delegate is called, or both (and in which order). Also whether the session delegate still
  gets methods that the task delegate lacks.
- U14 `finishTasksAndInvalidate()` with one task in flight: the order of the task's
  `didCompleteWithError` and the session's `didBecomeInvalidWithError`, and the error passed.
  `invalidateAndCancel()` with one task in flight: the same order, and the task's error code.
  The simulator outcome for creating a task after invalidation is listed under
  [Ended the process](#ended-the-process).
- U15 `URLSession.shared.finishTasksAndInvalidate()` followed by a data task on `shared`: the
  task completes normally (S1).
- U16 `ResponseDisposition`: `.cancel` gives the completion error code and final state.
  `.becomeDownload` gives the type of the new task, the order of `didBecome` relative to the
  later calls, the new task's `taskIdentifier` relative to the old one, and which of the two
  tasks gets `didCompleteWithError`.
- U17 Protocol failure: the protocol calls `didFailWithError` with an `NSError` of a custom domain
  and code. Record the error seen by the completion handler, by `didCompleteWithError` and by
  `data(for:)` (domain, code, and the sorted `userInfo` key names). Record whether the handler's
  `response` is nil when the protocol sent none.
- U18 The `async` forms: `data(for:)` on success (data, response class and status code), on a
  protocol failure (what is thrown), and under Swift task cancellation before the protocol
  answers (`URLError.cancelled`, `CancellationError` or another error).
- U19 Response object: whether `task.response` and the handler's response are the very object the
  protocol passed to `didReceive(_:cacheStoragePolicy:)`; `countOfBytesExpectedToReceive` with
  and without a `Content-Length` header; `countOfBytesReceived` after completion.
- U20 Requests seen by the protocol: whether `self.request` contains the configuration's
  `httpAdditionalHeaders` and the request's own headers, which value wins on a clash, and
  whether `task.originalRequest` and `task.currentRequest` contain the added headers. Also
  whether the protocol's `task` property is the task (`===`), and how many times `canInit(with:)`
  is called on the request and on the task overload.
- U21 Upload tasks: what the protocol sees for an upload from `Data` (`httpBody` nil or the
  bytes; `httpBodyStream` nil or not); `countOfBytesExpectedToSend` and `countOfBytesSent`;
  whether `didSendBodyData` is called at all when a protocol serves the request.
- U22 Download tasks: whether the file at the location passed to `didFinishDownloadingTo` exists
  during the call and after it returns; its contents equal to the protocol's body; the
  `pathExtension` of the location; for `download(for:)`, whether the returned file still exists
  after the call returns. The probe never prints paths.
- U23 Redirects: the protocol calls `wasRedirectedTo` with a 302 `HTTPURLResponse`. Record whether
  `willPerformHTTPRedirection` is called. Passing the new request versus nil changes what is
  delivered. The follow probe records the final status and both request paths. In the decline
  case, the fixture sent only a redirect notification and the completion callback did not arrive
  within the probe's wait. The repair records the redirect decision callback and request paths,
  then explicitly invalidates the session for cleanup.
- U24 `getTasksWithCompletionHandler` and `getAllTasks`: the count with a created, never resumed
  task, with a running task, and after its completion.
- U25 Initial values of a new task: `taskDescription`, `priority`, `earliestBeginDate`,
  `countOfBytesClientExpectsToSend` and `countOfBytesClientExpectsToReceive`,
  `prefersIncrementalDelivery` for each factory kind (T9), `delegate`, `response`, `error`.
- U26 `background(withIdentifier: "")`, run in isolation: it either returns a configuration
  (record `identifier`) or the process ends.
- U27 `description` of a session, a configuration and a task. The format is not documented. The
  probe records only whether it begins with `<` and contains the class name.

### Recorded observations

Probe names below are under `Foundation/URLSession`.

- U1. `responsedisposition_raw_values` records cancel, allow, becomeDownload and becomeStream
  at 0 through 3. `authchallengedisposition_raw_values` records useCredential,
  performDefaultHandling, cancelAuthenticationChallenge and rejectProtectionSpace at 0 through 3.
  `delayedrequestdisposition_raw_values` records continueLoading, useNewRequest and cancel at 0
  through 2. `state_raw_values` records running, suspended, canceling and completed at 0 through 3.
  For each type its `_negative` and `_past_last` probes preserve the supplied raw value.
- U2. `priority_constants` records 0.25, 0.5, 0.75 and a transfer size sentinel of -1.
  `priority_above` and `priority_below` leave the initial priority unchanged on the out-of-range
  assignments. `priority_zero` and `priority_one` accept the endpoints.
- U3–U4. `configuration_default`, `configuration_ephemeral` and `configuration_background`
  record expensive and constrained access enabled, ultra-constrained access disabled, classic
  loading enabled, early data and DNSSEC disabled, and no connectivity wait or container identifier.
  Launch events are true only for background configurations, narrowing C2's documented default.
  Additional headers are nil and the default protocol list has five entries, contrary to the
  empty defaults described in C2. These probes record the names `_NSURLHTTPProtocol`,
  `_NSURLDataProtocol`, `_NSURLFTPProtocol`, `_NSURLFileProtocol` and `NSAboutURLProtocol`.
  The target carries their class identities in configuration while loading through custom protocols.
  `configuration_ephemeral_cache_capacities` records an initial memory capacity of 512,000 bytes
  and a disk capacity of zero for the private ephemeral cache.
- U5. `configuration_default_identity`, `configuration_ephemeral_identity`,
  `configuration_copy`, `configuration_mutable_copy`, `session_configuration_copy` and
  `copy_identity` record independent configuration objects and identity copies of session and
  task. The mutable-copy probe records the properties it explicitly changes.
- U6–U7. `shared_identity` records a singleton with no delegate and a private serial queue.
  `configuration_shared` records the same configuration values as `configuration_default`.
  `delegate_one_chunk` and `delegate_supplied_queue` record synchronous creation on the
  calling main thread. Transfer callbacks run off-main, and the supplied queue is visible through
  `OperationQueue.current`. The default queue does not match `OperationQueue.current` in
  the delegate, handler, enumeration, flush or reset probes. This differs from S3 as observed
  through `OperationQueue.current`.
- U8–U10. `cancel_before_resume`, `cancel_running`, `running_task_suspend` and
  `suspend_before_resume` record completion in state 3 after cancellation, with a `URLError`
  on the task in the two cancellation probes. `running_task_suspend` records 0 before
  suspension, 1 immediately after suspension and resume, and 3 after cancellation. The
  cancellation error has a URL, its string, and a localized-description key. Callback errors
  additionally contain the failing and related
  session-task keys. `task_identifiers` and `shared_identifier_scope` record independent
  counters, beginning at 1 for configured sessions and advancing by 1 for shared tasks.
- U11–U12. `delegate_one_chunk` and `delegate_three_chunks` each record create, response,
  one combined data callback and completion. The states are suspended, suspended, running and
  completed. `delegate_cache_allowed` inserts a cache decision before completion.
  `delegate_cache_allowed_without_cache` and `delegate_cache_disallowed` omit it.
  `handler_data`, `handler_upload` and `handler_download` record create and the handler,
  followed by the session invalidation callback when the session is invalidated.
- U13. `task_delegate_precedence` records completion only on the task delegate and the
  remaining callbacks on the session delegate.
- U14–U15. `invalidate_finish` and `invalidate_cancel` record invalidation after task
  completion with nil invalidation error. The canceled task reports -999.
  `task_before_invalidation` records the cancellation of an existing suspended task.
  `shared_after_invalidation` records a successful transfer after shared-session invalidation.
- U16. `data_disposition_cancel` records a response and cancellation, with final state 3.
  `data_disposition_download` records the replacement's matching identifier, then write,
  download and completion callbacks, with final state 3 on the original.
- U17–U18. `handler_protocol_error`, `delegate_protocol_error` and `async_failure`
  preserve the protocol's error domain, code and fixture key and add the two session-task
  keys. The handler receives no response. `async_data`, `async_data_from_url`,
  `async_upload` and `async_download` return the fixture bytes and an HTTP 201 response.
  `async_cancel` throws a URL cancellation error, with the callback keys recorded in U10.
- U19. `handler_response_identity` records a different object from the supplied response,
  both in the handler and on the task. `handler_data` and `handler_no_length` record actual
  received byte counts and expected counts of 3 and -1 respectively.
- U20–U21. `request_headers` and `upload_protocol_request` record configuration headers on
  the current and protocol requests, with original request headers winning clashes. The task
  admission overload runs once and the protocol sees the same task. The upload places the data
  in a stream, records zero sent and expected to send, and delivers no body progress callback.
  `delegate_streamed_upload` records a body-stream request before the response.
- U22. `delegate_download`, `handler_download`, and `data_disposition_download` record
  a `.tmp` file containing the received body. `delegate_download` still sees the file after
  the callback, unlike the converted task and the lifetime given in O4. `async_download`
  finds the file after the async call returns.
- U23. `redirect_follow` records a redirect delegate decision before the destination response.
  Its original and current request paths differ. The target uses the limit of 16 from
  [URLResponse D17](URLResponse.md#documented-behavior). `redirect_decline` records the redirect
  decision and the unchanged current path after passing nil.
- U24. `task_enumeration_created`, `task_enumeration_running` and
  `task_enumeration_completed` report 0, 1, and 0 active tasks respectively. The omitted
  never-started task narrows S7.
- U25. The `initial_data`, `initial_upload`, `initial_upload_stream`, `initial_download`
  probes and their completion-handler variants record nil description, delegate, date, response
  and error, priority 0.5, and client byte expectations of -1. Incremental delivery starts true
  for non-download tasks without a handler and false otherwise.
- U26–U27. `background_empty_identifier` returns an empty identifier.
  `description_session` and `description_configuration` see an angle bracket prefix and the
  class name, while `description_task` sees neither.
- `task_cache_overloads` records cache misses through both task lookups and through the
  request lookup after a store using a never-resumed custom-scheme task. It also records a miss
  after removal.

### Ended the process

- U14. On the pinned simulator, calling `dataTask(with:completionHandler:)` on a configured
  `URLSession` after `invalidateAndCancel()` and delivery of its invalidation callback raised
  an uncaught `NSGenericException`. The input was a custom-scheme fixture URL and a completion
  handler. Create tasks only while the configured session accepts new tasks, before invalidation.
  The boundary probe creates a suspended task immediately before invalidating the session. The
  existing shared-session probe creates and runs a task after calling the same invalidation method
  on `URLSession.shared`.

## Follow-up oracle observations

- The four `task_cache_custom_scheme_*` and `task_cache_http_*` probes store an HTTP
  response through a never-resumed or completed task. For both schemes, all three lookups
  find the stored response, then miss after removal. `task_cache_store_response_type`
  holds a suspended HTTP task and cache fixed and finds the stored bytes through all
  three lookups for both plain `URLResponse` and `HTTPURLResponse`.
  The earlier `task_cache_overloads` stores a plain `URLResponse` through a
  custom-scheme task and records misses. The target admits stores for HTTP and HTTPS
  requests and for HTTP responses on other schemes.
- `priority_nan` records NaN after assignment, while `priority_positive_infinity` and
  `priority_negative_infinity` preserve the prior value of 0.75.
- `suspend_resume_between_chunks` sends one of three advertised bytes before blocking.
  The delegate receives no chunk before release and the task reports zero received bytes
  while suspended. After resume the task reports running. The delegate receives the three
  bytes together, then completion. The protocol records one start and one stop. The earlier
  `running_task_suspend` resumes before a response has arrived and still reads suspended
  immediately after that call. `suspend_resume_between_chunks_without_length` reports
  zero bytes before suspension and through the resume snapshot, when the task still
  reads suspended. It then delivers the three bytes together in state running before
  completing with three bytes received. The protocol records one start and one stop.
  Both `suspend_resume_between_chunks` and `suspend_resume_between_chunks_without_length`
  retain their original wait bounds because the oracle did not reproduce their existing
  golden observations with the extended bounds.
- `async_data_delegates`, `async_upload_delegates` and `async_download_delegates` each
  record creation on the explicit task delegate. The session delegate receives invalidation.
  Both logs record the async return and neither records a transfer-completion delegate call.
- `task_error_identity_failure` and `task_error_identity_cancel` record an NSString label
  with runtime class `__NSCFString` and a one-element `__NSSingleObjectArrayI` containing
  the matching label. Both labels end in the bracketed task identifier. Neither value is the
  task object. Neither diagnostic key is on `task.error`.
- `download_resume_empty` and `download_resume_empty_delegate` return a suspended task
  with nil requests. After resume they report NSURLErrorDomain code -1002 and no response.
  `async_download_empty_resume_data` records the same domain and code, creation on the
  explicit task delegate, and invalidation on the session delegate after the async return.
  Neither delegate log records task completion. `upload_resume_empty` and `upload_resume_empty_delegate` return a running task with
  nil requests. They record no completion during the bounded waits after resume and
  cancellation, and state remains running at the end of both waits. These observations do
  not establish the terminal behavior of the upload.
- The four `download_resume_produced*` and `upload_resume_produced*` probes record nil
  resume data after canceling a stalled custom-protocol task. No token is passed into a
  factory in those probes.

## Delivery before the end

What a data delegate receives before the load ends:

- Without a `Content-Type`, 1 byte is held (`suspend_resume_between_chunks` and its
  `_without_length` variant), 511 bytes are held and 512 or 600 arrive
  (`delegate_data_untyped_threshold`, `delegate_data_before_end`).
- 1 byte typed `image/png`, `image/jpeg`, `image/gif` or `image/bmp` is held
  (`delegate_data_declared_byte_types`, `delegate_data_type_sweep`,
  `delegate_data_image_and_nosniff`).
- Typed `text/plain`, 1 byte is held and 512 bytes arrive (`delegate_data_plain_text_byte`,
  `delegate_data_plain_text_block`).
- With `X-Content-Type-Options: nosniff` 1 byte arrives, untyped or typed `text/plain` or
  `image/png` (`delegate_data_type_sweep`, `delegate_data_image_and_nosniff`).
- 1 byte arrives when typed `application/octet-stream`, `application/json`, `text/html`,
  `text/css`, `text/csv`, `text/xml`, `application/xml`, `application/pdf`,
  `application/javascript`, `application/zip`, `image/svg+xml`, `image/webp`, `image/heic`,
  `image/tiff`, `audio/mpeg`, `video/mp4`, `multipart/mixed` or `application/x-nashi` (the probes
  of declared types).

- A response that is not an `HTTPURLResponse` follows another rule: typed
  `application/octet-stream`, 1 byte is held and 512 bytes arrive; typed `text/plain`, 1 byte
  arrives (`delegate_data_plain_response`).
- 512 bytes of an HTTP body typed `image/png` arrive (`delegate_data_plain_response`).

The simulator contradicts a developer's report on Apple's forums
(https://developer.apple.com/forums/thread/64875, seen as a search summary) that the first 512
bytes are held for every type but JSON. Nashi holds the cases held above until 512 bytes or the
advertised length have arrived, and passes any other declared type on as it arrives.

Awaiting an oracle answer: `delegate_data_plain_response_types` sends 1 byte of a response that is
not an `HTTPURLResponse` with a `mimeType` of `image/png`, `text/html` and `application/json`, with
1 byte of an `application/octet-stream` `HTTPURLResponse` as a control. Nashi passes all three on at
once; that is not confirmed until the answer.

Not probed: any further `mimeType` of such a response, which Nashi also passes on at once.

## Not probed

Background transfers, connectivity waiting, the scheduling effect of `earliestBeginDate`,
informational responses and challenges have compile coverage where applicable. The fixture
suite exercises background configuration without starting a background session. Starting
a background transfer on the target reaches `nashiUnimplemented`.

Nonempty resume data still has no runtime observation. A localized cancellation description depends
on process language and the probes record only its key.

### Authentication challenges

Delivery of a protocol's challenge to the delegates and back to its sender is specified in
[URLSessionChallenges.md](URLSessionChallenges.md).
