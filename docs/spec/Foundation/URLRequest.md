<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/URLRequest

This is the spec memo for the area `Foundation/URLRequest` (PROMPT.md §7.6 step 2). It covers
the value type `URLRequest`, the classes `NSURLRequest` and `NSMutableURLRequest`, the three
enumerations nested in `NSURLRequest`, and the deprecated alias `MutableURLRequest`. Everything
below is a summary in our own words. The pages are cited by URL and not quoted. The pinned
oracle is iOS 26.2 (`oracle/ORACLE_ENV.json`).

## Sources

| Tag | Source |
|---|---|
| D-type | https://developer.apple.com/documentation/foundation/urlrequest |
| D-ns | https://developer.apple.com/documentation/foundation/nsurlrequest (including its sections "Reserved HTTP headers" and "Custom protocol properties") |
| D-mut | https://developer.apple.com/documentation/foundation/nsmutableurlrequest |
| D-member | The member pages under the three type pages, `https://developer.apple.com/documentation/foundation/<type>/<member>`. The exact URLs are the `url` fields of the area's entries in `api-docs/Foundation.json`, fetched 2026-12-13. |
| D-enum | https://developer.apple.com/documentation/foundation/nsurlrequest/cachepolicy-swift.enum , `…/nsurlrequest/networkservicetype-swift.enum` , `…/nsurlrequest/attribution-swift.enum` and their case pages |
| D-alias | https://developer.apple.com/documentation/foundation/mutableurlrequest |
| D-swift | The requirement pages of the Swift protocols the structure conforms to, under https://developer.apple.com/documentation/swift/ (`customstringconvertible/description`, `customdebugstringconvertible/debugdescription`, `customreflectable/custommirror`, `hashable/hash(into:)`, `equatable/==(_:_:)`), and https://developer.apple.com/documentation/foundation/referenceconvertible |
| D-objc | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/isequal(_:) , `…/nsobjectprotocol/hash` , https://developer.apple.com/documentation/foundation/nscopying/copy(with:) , https://developer.apple.com/documentation/foundation/nsmutablecopying/mutablecopy(with:) , https://developer.apple.com/documentation/foundation/nscoding/encode(with:) |
| OSS-overlay | Apple's Swift Foundation overlay at swift-5.4-RELEASE, https://github.com/swiftlang/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/URLRequest.swift . This is an old release of Apple's own structure. Every fact taken from it is marked OSS-overlay and stays open until a golden confirms it on iOS 26.2. |
| OSS-corelibs | https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/FoundationNetworking/NSURLRequest.swift , Apple's Linux implementation. It was read only to see which questions exist. No behavior below is taken from it, because it does not claim to match Darwin. |

### Oracle coverage

No oracle observation exists yet for this area. No golden is cited, so this memo states no oracle
answer (R70). Each "Unspecified: confirm with a probe" line names the inputs that settle it and the
answers a probe must tell apart. Where a golden and a page disagree, the golden decides
(PROMPT.md §3).

## Scope

- In scope:
  - `URLRequest`: the initializer, its 19 properties (18 declared on the target; `httpBodyStream` is not), the three header methods,
    `==`, `hash(into:)`, `description`, `debugDescription`, `customMirror`, the three type
    aliases and `ReferenceType`, and bridging to `NSURLRequest`.
  - `NSURLRequest`: `init(url:)`, `init(url:cachePolicy:timeoutInterval:)`, `init(coder:)`, the
    read-only properties, `value(forHTTPHeaderField:)`, `supportsSecureCoding`,
    `encode(with:)`, `isEqual(_:)`, `hash`, `copy(with:)` and `mutableCopy(with:)`.
  - `NSMutableURLRequest`: the settable properties, `setValue(_:forHTTPHeaderField:)` and
    `addValue(_:forHTTPHeaderField:)`.
  - `NSURLRequest.CachePolicy`, `.NetworkServiceType` and `.Attribution`, with their cases,
    `init(rawValue:)` and `rawValue`, plus `CachePolicy.reloadIgnoringCacheData`.
- `httpBodyStream`: all three types declare it with type `InputStream?`. It is recorded in
  `api-docs` but not declared on the target, because the target has no `InputStream` yet. The
  same holds for the stream members of `PropertyListSerialization`. See `docs/known-gaps.md`.
  Probes of this area must not use `httpBodyStream` until a stream area exists. The documentation
  states facts about it (B3) for that later area.
- `NSMutableURLRequest.bind(to:)` takes an `NEHotspotHelperCommand`, a NetworkExtension type. It
  is out of this area and is not recorded in `api-docs`.
- The `init(URL:)` and `init(URL:cachePolicy:timeoutInterval:)` pages under `NSURLRequest` list
  no Swift availability in this memo. They are the pre-Swift-3 spellings that Swift imports as
  renamed stubs. `api-docs` records them with null availability, as it does for the other `URL:`
  spellings, and the target does not declare them. Unspecified: confirm with a compile probe
  whether `NSURLRequest(URL: u)` builds on the simulator. If the build fails, check whether the
  diagnostic names `init(url:)` as the replacement.
- Sending a request (`URLSession`, `URLProtocol`) is outside this area. `Foundation/URLProtocol`
  depends on this one.
- Probes of this area use `URL(string:)` and `Data` only to build inputs and to compare outputs.

## Declarations (the target)

- `Sources/Foundation/URLRequest/include/Foundation/NSURLRequest.h` declares the two class heads
  in Objective-C. It also declares `httpMethod`, which the immutable class gives as `String?`
  (D-member `nsurlrequest/httpmethod`) and the mutable class as `String` (D-member
  `nsmutableurlrequest/httpmethod`). Swift accepts that narrowing only from an imported property.
  The head also declares `initWithCoder:`, which supplies the `init?(coder:)` that `NSCoding`
  requires, as `NSCoder.h` does for the collections.
- `NSURLRequest.m` holds the Objective-C members: `httpMethod`, `init(coder:)`, `isEqual(_:)`,
  `hash`, `copy(with:)` and `mutableCopy(with:)`. `NSURLRequestMembers.swift` holds the other
  class members and the enumerations. `URLRequest.swift` holds the structure. Every body is
  `nashiUnimplemented` / `NASHI_UNIMPLEMENTED`.
- D-member calls `init(url:cachePolicy:timeoutInterval:)` the designated initializer of
  `NSURLRequest`. The target declares it as a convenience initializer in an extension, because
  its parameter is a Swift `URL`. Unspecified: confirm with a compile probe whether a program's
  subclass of `NSURLRequest` can call `super.init(url:cachePolicy:timeoutInterval:)` from its own
  designated initializer. The simulator is expected to accept this. If it does, the implementer
  moves the initializer to where it can be designated.
- Enumeration raw values: the declarations list the cases in the order of the D-enum pages, and
  Swift numbers them implicitly from 0. **These numbers are not a claim.** The pages give no
  values. Q1 to Q3 settle them, and the implementer replaces the numbers from the goldens.

## Behavior the documentation states

Creating (D-type, D-member `urlrequest/init(url:cachepolicy:timeoutinterval:)`,
`nsurlrequest/init(url:)-7dmpd`, `nsurlrequest/init(url:cachepolicy:timeoutinterval:)-2giyj`)

- I1. `URLRequest(url:)` defaults the cache policy to `.useProtocolCachePolicy` and the timeout
  to 60.0 seconds. Both can be passed explicitly.
- I2. `NSURLRequest(url:)` uses the same two defaults. The three-argument initializer takes
  all three values.

Method (D-member `…/httpmethod` of all three types)

- M1. When nothing was set, the HTTP method is `"GET"`.

Headers (D-member `…/value(forhttpheaderfield:)`, `…/setvalue(_:forhttpheaderfield:)`,
`…/addvalue(_:forhttpheaderfield:)`, `…/allhttpheaderfields`)

- H1. Field names are matched without regard to case when a value is read, set or appended.
- H2. `setValue` replaces any existing value of the field.
- H3. `addValue` appends to an existing value of the field, separated by a comma. If the field
  is absent, it adds the field.
- H4. `value(forHTTPHeaderField:)` returns `nil` when the field is absent.
- H5. `allHTTPHeaderFields` is a dictionary of every field and is settable on the mutable types.
- H6. D-ns names seven reserved fields that the loading system manages: `Content-Length`,
  `Authorization`, `Connection`, `Host`, `Proxy-Authenticate`, `Proxy-Authorization` and
  `WWW-Authenticate`. The page warns against setting them. It concerns sending, and says nothing
  about whether the request object stores them (H12).

Body (D-member `…/httpbody`, `…/httpbodystream`)

- B1. `httpBody` is the message body as `Data`.
- B2. A body and a body stream exclude each other. Setting one clears the other
  (D-member `nsmutableurlrequest/httpbody`, `…/httpbodystream`).
- B3. Copying keeps a body stream. Archiving with `NSCoding` loses it. This is not testable on
  the target yet (Scope).

Cache, timeout and the other properties

- P1. `timeoutInterval` defaults to 60 seconds (D-member `urlrequest/timeoutinterval`).
- P2. `httpShouldHandleCookies` defaults to `true` (D-member `…/httpshouldhandlecookies`).
- P3. `allowsCellularAccess` defaults to `true` (D-member `nsmutableurlrequest/allowscellularaccess`).
- P4. `httpShouldUsePipelining` defaults to `false` (D-member
  `nsmutableurlrequest/httpshouldusepipelining`). It is deprecated from iOS 18.4.
- P5. `attribution` is `.developer` when not set (D-member `…/attribution`, D-enum).
- P6. `NetworkServiceType` names `.default` as the type for ordinary connections (D-enum). The
  page does not say it is the default value of the property (U5).
- P7. `assumesHTTP3Capable`, `requiresDNSSECValidation` and `allowsPersistentDNS` default to
  `false` (their D-member pages, in each of the three types).
- P8. `CachePolicy` names `.useProtocolCachePolicy` as the default (D-enum).
  `reloadIgnoringCacheData` is a static property replaced by `.reloadIgnoringLocalCacheData`.
  Whether the two values are equal is Q1b.
- P9. `NetworkServiceType.voip` is deprecated from iOS 13.0 in favor of `.voice` (D-enum case page).
- P10. `MutableURLRequest` is a deprecated alias of `NSMutableURLRequest` (D-alias).

Coding, copying and types

- C1. `NSURLRequest.supportsSecureCoding` is `true` (D-member `nsurlrequest/supportssecurecoding`).
- C2. Per D-type relationships, `URLRequest` conforms to `CustomDebugStringConvertible`,
  `CustomReflectable`, `CustomStringConvertible`, `Equatable`, `Hashable`,
  `ReferenceConvertible` and `Sendable`. Neither `Encodable` nor `Decodable` is listed.
- C3. `NSURLRequest` conforms to `NSCoding`, `NSSecureCoding`, `NSCopying`, `NSMutableCopying`,
  `CVarArg`, `Equatable` and `Hashable`. `NSMutableURLRequest` additionally lists `Sendable`.
- C4. A structure bridges to `NSURLRequest` and to its mutable subclass (D-ns, D-mut asides).

## Behavior the old overlay states (OSS-overlay, open on iOS 26.2)

- O1. The structure keeps a mutable reference and copies it on the first change when shared, so
  copies of a `URLRequest` are independent values.
- O2. Setting `httpMethod` to `nil` on the structure stores `"GET"`.
- O3. `description` is the URL's description, or the text `url: nil` when there is no URL.
  `debugDescription` equals `description`.
- O4. `customMirror` has the display style `struct` and these children, in order: `url`,
  `cachePolicy` (its raw value), `timeoutInterval`, `mainDocumentURL`, `networkServiceType`,
  `allowsCellularAccess`, `httpMethod`, `allHTTPHeaderFields`, `httpBody`, `httpBodyStream`,
  `httpShouldHandleCookies` and `httpShouldUsePipelining`.
- O5. `==` compares the two underlying objects with `isEqual(_:)`. `hash(into:)` combines the
  underlying object, so it uses that object's `hash`.
- O6. Bridging to Objective-C gives a copy of the reference. Bridging back gives a structure that
  holds a mutable copy of the object. A conditional bridge from `NSURLRequest` always succeeds.
- O7. An `NSURLRequest` placed in an `AnyHashable` is represented as a `URLRequest`.

## Unspecified: confirm with a probe

Each item names the inputs and the answers a golden must tell apart.

Defaults of a fresh request (`URLRequest(url: URL(string: "https://example.com/a")!)`, and the
same through `NSURLRequest(url:)` and `NSMutableURLRequest(url:)`)

- U1. `httpMethod`: `"GET"` or `nil` on each of the three types (M1 says `"GET"`, but the
  immutable class's property is optional).
- U2. `allHTTPHeaderFields`: `nil` or `[:]`. Also record the result after a header is set and then
  removed with `setValue(nil, …)` (U2b).
- U3. `httpBody`: `nil` (expected). Also record the result after assigning `Data()`: `nil`, or
  `Data` with count 0.
- U4. Record each of the Boolean properties (`allowsExpensiveNetworkAccess`,
  `allowsConstrainedNetworkAccess`, `allowsUltraConstrainedNetworkAccess`, and the four of P2,
  P3, P4 and P7) as `true` or `false`. Record `cookiePartitionIdentifier` as `nil` or a string,
  and `mainDocumentURL` as `nil` or the URL.
- U5. `networkServiceType`: record its `rawValue` and whether it equals `.default` (P6).

Header case rules

- U6. After `setValue("a", forHTTPHeaderField: "content-type")` and then
  `setValue("b", forHTTPHeaderField: "Content-Type")`, record the keys of `allHTTPHeaderFields`:
  the first spelling, the last spelling, or both keys.
- U7. Run the same pair with `addValue`, and record the value and the key spelling. The value is
  `"a,b"`, `"a, b"`, or another text.
- U8. Assign `allHTTPHeaderFields = ["X-A": "1", "x-a": "2"]` and record the resulting dictionary
  and `value(forHTTPHeaderField: "X-A")`. Swift dictionary order is unstable, so use two
  single-key assignments where order matters.
- U9. Record `value(forHTTPHeaderField:)` with names that match only in case. Use ASCII and
  non-ASCII names, such as `"ÄBC"` against `"äbc"`, to tell ASCII-only folding from Unicode
  folding.
- U10. Record whether these are stored and how they read back: an empty field name, an empty
  value, a value with a leading or trailing space, a value that contains CR or LF, and a name
  that contains `:` or a space.
- U11. Record what `addValue` does after `setValue("", …)`: the value is `","`, `"x"` or `",x"`.
- U12. Record whether reserved fields (H6) such as `Content-Length` and `Host` are stored and
  read back unchanged on the request object.
- U13. Record whether `setValue(nil, forHTTPHeaderField:)` on an absent field changes
  `allHTTPHeaderFields` from `nil` to `[:]`.

Method

- U14. Record how `httpMethod` reads back after it is set to `"post"`, `""`, `"PATCH "` and a
  non-ASCII token: preserved, upper-cased, or replaced by `"GET"`. Record `URLRequest.httpMethod
  = nil` (O2) as `"GET"` or `nil`.

URL and timeout

- U15. Record whether `url` keeps a relative URL as given, with `baseURL` and `relativeString`
  unchanged, or makes it absolute. Record whether assigning `nil` gives `nil`.
- U16. Record what `timeoutInterval` reads back after it is set to `0`, `-1`, `.infinity`, `.nan`
  and `1e-9`: stored as is, clamped, or replaced by 60.

Enumerations (R68: these finite domains are recorded whole, one datum per case)

- Q1. Record the `rawValue` of every `CachePolicy` case, and `init(rawValue:)` for 0…8 and
  `UInt.max`. Q1b: record `CachePolicy.reloadIgnoringCacheData == .reloadIgnoringLocalCacheData`
  and its `rawValue`.
- Q2. Record the `rawValue` of every `NetworkServiceType` case, including `.voip`, and
  `init(rawValue:)` for 0…12 and `UInt.max`.
- Q3. Record the `rawValue` of both `Attribution` cases, and `init(rawValue:)` for 0…3.
- Q4. Record whether assigning a policy created by `init(rawValue:)` round-trips through
  `cachePolicy` on each type.

Equality and hashing

- U17. Record whether two requests built by the same steps are equal (`==` and `isEqual`) and
  whether their hashes are equal. Use one probe for each property that differs alone, for every
  property in scope, so the golden shows which properties equality reads.
- U18. Record whether requests that differ only in the case of a header name are equal, and
  whether requests that differ only in the order headers were added are equal.
- U19. Record `NSURLRequest(url: u).isEqual(NSMutableURLRequest(url: u))` in both directions, and
  `==` after bridging both to `URLRequest`.
- U20. Record whether `hash` of the object stays the same after a property that equality reads is
  changed on an `NSMutableURLRequest`. Record values only; do not print hash numbers (the seed is
  random).

Bridging and copying

- U21. Record the class of `URLRequest(...) as NSURLRequest`. Use `is NSMutableURLRequest` and
  `NSStringFromClass(type(of:))`, and mask names that are not public.
- U22. Record whether changing the structure after bridging changes the bridged object, and the
  reverse with an `NSMutableURLRequest` bridged to `URLRequest` (O1 and O6).
- U23. Record whether `copy()` of an `NSMutableURLRequest` returns an object that is
  `NSMutableURLRequest`. Record whether `copy()` of an `NSURLRequest` returns the same object
  (`===`). Record the class of `mutableCopy()`.
- U24. Record O7 as `AnyHashable(nsRequest).base is URLRequest`.

Description and mirror

- U25. Record `URLRequest.description` and `debugDescription` with a URL, and the structure with
  no URL (after `url = nil`), to confirm O3.
- U26. Record `NSURLRequest.description` with its address masked. The form is unspecified. One
  probe must give the text around the URL.
- U27. Record the labels and the order of `customMirror.children`, and `displayStyle`, to confirm
  O4 on iOS 26.2.

Coding

- U28. Archive an `NSURLRequest` with `NSKeyedArchiver` (secure coding on) and unarchive it with
  `unarchivedObject(ofClass:from:)`. Record the result as a whole: whether it `isEqual` the
  original, and each property read back. Use one probe for each property set to a non-default
  value: headers, body, method, timeout, cache policy, service type, Booleans and main document
  URL.
- U29. Record the class of the decoded object when an `NSMutableURLRequest` is archived.
- U30. Record what `unarchivedObject(ofClass: NSURLRequest.self, from:)` gives for an archive
  whose root is a string: `nil` with an error and its code, or a thrown error. If the process
  ends, record only that it ended, under the bounding probes (R66).

Subclassing

- U31. Record whether a program's subclass of `NSMutableURLRequest` that adds no members keeps
  its class after `copy()` and `mutableCopy()`. A compile probe of the subclass also settles the
  designated-initializer question under "Declarations".

## Not probed

No item has a golden yet. The probe author writes at least one probe for each U and Q item, plus
the compile probes for every `api-docs` entry of the area, except `httpBodyStream`, the
`URL:` spellings and `bind(to:)` (Scope).
