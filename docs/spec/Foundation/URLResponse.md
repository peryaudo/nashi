<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/URLResponse

Spec memo for the classes `URLResponse` and `HTTPURLResponse`, the structure `URLError` with its
`Code`, its two reason enumerations and its user-info accessors, and the global constants of the
URL error domain (`NSURLErrorDomain`, the user-info keys, the background cancellation reasons and
the integer `NSURLError…` codes) (PROMPT.md §7.6 step 2, ADR-0142). Every statement under
"Documented behavior" is an own-words summary of the cited page; nothing is quoted. What Apple's
open-source repositories say is under "What Apple's open source states" and is repeated as an
Unspecified item, since it describes an implementation and not the simulator. No golden of this
area exists yet: "Oracle answers" is empty, and every open point is under "Unspecified" with the
inputs and the values that tell its answers apart. Public probes will live under
`conformance/probes/Foundation/URLResponse/`.

## Sources

Fetched 2026-12-13 from developer.apple.com, one page at a time, at most one per second, as the
page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Foundation.json` under `url`. `R` = `https://developer.apple.com/documentation/foundation/urlresponse`,
`H` = `https://developer.apple.com/documentation/foundation/httpurlresponse`,
`E` = `https://developer.apple.com/documentation/foundation/urlerror`,
`F` = `https://developer.apple.com/documentation/foundation`.

| Tag | Page |
|---|---|
| [R] | R (overview, note, topics, inheritance, conformances) |
| [Rinit] | R/init(url:mimetype:expectedcontentlength:textencodingname:)-4s2s1 and the second spelling R/init(url:mimetype:expectedcontentlength:textencodingname:)-3n1n4; R/init(coder:) |
| [Rlen] | R/expectedcontentlength |
| [Rmime] | R/mimetype |
| [Renc] | R/textencodingname |
| [Rname] | R/suggestedfilename |
| [Rurl] | R/url |
| [UL] | F/nsurlresponseunknownlength (an Objective-C macro; read to scope it out) |
| [H] | H (overview, topics, conformances) |
| [Hinit] | H/init(url:statuscode:httpversion:headerfields:)-21j4x and the second spelling H/init(url:statuscode:httpversion:headerfields:)-3kiww |
| [Hall] | H/allheaderfields |
| [Hval] | H/value(forhttpheaderfield:) |
| [Hloc] | H/localizedstring(forstatuscode:) |
| [Hst] | H/statuscode |
| [E] | E (overview, topics, conformances) |
| [Eacc] | E/init(_:userinfo:), E/code-swift.property, E/userinfo, E/errorcode, E/erroruserinfo, E/failingurl, E/failureurlpeertrust, E/failureurlstring, E/downloadtaskresumedata, E/uploadtaskresumedata, E/backgroundtaskcancelledreason-swift.property, E/networkunavailablereason-swift.property |
| [Ecode] | E/code (the structure and its list of 48 constants), the 48 pages E/code/`<name>` and the 48 pages E/`<name>` |
| [Ebg] | E/backgroundtaskcancelledreason-swift.enum and its three case pages |
| [Enet] | E/networkunavailablereason-swift.enum and its four case pages |
| [Keys] | F/url-loading-system-error-info-keys, F/nsurlerrordomain, F/nsurlerrorfailingurlerrorkey, F/nsurlerrorfailingurlpeertrusterrorkey, F/nsurlerrorfailingurlstringerrorkey, F/nserrorfailingurlstringkey, F/nsurlerrorbackgroundtaskcancelledreasonkey, F/nsurlerrornetworkunavailablereasonkey, F/nsurlerrornetworkunavailablereason (Objective-C only; read to scope it out) |
| [Why] | F/url-session-background-task-cancellation-reasons and its three pages F/nsurlerrorcancelledreason`<reason>` |
| [Ncodes] | the 49 pages F/nsurlerror`<name>`-swift.var (the 48 names of [Ecode] and F/nsurlerrorfileoutsidesafearea-swift.var) |
| [Loading] | F/url-loading-system (read for its Errors topic) |
| [CNE] | F/customnserror/errordomain, the requirement `errorDomain` (the page E/errordomain does not exist) |
| [Std] | https://developer.apple.com/documentation/swift/equatable/==(_:_:), https://developer.apple.com/documentation/swift/hashable/hash(into:), https://developer.apple.com/documentation/swift/rawrepresentable/rawvalue-swift.property, https://developer.apple.com/documentation/swift/rawrepresentable/init(rawvalue:) (requirements the pages of this area do not have) |

Apple's official open-source repositories (PROMPT.md §2.1.4), read 2026-12-13:

| Tag | Source |
|---|---|
| [Ovl] | https://github.com/swiftlang/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/NSError.swift (the Foundation overlay of the Apple platforms as last published there: `URLError`, `URLError.Code`, the two reason enumerations, the accessors, and the helpers every stored-`NSError` wrapper gets) |
| [CLN] | https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/Foundation/NSURLError.swift (the toolchain's copy at that tag) |
| [CLE] | https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/Foundation/NSError.swift (its `URLError`) |
| [CLR] | https://github.com/swiftlang/swift-corelibs-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationNetworking/URLResponse.swift (its `URLResponse` and `HTTPURLResponse`) |

[Ovl] is the overlay of an older Swift than the simulator's and does not know the case
`ultraConstrained` or `uploadTaskResumeData`. [CLN], [CLE] and [CLR] are the Foundation of the
other platforms, not the simulator's. Neither is a contract: every statement taken from them is
repeated under "Unspecified" for the oracle, and the simulator decides (PROMPT.md §3).

## Scope

249 entries of `api-docs/Foundation.json` carry `"area": "Foundation/URLResponse"`. Four of them
were in `Foundation/TypeIndex` and moved here (ADR-0142): `URLResponse`, `HTTPURLResponse`,
`URLError`, `URLError.NetworkUnavailableReason`; they keep their TypeIndex compile probes. The
other 245 are new and name no compile probe; the probe author names them.

- `URLResponse` (23): the class; the 11 conformances [R] lists (`CVarArg`,
  `CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`, `Hashable`, `NSCoding`,
  `NSCopying`, `NSObjectProtocol`, `NSSecureCoding`, `Sendable`, `SendableMetatype`); the three
  initializers of [Rinit]; the five properties `url`, `mimeType`, `expectedContentLength`,
  `textEncodingName`, `suggestedFilename`; and the requirements `copy(with:)`, `encode(with:)`,
  `supportsSecureCoding` of the three protocols, recorded with `requirementOf`.
- `HTTPURLResponse` (18): the class; the same 11 conformances [H]; the two initializers of [Hinit];
  `statusCode`, `allHeaderFields`, `value(forHTTPHeaderField:)`, the class method
  `localizedString(forStatusCode:)`. Its `init(coder:)` is the inherited required initializer and
  has no entry of its own.
- `URLError` (70): the structure; 6 conformances [E] (`CustomNSError`, `Equatable`, `Error`,
  `Hashable`, `Sendable`, `SendableMetatype`); `init(_:userInfo:)`, `code`, `userInfo`,
  `errorCode`, `errorUserInfo`, `errorDomain` (requirement of `CustomNSError`); the seven
  accessors of the user info [Eacc]; `==` and `hash(into:)` as requirements; and the 48 static
  properties `URLError.<name>` of type `URLError.Code` [Ecode].
- `URLError.Code` (56): the structure; 5 conformances (`Equatable`, `Hashable`,
  `RawRepresentable`, `Sendable`, `SendableMetatype`); `rawValue` and `init(rawValue:)` as
  requirements; the 48 static properties [Ecode].
- `URLError.BackgroundTaskCancelledReason` (11) and `URLError.NetworkUnavailableReason` (12): the
  enumeration, 5 conformances, `rawValue` and `init?(rawValue:)` as requirements, and the cases
  (three [Ebg]; four [Enet], of which `ultraConstrained` is available from iOS 26.1).
- 59 global constants: `NSURLErrorDomain`; the six key constants of [Keys]
  (`NSURLErrorFailingURLErrorKey`, `NSURLErrorFailingURLStringErrorKey` (deprecated in iOS 18.4),
  `NSErrorFailingURLStringKey` (deprecated in iOS 4.0), `NSURLErrorFailingURLPeerTrustErrorKey`,
  `NSURLErrorBackgroundTaskCancelledReasonKey`, `NSURLErrorNetworkUnavailableReasonKey`), all
  `String`; the three `Int` reasons of [Why]; and 49 `Int` codes [Ncodes]. The pages give the
  string constants as `let` and the integer ones as read-only `var`.

Deprecated entries: `URLError.failureURLString` and `NSURLErrorFailingURLStringErrorKey` (iOS
18.4, macOS 15.4), `NSErrorFailingURLStringKey` (iOS 4.0; its page names no macOS).

Left out, with the reason:

- `NSURLResponseUnknownLength` [UL] and the enumeration `NSURLErrorNetworkUnavailableReason`
  [Keys] have only Objective-C declarations; Swift code has no such names.
- `CachedURLResponse` belongs to `Foundation/URLCache`; `URLSessionDownloadTaskResumeData`, the key
  `downloadTaskResumeData` reads, to the URLSession areas.
- `URLError.failureURLPeerTrust` is in `api-docs` but not declared: its type `SecTrust` is from
  the Security framework, which Nashi does not have (`docs/known-gaps.md`).
- No page documents the pattern match of a code against a thrown error (`catch URLError.cancelled`),
  the bridging of an `NSError` of the URL domain to `URLError` (`error as? URLError`), or the
  initializer from an `NSError`; [Ovl] has all three through underscored protocols. They are in
  `docs/known-gaps.md`, not in `api-docs` (R6), and are U23 to U25 below.
- Whether more `NSURLError…` integer constants have pages: no page lists them all (the "URL
  Errors" list of a page shows 15, and [Loading] links only `URLError` and [Keys]); the 49 here
  are the names of [Ecode] and the one [Ncodes] page found by search. U22.

## What Nashi declares

`Sources/Foundation/URLResponse/URLResponse.swift` (the two classes, Objective-C names
`NSURLResponse` and `NSHTTPURLResponse`) and `Sources/Foundation/URLResponse/URLError.swift`
(the structure, its nested types, the two static lists of codes, the 59 globals). Every body is
`nashiUnimplemented("<Type.member>")`. The string constants are declared as read-only computed
`var`s so that their bodies can be `nashiUnimplemented`; client code cannot tell that from a `let`
except in a key path or an `inout` use, which no probe needs. `URLError.Code` stores its
`rawValue`; the reason enumerations are `Int` enumerations with the cases in the order of [Ovl],
`ultraConstrained` last (U20).

## Documented behavior

### URLResponse

- D1 [R]: a response holds the metadata of the answer to a URL load, independent of the scheme;
  it never holds the body. An HTTP load gives an `HTTPURLResponse`.
- D2 [Rinit]: `init(url:mimeType:expectedContentLength:textEncodingName:)` is the designated
  initializer and sets the four values from its arguments. The length argument is `-1` when the
  length is not known; the encoding name may be `nil`. The second spelling
  `init(URL:MIMEType:expectedContentLength:textEncodingName:)` has a page with the same
  availability and no text (U2).
- D3 [Rlen]: `expectedContentLength` is an `Int64`; it is the unknown-length value
  (`NSURLResponseUnknownLength`, an Objective-C macro [UL] whose value no page gives) when the
  length cannot be told, which [UL] says happens for an HTTP response without `Content-Length`.
- D4 [Rmime]: `mimeType` usually comes from the source of the response; a protocol may correct it,
  and may guess one when the source gave none.
- D5 [Renc]: `textEncodingName` is the encoding name the source gave, `nil` when none was given.
- D6 [Rname]: `suggestedFilename` is computed on each read, trying in turn a file name from the
  `Content-Disposition` header, the last path component of the URL, and the host of the URL; when
  the host cannot be made into a file name the result is the word "unknown" (lower case on the
  page). The page adds that an extension matching the MIME type is usually appended, and that the
  result is always a valid file name.
- D7 [Rurl]: `url` is the URL of the response, optional.

### HTTPURLResponse

- D8 [Hinit]: `init?(url:statusCode:httpVersion:headerFields:)` makes a response from a status
  code, an HTTP version string (typically `HTTP/1.1`) and the header fields; it returns `nil` if
  an error occurs, without saying which inputs are errors (U8). Available from iOS 5.0. The
  second spelling `init?(URL:statusCode:HTTPVersion:headerFields:)` has a page and no text (U2).
- D9 [Hst]: `statusCode` is the HTTP status code.
- D10 [Hall]: `allHeaderFields` holds every header field of the response, keyed by the field name
  as received. The loading system puts some names into their canonical spelling (the page's
  example turns `content-length` into `Content-Length`); before iOS 5 every name was. In Swift the
  dictionary's keys are case-sensitive; the page sends case-insensitive lookups to
  `value(forHTTPHeaderField:)`. In Objective-C, the dictionary keeps the case of the first
  spelling set and takes the value of a later spelling of the same name.
- D11 [Hval]: `value(forHTTPHeaderField:)` (iOS 13.0) returns the value of a field looked up
  without regard to case, or `nil` when there is none.
- D12 [Hloc]: `localizedString(forStatusCode:)` returns a localized string, fit to show to a user,
  that describes the status code.

### URLError

- D13 [E]: the codes of `URLError` are those of `NSError`s whose domain is `NSURLErrorDomain`.
- D14 [Eacc]: `init(_:userInfo:)` makes an error of this domain from a code and a user info, which
  defaults to empty. `userInfo` is the user info of an error bridged from `NSError`; `code`,
  `errorCode`, `errorUserInfo` have pages without text.
- D15 [Eacc]: `failingURL` is the URL whose load failed; `failureURLString` (deprecated) the
  string of that URL; `failureURLPeerTrust` the state of a failed TLS handshake;
  `downloadTaskResumeData` (iOS 13.0) and `uploadTaskResumeData` (iOS 17.0) the opaque data that
  resumes a failed download or upload.
- D16 [Eacc]: `backgroundTaskCancelledReason` (iOS 13.0) is the reason a background task was
  cancelled, `nil` when the error is not such a cancellation; `networkUnavailableReason` (iOS
  13.0) is the reason the network was unavailable, `nil` when the error is not about that.
- D17 [Ecode]: `URLError.Code` has the 48 constants in the table below, each also reachable as a
  static property of `URLError` with the same page text; the pages give no numbers. A few pages
  say more than a phrase: `cancelled` is what a session sends its delegate when a task is
  cancelled; `httpTooManyRedirects` is a redirect loop or more redirects than allowed (16 at
  present); `fileIsDirectory` comes from FTP; `appTransportSecurityRequiresSecureConnection` is
  available from iOS 9.0, the others from iOS 8.0.
- D18 [Ebg], [Why]: the background cancellation reasons are a force quit by the user, background
  updates being disabled, and a lack of system resources; the `Int` constants of [Why] and the
  key `NSURLErrorBackgroundTaskCancelledReasonKey` (whose value is an `NSNumber`) carry them in a
  user info.
- D19 [Enet], [Keys]: the network-unavailable reasons are cellular access being off, an expensive
  interface, Low Data Mode (`constrained`), and `ultraConstrained` (iOS 26.1, no text); the key
  `NSURLErrorNetworkUnavailableReasonKey` carries one as an `NSNumber`.
- D20 [Keys]: these keys occur only in the URL domain. `NSURLErrorFailingURLErrorKey` holds an
  `NSURL`; `NSURLErrorFailingURLStringErrorKey` an `NSString`, and it has the same value as the
  older `NSErrorFailingURLStringKey`; `NSURLErrorFailingURLPeerTrustErrorKey` a `SecTrust`.
- D21 [Ncodes]: each `NSURLError…` constant is an `Int` with the meaning of the code of the same
  name. `NSURLErrorFileOutsideSafeArea` (iOS 10.3) is an internal file failure that third-party
  apps never receive; it has no `URLError.Code` constant.

## What Apple's open source states

- S1 [CLR]: the designated initializer of `URLResponse` stores its four arguments as given and
  takes `suggestedFilename` from the last path component of the URL, using a fixed capitalized
  word when that component is empty. Equality and hash use the URL, the length, the MIME type
  and the encoding name; `copy(with:)` returns the receiver itself. Coding uses keyed coding only,
  with five keys of the form `NS.<property>`.
- S2 [CLR]: `HTTPURLResponse`'s initializer never returns `nil`. It drops fields with an empty
  name and rewrites every other name: names starting with `x-`/`X-` stay as given, any spelling
  of `WWW-Authenticate` becomes that, and every other name is capitalized word by word (so
  `content-type` becomes `Content-Type`, `etag` becomes `Etag`). It then reads
  `expectedContentLength` from `Content-Length` (an integer, else `-1`), `suggestedFilename` from
  the `filename` parameter of `Content-Disposition` (path separators replaced, else the fixed
  word), and `mimeType` and `textEncodingName` from `Content-Type` (the part before the first `;`,
  and the `charset` parameter), both lower-cased; quotes and backslash escapes are removed while
  splitting. The HTTP version is not kept.
- S3 [CLR]: `value(forHTTPHeaderField:)` compares names case-insensitively.
  `localizedString(forStatusCode:)` has a text for each common code, then one text per class
  (1xx to 5xx), then a default for everything else.
- S4 [Ovl], [CLE]: `URLError` wraps one `NSError` of `NSURLErrorDomain`; `init(_:userInfo:)` makes
  that error from the code's raw value and the user info, and `code`, `errorCode`, `userInfo`,
  `errorUserInfo` read it back. Equality and hash are those of the wrapped `NSError`.
  `failingURL` reads the URL key, `failureURLString` the string key, the two reasons the integer
  under their keys converted to the enumeration (an unknown number gives `nil`), and
  `downloadTaskResumeData` the data under the URLSession key. The reason enumerations number their
  cases from 0 in the order userForceQuitApplication, backgroundUpdatesDisabled,
  insufficientSystemResources and cellular, expensive, constrained. [Ovl] makes `URLError.Code` a
  structure with a free raw value, [CLE] an enumeration with fixed cases; the page [Ecode] calls it
  a structure.
- S5 [CLN]: the string values `NSURLErrorDomain` = its own name, `NSURLErrorFailingURLErrorKey` =
  `NSErrorFailingURLKey`, `NSURLErrorFailingURLStringErrorKey` = `NSErrorFailingURLStringKey`,
  `NSURLErrorFailingURLPeerTrustErrorKey` and `NSURLErrorBackgroundTaskCancelledReasonKey` = their
  own names; the reasons 0, 1, 2 in the order force quit, updates disabled, resources.
- S6 the numbers of the codes. [Ovl] gives the raw value of each `URLError.Code` constant; [CLN]
  gives the integer globals, and in the TLS range they are one lower than [Ovl] (marked). No source
  gives `NSURLErrorFileOutsideSafeArea`.

| `URLError.Code` | [Ovl] raw value | global constant | [CLN] value |
|---|---|---|---|
| `unknown` | -1 | `NSURLErrorUnknown` | -1 |
| `backgroundSessionRequiresSharedContainer` | -995 | `NSURLErrorBackgroundSessionRequiresSharedContainer` | -995 |
| `backgroundSessionInUseByAnotherProcess` | -996 | `NSURLErrorBackgroundSessionInUseByAnotherProcess` | -996 |
| `backgroundSessionWasDisconnected` | -997 | `NSURLErrorBackgroundSessionWasDisconnected` | -997 |
| `cancelled` | -999 | `NSURLErrorCancelled` | -999 |
| `badURL` | -1000 | `NSURLErrorBadURL` | -1000 |
| `timedOut` | -1001 | `NSURLErrorTimedOut` | -1001 |
| `unsupportedURL` | -1002 | `NSURLErrorUnsupportedURL` | -1002 |
| `cannotFindHost` | -1003 | `NSURLErrorCannotFindHost` | -1003 |
| `cannotConnectToHost` | -1004 | `NSURLErrorCannotConnectToHost` | -1004 |
| `networkConnectionLost` | -1005 | `NSURLErrorNetworkConnectionLost` | -1005 |
| `dnsLookupFailed` | -1006 | `NSURLErrorDNSLookupFailed` | -1006 |
| `httpTooManyRedirects` | -1007 | `NSURLErrorHTTPTooManyRedirects` | -1007 |
| `resourceUnavailable` | -1008 | `NSURLErrorResourceUnavailable` | -1008 |
| `notConnectedToInternet` | -1009 | `NSURLErrorNotConnectedToInternet` | -1009 |
| `redirectToNonExistentLocation` | -1010 | `NSURLErrorRedirectToNonExistentLocation` | -1010 |
| `badServerResponse` | -1011 | `NSURLErrorBadServerResponse` | -1011 |
| `userCancelledAuthentication` | -1012 | `NSURLErrorUserCancelledAuthentication` | -1012 |
| `userAuthenticationRequired` | -1013 | `NSURLErrorUserAuthenticationRequired` | -1013 |
| `zeroByteResource` | -1014 | `NSURLErrorZeroByteResource` | -1014 |
| `cannotDecodeRawData` | -1015 | `NSURLErrorCannotDecodeRawData` | -1015 |
| `cannotDecodeContentData` | -1016 | `NSURLErrorCannotDecodeContentData` | -1016 |
| `cannotParseResponse` | -1017 | `NSURLErrorCannotParseResponse` | -1017 |
| `internationalRoamingOff` | -1018 | `NSURLErrorInternationalRoamingOff` | -1018 |
| `callIsActive` | -1019 | `NSURLErrorCallIsActive` | -1019 |
| `dataNotAllowed` | -1020 | `NSURLErrorDataNotAllowed` | -1020 |
| `requestBodyStreamExhausted` | -1021 | `NSURLErrorRequestBodyStreamExhausted` | -1021 |
| `appTransportSecurityRequiresSecureConnection` | -1022 | `NSURLErrorAppTransportSecurityRequiresSecureConnection` | -1022 |
| `fileDoesNotExist` | -1100 | `NSURLErrorFileDoesNotExist` | -1100 |
| `fileIsDirectory` | -1101 | `NSURLErrorFileIsDirectory` | -1101 |
| `noPermissionsToReadFile` | -1102 | `NSURLErrorNoPermissionsToReadFile` | -1102 |
| `dataLengthExceedsMaximum` | -1103 | `NSURLErrorDataLengthExceedsMaximum` | -1103 |
| `secureConnectionFailed` | -1200 | `NSURLErrorSecureConnectionFailed` | -1201 (differs) |
| `serverCertificateHasBadDate` | -1201 | `NSURLErrorServerCertificateHasBadDate` | -1202 (differs) |
| `serverCertificateUntrusted` | -1202 | `NSURLErrorServerCertificateUntrusted` | -1203 (differs) |
| `serverCertificateHasUnknownRoot` | -1203 | `NSURLErrorServerCertificateHasUnknownRoot` | -1204 (differs) |
| `serverCertificateNotYetValid` | -1204 | `NSURLErrorServerCertificateNotYetValid` | -1205 (differs) |
| `clientCertificateRejected` | -1205 | `NSURLErrorClientCertificateRejected` | -1206 (differs) |
| `clientCertificateRequired` | -1206 | `NSURLErrorClientCertificateRequired` | -1207 (differs) |
| `cannotLoadFromNetwork` | -2000 | `NSURLErrorCannotLoadFromNetwork` | -2000 |
| `cannotCreateFile` | -3000 | `NSURLErrorCannotCreateFile` | -3000 |
| `cannotOpenFile` | -3001 | `NSURLErrorCannotOpenFile` | -3001 |
| `cannotCloseFile` | -3002 | `NSURLErrorCannotCloseFile` | -3002 |
| `cannotWriteToFile` | -3003 | `NSURLErrorCannotWriteToFile` | -3003 |
| `cannotRemoveFile` | -3004 | `NSURLErrorCannotRemoveFile` | -3004 |
| `cannotMoveFile` | -3005 | `NSURLErrorCannotMoveFile` | -3005 |
| `downloadDecodingFailedMidStream` | -3006 | `NSURLErrorDownloadDecodingFailedMidStream` | -3006 |
| `downloadDecodingFailedToComplete` | -3007 | `NSURLErrorDownloadDecodingFailedToComplete` | -3007 |
| — | — | `NSURLErrorFileOutsideSafeArea` | — |

## Unspecified: confirm with a probe

Each item names the inputs and what tells its answers apart. "Record" means the probe writes the
value as the simulator gives it. `u` below is `URL(string: "https://example.com/a/b.txt")!`
unless an item says otherwise.

### The classes

- U1 Objective-C names and class identity: record `NSStringFromClass` of both classes, and
  `type(of:)` of a value from each initializer (whether `HTTPURLResponse(url:…)` gives exactly
  `HTTPURLResponse` or a subclass).
- U2 the second spellings `URLResponse(URL:MIMEType:expectedContentLength:textEncodingName:)` and
  `HTTPURLResponse(URL:statusCode:HTTPVersion:headerFields:)`: a compile probe each. Answers:
  compiles with no diagnostic / compiles with a deprecation or renaming warning (record the
  diagnostic) / does not compile (record the error). If it compiles, record that its values equal
  those of the first spelling for the same inputs.
- U3 `URLResponse` init as given: for `(u, "text/plain", 12, "utf-8")`, `(u, nil, -1, nil)`,
  `(u, "TEXT/HTML", 0, "UTF-8")`, `(u, "", Int.max, "")`, `(u, "x", -5, "bogus")` record all five
  properties. Tells apart storing as given (S1) from lower-casing, from mapping an empty string
  to `nil`, and from clamping a negative length to `-1`.
- U4 `URLResponse.suggestedFilename` without headers: URLs `https://example.com/a/b.txt`,
  `https://example.com/a/b` with MIME `text/html` and with `nil`, `https://example.com/`,
  `https://example.com`, `https://example.com/a/`, `file:///tmp/x.json`, `data:,hello`,
  `https://exa%20mple.com/`, `https://example.com/%E2%9C%93.txt`, `https://example.com/a:b`,
  `https://example.com/.hidden`; MIME types `text/html`, `text/plain`, `application/json`,
  `image/png`, `application/octet-stream`, `nil`. Record the string. Tells apart: last component
  as is (S1) / an extension appended from the MIME type (D6) / the host / `unknown` vs `Unknown`
  / percent-decoding / replacement of `:` and `/`.
- U5 equality and hash of `URLResponse`: pairs that differ in exactly one of URL, MIME type,
  length, encoding; two `HTTPURLResponse`s that differ only in status code, only in one header
  value, only in HTTP version; an `URLResponse` against an `HTTPURLResponse` with the same four
  values. Record `==`, `isEqual(_:)` and whether the hashes are equal.
- U6 `copy()`: record `===` between a response and its copy, for both classes, and the copy's
  values.
- U7 coding: archive each class with `NSKeyedArchiver(requiringSecureCoding: true)` and unarchive
  with `unarchivedObject(ofClass:from:)`; record success, `supportsSecureCoding`, every property
  after the round trip (including `allHeaderFields` and `suggestedFilename`), and the sorted keys
  of the object's dictionary in the archive, read back with `PropertyListSerialization`. Tells
  apart the `NS.<property>` keys of S1 from others.
- U8 when `HTTPURLResponse.init` returns `nil`: status codes `-1`, `0`, `99`, `100`, `200`, `599`,
  `600`, `999`, `1000`, `Int.max`, `Int.min`; HTTP versions `nil`, `""`, `"HTTP/1.1"`,
  `"HTTP/2"`, `"garbage"`; header fields `nil`, `[:]`. Record whether the result is `nil`, and
  `statusCode` when not.
- U9 the canonical names of `allHeaderFields`: one response with the fields `content-type`,
  `CONTENT-LENGTH`, `etag`, `x-custom-thing`, `X-UPPER`, `www-authenticate`, `set-cookie`,
  `last-modified`, `cache-control`, `content-md5`, `te`, `dnt`, `my_header`, `a-b-c`,
  `x`, `""` (empty name), `"Has Space"`; record the sorted keys and each value. Tells apart:
  names kept as given (D10's Swift dictionary) / a fixed list of canonical names (D10's
  example) / capitalizing every word (S2) / dropping the empty name.
- U10 two spellings of one name: header fields `["X-foo": "1", "X-Foo": "2"]` and
  `["content-type": "a/b", "Content-Type": "c/d"]` (a Swift dictionary, so the order of insertion
  is not under the probe's control: record the count of keys, whether both input values remain,
  whether retained values came from the input, whether the lookups agree, and whether their
  answers come from the input).
- U11 `value(forHTTPHeaderField:)`: lookups of `content-type`, `CONTENT-TYPE`, `Content-Type`,
  `content-typ`, `""`, `" content-type"` against fields `["Content-Type": "text/html"]`; record
  each result. Also a value with leading and trailing spaces and one that is empty: record whether
  it is trimmed or kept.
- U12 MIME type and encoding from `Content-Type`: values `text/html`, `text/html; charset=UTF-8`,
  `Text/HTML;Charset="ISO-8859-1"`, `application/json;charset=utf-8;q=1`, `text/plain; charset=`,
  `text/plain; foo=bar`, `"text/plain"`, `text/plain\;x`, `;charset=utf-8`, `  text/css  `,
  `multipart/form-data; boundary="a;b"`, `` (empty), `garbage`; and no `Content-Type` field with
  each URL of U4. Record `mimeType` and `textEncodingName`. Tells apart: lower-cased (S2) or kept,
  parameter names compared with or without case, quotes removed, a guessed type when the field is
  absent (D4) or `nil`.
- U13 `expectedContentLength` from `Content-Length`: values `"0"`, `"12"`, `" 12 "`, `"+12"`,
  `"-3"`, `"12abc"`, `"9223372036854775807"`, `"9223372036854775808"`, `""`, absent. Record the
  `Int64`. Tells apart the integer parse of S2 (anything else `-1`) from a lenient parse.
  Also: for an `HTTPURLResponse` with no `Content-Length`, record the value (D3's unknown length;
  S2 says `-1`).
- U14 `suggestedFilename` from `Content-Disposition`: `attachment; filename="report.pdf"`,
  `attachment; filename=report.pdf`, `inline; filename="a/b/c.txt"`, `attachment;
  filename="../x.txt"`, `attachment; filename=""`, `attachment; filename*=UTF-8''%E2%9C%93.txt`,
  `attachment; FILENAME="up.txt"`, `attachment`, `attachment; filename="a\"b.txt"`; each with
  the URL `https://example.com/download` and with `Content-Type` absent and `text/plain`. Record
  the string. Tells apart S2's rule (path separators replaced, else the fixed word) from D6's
  order (header, last path component, host), the RFC 5987 `filename*` form, and an appended
  extension.
- U15 `localizedString(forStatusCode:)`: the answer is one text per code with no rule to generate
  it (R68), so the domain is recorded whole: every code from `0` through `999`, plus `-1`,
  `1000`, `1001`, `Int.max`, `Int.min`, in the oracle's pinned locale (`en_US_POSIX`).
  Record each string. The goldens are the table; nothing in the implementation may be derived
  from S3's structure where they differ.
- U16 `description` of each class: record the text with the object address replaced by a fixed
  token (the probe replaces the hexadecimal address after `0x` before recording), for an
  `URLResponse` with all four values and with `nil`s, and an `HTTPURLResponse` with two header
  fields; with more than one header the order of the fields in the text may vary between runs,
  so that case records the text with one field only.
- U17 `allHeaderFields` types: record whether each key is a `String` and each value a `String`
  (`as? String`), and `allHeaderFields.count`, for the fields of U9.

### URLError

- U18 the raw values: record `rawValue` of each of the 48 `URLError.Code` constants, each of the
  48 `URLError.<name>` statics (and that it equals the `Code` constant), and the value of each of
  the 49 `NSURLError…` globals and the three reason globals. Tells apart [Ovl] from [CLN] in the
  TLS range (S6) and gives `NSURLErrorFileOutsideSafeArea`.
- U19 the string constants: record the value of `NSURLErrorDomain` and of the six key constants
  (the two deprecated ones under the deprecation warning, which the compile probe records).
  Tells apart S5 from other values, and whether `NSErrorFailingURLStringKey` equals
  `NSURLErrorFailingURLStringErrorKey` (D20).
- U20 the reason enumerations: record `rawValue` of each case, `init(rawValue:)` for `-1` through
  `5`, and, for `ultraConstrained`, its raw value on the simulator (iOS 26.2 per the oracle's
  runtime). Tells apart [Ovl]'s numbering from 0 (S4) and where `ultraConstrained` falls.
- U21 `init(_:userInfo:)` and the readers: for `URLError(.cancelled)`,
  `URLError(.timedOut, userInfo: [NSURLErrorFailingURLErrorKey: u, NSURLErrorFailingURLStringErrorKey: u.absoluteString, NSLocalizedDescriptionKey: "x"])`,
  and `URLError(URLError.Code(rawValue: 12345))`, record `code.rawValue`, `errorCode`,
  `URLError.errorDomain`, `userInfo` and `errorUserInfo` (sorted keys, each value's type and
  value), `failingURL`, `failureURLString`, `downloadTaskResumeData`, `uploadTaskResumeData`,
  `backgroundTaskCancelledReason`, `networkUnavailableReason`. Then with the reason keys set to
  `0`, `2`, `3`, `99`, the `Int` `1` as `NSNumber`, the string `"1"`, and with the key of the
  failing URL holding a string instead of a URL. Tells apart S4's `as?` reads (wrong type or
  unknown number gives `nil`) from coercions, and whether `userInfo` gains keys the code adds.
- U22 whether more `NSURLError…` integer constants exist than the 49 here: a compile probe of
  each name a documentation search turns up later; until then, none.
- U23 to U25 (not in `api-docs`, see Scope): U23 whether `catch URLError.cancelled` compiles and
  matches a thrown `URLError(.cancelled)` and a thrown `NSError(domain: NSURLErrorDomain, code:
  -999)`; U24 whether `NSError(domain: NSURLErrorDomain, code: -1001) as Error as? URLError`
  succeeds and keeps code and user info, and the same for the domain `"Other"` (expected `nil`);
  U25 `(URLError(.badURL) as NSError).domain`, `.code`, `.userInfo`.
- U26 `localizedDescription` of a `URLError` and of the bridged `NSError`, for each of the 48
  codes, `NSURLErrorFileOutsideSafeArea`, the codes `0`, `-2`, `-998`, `-1023`, `-9999`, and with
  and without `NSLocalizedDescriptionKey`: one text per code with no rule (R68), so the 49 known
  codes are recorded whole, with `localizedFailureReason` and `localizedRecoverySuggestion` of
  each, in the oracle's pinned locale (`en_US_POSIX`). Also with `NSURLErrorFailingURLErrorKey` set, to tell whether the
  URL enters the text.
- U27 equality and hash of `URLError`: equal codes and equal user infos; equal codes and
  different user infos; different codes; record `==` and whether the hashes are equal. Tells
  apart S4's `NSError` equality from comparing the code alone.
- U28 `URLError.Code` equality and hash: `Code(rawValue: -999) == .cancelled`, and a raw value no
  constant has (`12345`): record that it is accepted and its `rawValue`, which tells [Ovl]'s free
  structure from [CLE]'s closed enumeration.
- U29 `description`/`String(describing:)` and `String(reflecting:)` of `URLError(.cancelled)`, of
  `URLError.Code.cancelled` and of `URLError.NetworkUnavailableReason.cellular`: record the texts.

## Holdout coverage

Alternate inputs cover response construction and filename fallback, HTTP status acceptance,
header spelling and lookup, content length, content type and encoding, disposition filenames,
and URL error equality, failure URLs and reason accessors. The public set covers each of these
behaviors. The protected coverage is under `conformance/holdout/`.

## Oracle answers

None yet: no golden of `Foundation/URLResponse` exists. The TypeIndex goldens
`compile_URLResponse`, `compile_HTTPURLResponse`, `compile_URLError` and
`compile_URLError_NetworkUnavailableReason` record only that the four names compile.

## Ended the process

Nothing recorded yet.

## Not probed

- N1 crash bounds. No page states a precondition of these APIs. [CLR] stops the process when a
  response is decoded with a coder that is not keyed; [Ovl] stops it when a `URLError` wraps an
  `NSError` of another domain, which public code reaches only through U24. Inputs that would
  bound what the simulator does: `URLResponse(coder:)` with an `NSArchiver`-style unkeyed coder is
  not available on iOS, so the only public route is a keyed archive with a wrong type under a key
  (the URL key holding a string): record whether the result is `nil`, a response, or the end of
  the process (a crash probe, isolated per §7.2).
- N2 What a real load would put in these objects (canonicalization done by the loading system,
  guessed MIME types, the error codes of real failures) needs a network or `URLProtocol`, and
  belongs to `Foundation/URLProtocol` and the URLSession areas.
- N3 `failureURLPeerTrust` needs `SecTrust`, which Nashi does not have.
- N4 U23 requires the undocumented URL error code matcher. U24 and U25 use Swift's cast syntax.
- N5 U2 has compile probes for both alternate spellings. Comparing their values requires
  confirmation that the spellings compile on the oracle.
