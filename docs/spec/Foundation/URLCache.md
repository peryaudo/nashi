<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/URLCache

Spec memo for the class `URLCache` with its nested enumeration `StoragePolicy`, and the class
`CachedURLResponse` (PROMPT.md §7.6 step 2, ADR-0142). Every statement under "Documented
behavior" is an own-words summary of the cited page; nothing is quoted. What Apple's open-source
repositories say is under "What Apple's open source states" and is repeated as an Unspecified
item, since it describes another platform's implementation and not the simulator. The item's scope is the cache used directly, with no access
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
  The four compile goldens record successful signature checks on the simulator without
  creating a task or calling the methods [Ctask]. On the target, all four fail at the
  `URLSessionDataTask` type reference. The type has no declaration entry in
  `api-docs/Foundation.json`. The type is part of each overload's signature, so
  substituting `URLRequest` would check a different API. The four signature probes
  stay unchanged and are absent from `conformance/PASSING.txt`. Recheck them on
  the target after Foundation declares `URLSessionDataTask` and the overloads.
  The `Foundation/URLSession` item now declares `URLSessionDataTask` and the four overloads
  (`Sources/Foundation/URLSession/URLCacheDataTask.swift`). The URLSession memo gives
  their task semantics.
- No page documents an argument-less `URLCache()`, `isEqual`/`hash` overrides of either class, or
  the text of `description`; they have no `api-docs` entry (U21, U18, U22).

## What Nashi declares

The implementation is in `Sources/Foundation/URLCache/URLCache.swift`. The Objective-C class
names are `NSURLCache` and `NSCachedURLResponse`. Both classes use unchecked Sendable
conformance. The Swift storage policy preserves unnamed UInt values through RawRepresentable
(O1). The read-only response property retains the original response object (O17).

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

The numbered answers correspond to the questions above. Probe names refer to public goldens
in this area.

- O1: `storage_policy_raw_values` records 0, 1 and 2 and preserves unnamed value 3.
  `storage_policy_invalid_max` records a non-nil result for UInt.max.
- O2: `shared_identity` records 512,000 memory bytes, 10,000,000 disk bytes and stable
  get and set identity. `shared_restore_identity` also verifies restoration.
- O3: Initializers and setters preserve the tested memory capacities, including -1.
  The negative initializer goldens record 20 MiB for a disk input of -1.
  Both `disk_capacity_directory_sweep` and `disk_capacity_disk_path_sweep` record zero
  for zero, 20 MiB for positive sampled inputs up through 15,000, and the supplied
  capacity at 15,001 and larger sampled inputs. Both
  `disk_capacity_setter_from_zero` and `disk_capacity_setter_from_ten_mib` record
  that -1 and tested positive assignments through 5,242,879 preserve the previous
  capacity. Zero and the tested assignments from 5,242,880 upward take effect.
- O4: `init_directory_creation` and `init_relative_disk_path` observe no directory at
  initialization or after a store, contrary to D6 for that relative path.
  `init_default_directory_usable` records a hit.
- O5: `usage_fresh_and_stored` records zero initial usage, 1,000 memory bytes for 1,000
  bytes of data and zero disk usage both immediately and after a run-loop turn.
- O6: `stored_response_round_trip` preserves identity and all inspected fields.
- O7 and O8: The two `store_notAllowed_*` goldens record misses and unchanged usage.
  The two `store_allowedInMemoryOnly_*` goldens record hits and account for the data bytes,
  with zero disk usage and a miss in the second cache.
- O9: The `lookup_key_*` goldens distinguish scheme, port, path, query and fragment.
  Host case, method, header, policy and timeout changes preserve the hit.
- O10: The `store_*` goldens for plain, file, custom scheme, empty, POST, HTTP 200/404/500
  and no-store responses all record hits. D13 describes loading through a session.
- O11: `equal_memory_only`, `oversize_memory_only` and `oversize_with_disk` record misses
  and zero usage.
- O12: `remove_one` records that only the selected entry disappears, with memory usage
  changing from 400 to -312. `remove_memory_payload_sweep` records a debit equal to
  the selected payload size plus 512 bytes for payloads of 0, 1, 200 and 1,000 bytes.
  `remove_memory_metadata_variations` records the same 712-byte debit for a 200-byte
  payload across the tested URL length, headers and user info variations.
  `remove_missing` records no change.
- O13: `remove_all` and `remove_all_empty` record no hits and zero usage after clearing.
- O14: The `remove_since_*` goldens preserve both entries and their usage even for dates
  before storage and for the tested HTTP Date header. This differs from D10 for those entries.
  Nashi keeps direct stores in memory, so date-based removal leaves these entries in place
  and disk usage stays zero, as observed in O5 and the date-removal probes.
- O15: The `shrink_memory_*` goldens retain entries and usage after a reduction, including
  to zero, contrary to D12. The `shrink_disk_*` goldens start and finish with no hits or usage.
- O16: `directory_reopen` records misses in all caches, including the original disk-only cache.
  `directory_reopen_after_hit` records a writer hit, a hit in a second cache created before the
  store, and a hit in a cache reopened after the writer is released. All three use the same
  explicit directory in one process. In `directory_visibility_after_run_loop`, the reader
  retrieves the stored payload after a run-loop turn without a writer lookup. The discarded
  `directory_visibility_first_lookup` recorded immediate lookups and disk state together,
  and its three oracle runs disagreed. The refreshed `directory_visibility_immediate_payload`
  golden records false for both response presence and exact payload equality on the first
  reader lookup. Both caches share a fresh explicit directory and have 8,192 bytes of
  memory capacity and 10 MiB of disk capacity. The writer stores an 800-byte HTTP 200
  response, and the reader looks it up immediately, before any writer lookup, disk-state
  sampling, or run-loop turn. Nashi gives the writer its local entry immediately and
  makes an eligible entry visible to peers when the writer looks it up or when the
  storing thread's run loop processes its queued publication.
- O17: The `response_*` constructor goldens preserve response identity and data, distinguish
  nil from empty user info, and preserve the supplied policy and fields.
- O18: The three `equality_*` goldens record unequal objects and hashes for distinct
  instances, including those initialized with equal values.
- O19: The three `coding_*` goldens record secure-coding support and round-trip the inspected
  fields, including the distinction between nil and empty user info.
- O20: The three `copy_*` goldens record receiver identity.
- O22: `cache_description_prefix` and `response_description_prefix` record a matching prefix.

## Not probed

- Compare consecutive inserts whose total size exceeds capacity, replacement with a larger
  response and lookups before subsequent inserts to determine eviction. The implementation
  rejects inserts that exceed the remaining budget.
- Whether the response becomes visible after a delay without a run-loop turn or writer lookup
  remains open. The immediate miss and the later hits in O16 do not isolate elapsed time.
  ProbeKit's virtual clock advances only actions scheduled on it. It cannot advance time for
  the simulator's URLCache. Driving the run loop would introduce one of the events this
  comparison must exclude. R21 limits probe time advancement to those two mechanisms, so
  there is no bounded elapsed-time observation for this condition.
- Cross-process persistence remains open. The probe interface executes a recorder callback
  inside the iOS test app. Checking persistence requires the oracle runner to launch a second
  process with access to the first launch's cache directory and carry the result back.
- Test disk-only caches across capacities, payload sizes and wait intervals, checking storage
  and reopening.
- Inspect archive keys and decode a fixed simulator archive to determine cross-platform
  compatibility. O19 establishes local round trips for the tested types.
- U21: An argument-less initializer has no documented declaration.
- U23: The disk-path compile golden records success. Warning text requires compiler diagnostics.
- Data tasks, loading through a session, system purging and concurrent races are outside the item.
