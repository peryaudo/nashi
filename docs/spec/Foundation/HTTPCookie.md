<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/HTTPCookie

Spec memo for the class `HTTPCookie` (creation from a property dictionary, the properties of a
cookie, parsing response headers and building request headers), the structs
`HTTPCookiePropertyKey` and `HTTPCookieStringPolicy`, the enum `HTTPCookie.AcceptPolicy`, and the
class `HTTPCookieStorage` (`shared`, `setCookie(_:)`, `deleteCookie(_:)`, `cookies`, `cookies(for:)`,
`setCookies(_:for:mainDocumentURL:)`, `sortedCookies(using:)`, `removeCookies(since:)`, the accept
policy) with its two change notifications (BACKLOG.md `## M4`, ADR-0142). Every statement under
"Documented behavior" is an own-words summary of the cited page; nothing is quoted. "Questions
posed to the oracle" lists what the pages leave open, each item with the inputs that tell the
possible answers apart.

The storage is process state that outlives one probe on the oracle: the `shared` storage is
persistent and may hold cookies left by an earlier run. Every probe that writes to the storage
therefore removes each cookie it set and restores the accept policy it changed before it returns,
and never asserts on the whole content of `cookies` except relative to what it read at its start
(see "Means of observation").

## Sources

Fetched 2026-12-13, one page at a time, more than one second apart, as the page data the
documentation site renders (`https://developer.apple.com/tutorials/data/documentation/<path>.json`
for the page `https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Foundation.json` under `url`. The Objective-C names in the declarations come from the
Objective-C variant those pages carry.

| Tag | Source |
|---|---|
| [Cookie] | https://developer.apple.com/documentation/foundation/httpcookie (overview, topics, inheritance, conformances) |
| [Init] | https://developer.apple.com/documentation/foundation/httpcookie/init(properties:) |
| [Parse] | https://developer.apple.com/documentation/foundation/httpcookie/cookies(withresponseheaderfields:for:) |
| [Req] | https://developer.apple.com/documentation/foundation/httpcookie/requestheaderfields(with:) |
| [Props] | https://developer.apple.com/documentation/foundation/httpcookie/properties |
| [Dom] | https://developer.apple.com/documentation/foundation/httpcookie/domain |
| [Path] | https://developer.apple.com/documentation/foundation/httpcookie/path |
| [Ports] | https://developer.apple.com/documentation/foundation/httpcookie/portlist |
| [Ver] | https://developer.apple.com/documentation/foundation/httpcookie/version |
| [Exp] | https://developer.apple.com/documentation/foundation/httpcookie/expiresdate |
| [Sess] | https://developer.apple.com/documentation/foundation/httpcookie/issessiononly |
| [Sec] | https://developer.apple.com/documentation/foundation/httpcookie/issecure |
| [HO] | https://developer.apple.com/documentation/foundation/httpcookie/ishttponly |
| [SS] | https://developer.apple.com/documentation/foundation/httpcookie/samesitepolicy |
| [Cmt] | https://developer.apple.com/documentation/foundation/httpcookie/comment and .../commenturl |
| [NV] | https://developer.apple.com/documentation/foundation/httpcookie/name and .../value |
| [Keys] | https://developer.apple.com/documentation/foundation/httpcookiepropertykey and the pages of its 15 constants and two initializers |
| [SP] | https://developer.apple.com/documentation/foundation/httpcookiestringpolicy and its pages `init(rawvalue:)`, `samesitestrict`, `samesitelax` |
| [AP] | https://developer.apple.com/documentation/foundation/httpcookie/acceptpolicy and its pages `always`, `never`, `onlyfrommaindocumentdomain`, `init(rawvalue:)` |
| [Store] | https://developer.apple.com/documentation/foundation/httpcookiestorage (overview, sharing, subclassing notes, topics) |
| [Shared] | https://developer.apple.com/documentation/foundation/httpcookiestorage/shared |
| [Pol] | https://developer.apple.com/documentation/foundation/httpcookiestorage/cookieacceptpolicy |
| [Set1] | https://developer.apple.com/documentation/foundation/httpcookiestorage/setcookie(_:) (see below) |
| [Del] | https://developer.apple.com/documentation/foundation/httpcookiestorage/deletecookie(_:) |
| [SetN] | https://developer.apple.com/documentation/foundation/httpcookiestorage/setcookies(_:for:maindocumenturl:) |
| [All] | https://developer.apple.com/documentation/foundation/httpcookiestorage/cookies |
| [For] | https://developer.apple.com/documentation/foundation/httpcookiestorage/cookies(for:) |
| [Sort] | https://developer.apple.com/documentation/foundation/httpcookiestorage/sortedcookies(using:) |
| [Since] | https://developer.apple.com/documentation/foundation/httpcookiestorage/removecookies(since:) |
| [NChg] | https://developer.apple.com/documentation/foundation/nsnotification/name-swift.struct/nshttpcookiemanagercookieschanged |
| [NPol] | https://developer.apple.com/documentation/foundation/nsnotification/name-swift.struct/nshttpcookiemanageracceptpolicychanged |

The page data of [Set1] was refused by the server (HTTP 403) on three attempts; what this memo says
of `setCookie(_:)` comes from its entry in the topic list of [Store] (declaration and one-line
summary). Its page should be read when the site serves it.

The Swift toolchain's corelibs Foundation (swiftlang/swift-corelibs-foundation) has a Linux
`HTTPCookie`; it is not the iOS implementation, and nothing in this memo rests on it.

## Scope

### The declarations

90 entries of `api-docs/Foundation.json` carry `"area": "Foundation/HTTPCookie"` besides the two
classes, which move here from `Foundation/TypeIndex` (ADR-0131 Decision 1, ADR-0142): 17 members of
`HTTPCookie` and its eight conformances [Cookie]; the enum `HTTPCookie.AcceptPolicy` with its three
cases, `init(rawValue:)`, `rawValue` and six conformances [AP]; `HTTPCookieStringPolicy` with
`init(rawValue:)`, `rawValue`, two constants and five conformances [SP]; `HTTPCookiePropertyKey`
with its two initializers, `rawValue`, 15 constants and five conformances [Keys]; nine members of
`HTTPCookieStorage` and its eight conformances [Store]; and the two notification names.

### What Nashi declares

The Swift initializer accepts typed property keys. The Objective-C selector uses a
string-keyed dictionary and converts the keys before calling the Swift initializer.
`sortedCookies(using:)` applies descriptors in order through `NSSortDescriptor.compare(_:to:)`.
`s_sorted` exercises the key-and-direction form.

### Not in this area

- `HTTPCookieStorage.sharedCookieStorage(forGroupContainerIdentifier:)`: needs an app group
  entitlement the probe app does not have; not named by the goal.
- `storeCookies(_:for:)`, `getCookiesFor(_:completionHandler:)` and its `async` form
  `cookies(for:)` taking a task: their parameter is `URLSessionTask`, which belongs to the queued
  area `Foundation/URLSession`.
- `HTTPCookieStorage.CookiesChangedMessage` (iOS 26.0): conforms to
  `NotificationCenter.AsyncMessage`, which Nashi does not declare; it belongs with a later
  NotificationCenter messages item.

## Documented behavior

### HTTPCookie

- A cookie is immutable and is made from a dictionary of attributes. Two formats are supported:
  version 0 (the original Netscape form, the common case) and version 1 (RFC 6265) [Cookie][Ver].
- The class inherits from `NSObject` and conforms to `CVarArg`, `CustomDebugStringConvertible`,
  `CustomStringConvertible`, `Equatable`, `Hashable`, `NSObjectProtocol`, `Sendable` and
  `SendableMetatype` [Cookie]. The pages say nothing of what equality compares (U-E1).
- `init(properties:)` is failable: it gives `nil` when the properties are invalid. A cookie needs at
  least the path, name and value keys, and either the origin URL key or the domain key [Init].
- `properties` gives back a dictionary from which `init(properties:)` makes an equivalent cookie
  [Props]; the page does not list which keys it holds or the types of their values (U-P1).
- `domain`: without a leading dot the cookie goes only to that exact host; with one it also goes to
  other hosts of the domain, under restrictions RFC 6265 states [Dom].
- `path`: the cookie goes with requests for that path and every path it prefixes; `"/"` covers the
  whole domain [Path].
- `portList` is `nil` when the cookie has no port list, and then the cookie goes to any port;
  otherwise it holds the allowed ports as `NSNumber` integers [Ports].
- `expiresDate` is `nil` when there is no specific expiry, as for session cookies [Exp].
- `isSessionOnly` is true when the cookie is dropped at the end of the session whatever its expiry
  [Sess]. `isSecure` is true when the cookie may only travel over secure channels [Sec].
  `isHTTPOnly` is true when the cookie may only be sent in HTTP headers [HO].
- `sameSitePolicy` (iOS 13) is an `HTTPCookieStringPolicy` or `nil`; `nil` means cross-site
  requests carry the cookie [SS].
- `comment` and `commentURL` are `nil` when the cookie has none [Cmt].
- `cookies(withResponseHeaderFields:for:)` makes cookies from a response's header fields, ignoring
  fields that do not concern cookies. A cookie whose header names no domain gets the domain from the
  URL; one whose header names no path gets `"/"` [Parse].
- `requestHeaderFields(with:)` turns cookies into a header-field dictionary to put on a request
  [Req]; the page does not give the field name or the format (U-Q1).

### HTTPCookiePropertyKey

A `RawRepresentable` string struct; `init(_:)` is the same as `init(rawValue:)` and either makes a
key that has no predefined constant [Keys]. What each constant's value may be [Keys]:

| Key | Value per the pages |
|---|---|
| `name`, `value` | string; required |
| `path` | string; required |
| `domain` | string; when absent it is derived from `originURL`, and one of the two must be given |
| `originURL` | URL or string: the URL that set the cookie |
| `version` | `"0"` or `"1"`; default `"0"` |
| `expires` | date or string; used only by version 0; optional |
| `maximumAge` | string holding an integer number of seconds; version 1 and later; default `"0"` |
| `discard` | `"TRUE"` or `"FALSE"`; default `"FALSE"`, except that a version 1 cookie without `maximumAge` is taken as `"TRUE"` |
| `secure` | string; any value at all marks the cookie secure |
| `comment` | string; version 1 and later |
| `commentURL` | URL or string; version 1 and later |
| `port` | string of comma-separated integers; version 1 and later; default `""` |
| `sameSitePolicy` (iOS 13) | string naming the same-site policy |
| `setByJavaScript` (iOS 18.2) | string marking a cookie set by JavaScript |

No constant names the HTTP-only attribute, although `isHTTPOnly` exists (U-C6).

### HTTPCookieStringPolicy and HTTPCookie.AcceptPolicy

- `HTTPCookieStringPolicy` is a `RawRepresentable` string struct with `sameSiteStrict` (no
  cross-site request carries the cookie) and `sameSiteLax` (top-level navigations carry it). The
  URL loading system ignores raw values other than the two predefined ones, which the page names as
  `strict` and `lax` [SP]; whether those are the exact raw strings is asked in U-K2.
- `HTTPCookie.AcceptPolicy` has `always` (the default), `never` and `onlyFromMainDocumentDomain`,
  with a failable `init?(rawValue: UInt)` [AP]. The integer of each case is not documented (U-K3).

### HTTPCookieStorage

- `shared` is the shared storage [Shared]. On iOS each app has its own persistent store; session
  cookies (`isSessionOnly`) stay in the process [Store].
- `cookieAcceptPolicy` defaults to `always` [Pol]. Where a storage is shared between processes a
  change affects them all [Store][Pol].
- `setCookie(_:)` stores one cookie when the accept policy allows it [Set1].
- `setCookies(_:for:mainDocumentURL:)` adds cookies when the policy allows; each replaces a stored
  cookie with the same name, domain and path. With `never` they are ignored. `mainDocumentURL`
  (which may be `nil`) decides acceptance under `onlyFromMainDocumentDomain` [SetN].
- `deleteCookie(_:)` removes the given cookie [Del].
- `cookies` is every stored cookie; to sort them, `sortedCookies(using:)` is the recommended way
  [All]. `sortedCookies(using:)` (iOS 5) gives all cookies ordered by the sort descriptors [Sort].
- `cookies(for:)` gives the stored cookies that would be sent to the URL [For].
- `removeCookies(since:)` (iOS 8) removes the cookies stored after the date [Since].
- The class may be subclassed; the task-based methods are the ones the system prefers [Store].
- `NSHTTPCookieManagerCookiesChanged` is posted when the stored cookies change; its object is the
  storage and it has no `userInfo` [NChg]. `NSHTTPCookieManagerAcceptPolicyChanged` (deprecated in
  iOS 9) is posted when the policy changes, with the storage as object and no `userInfo` [NPol].

## Means of observation

A probe reads back values: the properties of a cookie, the dictionary `properties` (each key's
raw value and the dynamic type of each value, `String`, `Date`, `URL`, `NSNumber`, recorded as a
type name), header dictionaries, whether a failable call gave `nil`, and for the storage the
cookies it set as seen through `cookies`, `cookies(for:)` and `sortedCookies(using:)`, filtered to
the probe's own names (every probe uses names with a probe-specific prefix and the domain
`example.com` or a subdomain of it). Dates are given as `Date(timeIntervalSince1970:)` with whole
seconds and read back as seconds since 1970.

Notifications are observed with `NotificationCenter.default.addObserver(forName:object:queue:using:)`
with a `nil` queue and a single observer per probe. The records give one entry per delivery
immediately after the call and after a bounded run-loop spin. Each entry reports storage
identity and whether `userInfo` is `nil`. The raw notification names are recorded separately.
The batch probe compares the probe entry thread and a detached caller thread.

Cleanup: before returning, each storage probe calls `deleteCookie(_:)` for every cookie in
`cookies` whose name has its prefix and sets `cookieAcceptPolicy` back to the value it read at its
start; a probe that observes notifications removes its observer before the cleanup.

## Questions posed to the oracle

Unspecified: confirm with a probe. Each item names the inputs and the answers a probe tells apart.

### C: init(properties:)

- U-C1. Required keys. With the full set `name`, `value`, `path`, `domain` as strings: a cookie.
  The same set less each one key in turn (`name`, `value`, `path`, `domain`): `nil` or a cookie
  (and then the value of the missing property, e.g. `path` `"/"` or `""`). With `originURL`
  `https://example.com/a/b` and no `domain`: `nil` or a cookie, and its `domain`
  (`example.com`) and, with no `path` too, its `path` (`nil` result, `"/"`, `"/a"`).
  With both `domain` and `originURL` naming different hosts: which wins.
- U-C2. Empty strings: `name` `""`, `value` `""`, `path` `""`, `domain` `""`: `nil` or a cookie,
  each separately. A `name` or `value` holding `;`, `=`, a space, a newline, or a non-ASCII letter:
  `nil` or a cookie, and the read-back value.
- U-C3. Value types. `name` given as `NSNumber(1)` or as `1` (Swift `Int`); `domain` as a `URL`;
  `originURL` as a `String` versus a `URL`; `version` as `"1"`, `1` (Int), `"2"`, `"x"`: `nil` or
  a cookie, and `version` read back (0, 1, 2). A value of a kind the page does not list ends the
  process or gives `nil`: record which.
- U-C4. Expiry. `expires` as a fixed future `Date`, as a fixed past `Date`, and as a string in
  RFC 1123 form (`"Wed, 21 Oct 2037 07:28:00 GMT"`) and as an unparsable string: `expiresDate`
  presence and whether it matches the fixed date, and `isSessionOnly`. `maximumAge` `"3600"` with `version` `"0"` and
  with `"1"`, and `"0"`, `"-1"`, `"x"`: `expiresDate` (`nil` or a date about creation + 3600 s,
  recorded as whether it lies within 10 s of that) and `isSessionOnly`. Neither key: `expiresDate`
  `nil`, `isSessionOnly` `true` or `false`.
- U-C5. `discard` `"TRUE"`, `"FALSE"`, `"true"`, `"yes"`, absent, each with version 0 and 1 and
  with or without `maximumAge`: `isSessionOnly`.
- U-C6. `secure` `"TRUE"`, `"FALSE"`, `""`, `true` (Bool), absent: `isSecure`. The raw key
  `HTTPCookiePropertyKey("HttpOnly")` with `"TRUE"`, and absent: `isHTTPOnly` (true or false).
- U-C7. `port` `"80"`, `"80,443"`, `"80, 443"`, `""`, `"x"`, each with version 0 and 1: `portList`
  (`nil`, `[]`, or the integers).
- U-C8. `comment` `"c"` and `commentURL` `"https://example.com/c"` (string) and as a `URL`, each with
  version 0 and 1: `comment`, `commentURL?.absoluteString` (`nil` or the value). See the
  process exits below for the `URL` object cases.
- U-C9. `sameSitePolicy` `"lax"`, `"strict"`, `"Lax"`, `"none"`, `"bogus"`, absent: `sameSitePolicy`
  (`nil`, or a policy and its `rawValue`).
- U-C10. Domain form. `domain` `"Example.COM"`, `".example.com"`, `"example.com."`, `"localhost"`,
  `"192.0.2.1"`: the `domain` read back (unchanged, lowercased, dot added or removed).

### P: properties and the keys

- U-P1. For a cookie made from `name`, `value`, `path`, `domain` alone, and for one made with every
  documented key: the set of raw key strings in `properties` and the type name of each value. Then
  `HTTPCookie(properties: c.properties!)`: a cookie, and whether each property of it equals the
  original's.
- U-P2. The raw value of each of the 15 constants of `HTTPCookiePropertyKey`. The domain is the
  fixed list of constants, which no rule generates; it must be recorded whole, one value per
  constant. `HTTPCookiePropertyKey("Name") == .name` and `init(_:)` versus `init(rawValue:)` on the
  same string: equal or not.
- U-P3. A key unknown to the class (`HTTPCookiePropertyKey("X-Probe")` with `"v"`): `nil`, a
  cookie, and whether `properties` keeps it.

### K: raw values

- U-K1. `HTTPCookieStringPolicy(rawValue: "x").rawValue` is `"x"` or not.
- U-K2. `HTTPCookieStringPolicy.sameSiteLax.rawValue` and `.sameSiteStrict.rawValue` (e.g. `"lax"`,
  `"Lax"`, `"strict"`).
- U-K3. `rawValue` of the three cases of `HTTPCookie.AcceptPolicy`, and `init(rawValue:)` for
  0, 1, 2, 3 and `UInt.max`: a case or `nil`.

### E: equality and description

- U-E1. Two cookies made from the same dictionary: `==`, `isEqual(_:)`, equal `hash`. Two that
  differ only in `value`, only in `expires`, only in the letter case of `domain` or of `name`:
  equal or not.
- U-E2. `description` contains the name and value, or not (record only those two truths).

### R: cookies(withResponseHeaderFields:for:)

URL `https://www.example.com/dir/page` unless stated.

- U-R1. `["Set-Cookie": "a=1"]`: count, and `name`, `value`, `domain` (`www.example.com`,
  `.www.example.com`), `path` (`"/"` as the page says, or `"/dir"` as RFC 6265 defaults), `version`,
  `isSessionOnly`, `expiresDate`.
- U-R2. Header name letter case: `set-cookie`, `SET-COOKIE`: the cookie or none.
- U-R3. Several cookies in one field joined by `", "`: `"a=1, b=2"`, and with an `Expires` date
  holding a comma between them: count and names.
- U-R4. Attributes, each alone after `a=1; `: `Path=/x`, `Domain=example.com`,
  `Domain=.example.com`, `Domain=other.com` (rejected or kept), `Secure`, `HttpOnly`,
  `Max-Age=60`, `Max-Age=0`, `Expires=Wed, 21 Oct 2037 07:28:00 GMT`, `SameSite=Lax`,
  `SameSite=Strict`, `SameSite=None`, `Version=1`, `Comment=c`, `Port="80"`, unknown `Foo=bar`:
  the property each sets, and whether the cookie is dropped. Attribute names in lower case.
- U-R5. Malformed fields: `""`, `"=1"`, `"a"`, `"a="`, `";"`, `" a = 1 "`: count, name, value.
- U-R6. Other header fields alongside (`Content-Type`): ignored. URL `http://example.com` (no path),
  `file:///tmp/x`: count and `domain`.

### Q: requestHeaderFields(with:)

- U-Q1. `[]`: `[:]` or `["Cookie": ""]`. One cookie `a=1`: the dictionary. Two cookies `a=1`, `b=2`
  in that order and reversed: the field value, its separator and its order.
- U-Q2. A cookie whose value is empty, and one whose value holds a space or `;`: the field.

### S: the storage

Each item cleans up as "Means of observation" states.

- U-S1. `HTTPCookieStorage.shared === HTTPCookieStorage.shared`. `cookieAcceptPolicy` at the start
  of a probe (`always` as documented, or another).
- U-S2. `setCookie(_:)` of a fresh cookie: it appears in `cookies` (by name), once. The same
  cookie set twice: one or two entries. A second cookie with the same name, domain and path and
  another value: it replaces the first (one entry, new value) or both are kept. Same name and
  domain with another path; same name and path with `domain` differing only in letter case or a
  leading dot: one entry or two.
- U-S3. `deleteCookie(_:)` given the stored object, given a different object made from the same
  properties, given a cookie that differs only in `value`: removed or still present. Deleting a
  cookie never stored: returns normally.
- U-S4. A cookie whose `expires` lies in the past, set with `setCookie(_:)`: stored or not.
- U-S5. `cookies(for:)` with cookies on `example.com` path `/`, `www.example.com` path `/a`,
  `.example.com` path `/`, a secure cookie, and a port-listed version 1 cookie (`port` `"8443"`):
  which names come back for `https://www.example.com/a/b`, `http://www.example.com/a`,
  `https://example.com/`, `https://www.example.com/ab`, `https://www.example.com:8443/`,
  `https://other.com/`; for a URL with no match, `nil` or `[]`. The order of the returned names
  (by path length, insertion, or other).
- U-S6. The order of the probe's cookies within `cookies` after setting `b`, `a`, `c` in that
  order: insertion, by name, or other.
- U-S7. `sortedCookies(using: [NSSortDescriptor(key: "name", ascending: true)])` and descending,
  and with key `"value"`: the order of the probe's names. (Needs `NSSortDescriptor`.)
- U-S8. Accept policy. With `never`: `setCookie(_:)` and `setCookies(_:for:mainDocumentURL:)` store
  nothing, or `setCookie(_:)` stores anyway. With `onlyFromMainDocumentDomain`: `setCookies` of an
  `example.com` cookie with `mainDocumentURL` `https://example.com/`,
  `https://www.example.com/`, `https://other.com/` and `nil`; and `setCookie(_:)` alone: stored or
  not, each. `cookieAcceptPolicy` read back after each assignment.
- U-S9. `setCookies(_:for:mainDocumentURL:)` with policy `always`: a cookie whose `domain` differs
  from or matches the `for` URL's host (`other.com` for `https://example.com/` or
  `https://other.com/`): stored or not. See the process exit below for a nil `for` URL.
- U-S10. `removeCookies(since:)`: set `a`, take date `d` after a 1.1 s pause, set `b`; then
  `removeCookies(since: d)`: which of `a`, `b` remain. With `Date.distantPast`: whether every
  probe cookie is gone (and, for that reason, such a probe sets and reads only its own names).
  With `Date.distantFuture`: nothing removed.
- U-S11. Session cookies: a cookie without expiry stays in `cookies` within the process (yes or no).

### N: notifications

- U-N1. `NSHTTPCookieManagerCookiesChanged` after `setCookie(_:)` of a new cookie: count of
  deliveries before the spin and after it (0 then 1, 1 then 1, ...), `object` identical to
  `shared` and `userInfo` `nil`.
- U-N2. The same count for: setting an identical cookie again, replacing the value, `setCookies`
  of three cookies at once (one notification or three), `deleteCookie(_:)` of a stored and of an
  absent cookie, `removeCookies(since:)` removing two and removing none, and a set refused by
  policy `never`.
- U-N3. `NSHTTPCookieManagerAcceptPolicyChanged` after assigning a different policy, and the same
  policy again: count before and after the spin, `object`, `userInfo`.
- U-N4. The raw string of each notification name (`NSHTTPCookieManagerCookiesChangedNotification`
  as the Objective-C name suggests, or other).

## Ended the process

The iOS simulator oracle request `001797232512176-4795a5e2` observed these process exits:

- `HTTPCookie.init(properties:)` ended the process while constructing a cookie with name `a`,
  value `1`, domain `example.com`, path `/`, comment `c`, and a `URL` object for
  `commentURL` (`https://example.com/c`), with version `"0"` and with version `"1"`. The
  full property dictionary with version `"1"`, an origin URL, expiry, maximum age, discard,
  secure, port, same-site and JavaScript attributes also ended the process with a `URL`
  object for `commentURL`. Supply comment URLs as strings or omit the key. The probes
  exercise both forms across versions and inspect the full returned dictionary before reuse.
- `HTTPCookieStorage.shared.setCookies(_:for:mainDocumentURL:)` ended the process with
  policy `.always`, an empty set of the probe's own cookies, a batch containing one
  `other.com` cookie (path `/`, value `1`), a nil request URL, and main document URL
  `https://example.com/`. Supply a non-nil request URL for a nonempty batch under
  `.always`. The probe exercises a request URL whose host matches the cookie domain
  and one whose host differs, keeping the main document URL fixed.

## Oracle answers

Probe names below refer to the public goldens for this area.

- U-C1–C3. `c_required` requires name, value, path and either domain or origin URL.
  An explicit domain wins. `c_origin_types` accepts either origin URL representation.
  `c_empty` rejects an empty name, accepts empty values and domains, and changes an empty path
  to `/`. The two `c_characters` probes reject a newline and preserve their other inputs.
  `c_name_int`, `c_name_number` and `c_domain_url` reject their wrong-type inputs.
  `c_version` and `c_version_int` show integer conversion, including 0 for invalid text.
- U-C4–C5. `c_expiry_readback` preserves the past date and shortens each of the three future
  dates to near 400 days from creation. The two far-future dates share a ceiling within the comparison tolerance.
  Neither string yields an expiry. [Keys] also lists a string expiry.
  `c_maximum_age` observes expiry for all supplied ages, and the one-hour ages land within
  the expected interval in both versions. `c_discard` reports session-only for every explicit
  discard input even with an age, and persistent only for the age with discard absent.
- U-C6–C10. The flags in `c_secure`, `c_secure_bool` and `c_http_only` track key presence
  for their inputs. `c_ports_v0` and `c_ports_v1` see one integer, including 0 for empty
  and invalid text. `c_comment_v0` and `c_comment_v1` accept the string forms. These results
  differ from the version restrictions in [Keys]. `c_same_site` recognizes lax and strict
  case-insensitively and yields nil for its other inputs. `c_domain` shows lowercase conversion,
  removal of a trailing dot and preservation of a leading dot.
- U-P1–P3. `p_properties_minimal` returns Name, Value, Domain, Path and Discard strings with
  a Created NSNumber. `p_properties_full` additionally returns Comment, CommentURL, SameSite,
  Secure, SetInJavaScript and Version strings and a Port `[NSNumber]` containing 443.
  The dictionary omits OriginURL, Expires and Max-Age for its input. Both record their listed round-trip predicates.
  `p_key_constants` records all fifteen raw key values. The key initializer probes verify
  equivalent initializers and custom and empty strings. `p_unknown_key` sees the key dropped.
- U-K1–K3. `k_string_policy` preserves custom values and records lax and strict.
  `k_accept_policy` maps the cases to 0, 1 and 2, rejecting 3 and UInt.max.
  `compile_conforms_AcceptPolicy_BitwiseCopyable` confirms the conformance.
- U-E1–E2. `e_equality` distinguishes different values, name case and expiry. The expiry-only
  difference has the same hash. Domain case has no effect. `e_description` finds name and value.
- U-R1–R3. `r_defaults` gives a version-zero session cookie for the request host and directory
  path, differing from the path default in [Parse]. `r_header_case` rejects the tested case
  variants. `r_combined` reads both cookies with and without an Expires comma.
- U-R4–R6. The attribute probes recognize lowercase attribute names. An explicit domain gets
  a leading dot even when unrelated. Secure and HttpOnly set their flags. Positive Max-Age
  yields a future expiry and zero does not. SameSite None and unknown fields are ignored,
  and quoted ports read as 0. `r_malformed` accepts an empty value and trims surrounding
  spaces. `r_other_fields` ignores unrelated headers and records `/` for a URL without a path
  and the domain `.^filecookies^` and directory path for a file URL.
- U-Q1–Q2. The request probes observe an empty dictionary for no cookies and an unescaped
  Cookie value with pairs joined by semicolon and space in input order.
- U-S1–S7. `s_shared` observes one instance and policy 2, differing from the default in [Pol].
  The insertion and deletion probes show replacement and removal by normalized domain, name
  and path, keeping the leading domain dot significant. `s_expired` rejects the expired
  cookie. `s_matching` records path boundaries, subdomain matching, secure and port restrictions
  and an empty non-nil result. `s_order` and `s_sorted` record insertion order without
  descriptors and ascending and descending ordering by name and value.
- U-S8–S11. `s_never` accepts single insertion and refuses batch insertion, contrary to [Set1]
  for the single insertion. `s_main_document` accepts the same or subdomain main document,
  nil, and single insertion. It refuses the unrelated main document. `s_batch_url` only accepts
  the tested matching request host. The removal probes show both cookies retained for the
  immediate and future cutoffs and both removed for the past cutoff. `s_session` finds a
  session cookie in the store.
- U-N1–N4. The single-insert, deletion and removal probes observe one deferred delivery,
  including the identical insert, the absent delete and the empty removal. `n_refused`
  likewise observes one deferred notification from a single insertion under never.
  The current `n_batch` golden records two immediate deliveries and three after the
  run-loop spin on both caller threads. Neither policy assignment probe sees a delivery,
  including the changed assignment documented in [NPol]. `n_names` records the two notification names.

## Additional oracle answers

- `c_expiry_ceiling` preserves the requested dates below and at the 400-day boundary
  within the probe's tolerance and caps the date above it. The cap tracks construction
  time when a backdated Created value is supplied. `c_max_age_ceiling` preserves the
  expiry implied by Max-Age at 399 and 400 days and caps the 401-day expiry.
  `r_expires_readback` preserves the valid past header date, caps the valid far-future
  header date, and leaves expiry unset for invalid text.
- `s_main_document_host_relationship` accepts an exact match, a parent document,
  and sibling subdomains. For the suffix pairs without a label boundary it accepts
  `notexample.com` as the document for `example.com` and rejects the reverse.
- `s_remove_time_basis` retains all three cookies across its subsecond cutoff,
  including the cookie constructed and inserted after that cutoff.
  `s_remove_whole_second` retains all three just above the whole-second boundary.
  At the boundary it removes the cookie created after it, keeping both cookies
  created before it, including the one inserted after it. The cutoff just below
  the boundary removes no further cookies. These observations support comparing
  creation time rounded down to whole seconds against the supplied cutoff, including
  equality. This differs from the insertion basis described in [Since].
- Three oracle runs disagreed on the discarded `n_batch_acceptance` probe.
  `s_batch_acceptance` reads stored cookie names without observing notifications.
  For its partially accepted batches, `s_batch_acceptance` retains only the cookies
  matching the request host. The empty and refused batches store nothing.
  `n_batch_settled` records one delivery per accepted cookie after driving the run
  loop and zero for the empty and refused batches.

- The revised `s_remove_time_basis` bounds its cutoff, late construction and late
  insertions to one measured second. Its golden again retains all three cookies.
- `s_main_document_site_boundaries` accepts the same-site pairs and refuses the
  cross-site pairs under the tested public and private suffixes. The tested
  distinct IPv4 addresses sharing their last two components and the tested
  single-label request host with a document host ending in that label are accepted.
  Both bracketed IPv6 cookie domains fail the `.always` control.
- `s_main_document_wildcard` and `s_main_document_exception` accept the tested
  same-site document and refuse the other-site document. All four `.always`
  controls accept. `s_main_document_suffix_host` accepts only the exact document
  host when the request host is `k12.ca.us`. Both the child host and the other
  host are refused under the restricted policy, and all three `.always` controls
  accept.
- In `s_main_document_ipv6`, explicit bare domains, origin-derived domains and
  cookies parsed without a Domain attribute all give bare IPv6 cookie domains
  and pass the `.always` controls. Explicit bracketed domains retain the brackets
  and fail every `.always` control. The restricted policy accepts the same literal
  and refuses the different literal for all three addresses tested. It refuses
  alternate spellings of the documentation and loopback addresses and accepts
  the alternate hexadecimal spelling of the IPv4-mapped address.
- Apple's pages for [AP] and [SetN] say only that the main document's domain decides
  acceptance and leave "domain" undefined. Nashi first checks for an exact host
  match. For IPv6 it also compares the embedded IPv4 addresses of mapped literals.
  For DNS hosts it uses libpsl (ADR-0180) to find the request host's registrable
  domain, including private suffixes. It tests whether the document host ends in
  that string, allowing a match within a label as observed by
  `s_main_document_host_relationship`. Without a registrable domain, Nashi uses
  suffix matching only for single-label request hosts. Libpsl's implicit wildcard
  provides a two-component suffix for the tested IPv4 addresses.

## Not probed

- Relative URL matching order with path length, domain dot, explicit ports and insertion order
  independently varied. The implementation prioritizes longer paths, dot domains, and explicit
  ports, keeping insertion order for ties.
- Persistence across launches and sharing with app extensions or web views [Store]. The
  implementation currently keeps the shared store in process.
- Immediate notification counts for batches containing one or two matching cookies,
  a mix of matching and nonmatching cookies, and a batch refused under `.never`.
  The settled counts for these inputs are recorded in `n_batch_settled`.
- Accept-policy notifications originating in another process [NPol].

- With `.always` acceptance as a control, compare a mapped IPv6 request to a
  document with the corresponding bare IPv4 address, and compare scoped IPv6
  literals whose zone identifiers differ. The implementation compares address
  bytes only when both hosts parse as IPv4-mapped IPv6 literals.

## Probes

The public compile probes correspond to the declarations in api-docs. The public runtime probes
use prefixes `c_`, `p_`, `k_`, `e_`, `r_`, `q_`, `s_` and `n_` for the groups above.
The alternate inputs in the protected set cover initializer validation and normalization,
property dictionaries and key initializers, response parsing, request formatting, storage
replacement, deletion, URL matching, main-document matching under a wildcard suffix,
a future removal cutoff, and change notifications.

Past and between-insertions removal probes check that the store has no unrelated cookies before
calling the store-wide removal API. The between-insertions cutoff is captured immediately after
the first insert so the probe fits the one-second bound. Whether this separates the two inserts
depends on the oracle's timestamp resolution. Expiry probes use fixed dates for absolute expiry
and record predicates on elapsed time for relative expiry.
