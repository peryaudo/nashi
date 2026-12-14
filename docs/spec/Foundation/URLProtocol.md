<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/URLProtocol

This is the spec memo for the area `Foundation/URLProtocol` (PROMPT.md §7.6 step 2). It covers the
abstract class `URLProtocol`, the protocol `URLProtocolClient`, and the observed behavior of the
enumeration `URLCache.StoragePolicy` that the client's response callback takes (the URLCache memo
owns its declaration). Everything below is a summary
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
below. Later oracle runs recorded the replacement probes, including the subclass description
with its module prefix normalized in commit 2dafa6fd3.

### Probe coverage

Compile probes check the declared types, conformances, initializers, methods, properties and
client callback signatures. The runtime probes cover the observations in U1–U8 and U10–U14 that
can be made with direct calls and a request-based initializer, with the process-ending cases
recorded below. The task overloads and the client
callbacks have compile coverage here, including a subclass override of task-based admission.
The new direct-call probes record whether canonicalization preserves an explicit Accept
header and whether cache equivalence treats an explicit default port like an omitted port. Loading-system behavior, task-based initialization behavior
and a non-nil cached response are deferred as described under "Not probed".

The holdout samples duplicate registration, request admission and canonicalization,
cache equivalence, property identity, copying, mutation, removal and secure archiving,
request-based initialization, cancellation, description, equality and storage-policy
raw values. It also samples task-based admission override compilation, an explicit Accept
header, and cache equivalence for a default port. The public probes cover the same behaviors
with independent inputs.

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
- `URLCache`, `CachedURLResponse` and `URLCache.StoragePolicy` (cases, `init(rawValue:)`,
  `rawValue`, and the conformances D-policy lists) are specified by
  [the URLCache memo](URLCache.md), declared under `Sources/Foundation/URLCache/`, and carry the
  area `Foundation/URLCache`, which `conformance/TARGET_AREAS.txt` lists. Their compile probes are
  that area's. This area only uses them in its signatures. The storage-policy observations
  U12 and U13 below were recorded by this area's probes and stay here as oracle answers.
- `URLSessionTask` and `URLAuthenticationChallenge` appear in the signatures above. Their type
  entries stay in `Foundation/TypeIndex`. This area declares each as an empty class (no members of
  its own) so that the signatures compile. Their members belong to `Foundation/URLSession` and to
  whichever item implements the authentication types.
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
- `Foundation/URLCache` imports the open Objective-C enumeration `NSURLCacheStoragePolicy`
  and aliases it as `URLCache.StoragePolicy` for the client callback. The oracle recorded
  raw values 0, 1 and 2 for the named cases and preserved the unnamed raw values tested (U12).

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

## Oracle answers to unspecified behavior

- U1. `register_subclass` and `register_twice` return true for concrete subclass registration,
  including a repeated registration. `register_base` and `register_unrelated` return false.
  `unregister_absent` returns normally. `unregister_then_register` succeeds both times.
- U2. The inherited request overload ends the process as detailed below. `can_init_override`
  records the concrete override accepting one request and declining another.
- U3. `canonical_base` records the base class returning an unequal HTTPS request with Accept,
  Accept-Encoding and Accept-Language defaults added alongside the existing header. It disables
  HTTP pipelining and preserves the remaining recorded fields. The inherited subclass call ends the process. `canonical_override`
  records an idempotent concrete override.
  The baseline probe replaces the header's leading language tag with a placeholder only
  when it matches the first effective preference. It preserves the remaining header tokens
  and weights. The refreshed baseline golden records the unnormalized French header
  `fr-CA,fr;q=0.9`. Target conformance records `<preferred language>`.
  The oracle recorded that an override of the volatile argument domain's AppleLanguages value
  became the effective [Locale.preferredLanguages](https://developer.apple.com/documentation/foundation/locale/preferredlanguages)
  list in both probes. `canonical_accept_language_short` records `fr-CA,fr;q=0.9` for
  `[fr-CA, en-GB]`. `canonical_accept_language_long` records only `ja` for the eleven-entry
  list beginning with `ja-JP`. Neither header includes the second preference.
  The `canonical_accept_language_ja_single`, `canonical_accept_language_short_ja` and
  `canonical_accept_language_long_fr` probes test a single Japanese preference and exchange
  the two lists' first entries while holding each list's tail fixed. The oracle records
  `ja` for the single `ja-JP` preference and `fr-CA,fr;q=0.9` for the long list beginning with
  `fr-CA`. The short list beginning with `ja-JP` also records `fr-CA,fr;q=0.9`, although the
  effective preferences are `[ja-JP, en-GB]`. List length alone cannot explain these answers.
  The probes do not distinguish state retained across requests from another source of the
  French header.
  Three follow-up probes record the effective preferences immediately before canonicalization
  and the raw Accept-Language header afterward. Request each public probe ID in its own
  oracle job before any area-wide request. The area-wide job batches uncached probes into
  one process and can cache results from a process with earlier canonicalizations.

  - `Foundation/URLProtocol/canonical_accept_language_fresh_ja_pair` sets `[ja-JP, en-GB]`.
  - `Foundation/URLProtocol/canonical_accept_language_fresh_ja_single` sets `[ja-JP]`.
  - `Foundation/URLProtocol/canonical_accept_language_switch_fr_to_ja` makes two calls in
    one process, first with `[fr-CA, en-GB]` and then with `[ja-JP, en-GB]`. Both calls
    canonicalize newly constructed requests for the same URL.

  The two fresh-case goldens record `ja` and confirm that the effective lists differ by
  the presence of `en-GB`. The switch golden records `ja` on both calls, including the
  first call with effective preferences `[fr-CA, en-GB]`. That differs from
  `canonical_accept_language_short`, which records `fr-CA,fr;q=0.9` with those preferences.
  Likewise, `canonical_accept_language_short_ja` records `fr-CA,fr;q=0.9` with the same
  preferences for which the fresh-pair golden records `ja`. The switch result does not
  establish whether a French header produced earlier in the process survives the switch,
  since its first recorded header was already Japanese.

  The target uses the standard `UserDefaults` volatile argument domain's `AppleLanguages`
  override for `Locale.preferredLanguages`. This lets the explicit-list probes use the
  same preference fixture as the simulator.
  The target computes the header from the effective list at each call. The oracle records
  above do not establish a rule for header lifetime or when to omit a regional subtag.
  `canonical_explicit_accept` records that an explicit `Accept: application/json` survives
  canonicalization.
- U4. `equivalence_identical`, `equivalence_method`, `equivalence_header`, `equivalence_body` and
  `equivalence_policy` return true. `equivalence_host_case`, `equivalence_scheme_case`,
  `equivalence_root_slash` and `equivalence_relative` also return true. `equivalence_path` and
  `equivalence_fragment` return false. `equivalence_default_port` records false when one
  URL spells the default port.
- U5. `property_identity` records the same retained mutable string. The `property_value_*`
  probes record strings, numbers, data, dates, arrays, dictionaries and custom objects surviving
  lookup. `property_case_sensitive` distinguishes case and `property_empty_key` accepts an empty
  key. `property_overwrite` keeps the last value, `property_missing` returns nil, and
  `property_remove_absent` and `property_remove_present` preserve unrelated values.
  `property_copies` preserves properties through bridging and both kinds of copy.
  `property_equality` records unequal requests with equal object hashes when one request has an
  extra property. `property_archive_secure_string` and `property_archive_nonsecure_string`
  preserve the string. `property_archive_secure_object` and `property_archive_nonsecure_object`
  successfully round-trip the request and drop the non-coding object. `property_mutate_url` keeps
  a property after changing the URL. `property_visibility` finds no sign of the property in
  descriptions, headers or mirrors.
- U6. `init_attributes` records an equal request, the identical client, nil cached response and
  nil task. `init_nil_client` keeps nil. `init_canonical_override` keeps the original request.
- U7. `init_request_mutation` records separate URL and header values after changing the caller's
  request.
- U8. Inherited loading methods end the process as detailed below. `start_override` and
  `stop_override` run the concrete implementations.
- U9. Task-based initialization is deferred to N10 below.
- U10. `description_base` and `description_subclass` record the normal NSObject address form
  with `NSURLProtocol` and the module-qualified subclass name, respectively. The subclass
  probe replaces the prefix with `<probe module>` only if it matches the module the probe was
  compiled into. It also masks the object address. The subclass
  probe replaces its own module prefix with a placeholder and preserves the class name and
  description format.
- U11. `object_equality` records identity equality and stable hashing within the run.
- U12. `raw_policy` records named cases at 0, 1 and 2. The failable initializer also succeeds
  for 3 and UInt.max and preserves each raw value. The documentation's failable signature
  permits these successful initializations.
- U13. `policy_description` records `NSURLCacheStoragePolicy(rawValue: …)`.
  `policy_reflection` records the same form with the `__C.` module prefix.
- U14. `objc_class_name` records `NSURLProtocol`.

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

Additional direct-call cases remain unprobed.

- The general Accept-Language transformation is unsettled. Nashi uses the first effective
  preferred language and adds its primary subtag at weight 0.9 for a compound tag. This follows
  the form observed for `canonical_accept_language_short`. When the preferred list is empty,
  canonicalization leaves the header absent. The oracle sometimes reduces `ja-JP` to `ja`, and
  the short Japanese-first probe records a French header. The follow-up results in U3
  leave the effect of an earlier canonicalization open. Script tags and additional
  regional tags are needed to determine when the exact tag is kept.
- Base canonicalization of a request with a custom scheme. The implementation applies the
  observed defaults only to HTTP and HTTPS.
- Base cache equivalence for nil URLs and escapes in paths, queries or hosts. Normalization is
  limited to scheme and host case and empty HTTP(S) root paths.
- Property archives containing coding objects outside the property-list types, or nested
  property lists mixing dates, data and containers. The implementation archives property-list
  values. Equal-but-distinct custom property objects should also be compared to determine the
  exact effect of their equality implementations.
