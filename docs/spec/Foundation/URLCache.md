<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/URLCache

Spec memo for the class `URLCache` with its nested enumeration `StoragePolicy`, and the class
`CachedURLResponse` (PROMPT.md §7.6 step 2, ADR-0142). Every statement under "Documented
behavior" is an own-words summary of the cited page; nothing is quoted. What Apple's open-source
repositories say is under "What Apple's open source states" and is repeated as an Unspecified
item, since it describes another platform's implementation and not the simulator. No golden exists
yet for this area: there are no "Oracle answers", and every point a probe must settle is listed
under "Unspecified" and "Not probed". The item's scope is the cache used directly, with no access
to a network: no `URLSession` and no data task.

## Sources

Fetched 2026-12-14 from developer.apple.com, one page at a time, at most one per second, as the
page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Foundation.json` under `url`. `C` = `https://developer.apple.com/documentation/foundation/urlcache`,
`R` = `https://developer.apple.com/documentation/foundation/cachedurlresponse`.

| Tag | Page |
|---|---|
| [C] | C (overview, the notes on thread safety and subclassing, topics, inheritance, conformances) |
| [Cshared] | C/shared |
| [Cdir] | C/init(memorycapacity:diskcapacity:directory:) |
| [Cpath] | C/init(memorycapacity:diskcapacity:diskpath:) |
| [Cget] | C/cachedresponse(for:) |
| [Cstore] | C/storecachedresponse(_:for:)-7p7bl |
| [Ctask] | C/storecachedresponse(_:for:)-8uq91, C/getcachedresponse(for:completionhandler:), C/removecachedresponse(for:)-1zwp6 (read to scope them out) |
| [Crm] | C/removecachedresponse(for:)-1dh89 |
| [Csince] | C/removecachedresponses(since:) |
| [Call] | C/removeallcachedresponses() |
| [Cdisk] | C/diskcapacity, C/currentdiskusage |
| [Cmem] | C/memorycapacity, C/currentmemoryusage |
| [P] | C/storagepolicy, its three case pages C/storagepolicy/allowed, …/allowedinmemoryonly, …/notallowed, and C/storagepolicy/init(rawvalue:) |
| [R] | R (overview, topics, inheritance, conformances) |
| [Rinit] | R/init(response:data:) |
| [Rinit4] | R/init(response:data:userinfo:storagepolicy:) |
| [Rcoder] | R/init(coder:) (declaration only, no text) |
| [Rprop] | R/data, R/response, R/storagepolicy, R/userinfo |
| [Art] | https://developer.apple.com/documentation/foundation/accessing-cached-data |
| [Std] | https://developer.apple.com/documentation/foundation/nscopying/copy(with:), https://developer.apple.com/documentation/foundation/nscoding/encode(with:), https://developer.apple.com/documentation/foundation/nssecurecoding/supportssecurecoding, https://developer.apple.com/documentation/swift/rawrepresentable/rawvalue |

Apple's official open-source repositories (PROMPT.md §2.1.4), read 2026-12-14:

| Tag | Source |
|---|---|
| [CLC] | https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationNetworking/URLCache.swift (the toolchain's `URLCache`, `CachedURLResponse` and `StoragePolicy`) |

[CLC] is the Foundation of the other platforms, not the simulator's, and it lacks the initializer
with a directory. It is not a contract.

## Scope

57 entries of `api-docs/Foundation.json` carry `"area": "Foundation/URLCache"` and were added by
this memo; two more, `URLCache` and `CachedURLResponse`, were in `Foundation/TypeIndex` and moved
here (ADR-0142). They keep their TypeIndex compile probes and now have `membersTranscribed: true`.

- `URLCache` (8 conformances [C]: `CVarArg`, `CustomDebugStringConvertible`,
  `CustomStringConvertible`, `Equatable`, `Hashable`, `NSObjectProtocol`, `Sendable`,
  `SendableMetatype`; [C] lists neither `NSCoding` nor `NSCopying`). Members: the class property
  `shared` (get and set); the two initializers; `cachedResponse(for:)`, the two
  `storeCachedResponse(_:for:)`, the two `removeCachedResponse(for:)`,
  `getCachedResponse(for:completionHandler:)` with its `async` spelling `cachedResponse(for:)`
  taking a data task, `removeCachedResponses(since:)`, `removeAllCachedResponses()`; the four
  properties `memoryCapacity`, `diskCapacity` (get and set), `currentMemoryUsage`,
  `currentDiskUsage` (get only).
- `URLCache.StoragePolicy`: the enumeration, 6 conformances [P] (`BitwiseCopyable`, `Equatable`,
  `Hashable`, `RawRepresentable`, `Sendable`, `SendableMetatype`), the cases `allowed`,
  `allowedInMemoryOnly`, `notAllowed`, `init?(rawValue: UInt)` and the requirement `rawValue`.
- `CachedURLResponse` (11 conformances [R]: the 8 of `URLCache` plus `NSCoding`, `NSCopying`,
  `NSSecureCoding`). Members: the two initializers [Rinit] [Rinit4], `init?(coder:)` [Rcoder], the
  four read-only properties `response` (marked `@NSCopying`), `data`, `userInfo`, `storagePolicy`,
  and the requirements `copy(with:)`, `encode(with:)`, `supportsSecureCoding`, recorded with
  `requirementOf`.

Availability: everything from iOS 2.0, except the directory initializer (iOS 13.0),
`removeCachedResponses(since:)` and the three data-task members (iOS 8.0). The page data gives
`init(memoryCapacity:diskCapacity:diskPath:)` as deprecated from 27.3 on every platform (later than
the oracle's iOS 26.2); its entry has `deprecated: true` and `deprecatedAt` 27.3, as earlier areas
did for that version.

Left out, with the reason:

- The data-task members (`storeCachedResponse(_:for:)` and `removeCachedResponse(for:)` taking a
  `URLSessionDataTask`, `getCachedResponse(for:completionHandler:)`, and the `async`
  `cachedResponse(for:)`) are in `api-docs` but not declared: the target has no
  `URLSessionDataTask`, and the item excludes the network (`docs/known-gaps.md`).
- No page documents an argument-less `URLCache()`, `isEqual`/`hash` overrides of either class, or
  the text of `description`; they have no `api-docs` entry (U21, U18, U22).

## What Nashi declares

`Sources/Foundation/URLCache/URLCache.swift`: `URLCache` (Objective-C name `NSURLCache`,
`@unchecked Sendable`), its `StoragePolicy` (`@objc` enumeration of `UInt`, cases in page order),
and `CachedURLResponse` (Objective-C name `NSCachedURLResponse`, `NSSecureCoding`, `NSCopying`,
`@unchecked Sendable`). Every body is `nashiUnimplemented("<Type.member>")`. The `@NSCopying`
attribute of `response` cannot be spelled on a computed property; the declaration is a read-only
`open var`. The enumeration's raw values in the declaration are the implicit ones and are not a
claim (U1); the implementer sets them from the golden.

## Documented behavior

### URLCache

- D1 [C]: the cache maps URL requests to `CachedURLResponse` objects; it combines a memory part and
  a disk part whose sizes can be set, and the place of the disk data can be chosen. In iOS the
  system may purge the disk part when space runs low, only while the app is not running.
- D2 [C]: from iOS 8 the instance methods may be called from several threads; a read and a write of
  the same request race with each other. Subclasses must stay thread safe.
- D3 [C]: a subclass should override the data-task forms, which the system prefers, besides or
  instead of the request forms. [Cget], [Cstore] and [Crm] repeat this per method.
- D4 [Cshared]: `shared` is the cache the app gets by default; an app may assign its own cache to
  it, and should do so before the first read.
- D5 [Cdir]: the directory initializer takes the two capacities in bytes and a directory URL where
  the disk part lives; with `nil` a default directory is used. The default argument of `directory`
  is `nil`.
- D6 [Cpath]: the older initializer takes the capacities and a path; in iOS the path names a
  subdirectory of the app's default cache directory, made if missing (in macOS it is the location
  itself).
- D7 [Cget]: `cachedResponse(for:)` gives the response stored for the request, or `nil` when none
  is stored.
- D8 [Cstore]: `storeCachedResponse(_:for:)` stores the cached response under the request.
- D9 [Crm]: `removeCachedResponse(for:)` removes the response stored for the request; when there is
  none nothing happens.
- D10 [Csince]: `removeCachedResponses(since:)` removes the responses dated later than the given
  date; those dated earlier remain. The page does not say which date of a response counts (U14).
- D11 [Call]: `removeAllCachedResponses()` empties the cache.
- D12 [Cmem] [Cdisk]: `memoryCapacity` and `diskCapacity` are capacities in bytes; setting one makes
  that part truncate its contents to the new size when needed. `currentMemoryUsage` and
  `currentDiskUsage` are the current sizes in bytes.
- D13 [Art]: the loading system caches only HTTP and HTTPS responses (said of loading through a
  session; whether direct storage of another scheme is kept is U10). The article names the four
  size properties as the way to inspect the cache and the three removal methods as the way to clear
  it, and `storeCachedResponse(_:for:)` as the way to write it from code.

### StoragePolicy

- D14 [P]: `allowed` permits storage without restriction (before iOS 5 it was treated as memory
  only); `allowedInMemoryOnly` permits storage in memory only; `notAllowed` forbids storage in
  memory and on disk. The raw type is `UInt`; no page gives the raw values.

### CachedURLResponse

- D15 [R]: a cached response pairs the response metadata (a `URLResponse`) with the content data,
  carries a storage policy and an optional user-info dictionary for the app.
- D16 [Rinit]: `init(response:data:)` sets the policy to `allowed` and the user info to `nil`.
- D17 [Rinit4]: `init(response:data:userInfo:storagePolicy:)` sets all four; `userInfo` may be
  `nil` and defaults to `nil` in Swift.
- D18 [Rprop]: the four properties return the stored values; `userInfo` is `nil` when there is no
  dictionary. `response` is declared `@NSCopying` (whether the object read back is the one passed
  in is U17).

## What Apple's open source states

[CLC], for the other platforms; each point is repeated as an Unspecified item.

- S1: the raw values of `StoragePolicy` follow declaration order, 0, 1, 2 (U1).
- S2: the lazily made shared cache has 4 MiB memory and 20 MiB disk capacity (U2).
- S3: an entry is keyed by the lowercased host, the port and the path of the request URL; the
  scheme, query, fragment, method and headers do not enter the key, and a URL without a host is
  never stored (U9).
- S4: `notAllowed` is not stored; `allowedInMemoryOnly` is stored only in memory; an entry is
  stored in a part only if its cost is below that part's capacity; the memory part evicts the
  oldest entries first (U5, U7, U8, U15).
- S5: the cost of an entry is the size of its archived form when written to disk, else the data
  length plus 500 per user-info entry (U5).
- S6: each entry is dated when it is stored; `removeCachedResponses(since:)` removes entries dated
  after the argument (U14).
- S7: the cached response keeps a copy of the response and compares equal to another with an equal
  response, data and policy, ignoring the user info; `copy(with:)` returns the receiver
  (U17, U18, U20). Its `CachedURLResponse` is not `NSSecureCoding` there, unlike [R].

## Unspecified: confirm with a probe

Each item names the observation that tells the open answers apart.

- U1: the raw values of `allowed`, `allowedInMemoryOnly`, `notAllowed` (print `rawValue` of each,
  and `init(rawValue:)` of 0 to 3: which give a case and which `nil`). The domain is three cases;
  record it whole.
- U2: `shared`: two reads are identical (`===`); its `memoryCapacity` and `diskCapacity` as read at
  probe start; after assigning a new cache, a read returns that very object.
- U3: the capacities read back after each initializer equal the arguments, for 0, a small value
  (e.g. 1 024), a large value (e.g. 10 MiB) and a negative value (-1); and after setting each
  property to those values.
- U4: the directory initializer with a URL below a temporary directory the probe makes: whether the
  directory exists right after initialization (`FileManager.fileExists`), and after a store; with
  `nil`, whether the initializer returns a usable cache. The diskPath initializer with a relative
  name: whether that subdirectory appears under the app's Caches directory.
- U5: `currentMemoryUsage` and `currentDiskUsage` of a fresh cache with its own directory (0 or
  not); after storing one `allowed` response with data of 1 000 bytes: whether each grew, and by
  what amount (equal to the data length, larger, or 0); whether the disk value is updated before
  the store returns or only later (read once at once and once after a short `RunLoop` turn).
- U6: after a store, `cachedResponse(for:)` with an equal request returns a response that is or is
  not identical (`===`) to the stored object, whose `data`, `response.url`, `response.mimeType`,
  `storagePolicy` and `userInfo` equal the stored ones.
- U7: storing with `notAllowed`: the lookup gives `nil` and the usages do not change.
- U8: storing with `allowedInMemoryOnly`: the lookup gives the response; `currentDiskUsage` does not
  grow; a second cache over the same directory does not see it.
- U9: which request differences make a lookup miss: another query, fragment, scheme (http vs
  https), host case, port, method (`POST`), an added header field, a different cache policy or
  timeout of the request. One probe per difference, printing hit or miss.
- U10: what is kept: a response of a `file:` or custom scheme URL; a plain `URLResponse` versus an
  `HTTPURLResponse` with status 200, 404 and 500; an `HTTPURLResponse` whose header has
  `Cache-Control: no-store`; a request of method `POST`; empty data.
- U11: an entry whose data is at least the memory capacity (memory 1 024, data 2 048, disk 0):
  stored or not; with the disk capacity large instead, whether it is then found.
- U12: `removeCachedResponse(for:)` makes the lookup `nil` and lowers the usages; for a request
  never stored it changes nothing.
- U13: `removeAllCachedResponses()`: lookups give `nil`; the two usages afterwards (0 or not).
- U14: `removeCachedResponses(since:)` with a date before the store removes the entry, with a date
  after it (e.g. now + 3 600 s) keeps it, with `Date.distantPast` removes everything; which date
  counts (the store time, or a `Date` header of an `HTTPURLResponse`).
- U15: lowering `memoryCapacity` (or `diskCapacity`) below the usage: whether entries go, which
  ones (oldest stored first or another order), and the usage afterwards.
- U16: two caches made over the same directory: whether an `allowed` entry stored in one is found
  by the other, at once and after the first is released.
- U17: `response` of a cached response is or is not identical (`===`) to the object passed in;
  `data` equals the passed data; `userInfo` round-trips the keys and values (`String` and `Int`);
  the defaults of `init(response:data:)` (policy `allowed`, `userInfo` `nil`); the default
  `userInfo` of the four-argument initializer when omitted.
- U18: `==` and `hashValue` equality of two cached responses built from the same response, data and
  policy; with the same values but a different `userInfo`; with a different policy.
- U19: `CachedURLResponse.supportsSecureCoding`; whether a keyed archive with secure coding round
  trips, and which properties survive it.
- U20: `copy()` returns the receiver (`===`) or a new object.
- U21: whether `URLCache()` compiles and, if so, its capacities.
- U22: the `description` of a cached response and of a cache (only whether it starts with the class
  name; the address part varies).
- U23: whether the oracle compiler warns on `init(memoryCapacity:diskCapacity:diskPath:)` in iOS
  26.2 (its deprecation version is 27.3).

## Oracle answers

None yet: the oracle has not run for this area.

## Not probed

Everything in U1 to U23. Out of scope for the item: the data-task members, loading through a
session and the cache policies of requests, purging by the system, and the concurrent race D2
names. A probe of this area must make its own cache over a directory below a temporary directory
it creates, and remove it at the end, so that `shared` and earlier runs do not leak into its
answers; probes that read `shared` record only identity and the values read at start.

## Probe coverage before the oracle run

The public suite links compile probes for the documented request-based API, cached-response
members, storage policy and conformances. The two type entries retain their TypeIndex compile
probes. The data-task overloads remain outside this area's direct-cache tests.

The behavioral probes cover U1–U20 and U22. They record capacities and usage, separate the request
key differences, and exercise policy filtering, removal, capacity reductions, and reopening the
same cache directory. Cached-response probes inspect constructor defaults, equality, copying, and
secure coding. The holdout samples the same public behaviors with other inputs in
`conformance/holdout/`.

For U21, no official page documents a zero-argument initializer for this class. The probes use
the documented capacity initializers, including the directory initializer with its default
argument. For U23, the disk-path signature has a compile probe. A compile golden records build
success and cannot settle whether the compiler issued a warning.
