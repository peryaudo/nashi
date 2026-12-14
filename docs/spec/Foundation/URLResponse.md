<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/URLResponse

Spec memo for the classes `URLResponse` and `HTTPURLResponse`, the structure `URLError` with its
`Code`, its two reason enumerations and its user-info accessors, and the global constants of the
URL error domain (`NSURLErrorDomain`, the user-info keys, the background cancellation reasons and
the integer `NSURLError…` codes) (PROMPT.md §7.6 step 2, ADR-0142). Every statement under
"Documented behavior" is an own-words summary of the cited page; nothing is quoted. What Apple's
open-source repositories say is under "What Apple's open source states" and is repeated as an
Unspecified item, since it describes an implementation and not the simulator. The public probes
under `conformance/probes/Foundation/URLResponse/` have goldens (commit ad7e756d0); what they
record is under "Oracle answers", each with the golden it comes from, and where a golden and an
earlier summary or OSS statement differ, the golden decides. Points no golden settles stay under
"Unspecified" and "Not probed".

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

Two registries outside Apple define the input domains of U30 and U31. They are used only to name
the inputs. What the simulator does with each input is known only from goldens. Both were read
2026-12-14, one file at a time:

| Tag | Registry |
|---|---|
| [IANA-F] | IANA "Hypertext Transfer Protocol (HTTP) Field Name Registry", https://www.iana.org/assignments/http-fields/http-fields.xhtml (CSV: https://www.iana.org/assignments/http-fields/field-names.csv), last updated 2026-11-02: 260 rows (permanent, provisional, deprecated and obsoleted together), including the reserved name `*`; fetched 2026-12-14 into `URLResponse-http-field-names.txt` |
| [IANA-M] | IANA "Media Types" registry, https://www.iana.org/assignments/media-types/media-types.xhtml (one CSV per top-level type: https://www.iana.org/assignments/media-types/<top>.csv for `application`, `audio`, `font`, `haptics`, `image`, `message`, `model`, `multipart`, `text`, `video`), last updated 2026-12-10: 2395 rows, each with a `type/subtype` in its Template column (application 1834, audio 166, font 6, haptics 3, image 89, message 27, model 46, multipart 17, text 110, video 97); fetched 2026-12-14 into `URLResponse-media-types.txt` |

## Scope

246 entries of `api-docs/Foundation.json` carry `"area": "Foundation/URLResponse"`. Four of them
were in `Foundation/TypeIndex` and moved here (ADR-0142): `URLResponse`, `HTTPURLResponse`,
`URLError`, `URLError.NetworkUnavailableReason`; they keep their TypeIndex compile probes.

- `URLResponse` (22): the class; the 11 conformances [R] lists (`CVarArg`,
  `CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`, `Hashable`, `NSCoding`,
  `NSCopying`, `NSObjectProtocol`, `NSSecureCoding`, `Sendable`, `SendableMetatype`); the current Swift
  initializer and `init(coder:)` from [Rinit]; the five properties `url`, `mimeType`, `expectedContentLength`,
  `textEncodingName`, `suggestedFilename`; and the requirements `copy(with:)`, `encode(with:)`,
  `supportsSecureCoding` of the three protocols, recorded with `requirementOf`.
- `HTTPURLResponse` (17): the class; the same 11 conformances [H]; the current Swift initializer from [Hinit];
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
- 58 global constants: `NSURLErrorDomain`; the five key constants of [Keys]
  (`NSURLErrorFailingURLErrorKey`, `NSURLErrorFailingURLStringErrorKey` (deprecated in iOS 18.4),
  `NSURLErrorFailingURLPeerTrustErrorKey`,
  `NSURLErrorBackgroundTaskCancelledReasonKey`, `NSURLErrorNetworkUnavailableReasonKey`), all
  `String`; the three `Int` reasons of [Why]; and 49 `Int` codes [Ncodes]. The pages give the
  string constants as `let` and the integer ones as read-only `var`.

Deprecated entries: `URLError.failureURLString` and `NSURLErrorFailingURLStringErrorKey` (iOS
18.4, macOS 15.4).

Left out, with the reason:

- `NSURLResponseUnknownLength` [UL] and the enumeration `NSURLErrorNetworkUnavailableReason`
  [Keys] have only Objective-C declarations; Swift code has no such names.
- The iOS 26.2 oracle compiler reports that the older initializer spellings listed in [Rinit]
  and [Hinit] were obsoleted in Swift 3 and diagnoses their current spellings. It also reports
  that `NSErrorFailingURLStringKey` is unavailable in iOS and points to
  `NSURLErrorFailingURLErrorKey`. These diagnostics come from the oracle's build log, not from a
  golden. The three names are therefore not in the Swift API index, and Nashi does not declare them.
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
(the structure, its nested types, the two static lists of codes, and the 58 globals).
The classes store immutable response metadata and use object identity (O4).
The error wraps an NSError, including its user info. The code structure accepts any Int
raw value, while the two reason enumerations accept only their recorded cases.

## Documented behavior

### URLResponse

- D1 [R]: a response holds the metadata of the answer to a URL load, independent of the scheme;
  it never holds the body. An HTTP load gives an `HTTPURLResponse`.
- D2 [Rinit]: `init(url:mimeType:expectedContentLength:textEncodingName:)` is the designated
  initializer and sets the four values from its arguments. The length argument is `-1` when the
  length is not known; the encoding name may be `nil`. The second spelling
  `init(URL:MIMEType:expectedContentLength:textEncodingName:)` has a page with the same
  availability and no text (see the oracle compiler diagnostics in Scope).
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
  second spelling `init?(URL:statusCode:HTTPVersion:headerFields:)` has a page and no text (see Scope).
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
- U2 The oracle compiler settled the availability of both older spellings (see Scope).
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

- U30 (settled by O34) the canonical spelling `allHeaderFields` gives a header name. No rule generates it: O9
  through O9b show a fixed set of rewritten names next to names kept as given, and the set does
  not follow from the registry status or the shape of the name (`Etag` and `Www-Authenticate`
  are rewritten, `If-Match` and `Allow` are not). So the domain must be recorded whole over a
  public range (R68). The range is every Field Name of [IANA-F] at the date above, each sent once
  in all lower case and once in all upper case, in a one-field response
  (`HTTPURLResponse(url: u, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: [name: "v"])`).
  Record the single key of `allHeaderFields` for each input, and whether
  `value(forHTTPHeaderField:)` with the other case finds `"v"`. One field per response avoids U10's
  collisions. The answers to tell apart for each name: kept as given / one canonical spelling for
  both cases / a canonical spelling for one case only. Other names keep their supplied spelling,
  as O9 records for `x-custom-thing`, `X-UPPER`, `my_header` and `a-b-c`. The goldens cite the
  registry date; a newer registry revision is a new range and needs an oracle re-run.
  `http_header_spelling_lookup_case` asks both questions on a sample. The dated input list of
  the whole range is `URLResponse-http-field-names.txt` in this directory (260 names in registry
  order after three `#` header lines; it includes the reserved name `*`).
- U31 (settled by O33) the extension `suggestedFilename` appends for a MIME type. No rule generates it: O3a through
  O3c show registered types that get an extension next to registered types that do not
  (`application/wasm`, `font/woff2`, `text/markdown`). So the domain must be recorded whole over a
  public range (R68). The range is every Template value (`type/subtype`) of [IANA-M] at the date
  above, as written in the registry, each as the MIME type of
  `URLResponse(url: URL(string: "https://example.com/download")!, mimeType: type, expectedContentLength: -1, textEncodingName: nil)`.
  Record `suggestedFilename` for each input. The answers to tell apart: `download` unchanged / `download.<ext>`
  with the recorded extension. Whether the answer depends on the case of the type is a separate
  question. Settle it with an upper-cased copy of the O3 to O3c types, kept apart from the whole
  range. O3c also records some types outside this snapshot that append extensions (see O33).
  Remaining types follow the behavior of O3a's `x/y` and O3b's two synthetic types, which
  leave the name unchanged. The goldens cite the registry date. A newer revision needs an oracle re-run.
  `plain_mime_filename_case` compares the spellings from O3 through O3c with their upper-case
  equivalents. The dated input list of the whole range is `URLResponse-media-types.txt` in this
  directory (2395 `type/subtype` values as written in the registry, mixed case kept, after three
  `#` header lines).
- U32 (archive class shapes settled by O35 and O36) the two original archive probes
  disagreed over three oracle runs (see N10).
  `response_secure_coding_class_shapes` replaces the slot traversal with sorted sets of
  archived class names and keyed-object key sets. `http_secure_coding_metadata_shapes`
  isolates the MIME type, charset, content length, and HTTP version (O36). O6 covers
  property values after a round trip. The fixture capture remains quarantined because
  its serialized byte sequence varied across the oracle runs.


### URLError

- U18 the raw values: record `rawValue` of each of the 48 `URLError.Code` constants, each of the
  48 `URLError.<name>` statics (and that it equals the `Code` constant), and the value of each of
  the 49 `NSURLError…` globals and the three reason globals. Tells apart [Ovl] from [CLN] in the
  TLS range (S6) and gives `NSURLErrorFileOutsideSafeArea`.
- U19 the string constants: record `NSURLErrorDomain` and the five Swift-accessible key
  constants, including the deprecated `NSURLErrorFailingURLStringErrorKey`. This distinguishes S5
  from other values. The compiler rejected the older `NSErrorFailingURLStringKey` as unavailable,
  so the probe cannot name both constants in Swift on iOS to check D20's equality claim. It checks
  the claim through the value of `NSURLErrorFailingURLStringErrorKey` instead.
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
and URL error equality, failure URLs and reason accessors. Sampled casing comparisons cover
header spelling with opposite-case lookup and the MIME-derived extension. The registry
holdout samples both domains using different response URLs, and uses a different header value
for the field-name sweep. HTTP archive shape coverage varies the MIME type, charset, length,
and HTTP version with alternate input values. Alternate parameter values also cover
duplicate charset precedence and the precedence of literal and extended disposition filenames.
The public set covers each of these behaviors.
The protected coverage is under `conformance/holdout/`.

The public `http_iana_field_names_*` probes cover all 260 field names in U30 and test both
cases in separate responses. The public `plain_iana_media_types_*` probes cover all 2395
template values in U31 in the registry's original spelling. Both sweeps record the registry
revision date with the observed values (O33 and O34).

## Oracle answers

Each item names the golden under `conformance/goldens/Foundation/URLResponse/` it summarizes;
the golden is authoritative and the tables it holds are not repeated in full here. `u` is
`https://example.com/a/b.txt`. The TypeIndex goldens `compile_URLResponse`,
`compile_HTTPURLResponse`, `compile_URLError` and `compile_URLError_NetworkUnavailableReason`
record only that the four names compile.

### Compile probes

- Every `compile_*` probe of this area that has a golden records that it compiled. This includes
  the three probes repaired after the first oracle run:
  `compile_URLResponse_alternate_initializer` (`URLResponse(url:mimeType:expectedContentLength:textEncodingName:)`),
  `compile_HTTPURLResponse_alternate_initializer` (`HTTPURLResponse(url:statusCode:httpVersion:headerFields:)`)
  and `compile_NSErrorFailingURLStringKey`. Despite its name, that last probe now builds a
  `URLError` whose user info is keyed by `NSURLErrorFailingURLErrorKey`.

### The classes

- O1 (`class_identity`, settles U1) `NSStringFromClass` gives `NSURLResponse` and
  `NSHTTPURLResponse`; a value from each initializer has exactly the declared type.
- O2 (`plain_initializer`, settles U3) the initializer keeps URL, MIME type, length and encoding as
  given: no case change (`TEXT/HTML`, `UTF-8` kept), an empty string stays empty, `Int.max` and
  `-5` are kept as the length. One exception: a `nil` MIME type reads back as
  `application/octet-stream`; a `nil` encoding stays `nil`. `suggestedFilename` was `b.txt` in
  every case.
- O3 (`plain_filename`, settles U4) `suggestedFilename` of a plain response, over the eleven URLs
  of U4 and the six MIME types `text/html`, `text/plain`, `application/json`, `image/png`,
  `application/octet-stream`, `nil`:
  - a last path component that has an extension is used unchanged whatever the MIME type
    (`b.txt`, `x.json` from the file URL, `✓.txt` percent-decoded from `%E2%9C%93.txt`);
  - a component with no extension gets the extension of the MIME type: `.html`, `.txt`,
    `.json`, `.png` for the first four, nothing for `application/octet-stream` and for `nil`
    (`b.html` … `b`);
  - with an empty path (`https://example.com/` and `https://example.com`) the host is used,
    then the same extension rule (`example.com.html`, …, `example.com`); the host
    `exa%20mple.com` gives `exa mple.com` (percent-decoded);
  - `https://example.com/a/` gives `a` plus the extension;
  - `data:,hello` gives `,hello` plus the extension;
  - `:` is replaced by `_` (`a:b` gives `a_b` plus the extension);
  - a leading dot is removed and the rest counts as having no extension (`.hidden` gives
    `hidden.html`, …, `hidden`).
- O3a (`plain_mime_filename_extension`, extends O3) for a path ending in `b` with
  MIME types `text/css`, `image/jpeg`, `application/pdf`, `application/zip`, and
  `text/csv`, the extensions are `.css`, `.jpeg`, `.pdf`, `.zip`, and `.csv`.
  An input of `x/y` gives `b` unchanged.
- O3b (`plain_mime_filename_extension_additional`, extends O3a) for a path ending in
  `download`, MIME types `image/gif`, `image/webp`, `audio/mpeg`, `video/mp4`, and
  `application/xml` append `.gif`, `.webp`, `.mp3`, `.mp4`, and `.xml` respectively.
  The two synthetic types in the golden leave `download` unchanged.
- O3c (`plain_mime_filename_extension_registered`, extends O3b) records additional
  preferred extensions, including `.svg` for `image/svg+xml` and `.js` for
  `text/javascript`. The sample includes `application/wasm`, `application/rtf`,
  `font/woff2`, and `text/markdown`, each leaving `download` unchanged.
- O4 (`plain_equality`, `http_equality`, settles U5) for every recorded pair, including a pair
  built from identical inputs, `==` and `isEqual(_:)` were `false` and the two `hash` values
  differed: equality of both classes is object identity on the simulator, against S1's
  value comparison. The `HTTPURLResponse` pairs (identical, other status, other header value,
  other HTTP version, a plain `URLResponse` with the same four values) all gave `false`.
- O5 (`plain_copy`, `http_copy`, settles U6) `copy()` returns the same object (`===` is `true`)
  for both classes, with all values unchanged.
- O6 (`plain_secure_coding`, `http_secure_coding`, settles U7) `supportsSecureCoding` is `true`;
  a secure keyed archive round trip succeeds and keeps every property, `statusCode` and
  `allHeaderFields`. The archived response object does not use S1's `NS.<property>` keys: its
  keys are `$0`, `$1`, `$2` (plain) or `$0` … `$4` (HTTP), `$class`, and
  `__nsurlrequest_proto_prop_obj_0` … `__nsurlrequest_proto_prop_obj_6`; the other archived
  objects carry the URL (`NS.base`, `NS.relative`), a dictionary (`NS.keys`, `NS.objects`) and a
  string (`NS.string`). The golden records only the key sets; what each slot holds is not
  recorded.
- O7 (`http_status`, part of U8) with HTTP version `HTTP/1.1` and no header fields, no status
  code gave `nil`. The stored `statusCode`: `-1` → `1023`, `0` → `0`, `99` → `99`, `100`,
  `200`, `599`, `600`, `999`, `1000` unchanged, `Int.max` → `1023`, `Int.min` → `0`. Every
  answer fits the low ten bits of the input. `http_status_reduction` adds `1023`, `1024`,
  `1025`, `2047`, `2048`, `-2`, `-1024`, `-1025`, giving `1023`, `0`, `1`,
  `1023`, `0`, `1022`, `0`, `1023` respectively. The implementation uses
  reduction modulo 1024 for the entire Int domain.
- O8 (`http_version`, rest of U8) the HTTP versions `nil`, `""`, `HTTP/1.1`, `HTTP/2`, `garbage`,
  each with header fields `nil` and `[:]`, all gave a response with status `200`.
- O9 (`http_header_spelling`, `http_header_types`, settles U9 and U17) `allHeaderFields` has 17
  keys, all `String` keys with `String` values, each with its input value. Names in a fixed set
  are rewritten to a canonical spelling: `content-type` → `Content-Type`, `CONTENT-LENGTH` →
  `Content-Length`, `etag` → `Etag`, `www-authenticate` → `Www-Authenticate`, `set-cookie` →
  `Set-Cookie`, `last-modified` → `Last-Modified`, `cache-control` → `Cache-Control`. The other names in this sample
  are kept exactly as given: `x-custom-thing`, `X-UPPER`, `content-md5`, `te`, `dnt`,
  `my_header`, `a-b-c`, `x`, the empty name, and `Has Space`. So S2's capitalization of every
  word does not hold. O34 records the spelling table over [IANA-F].
- O9a (`http_header_spelling_isolated`, extends O9) both lower- and upper-case inputs
  produce the keys `Accept`, `Content-Encoding`, `Content-Disposition`, `Date`, `Expires`,
  `Host`, `Location`, `Server`, `User-Agent`, `Vary`, `Connection`, `Transfer-Encoding`,
  `Content-Language`, `Pragma`, and `Age` in one-field responses. `allow` and `ALLOW`
  retain their input spelling.
- O9b (`http_header_spelling_standard`, extends O9a) lower- and upper-case inputs
  produce the same canonical key for recorded names such as `Accept-Encoding`,
  `If-None-Match`, `Sec-WebSocket-Accept`, and `Strict-Transport-Security`. The recorded
  `if-match`, `content-range`, and `retry-after` inputs keep their original case in both
  forms. The mixed-case input `eTaG` produces `Etag`. The golden records each sampled input
  and output spelling.
- O10 (`http_header_collisions`, settles U10) for both pairs (`X-foo`/`X-Foo` and
  `content-type`/`Content-Type`), `allHeaderFields` keeps one key and one of the two input
  values, and every lookup returns that retained input value.
- O11 (`http_header_lookup`, settles U11) with fields `Content-Type: text/html`,
  `X-Spaces: "  padded  "`, `X-Empty: ""`: `content-type`, `CONTENT-TYPE` and `Content-Type`
  find `text/html`; `content-typ`, the empty name and ` content-type` (leading space) give
  `nil`; `x-spaces` gives the value with its spaces kept; `x-empty` gives `""`. The lookup
  ignores case and nothing else.
- O12 (`http_content_type`, settles the first half of U12) `(mimeType, textEncodingName)` for
  each `Content-Type` value:
  - `text/html` → (`text/html`, `nil`);
  - `text/html; charset=UTF-8` → (`text/html`, `utf-8`);
  - `Text/HTML;Charset="ISO-8859-1"` → (`text/html`, `"iso-8859-1"` with the quotes kept):
    both are lower-cased, the parameter name is matched without case, quotes are not removed;
  - `application/json;charset=utf-8;q=1` → (`application/json`, `utf-8`);
  - `text/plain; charset=` and `text/plain; foo=bar` → (`text/plain`, `nil`);
  - `"text/plain"` → (`"text/plain"` with the quotes, `nil`);
  - `text/plain\;x` → (`text/plain\` with the backslash, `nil`): the split at `;` ignores the
    backslash;
  - `;charset=utf-8` → (`nil`, `utf-8`);
  - `  text/css  ` → (`text/css`, `nil`): surrounding spaces are trimmed;
  - `multipart/form-data; boundary="a;b"` → (`multipart/form-data`, `nil`);
  - the empty value → (`nil`, `nil`); `garbage` → (`garbage`, `nil`);
  - `http_charset_precedence` returns the first charset when both parameters have nonempty
    values, for UTF-8 and ISO-8859-1 in either order.
- O13 (`http_content_type_missing`, second half of U12) an `HTTPURLResponse` with no header
  fields has `mimeType` and `textEncodingName` `nil` for each of the eleven URLs of U4, even
  `.txt` and `.json` paths: no type is guessed, and unlike O2 no `application/octet-stream`.
- O14 (`http_content_length`, settles U13) `expectedContentLength` for the `Content-Length`
  values `"0"`, `"12"`, `" 12 "`, `"+12"`, `"-3"`, `"12abc"`, `"9223372036854775807"`,
  `"9223372036854775808"`, `""` and no field: `0`, `12`, `12`, `12`, `-1`, `12`,
  `9223372036854775807`, `9223372036854775807`, `0`, `-1`. The parse is lenient: spaces and a
  `+` are accepted, digits are read up to the first other character, an overflow saturates at
  `Int64.max`, the empty string gives `0`, a negative number gives `-1`, and a missing field gives
  `-1`.
- O15 (`http_disposition_filename`, settles U14) with URL `https://example.com/download`,
  `suggestedFilename` without and with `Content-Type: text/plain`:
  - `filename="report.pdf"` and `filename=report.pdf` → `report.pdf` (both);
  - `filename="a/b/c.txt"` → `a_b_c.txt`; `filename="../x.txt"` → `_x.txt` (separators become
    `_`, then the leading dots are removed);
  - `filename=""` and a bare `attachment` → `download` / `download.txt`: the last path
    component of the URL, with the MIME type's extension;
  - `filename*=UTF-8''%E2%9C%93.txt` → `✓.txt`; `FILENAME="up.txt"` → `up.txt`;
  - `filename="a\"b.txt"` → `a"b.txt` (the backslash escape is resolved);
  - a header name that already has an extension never gets the MIME type's extension;
  - `http_disposition_precedence` selects the UTF-8 extended filename over the literal
    filename in both orders, returning `cafe` followed by U+0301 and `.txt`.
- O16 (`http_status_text_0` … `http_status_text_9`, `http_status_text_outside`, settles U15) the
  text of `localizedString(forStatusCode:)` for every code 0 through 999 and for `-1`, `1000`,
  `1001`, `Int.max`, `Int.min`, in the oracle's pinned locale. This is a table (R68): the goldens
  hold it whole and an implementation takes it from them, not from a rule. Its shape: specific
  lower-case texts for 100–101, 200–206, 300–305, 307, 400–417 and 500–505; every other code
  of 100–199 gives a generic informational text, of 200–299 a generic success text, of 300–399
  a generic redirection text, of 400–499 a generic client-error text, of 500–599 a generic
  server-error text; every code below 100, from 601 up, and every code outside 0…999 gives the
  same text as the generic 5xx one; code 600 alone gives the empty string.
- O17 (`response_description`, settles U16) `description` with the address replaced by a token:
  for a plain response, the class name and address in angle brackets followed by the URL in
  braces, the same whether MIME type, length and encoding are set or `nil`; for an
  `HTTPURLResponse` the same followed by a second brace group with the status code and the
  headers printed as an old-style property-list dictionary whose values are one-element arrays.
  The golden holds the exact texts, line breaks and indentation included.

### URLError

- O18 (`error_code_values_0` … `error_code_values_36`, settles U18 except the reason globals) for
  each of the 48 codes, `URLError.Code.<name>.rawValue`, `URLError.<name>.rawValue` and
  `NSURLError<Name>` are equal; the golden gives each number (for example `cancelled`
  `-999`, `timedOut` `-1001`, `appTransportSecurityRequiresSecureConnection` `-1022`,
  `clientCertificateRequired` `-1206`, `downloadDecodingFailedToComplete` `-3007`). The golden
  is the table.
- O19 (`error_other_integers`) the three cancellation reason globals are `0`, `1`, `2`
  (`UserForceQuitApplication`, `BackgroundUpdatesDisabled`, `InsufficientSystemResources`), and
  `NSURLErrorFileOutsideSafeArea` is `-1104`.
- O20 (`error_reason_raw_values`, settles U20) both reason enumerations number their cases from
  `0` in declaration order; `ultraConstrained` is `3`. `init(rawValue:)` accepts `0`…`2` for the
  background reason and `0`…`3` for the network reason and gives `nil` for `-1`, `4`, `5` (and
  `3` for the background reason).
- O21 (`error_initializer`, part of U21) `URLError.errorDomain` is `NSURLErrorDomain`. `code`
  and `errorCode` equal the raw value, including `12345`. `userInfo` and `errorUserInfo` are equal
  and hold exactly the input entries with their types (a `URL` under `NSErrorFailingURLKey`, a
  `String` under `NSErrorFailingURLStringKey` and under `NSLocalizedDescription`); no key is added.
  These are the key strings of `NSURLErrorFailingURLErrorKey`,
  `NSURLErrorFailingURLStringErrorKey` and `NSLocalizedDescriptionKey`.
- O21a (`error_string_constants`, settles U19) `NSURLErrorDomain` is `"NSURLErrorDomain"`;
  `NSURLErrorFailingURLErrorKey` is `"NSErrorFailingURLKey"`; `NSURLErrorFailingURLStringErrorKey`
  is `"NSErrorFailingURLStringKey"`. That string is the name of the older constant, which agrees
  with D20 and S5. `NSURLErrorFailingURLPeerTrustErrorKey`,
  `NSURLErrorBackgroundTaskCancelledReasonKey` and `NSURLErrorNetworkUnavailableReasonKey` are
  each their own name.
- O22 (`error_failing_url`, part of U21) `failingURL` is the `URL` under its key and `nil` when
  the key is missing or holds a `String`; `failureURLString` is the `String` under its own key
  and `nil` when that key is missing or holds a number; neither reader falls back to the other
  key.
- O23 (`error_reason_accessors`, part of U21) with both reason keys set to the same value on
  errors with codes `cancelled`, `notConnectedToInternet` and `badURL`: the readers do not depend
  on the code (the `badURL` error gives the same answer as the matching code). Value `nil` → both
  `nil`; `0` → `0` and `0`; `2` → `2` and `2`; `3` → background `nil`, network `3`; `99` → both
  `nil`; `NSNumber(1)` → `1` and `1`; the string `"1"` → both `nil`.
- O24 (`error_resume_data`) `downloadTaskResumeData` and `uploadTaskResumeData` read `Data` under
  the keys `NSURLSessionDownloadTaskResumeData` and `NSURLSessionUploadTaskResumeData`; each
  reads only its own key, and a `String` under the key gives `nil`.
- O25 (`error_bridge_from_nserror`, settles the second half of U24) an `NSError` in
  `NSURLErrorDomain` with code `-1001` casts to `URLError`, keeping the code and the user info;
  one in the domain `Other` gives `nil` from `as? URLError`, and the process continues.
- O26 (`error_bridge_to_nserror`, settles U25) `URLError(.badURL) as NSError` has domain
  `NSURLErrorDomain`, code `-1000`, and an empty user info; a `URLError` with user info keeps
  exactly those keys.
- O27 (`error_localized_text_0` … `error_localized_text_48`, settles U26) for every one of the 48
  codes, `NSURLErrorFileOutsideSafeArea` and the codes `0`, `-2`, `-998`, `-1023`, `-9999`:
  `localizedDescription` of the `URLError` and of the bridged `NSError` is the generic
  Foundation text that names the domain `NSURLErrorDomain` and the code number, with a typographic
  apostrophe; it is the same with `NSURLErrorFailingURLErrorKey` set (the URL does not enter
  the text); with `NSLocalizedDescriptionKey` set it is that value. `localizedFailureReason` and
  `localizedRecoverySuggestion` are `nil` in every case. The goldens hold each text whole.
- O28 (`error_equality`, settles U27) equal codes with equal user info: `==` `true`, hashes equal;
  equal codes with different user info: `==` `false`, hashes equal; different codes: `==`
  `false`, hashes differ. Equality compares the user info, the hash does not.
- O29 (`error_code_equality`, settles U28) `Code(rawValue: -999) == .cancelled` and their hashes
  agree; `Code(rawValue: 12345)` is accepted, keeps `12345`, differs from `.cancelled` and
  round-trips through `init(rawValue:)`.
- O30 (`error_description`, settles U29) the golden records `description` and
  `String(reflecting:)` of `URLError(.cancelled)` (the wrapped `NSError` in a `_nsError:` label,
  `(null)` as its description), of `URLError.Code.cancelled` (`Code(rawValue: -999)`) and of
  `NetworkUnavailableReason.cellular` (`cellular`), the reflecting forms with the module and
  type prefix.

### Registry sweeps and archive shapes

- O33 (`plain_iana_media_types_0000` through `plain_iana_media_types_2320`, settles U31)
  records 105 preferred extensions and 2290 unchanged filenames for the 2026-12-10
  snapshot. `plain_mime_filename_case` records equal results for both spellings of every
  sampled type. O3c separately records extensions for six types outside the snapshot:
  `application/x-7z-compressed`, `application/x-tar`, `audio/wav`, `audio/wave`,
  `audio/x-wav`, and `video/webm`.
- O34 (`http_iana_field_names_000` through `http_iana_field_names_195`, settles U30)
  records 53 common spellings for both cases in the 2026-11-02 snapshot. The other
  207 names retain the supplied spelling in both cases. Opposite-case lookup finds
  the value for every name. `http_header_spelling_lookup_case` records both behaviors
  on the sample.
- O35 (`response_secure_coding_class_shapes`, supplements O6 and U32) records
  `NSURL` and `NSURLResponse` for the plain archive, and `NSHTTPURLResponse`,
  `NSMutableDictionary`, and `NSURL` for the HTTP archive. The plain response object's
  keys match O6. The HTTP response in this observation has no MIME type or text encoding,
  and its response object has protocol keys 0 through 4. The O6 HTTP archive contains
  both MIME type and text encoding and additionally has protocol keys 5 and 6 and an
  object with an `NS.string` key.
- O36 (`http_secure_coding_metadata_shapes`, extends O35) records HTTP protocol
  keys 0 through 4 when Content-Type is absent or contains only a charset. A MIME
  type, with or without a charset, adds both protocol keys 5 and 6 and a
  `NSMutableString` object with an `NS.string` key. These shapes are the same
  with and without Content-Length and with and without an HTTP version in the
  recorded cases.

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
- N3 `compile_URLError_failureURLPeerTrust` compiles on the oracle and confirms the
  documented `SecTrust?` property type. The Nashi target judge reports a build
  error at `import Security` because that module is unavailable. The probe's
  signature assertion depends on `SecTrust` itself, so the probe stays unchanged
  until the target provides Security and declares the property. The probe has
  no entry in `conformance/PASSING.txt`. Accessor behavior remains unverified.
- N4 U23 requires the undocumented URL error code matcher. U24 and U25 use Swift's cast syntax.
- N5 The oracle build log records the diagnostics for the obsoleted initializer spellings and
  `NSErrorFailingURLStringKey` (see Scope). The current probe format records values after a
  successful build and treats a compiler rejection as a build error. Diagnostic goldens would
  require harness support for expected compiler failures. The existing compile goldens check
  the supported spellings.
- N6 (settled by O21a.)
- N7 (settled by O7 and `http_status_reduction`.)
- N8 O34 settles the dated header sweep. Mixed-case spellings beyond O9b can be checked
  by repeating O34 with alternating letter case.
- N9 O33 settles the dated MIME sweep. Probe upper-case forms of the registered types
  outside the O33 casing sample to verify the case-insensitive lookup across the full
  snapshot. Unobserved unregistered types leave the name unchanged.
- N10 O6 records archive key sets and property round trips.
  `plain_secure_coding_fixture_capture` stays quarantined because three runs disagreed on the
  serialized bytes. Clearing quarantine under §7.2 requires three matching oracle runs.
  For this fixture, the recorded value is the original archive used as fixed decode input.
  Normalizing the capture changes that input, and local round trips cannot establish interchange.
  See `docs/known-gaps.md` for the quarantine disposition.
  `response_secure_coding_slot_values` was discarded after the same three-run failure.
  Its replacement records class names and key sets without slot order or UIDs (O35).
  O36 establishes when protocol keys 5 and 6 and a mutable string occur in
  the sampled HTTP archives. Nashi encodes the HTTP MIME type as that mutable
  string. The class and key sets do not identify what individual slots hold.
  Per-slot values and archive interchange remain unverified.
- N11 O14 records decimal strings. Probe Content-Length with a nonfinite spelling, a
  fraction, and a nonnumeric prefix to distinguish prefix parsing from strict validation.
  For reason accessors, probe boxed NaN, infinity, fractions, and integers outside Int.
- N12 O16 records the pinned English locale. To establish behavior in another locale, record
  at least a specific status, a generic status, and the empty result for status 600.
- N13 Probe duplicate `charset` attributes with an empty first value, quoted filenames
  with leading and trailing spaces, and an extended filename in a charset other than UTF-8.
  Probe a literal filename with a precomposed accented character to check whether the
  decomposition observed for an extended filename in O15 also applies to literal filenames.
- N14 O3 always finds a URL path component or a host. Probe an empty relative URL and a
  hostless URL with an empty path to check the documented `unknown` fallback.
