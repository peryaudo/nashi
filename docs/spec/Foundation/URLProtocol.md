<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/URLProtocol

This is the spec memo for the area `Foundation/URLProtocol` (PROMPT.md §7.6 step 2). It covers the
abstract class `URLProtocol`, the protocol `URLProtocolClient`, and the enumeration
`URLCache.StoragePolicy` that the client's response callback takes. Everything below is a summary
in our own words. The pages are cited by URL and not quoted. The pinned oracle is iOS 26.2
(`oracle/ORACLE_ENV.json`).

ADR-0131 queued the area so that `URLSession` can be probed and driven without a network: every
response comes from a `URLProtocol` subclass that the program registers or puts in a session
configuration's `protocolClasses`. The same seam is the response injection of the L2 `URLSession`
line of PROMPT.md §8. Nothing else in Nashi offers a public way to inject a response.

## Sources

Fetched 2026-12-14, one page at a time, at least 1.2 s apart, as the page data the documentation
site renders (`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`).

| Tag | Source |
|---|---|
| D-class | https://developer.apple.com/documentation/foundation/urlprotocol |
| D-client | https://developer.apple.com/documentation/foundation/urlprotocolclient |
| D-policy | https://developer.apple.com/documentation/foundation/urlcache/storagepolicy and its three case pages and `init(rawValue:)` page |
| D-member | The member pages under D-class and D-client. Their exact URLs are the `url` fields of the area's entries in `api-docs/Foundation.json`. |
| D-nsreq | https://developer.apple.com/documentation/foundation/nsurlrequest , section "Custom protocol properties" |

No WWDC session or Apple OSS was used for a behavior below. Apple's Linux Foundation
(swift-corelibs-foundation) has a `URLProtocol`, but it does not claim to match Darwin, so this memo
takes nothing from it.

### Oracle coverage

The first iOS 26.2 oracle run produced goldens and found the process-ending calls documented
below. The goldens record the other observations made by that run.

### Probe coverage

Compile probes check the declared types, conformances, initializers, methods, properties and
client callback signatures. The runtime probes cover the observations in U1–U8 and U10–U14 that
can be made with direct calls and a request-based initializer, with the process-ending cases
recorded below. The task overloads and the client
callbacks have compile coverage here. Loading-system behavior, task-based initialization behavior
and a non-nil cached response are deferred as described under "Not probed".

The holdout samples duplicate registration, request admission and canonicalization,
cache equivalence, property identity, copying, mutation, removal and secure archiving,
request-based initialization, cancellation, description, equality and storage-policy
raw values. The public probes cover the same behaviors with independent inputs.

## Scope

- In scope, declared under `Sources/Foundation/URLProtocol/`:
  - `URLProtocol`: `init(request:cachedResponse:client:)`, `init(task:cachedResponse:client:)`,
    `registerClass(_:)`, `unregisterClass(_:)`, the two `canInit(with:)` (request and task),
    `canonicalRequest(for:)`, `requestIsCacheEquivalent(_:to:)`, `property(forKey:in:)`,
    `setProperty(_:forKey:in:)`, `removeProperty(forKey:in:)`, `startLoading()`, `stopLoading()`,
    and the properties `request`, `cachedResponse`, `client` and `task`. Its conformances, as
    D-class lists them, are those of `NSObject`: `CVarArg`, `CustomStringConvertible`,
    `CustomDebugStringConvertible`, `Equatable`, `Hashable`, `NSObjectProtocol`. `Sendable` is not
    listed.
  - `URLProtocolClient`: its eight requirements (D-client). It refines `NSObjectProtocol` and
    `Sendable`.
  - `URLCache.StoragePolicy`: the three cases, `init(rawValue:)` and `rawValue`, and the
    conformances D-policy lists (`BitwiseCopyable`, `Equatable`, `Hashable`, `RawRepresentable`,
    `Sendable`, `SendableMetatype`).
- `URLCache.StoragePolicy` is nested in `URLCache`, whose type entry is still in
  `Foundation/TypeIndex` with members not transcribed. `tools/api-docs-check` refuses a member of
  such a type in a listed area. So the enumeration's entries carry the area `Foundation/URLCache`,
  which no line lists yet, while their compile probes live with this area's probes, since the
  client's response callback cannot be written without it. See `docs/known-gaps.md`.
- `URLSessionTask`, `CachedURLResponse`, `URLCache` and `URLAuthenticationChallenge` appear in the
  signatures above. Their type entries stay in `Foundation/TypeIndex`. This area declares each as an
  empty class (no members of its own) so that the signatures compile. Their members belong to
  `Foundation/URLSession` and to whichever item implements the cache and authentication types.
- Out of scope: how `URLSession` drives a protocol object (which class it picks, the order and
  thread of its calls, how client callbacks become delegate calls and completion values). That
  needs a loading system, and `Foundation/URLSession` (after this area) probes it. The points this
  memo cannot settle without it are under "Not probed".
- watchOS: D-class says custom protocols cannot be defined on watchOS 2 and later. Nashi targets
  iOS only, so this has no effect.

## Declarations (the target)

- `URLProtocol` is an open `NSObject` subclass exposed to Objective-C as `NSURLProtocol`. The
  class methods are `open class func` and can be overridden. `init(request:cachedResponse:client:)`
  is the designated initializer and `init(task:cachedResponse:client:)` is a convenience
  initializer (their D-member pages).
- `cachedResponse` and `task` are marked `@NSCopying` on their pages. In the Objective-C sense this
  describes the setter. The Swift properties are read-only, so it is recorded in `api-docs` only.
- `URLProtocolClient` is an Objective-C protocol (`NSURLProtocolClient`) with all eight members
  required.
- The raw values of `URLCache.StoragePolicy` are not on any page (U12). The declaration lists the
  cases in the documentation's order, so their implicit raw values are 0, 1, 2 until a golden says
  otherwise.

## Behavior the documentation states

Creating protocol objects (D-class, D-member `init(request:cachedresponse:client:)`,
`init(task:cachedresponse:client:)`)

- A1. Programs do not create protocol objects themselves. The loading system creates an instance of
  a registered subclass for each request it decides that subclass should load.
- A2. `init(request:cachedResponse:client:)` is the designated initializer. It keeps (retains) the
  request and the client. `cachedResponse` may be nil when the cache holds nothing for the request.
- A3. `init(task:cachedResponse:client:)` forwards to the request-based initializer.
  Which request of the task it passes is not stated (U9).
- A4. When both forms exist, the system prefers the task-based `canInit(with:)` and the task-based
  initializer. Subclasses should override the task-based forms, alone or alongside the request
  forms.

Registering (D-member `registerclass(_:)`, `unregisterclass(_:)`)

- R1. `registerClass(_:)` returns `true` on success. Its only failure is a class that is not a
  subclass of `URLProtocol`, and then it returns `false`.
- R2. Register before starting requests. For each request the loading system asks registered classes
  in reverse order of registration (last registered first). The first that answers `true` to
  `canInit(with:)` loads the request. Not every registered class is necessarily asked.
- R3. The canonical form of a request is found by the same kind of lookup.
- R4. After `unregisterClass(_:)` the loading system no longer asks that class.

Abstract methods (D-member `caninit(with:)-76brg`, `caninit(with:)-18gbo`,
`canonicalrequest(for:)`, `startloading()`, `stoploading()`)

- B1. `canInit(with:)` (both forms), `canonicalRequest(for:)`, `startLoading()` and
  `stopLoading()` are abstract: a subclass must implement them. What the base class does when
  one is called on it is not stated (U2, U3, U8).
- B2. `canonicalRequest(for:)` must return the same canonical form for the same input. The canonical
  form is the key of URL cache lookups, which compare requests for equality.
- B3. `startLoading()` begins the load and reports progress through the client.
- B4. `stopLoading()` may arrive while a load is in progress, for example on cancellation. After it,
  the subclass should send nothing more to the client.

Cache equivalence (D-member `requestiscacheequivalent(_:to:)`)

- E1. Two requests are cache equivalent only when the same protocol would handle both and that
  protocol says they are equivalent.
- E2. The base implementation compares the two requests' URLs. Subclasses may override it.

Properties on a request (D-member `property(forkey:in:)`, `setproperty(_:forkey:in:)`,
`removeproperty(forkey:in:)`, D-nsreq, D-class overview)

- P1. A protocol keeps its own data on a request under string keys. `setProperty(_:forKey:in:)` and
  `removeProperty(forKey:in:)` take an `NSMutableURLRequest`. `property(forKey:in:)` takes a
  `URLRequest`.
- P2. `property(forKey:in:)` returns nil when no value is stored for the key.
- P3. D-nsreq suggests wrapping these calls in accessors added to the request class by an
  extension.

Protocol attributes (D-member `request`, `cachedresponse`, `client`, `task`)

- G1. `request` is the protocol's request. `client` is the object it reports to. `task` is the
  protocol's task, nil-able.
- G2. Unless a subclass overrides it, `cachedResponse` returns the cached response given to the
  initializer.

Client callbacks (D-client and its member pages)

- C1. A program never implements `URLProtocolClient`. Its `URLProtocol` subclass calls the methods
  on its own `client`.
- C2. `urlProtocol(_:didReceive:cacheStoragePolicy:)` hands over the response the protocol created,
  with a storage policy that the client uses to decide whether to cache it.
- C3. `urlProtocol(_:didLoad:)` hands over data. Each call carries only the data loaded since the
  previous call.
- C4. `urlProtocolDidFinishLoading(_:)` reports that loading finished.
  `urlProtocol(_:didFailWithError:)` reports that it failed with the given error.
- C5. `urlProtocol(_:wasRedirectedTo:redirectResponse:)` reports a redirect: the new request and the
  response that caused it.
- C6. `urlProtocol(_:cachedResponseIsValid:)` reports that a cached response is still valid.
- C7. `urlProtocol(_:didReceive:)` (a challenge) passes an authentication challenge on. The
  client answers on the thread that made the call, and may add a default credential when the
  protocol supplied none. `urlProtocol(_:didCancel:)` reports that a challenge was cancelled.

Storage policy (D-policy and its case pages)

- S1. `.allowed`: the response may be cached without restriction. `.allowedInMemoryOnly`: it may be
  cached in memory only. `.notAllowed`: it may not be cached at all. The page of `.allowed` adds
  that iOS before 5 treated it as memory-only, which is irrelevant to iOS 26.2.
- S2. `init(rawValue:)` is failable and takes a `UInt`.

## Unspecified: confirm with a probe

Each item names the answers a probe must tell apart. All of these can be observed with no
loading system: the probe calls the API directly, implementing `URLProtocolClient` itself where
it needs a client (C1 says apps should not, but the compiler allows it).

- U1. Registration results. `registerClass(_:)` with: a subclass (expected `true` by R1); the same
  subclass a second time (`true` or `false`); `URLProtocol.self` itself (`true` or `false`); a
  class that is not a subclass, such as `NSObject.self` (`false` by R1, or the process ends).
  `unregisterClass(_:)` of a class that was never registered: it returns normally, or the process
  ends.
- U2. `URLProtocol.canInit(with:)` (request form) called on the base class, and on a subclass that
  does not override it: it returns `false`, it returns `true`, or the process ends. The same
  question for the task form needs a task and is under "Not probed".
- U3. `URLProtocol.canonicalRequest(for:)` on the base class and on a subclass that does not
  override it: it returns a request equal to the input (`==` and every property the same), a
  changed request (which properties), or the process ends.
- U4. Base `requestIsCacheEquivalent(_:to:)` (E2), for pairs with: the same URL and a different
  method, header, body or cache policy (`true` by E2, or `false`); URLs that differ only in the
  fragment, in the case of the scheme or host, or by `http://h` against `http://h/`; a relative URL
  against the absolute URL with the same `absoluteString`. Each pair answers `true` or `false`.
- U5. Request properties, using `NSMutableURLRequest`:
  - a. A value set and read back is the same object (`===`), an equal copy, or something else.
    Test with an `NSMutableString`, whose copy is a different object.
  - b. Accepted value kinds: an `NSString`, an `NSNumber`, an `NSData`, an `NSDate`, an array,
    a dictionary, and an instance of a program's own `NSObject` subclass. Each is stored and read
    back, is read back as nil, or the process ends.
  - c. Keys are compared with case (`"k"` against `"K"`), and the empty string is a key (stored,
    ignored, or process ends).
  - d. Setting a key twice keeps the last value. Removing an absent key changes nothing.
  - e. After `setProperty`, the request bridged to `URLRequest` (`m as URLRequest`), a
    `copy()`, and a `mutableCopy()` all give the value back, or some lose it.
  - f. Two requests that differ only by a property: `==` and `isEqual(_:)` answer `true` or
    `false`. Their `hash` values are equal or not.
  - g. A property survives `NSKeyedArchiver` with and without secure coding, is lost, or makes
    archiving fail, for a plist value (`NSString`) and for a non-coding value.
  - h. Changing a `URLRequest` copy (`var r = m as URLRequest; r.url = ...`) keeps the property, or
    drops it.
  - i. The property does or does not appear in the request's `description`, its
    `allHTTPHeaderFields`, or its mirror.
- U6. `init(request:cachedResponse:client:)` called directly with a request, nil cached response and
  a probe-made client: `request` equals the given request, or not (and if not, how it differs).
  `client` is the same object (`===`), wrapped, or nil. `cachedResponse` is nil. `task` is nil.
  Whether `request` is the canonical form of the input (U3) is the same question asked through a
  subclass that overrides `canonicalRequest(for:)`.
- U7. A subclass's `request` after the program changes its own copy of the input request: the
  protocol's value changes too, or does not.
- U8. `startLoading()` and `stopLoading()` on an instance of a subclass that does not override them:
  each returns normally (no client call), or the process ends.
- U9. Which request `init(task:cachedResponse:client:)` passes to the designated initializer:
  `task.currentRequest`, `task.originalRequest`, or another. This needs a task and is under
  "Not probed".
- U10. `description` of an instance of `URLProtocol` and of a program's subclass: the
  `<ClassName: 0x…>` form of `NSObject`, with the Objective-C name `NSURLProtocol` for the base,
  or another form. Mask the address.
- U11. Equality and hash of protocol objects: identity (`NSObject`'s default), or something based on
  the request.
- U12. `URLCache.StoragePolicy` raw values. The probe records `rawValue` of each case, and
  `init(rawValue:)` for 0, 1, 2, 3 and `UInt.max`. The answers to tell apart: 0/1/2 in documentation
  order, another assignment, and which raw values give nil.
- U13. `String(describing:)` and `String(reflecting:)` of each storage-policy case
  (`allowed` against `URLCache.StoragePolicy.allowed` against `NSURLCacheStoragePolicy(rawValue: 0)`
  or another form).
- U14. The class's Objective-C name: `NSStringFromClass(URLProtocol.self)` is `NSURLProtocol`, or
  another name.

## Ended the process

The first iOS 26.2 oracle run ended with an uncaught `NSInvalidArgumentException` for each of
these public calls.

- U2. `canInit(with:)` received a request for `https://example.invalid/resource` on the
  `URLProtocol` metatype and on the metatype of a subclass without an override. The request
  overload requires a subclass with a concrete implementation.
- U3. `canonicalRequest(for:)` received a PATCH request for `https://example.invalid/resource`
  with the X-Probe header, a two-byte body, and nondefault request settings. The receiver was
  the metatype of a subclass without an override. A subclass needs a concrete implementation
  of this method. The base-class call produced a golden.
- U8. `startLoading()` and `stopLoading()` were called separately on newly initialized subclass
  instances that inherited the respective method. Each instance held a PUT request for
  `https://example.invalid/resource` with an X-Probe header, a test client, and no cached response.
  The receiver needs an implementation of the method being called.

The registration and request-based initializer probes exercise setup without making an abstract
call. The override probes exercise the nearest callable cases through the base type. The admission
probe sends both an accepted and a declined request to the same concrete override.

## Not probed

These need a loading system (`URLSession`) or a `URLSessionTask`, `CachedURLResponse` or
`URLAuthenticationChallenge`, which this area does not implement. `Foundation/URLSession` probes
them, each by a session whose configuration's `protocolClasses` holds a probe subclass, or by
`registerClass(_:)` and `URLSession.shared`, against a URL such as `nashi-test://host/path`:

- N1. Which class is asked first when several are registered (R2), and whether a class in
  `protocolClasses` is asked before registered ones.
- N2. Which of the two `canInit(with:)` and which initializer the session calls, when a subclass
  overrides both forms (A4), and with which request (U9).
- N3. How many times `canInit(with:)` and `canonicalRequest(for:)` are called per task, and whether
  the protocol's `request` is the canonical form.
- N4. The thread or queue of `startLoading()`, and whether client calls must come from it.
- N5. What a data task delivers for each sequence of client calls: response then data then finish;
  data before any response; finish with no response; two responses; failure after data; any call
  after finish or after `stopLoading()`.
- N6. What error a completion handler receives after `urlProtocol(_:didFailWithError:)` with a
  `URLError`, with an `NSError` of another domain, and with a Swift error.
- N7. When `stopLoading()` is called: after finish, after failure, after a task's `cancel()`.
- N8. Redirects (C5): whether the session follows them by restarting the load with a new protocol
  object, and what the delegate's redirect method sees.
- N9. Whether `urlProtocol(_:didReceive:cacheStoragePolicy:)` with `.allowed` stores the response in
  the session's `URLCache`, and whether a later task then gets a non-nil `cachedResponse` (G2).
- N10. The task form of `canInit(with:)` on the base class (U2), `task` on a protocol the session
  made, and `init(task:cachedResponse:client:)` (U9).
- N11. Challenges (C7).
- N12. The class and identity of the client object the session passes.
