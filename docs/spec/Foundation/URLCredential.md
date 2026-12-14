<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/URLCredential

Spec memo for the classes `URLCredential` (with its enum `URLCredential.Persistence`),
`URLProtectionSpace` (with its 15 string constants of protocols, proxy types and authentication
methods) and `URLAuthenticationChallenge`, and the protocol `URLAuthenticationChallengeSender`
(BACKLOG.md `## M4`, ADR-0142). Every statement under "Documented behavior" is an own-words summary
of the cited page; nothing is quoted. "Questions posed to the oracle" lists what the pages leave
open, each item with the inputs that tell the possible answers apart.

None of these objects needs the network to be made: a probe builds credentials, protection spaces
and challenges with their public initializers and reads them back. `URLCredentialStorage` is not in
this area (it keeps its own entry in `Foundation/TypeIndex`).

## Sources

Fetched 2026-12-14, one page at a time, more than one second apart, as the page data the
documentation site renders (`https://developer.apple.com/tutorials/data/documentation/<path>.json`
for the page `https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is in
`api-docs/Foundation.json` under `url`. The Objective-C names in the declarations come from the
Objective-C variant those pages carry.

| Tag | Source |
|---|---|
| [Cred] | https://developer.apple.com/documentation/foundation/urlcredential (overview, topics, inheritance, conformances) |
| [CInit] | https://developer.apple.com/documentation/foundation/urlcredential/init(user:password:persistence:) |
| [CUser] | https://developer.apple.com/documentation/foundation/urlcredential/user |
| [CPw] | https://developer.apple.com/documentation/foundation/urlcredential/password |
| [CHas] | https://developer.apple.com/documentation/foundation/urlcredential/haspassword |
| [CPers] | https://developer.apple.com/documentation/foundation/urlcredential/persistence-swift.property |
| [CCert] | https://developer.apple.com/documentation/foundation/urlcredential/certificates |
| [CId] | https://developer.apple.com/documentation/foundation/urlcredential/identity |
| [CTrust] | https://developer.apple.com/documentation/foundation/urlcredential/init(trust:) and .../init(fortrust:) |
| [CIdInit] | https://developer.apple.com/documentation/foundation/urlcredential/init(identity:certificates:persistence:) |
| [CCoder] | https://developer.apple.com/documentation/foundation/urlcredential/init(coder:) |
| [Pers] | https://developer.apple.com/documentation/foundation/urlcredential/persistence-swift.enum and the pages of its four cases and `init(rawvalue:)` |
| [Space] | https://developer.apple.com/documentation/foundation/urlprotectionspace (overview, topics, conformances) |
| [SInit] | https://developer.apple.com/documentation/foundation/urlprotectionspace/init(host:port:protocol:realm:authenticationmethod:) |
| [SProxy] | https://developer.apple.com/documentation/foundation/urlprotectionspace/init(proxyhost:port:type:realm:authenticationmethod:) |
| [SProps] | the pages `authenticationmethod`, `host`, `port`, `protocol`, `proxytype`, `realm`, `receivescredentialsecurely`, `isproxy()`, `init(coder:)` under https://developer.apple.com/documentation/foundation/urlprotectionspace/ |
| [SDN] | https://developer.apple.com/documentation/foundation/urlprotectionspace/distinguishednames |
| [STrust] | https://developer.apple.com/documentation/foundation/urlprotectionspace/servertrust |
| [Proto] | https://developer.apple.com/documentation/foundation/nsurlprotectionspace-protocol-types and the pages of its three constants |
| [PxT] | https://developer.apple.com/documentation/foundation/nsurlprotectionspace-proxy-types and the pages of its four constants |
| [AuthM] | https://developer.apple.com/documentation/foundation/nsurlprotectionspace-authentication-method-constants and the pages of its eight constants |
| [Chal] | https://developer.apple.com/documentation/foundation/urlauthenticationchallenge (overview, topics, conformances) |
| [ChInit] | https://developer.apple.com/documentation/foundation/urlauthenticationchallenge/init(protectionspace:proposedcredential:previousfailurecount:failureresponse:error:sender:) |
| [ChCopy] | https://developer.apple.com/documentation/foundation/urlauthenticationchallenge/init(authenticationchallenge:sender:) |
| [ChProps] | the pages `protectionspace`, `proposedcredential`, `previousfailurecount`, `failureresponse`, `error`, `sender`, `init(coder:)` under https://developer.apple.com/documentation/foundation/urlauthenticationchallenge/ |
| [Send] | https://developer.apple.com/documentation/foundation/urlauthenticationchallengesender and the pages of its five methods |

The Swift toolchain's corelibs Foundation (swiftlang/swift-corelibs-foundation) has Linux versions
of these classes; they are not the iOS implementation, and nothing in this memo rests on them.

## Scope

### The declarations

`api-docs/Foundation.json` holds 109 entries with `"area": "Foundation/URLCredential"`: the four type
entries `URLCredential`, `URLProtectionSpace`, `URLAuthenticationChallenge` and
`URLAuthenticationChallengeSender`, which move here from `Foundation/TypeIndex` (ADR-0131 Decision 1,
ADR-0142, ADR-0186), and 105 entries for their members:

- `URLCredential`: three initializers besides `init(coder:)`, six properties, the three coding and
  copying requirements (`copy(with:)`, `encode(with:)`, `supportsSecureCoding`) and 11 conformances
  [Cred]; `URLCredential.Persistence` with four cases, `init(rawValue:)`, `rawValue` and six
  conformances [Pers].
- `URLProtectionSpace`: two initializers besides `init(coder:)`, nine properties, `isProxy()`, the
  three coding and copying requirements and 11 conformances [Space]; the 15 global constants
  [Proto][PxT][AuthM].
- `URLAuthenticationChallenge`: two initializers besides `init(coder:)`, six properties,
  `encode(with:)`, `supportsSecureCoding` and 10 conformances [Chal] (the page lists no
  `NSCopying`).
- `URLAuthenticationChallengeSender`: five methods, of which `performDefaultHandling(for:)` and
  `rejectProtectionSpaceAndContinue(with:)` are optional requirements [Send].

### What Nashi declares

The three classes and the sender protocol are implemented in
`Sources/Foundation/URLCredential/URLCredential.swift`. `SecTrust`, `SecIdentity` and
`SecCertificate` belong to the `Security` module, which the target lacks and M4 does not bring
(ADR-0196). The members that depend on that module are `init(trust:)`,
`init(identity:certificates:persistence:)`, `URLCredential.identity` and
`URLProtectionSpace.serverTrust`. They keep their `api-docs` entries, because each is documented,
but they stay undeclared on the target. A block guarded by `canImport(Security)` is not compiled
there and does not count as a declaration. The probes that name these members fail to compile on
the target. They stay unskipped and unedited, are named in `docs/known-gaps.md` with the `Security`
module, and are the stated exception to this area's target-pass goal. `certificates` (`[Any]`) and
`distinguishedNames` (`[Data]?`) name no Security type and are declared. For locally constructed
password credentials and protection spaces, `certificates` is empty and `distinguishedNames` is
nil (U-C3, U-S6).

For the day the target has `Security`: the oracle records `identityIsNil: true` for a password
credential in `c_identity_password`, consistent with [CId]. The `identity` getter then answers nil
for such a credential. Only operations that need a real client identity, such as building an
identity-backed credential, are left unimplemented.

### Not in this area

- `URLCredentialStorage` and the storing side of persistence (keychain, `synchronizable`): a later
  item; this area only records the `persistence` value a credential carries.
- Delivery of real challenges by `URLSession` (`urlSession(_:task:didReceive:completionHandler:)`)
  and `URLSession.AuthChallengeDisposition`: they belong to `Foundation/URLSession` and need a
  server.

## Documented behavior

### URLCredential

- A credential holds what one kind of authentication needs: a user name and password, a client
  certificate identity, or an accepted server trust, plus how long it should be kept [Cred].
- The class inherits from `NSObject` and conforms to `CVarArg`, `CustomDebugStringConvertible`,
  `CustomStringConvertible`, `Equatable`, `Hashable`, `NSCoding`, `NSCopying`, `NSObjectProtocol`,
  `NSSecureCoding`, `Sendable` and `SendableMetatype` [Cred]. No page says what equality, hashing,
  copying or the description compare or show (U-E, U-D).
- `init(user:password:persistence:)` makes a password credential with the given user, password and
  persistence. With `.permanent` the credential is put in the keychain, with `.synchronizable` also
  on the user's other devices [CInit]. The page does not say whether creating the credential alone
  stores it, or whether that happens only when it is used or handed to `URLCredentialStorage`
  (Not probed).
- `user` and `password` are optional strings [CUser][CPw]. Reading `password` may ask the user for
  keychain access; `hasPassword` reports whether a password exists without fetching it, and a
  keychain-backed credential can answer `true` there while `password` gives `nil` [CPw][CHas].
- `persistence` is the setting the credential was made with [CPers].
- Permanent storage applies only to password credentials; TLS credentials are never stored
  permanently [Cred].
- `certificates` holds the intermediate certificates (`SecCertificate`) of a client certificate
  credential; the page says the value is `nil` for any other credential, while the declared type
  is a non-optional array [CCert] (U-C3).
- `identity` is `nil` for a credential that is not a client certificate credential [CId].
- `init(identity:certificates:persistence:)` ignores its persistence argument; `forSession` is the
  value that matches what happens [CIdInit]. `init(trust:)` wraps a server trust the caller has evaluated [CTrust]. The iOS oracle
  compiler reported that Swift 3 renamed `init(forTrust:)` to `init(trust:)`. The compile probe
  with the historical spelling in its ID now checks the current call syntax.

### URLCredential.Persistence

Cases `none` (not stored), `forSession` (kept for this session), `permanent` (kept in the
keychain) and `synchronizable` (iOS 6; also shared with the user's other devices); a failable
`init?(rawValue: UInt)`. It conforms to `BitwiseCopyable`, `Equatable`, `Hashable`,
`RawRepresentable`, `Sendable`, `SendableMetatype` [Pers]. On iOS the stored credentials go into
the app's keychain [Pers]. The integers are not documented (U-K1).

### URLProtectionSpace

- A protection space is the set of matching constraints (host, port, protocol, realm,
  authentication method) that select a credential [Space].
- Plain `init()` always gives `nil`; one of the two documented initializers must be used [Space].
- `init(host:port:protocol:realm:authenticationMethod:)`: a port of 0 means the protocol's default
  port (80 for HTTP); the protocol is a URL scheme such as `http`; the realm may be `nil`; a `nil`
  method means `NSURLAuthenticationMethodDefault` [SInit]. Whether 0 is replaced at creation or
  kept and read back as 0 is not stated (U-S2).
- `init(proxyHost:port:type:realm:authenticationMethod:)` makes a proxy space; `type` is one of the
  proxy type constants; port 0 and a `nil` method as above [SProxy].
- `authenticationMethod` (non-optional `String`), `host`, `port`, `realm` (`nil` when none was
  set; mostly used with HTTP and HTTPS) [SProps].
- `protocol` is `nil` for a proxy space; `proxyType` is `nil` for a space that is not a proxy
  [SProps].
- `receivesCredentialSecurely` reports whether credentials for the space can be sent securely
  [SProps]; the rule (scheme, method, proxy type) is not stated (U-S4).
- `isProxy()` has no description on its page [SProps] (U-S3).
- `distinguishedNames` is `nil` unless the method is client certificate; otherwise it holds the
  acceptable issuers in DER [SDN]. `serverTrust` is `nil` unless the method is server trust
  [STrust].
- Conformances as for `URLCredential` [Space].

### The constants

- Protocols [Proto]: `NSURLProtectionSpaceHTTP`, `NSURLProtectionSpaceHTTPS`,
  `NSURLProtectionSpaceFTP` (deprecated in iOS 18.4).
- Proxy types [PxT]: `NSURLProtectionSpaceHTTPProxy`, `NSURLProtectionSpaceHTTPSProxy`,
  `NSURLProtectionSpaceFTPProxy` (deprecated in iOS 18.4), `NSURLProtectionSpaceSOCKSProxy`.
- Authentication methods [AuthM]: `NSURLAuthenticationMethodDefault`, `...HTTPBasic`,
  `...HTTPDigest`, `...HTMLForm` (never issued by the loading system; for storing credentials of a
  form login), `...Negotiate` (Kerberos or NTLM), `...NTLM`, `...ClientCertificate` (iOS 3; any
  protocol), `...ServerTrust` (iOS 3; any protocol, mostly to override TLS chain validation).
- No page gives any of the 15 string values (U-K2).

### URLAuthenticationChallenge

- A challenge carries what a client needs to answer a server's demand for authentication; at its
  core is a protection space [Chal].
- It inherits from `NSObject` and conforms to `CVarArg`, `CustomDebugStringConvertible`,
  `CustomStringConvertible`, `Equatable`, `Hashable`, `NSCoding`, `NSObjectProtocol`,
  `NSSecureCoding`, `Sendable`, `SendableMetatype` [Chal].
- `init(protectionSpace:proposedCredential:previousFailureCount:failureResponse:error:sender:)`
  makes a challenge with the given values; the failure count counts earlier failures of the
  request across all protection spaces; the response and error may be `nil` [ChInit].
- `init(authenticationChallenge:sender:)` copies an existing challenge with a new sender [ChCopy].
- `protectionSpace`, `proposedCredential` and `failureResponse` are declared `@NSCopying`
  [ChProps]: the challenge keeps copies, so whether the object read back is the one passed in is a
  question (U-H2). `proposedCredential` is `nil` when there is no default credential; after a
  failure it is the last credential that failed [ChProps].
- `failureResponse` and `error` are `nil` when the protocol does not use them [ChProps].
- `sender` is optional; with `URLSession` it is informational only [ChProps].

### URLAuthenticationChallengeSender

A protocol for the legacy `NSURLConnection` and `NSURLDownload` APIs, refining `NSObjectProtocol`
and `Sendable`, with `use(_:for:)`, `continueWithoutCredential(for:)`, `cancel(_:)` and the optional
`performDefaultHandling(for:)` and `rejectProtectionSpaceAndContinue(with:)`; using a credential or
continuing without one has no effect on a challenge already handled [Send]. A probe implements it
with its own `NSObject` subclass that records calls; the challenge itself never calls the sender
(U-H5).

## Means of observation

A probe reads back values: each property of a credential, protection space and challenge; whether
a value is `nil`; `rawValue` integers; the strings of the constants; `==`, `isEqual(_:)` and whether
two `hash` values are equal (recorded as a truth, never the hash itself); `===` identity of objects
read back against the objects passed in; `type(of:)` names of copies and of decoded objects; and
for coding, the result of `NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding: true)`
followed by `NSKeyedUnarchiver.unarchivedObject(ofClass:from:)` (each property of the result, and
whether it is `nil`). The round-trip probes avoid recording archive bytes: they need not be stable between runs
(the `Foundation/URLResponse` quarantine shows that). The sender in a probe is a probe-defined
`NSObject` subclass conforming to `URLAuthenticationChallengeSender`.

No probe uses `.permanent` or `.synchronizable` with a credential handed to `URLCredentialStorage`;
making such a credential with the initializer alone is allowed (see Not probed).

## Questions posed to the oracle

Unspecified: confirm with a probe. Each item names the inputs and the answers a probe tells apart.

### C: URLCredential

- U-C1. `URLCredential(user: "u", password: "p", persistence: p)` for each of the four cases:
  `user`, `password`, `hasPassword`, `persistence` read back (the same case, or `forSession` for
  some).
- U-C2. Empty strings: user `""` with password `"p"`, user `"u"` with password `""`, both `""`:
  `user` (`""` or `nil`), `password` (`""` or `nil`), `hasPassword` (true or false). Non-ASCII and
  long values (user `"ü"`, a 1000-character password): read back unchanged or not.
- U-C3. `certificates` of a password credential: `[]` (count 0) or something else; `identity` is
  not declared on the target (Scope) and is probed only on the oracle, as `nil` or not.
- U-C4. `URLCredential.supportsSecureCoding`: true or false.

### K: raw values and constants

- U-K1. `rawValue` of `none`, `forSession`, `permanent`, `synchronizable`;
  `URLCredential.Persistence(rawValue:)` for 0, 1, 2, 3, 4 and `UInt.max`: a case or `nil`.
- U-K2. The string of each of the 15 constants. The domain is the fixed list of documented
  constants, which no rule generates; it must be recorded whole, one value per constant.

### S: URLProtectionSpace

- U-S1. `URLProtectionSpace(host: "example.com", port: 443, protocol: NSURLProtectionSpaceHTTPS,
  realm: "r", authenticationMethod: NSURLAuthenticationMethodHTTPBasic)`: every property, and
  `isProxy()`.
- U-S2. Defaults. Port 0 with protocol `http`, `https`, `ftp`, `"x-unknown"` and `nil`: `port`
  read back (0, 80, 443, 21, ...). Authentication method `nil`: `authenticationMethod` read back
  (the string of `NSURLAuthenticationMethodDefault`, `""`, or other). Realm `nil`: `realm` `nil`.
  Protocol `nil`: `protocol` `nil` or `""`.
- U-S3. Proxy spaces: `URLProtectionSpace(proxyHost: "proxy.example.com", port: 8080, type: t,
  realm: nil, authenticationMethod: nil)` for each of the four proxy types and `nil`: `host`,
  `port` (and port 0 for each type), `protocol`, `proxyType`, `isProxy()`. A host space made with
  a proxy type string as its protocol (`protocol: NSURLProtectionSpaceHTTPProxy`): `isProxy()`.
- U-S4. `receivesCredentialSecurely` for: `http` with each method of [AuthM], `https` with
  `HTTPBasic`, each proxy type with `HTTPBasic` and with `HTTPDigest`, protocol `nil`.
- U-S5. Letter case and form: host `"Example.COM"`, protocol `"HTTPS"`, realm with spaces and
  non-ASCII: read back unchanged, lowercased, or other. Negative port `-1`: read back.
- U-S6. `distinguishedNames` for methods `ClientCertificate`, `ServerTrust`, `HTTPBasic` on a
  space made with the initializer: `nil`, `[]` or other.
- U-S7. `URLProtectionSpace.supportsSecureCoding`.

### E: equality, hashing and copying

- U-E1. Two credentials from the same user, password and persistence: `==`, `isEqual(_:)`, equal
  `hash`. Pairs differing only in password, only in persistence, only in the letter case of user:
  equal or not.
- U-E2. Two protection spaces from the same arguments: equal, equal `hash`. Pairs differing only in
  realm, only in method, only in port, only in the letter case of host or of protocol, a host
  space against a proxy space with the same host and port, `nil` realm against `""`, `nil` method
  against `NSURLAuthenticationMethodDefault`, port 0 against 80 for `http`: equal or not.
- U-E3. `copy()` of a credential and of a protection space: `===` the original or a new object,
  `==` the original, the class name of the copy.
- U-E4. Two challenges made from the same space, credential, count, response, error and sender:
  `==` or not; a challenge against itself: `==` (true expected of `NSObject` identity).

### D: description

- U-D1. Whether `description` of a credential contains the user, and whether it contains the
  password (record only these truths). Whether `description` of a protection space contains its
  host.

### H: URLAuthenticationChallenge

- U-H1. A challenge from a space, a password credential, count 2, an `HTTPURLResponse` (status
  401) and an `NSError` (domain `NSURLErrorDomain`, code -1012): `previousFailureCount`,
  `proposedCredential?.user`, `failureResponse` status and URL, `(error as NSError?)` domain and
  code, `protectionSpace.host`, `sender` non-`nil`.
- U-H2. Identity: `protectionSpace === space`, `proposedCredential === credential`,
  `failureResponse === response`, `(error as AnyObject?) === error`, `sender === sender`: each
  true or false.
- U-H3. `nil` credential, response and error; negative count `-1`: read back.
- U-H4. `init(authenticationChallenge:sender:)` with a second sender: each property of the copy
  equals the original's, `sender` is the new sender, and the identity questions of U-H2 against
  the original's objects.
- U-H5. No method of the probe's sender is called by making or reading a challenge (count of
  recorded calls 0).
- U-H6. `URLAuthenticationChallenge.supportsSecureCoding`.

### A: coding

- U-A1. Secure keyed round trip of a password credential for each persistence: a credential or
  `nil`; then `user`, `password`, `hasPassword`, `persistence`, and `==` to the original.
- U-A2. The same for a host and a proxy protection space (every property, `isProxy()`, `==`).
- U-A3. The same for a challenge with a space, a credential and `nil` response and error, and
  with a response and an error: `nil` or a challenge; then each property and whether `sender` is
  `nil` after decoding.
- U-A4. Non-secure `NSKeyedArchiver.archivedData(withRootObject:requiringSecureCoding: false)` and
  `unarchiveTopLevelObjectWithData` (or `unarchivedObject(ofClasses:from:)` with the class) of a
  challenge whose sender is the probe's object (not `NSCoding`): archive made or error thrown
  (record the `NSError` domain and code only).

### R: what `encode(with:)` asks of a coder

The keyed XML captures for a response alone, a response with a proposed credential and
an error, and an error with two user-info entries disagreed across oracle runs. A probe-defined
`NSCoder` advertises secure keyed coding and records the challenge's encoding calls in order.
The object calls record the selector, archive key and public value kind. The root probes also
list the dictionary's field names. The payload probes walk the supplied values through public
collection and scalar APIs, with dictionary fields sorted by key and array elements in their
original order. The recorder implements the keyed and sequential entry points described in
`docs/spec/Foundation/NSCoding.md` D4 and D5.
https://developer.apple.com/documentation/foundation/nscoder

- U-R1. The root probes observe the challenge's object encoding call and the names
  of the top-level dictionary fields. For the stable payload cases, compare the
  dictionary's value kinds and values with the XML capture. For paired `keys` and
  `vals` dictionaries, the record includes each shared index, source key and value tag.
- U-R2. The simulator accepts the recording coder. The full response payloads and
  multi-entry error slot traces varied across oracle runs even with sorted dictionary
  fields. The unstable captures and traces were discarded.
- U-R3. The secure round trips restore both HTTP response cases and the two-entry
  error. The plain `URLResponse` round trip records the restored URL, MIME type,
  text encoding and expected content length.
  https://developer.apple.com/documentation/foundation/urlresponse

## Ended the process

Archiving a challenge with a non-coding sender completed successfully
(`a_challenge_nonsecure_sender`). The oracle reported that two recorder probes
ended in their JSON boolean classifier when it tried to serialize boxed NaN
and positive infinity. The classifier now records nonfinite values as strings
before calling JSON serialization. This was a failure in the recorder.

## Oracle answers

Probe IDs below are relative to `Foundation/URLCredential`.

- U-C1–U-C4. All four persistence cases and the supplied strings round trip through the
  initializer (`c_persistence_*`, `c_unicode_long`). An empty password is present and
  `hasPassword` is true (`c_empty_*`). A password credential has zero certificates and a nil
  identity (`c_certificates_password`, `c_identity_password`). Secure coding is supported
  (`c_secure_coding_support`).
- U-K1–U-K2. The raw values are 0 through 3 in case order. Raw 4 and UInt.max reach the unknown-case branch of the switch
  (`k_persistence_values`, `k_persistence_from_raw`). The authentication strings equal their
  symbol names. The protocol and proxy strings are `http`, `https` and `ftp`, with
  `SOCKS` for SOCKS proxy (`k_constant_*` records every constant).
- U-S1–U-S3. The HTTPS host initializer preserves the supplied fields (`s_host_fields`).
  Port zero stays zero on readback. Nil and unrecognized host protocols read back as `http`;
  a nil method reads back as the Default constant and a nil realm stays nil (`s_defaults_*`).
  Proxy spaces report their scheme in both `protocol` and `proxyType`, contrary to the
  documented nil `protocol`. Nil proxy type gives `http`. The proxy initializer sets
  `isProxy()`, even for nil type. The host initializer with the HTTP proxy string reports
  false (`s_proxy_*`).
- U-S4–U-S7. For HTTP, Digest, Negotiate, NTLM, ClientCertificate and ServerTrust report
  secure. Default, Basic and HTMLForm do not (`s_secure_http_*`). HTTPS host spaces report
  secure with Basic and Default (`s_secure_https_basic`, `s_defaults_https`). All four
  proxy types report insecure with Basic and secure with Digest (`s_secure_*Proxy_*`).
  Host and realm spelling are preserved, uppercase HTTPS falls back to HTTP, and port -1
  stays -1 (`s_exact_spelling`, `s_negative_port`). Locally constructed spaces report nil
  distinguished names for the three tested methods (`s_distinguished_names_*`). Secure
  coding is supported (`s_secure_coding_support`).
- U-E1–U-E4. Credential equality agrees for identical fields, with matching hashes, and
  distinguishes password, persistence and user case (`e_credential_*`). Protection space
  equality distinguishes host case, port, realm, method, the tested protocol case pair and
  proxy status, while equating nil and empty realm and nil and explicit Default method
  (`e_space_*`). Copies of the two base classes preserve identity. Swift reflection
  prints `NSURLCredential` and `NSURLProtectionSpace` on the simulator
  (`e_copy_credential`, `e_copy_space`). Two challenges with the same fields
  compare unequal, and a challenge compares equal to itself (`e_challenge`).
- U-D1. Credential description contains the user without the password. Protection space
  description contains the host (`d_credential`, `d_space`).
- U-H1–U-H6. The challenge reads back its supplied fields and preserves reference identity
  for all five reference properties (`h_fields`, `h_reference_identity`). Nil fields and
  count -1 survive construction (`h_nil_fields_negative_count`). The replacement initializer
  preserves the fields and uses the replacement sender (`h_copy_replaces_sender`).
  Construction and inspection make no sender calls (`h_sender_is_not_called`). Secure
  coding is supported (`h_secure_coding_support`).
- U-A1–U-A4. All four credential persistence values and the tested host and proxy spaces
  survive secure keyed round trips and compare equal afterward (`a_credential_*`,
  `a_host_space`, `a_proxy_space`). The decoded proxy space reports nil realm for a
  supplied nonempty realm and still compares equal to the original. The two secure challenge round trips preserve the
  recorded field values and decode with nil sender (`a_challenge_nil_response_error`,
  `a_challenge_with_response_error`). The ordinary keyed round trip also succeeds with
  a sender that does not conform to NSCoding (`a_challenge_nonsecure_sender`).

## Follow-up oracle answers

- The original copy probes record the Objective-C spelling in Swift reflection on the
  simulator (`e_copy_credential`, `e_copy_space`). The target's Swift runtime reflects
  the Swift class name and the area judge reports these two failures. Independently,
  `e_copy_credential_class` and `e_copy_space_class` record identity and equality as true
  and `NSStringFromClass` as `NSURLCredential` and `NSURLProtectionSpace`, respectively.
  The area judge passes both probes.
- Absent, empty and nonempty proxy realms all read back as nil before archiving.
  All three pairs compare equal and have matching hashes (`s_proxy_realm_comparison`).
- HTTP, nil, uppercase HTTP and an unknown host scheme all read back as `http`.
  All six pairs compare equal (`s_host_scheme_comparison`). The unknown proxy type
  reads back as `http` and the unknown proxy authentication method reads back as
  Default. All three tested combinations report insecure
  (`s_unknown_proxy_type_and_method`).
- The challenge keeps its sender alive after the caller releases its last strong
  reference (`h_sender_lifetime`). Neither initializer calls the subclass
  `copy(with:)` overrides. Each challenge exposes the original protection space,
  proposed credential and response (`h_subclass_copy_callbacks`). This observed
  behavior takes precedence over the copy annotations described under [ChProps].
- The oracle supplied keyed XML captures for the password credential, host and proxy
  spaces, and challenge with absent optional fields (`a_capture_xml_password`,
  `a_capture_xml_host`, `a_capture_xml_proxy`, `a_capture_xml_challenge_nil_fields`).
  The captured root objects wrap dictionaries under
  `__nsurlcredential_proto_plist`, `__nsurlprotectionspace_proto_plist`, and
  `__nsurlauthenticationchallenge_proto_plist`, respectively. The password sample
  archives persistence as 2 for the public `forSession` raw value 1.

- The host initializer maps an unknown method to Default for HTTP and HTTPS.
  HTTP reports insecure and HTTPS reports secure (`s_unknown_method_http`,
  `s_unknown_method_https`).
- All four fixed simulator archives decode successfully. The password credential exposes
  the archived strings and public persistence raw value 1. The host and proxy expose
  HTTPS and their original port, with the host realm present and the proxy realm absent.
  The challenge exposes its nested host space, a count of 2, and nil credential,
  response, error, and sender (`a_decode_fixture_*`).
- The version 3 password archive uses kind `credential`, credential kind 0, and
  persistence codes 1 through 4 in public case order (`a_encode_password_persistence`).
  The protection-space archive uses kind `protection_space`. Its `type` codes are
  1, 2, 3 for HTTP, HTTPS, FTP host spaces, and 5, 6, 7, 8 for HTTP, HTTPS, FTP, SOCKS
  proxy spaces. Its `scheme` codes are 1 through 8 for Default, Basic, Digest, HTMLForm,
  NTLM, Negotiate, ClientCertificate and ServerTrust in order. The proxy archives omit
  the realm (`a_encode_space_schemes`, `a_encode_space_methods`).
- The version 3 challenge with absent optional fields uses kind `auth_challenge`,
  `count`, and `space`. The nested space pairs `keys` and `vals` by their common
  index keys. Each dictionary has a `count` entry with the number of pairs.
  Each member is wrapped with `kind` and `valu`; the observed string
  and integer tags are 2031619 and 1966083
  (`a_capture_xml_challenge_nil_fields`, `a_decode_fixture_challenge_nil_fields`).

- Password credentials constructed with raw persistence values 4 and `UInt.max`
  round-trip with their original values (`a_unknown_persistence_4`,
  `a_unknown_persistence_max`). Their version 3 archive persistence codes are
  5 and 0 respectively (`a_capture_xml_unknown_persistence_4`,
  `a_capture_xml_unknown_persistence_max`). The archive adds one before storing the code.
- The credential dictionary traverses persistence, username, version, password,
  credential kind and kind in that order. The proxy dictionary traverses port,
  version, host, type, scheme and kind. The host dictionary with a realm
  traverses port, scheme, version, kind, host, realm and type
  (`a_capture_xml_password`, `a_capture_xml_proxy`, `a_capture_xml_host`).
  The proxy's scheme code shares the version's integer object when both are 3.
  The maximum-persistence capture shares the integer zero with credential kind.
- The challenge capture traverses version, space, count and kind. Its space uses
  the host field order above to assign slots. Both halves traverse slots
  0, 3, 6, count, 2, 5, 1 and 4. Member nodes traverse kind and value.
  Repeated structural strings and repeated integer objects share references,
  including the nested space's type code and the challenge's count
  (`a_capture_xml_challenge_nil_fields`).

- Challenges whose space omits the realm use the same slot assignment for the
  host and proxy samples: port, version, host, type, scheme and kind. The slot
  traversal omits slot 6 (`a_capture_xml_challenge_realmless_host`,
  `a_capture_xml_challenge_proxy_space`).
- A challenge with only a proposed credential adds `proposed` before `count`.
  It uses paired dictionaries in the credential field order and shares the
  structural strings and integer values with the containing graph
  (`a_capture_xml_challenge_credential_only`).
- A challenge with only an error adds `error` after `count`. The error dictionary
  traverses code, userinfo and domain. Empty user info consists of paired
  dictionaries with a shared zero count (`a_capture_xml_challenge_error_only`).
- The standalone credential with equal user and password strings encodes two
  separate string objects (`a_capture_xml_password_shared_string`).
- For raw persistence `UInt(Int.max) - 1` and `UInt(Int.max)`, the XML stores
  codes -1 and 0. Decoding returns `UInt.max - 1` and `UInt.max`, respectively
  (`a_capture_xml_persistence_int_max_minus_one`, `a_capture_xml_persistence_int_max`,
  `a_restore_persistence_int_max_minus_one`, `a_restore_persistence_int_max`).
  Nashi writes the offset as a signed 32-bit integer and sign-extends it on
  decode before subtracting one.
- Each `a_restore_challenge_*` probe records successful restoration with the
  supplied credential, HTTP response and error fields when present, plus the
  protection space, failure count and nil sender.

- In a challenge holding a proposed credential and error with no response,
  the error precedes version, space, proposed credential, count and kind.
  The empty user-info count shares zero with the proposed credential's kind
  (`a_capture_xml_challenge_credential_and_error`).
- The error with one string user-info entry encodes the count first in each
  paired dictionary, followed by slot 0. Both dictionaries share the count
  object and use the same string tag for the key and value
  (`a_capture_xml_challenge_error_user_info`).
- At `UInt(Int32.max)` and `UInt(UInt32.max)`, the stored persistence codes are
  -2147483648 and 0, respectively
  (`a_capture_xml_persistence_int32_max`, `a_capture_xml_persistence_uint32_max`).
  The corresponding restore probes record raw values 18446744071562067967 and
  18446744073709551615. These observations confirm signed 32-bit storage of
  the offset code and sign extension before removing the offset.

- In the single integer user-info capture, the key keeps the string tag and
  the value uses integer tag 1966083. Each side stores its count before slot 0
  (`a_capture_xml_challenge_error_user_info_integer`). The corresponding restore
  probe records the integer 42 for `attempt`. The two-string restore probe
  records `detail` as `credentials expired` and `reason` as `retry denied`
  (`a_restore_challenge_error_user_info_integer`,
  `a_restore_challenge_error_user_info_two_strings`).

- The single boolean user-info entry encodes `true` as a plist boolean with
  tag 1900547. The single floating-point entry encodes 1.5 as a plist real
  with tag 1966083, the same tag used for integers
  (`a_capture_xml_challenge_error_user_info_boolean`,
  `a_capture_xml_challenge_error_user_info_floating_point`).
  Decoding preserves the boolean and number as `{"retry":true}` and
  `{"delay":1.5}` (`a_restore_challenge_error_user_info_boolean`,
  `a_restore_challenge_error_user_info_floating_point`).

- NaN and positive infinity use the numeric tag 1966083 and the plist real
  spellings `nan` and `+infinity`
  (`a_capture_xml_challenge_error_user_info_nan`,
  `a_capture_xml_challenge_error_user_info_positive_infinity`).
  Both restore as numbers and retain their respective NaN and positive-infinity
  predicates (`a_restore_challenge_error_user_info_nan`,
  `a_restore_challenge_error_user_info_positive_infinity`).

- A single URL user-info value uses tag 2686979 and stores the absolute URL
  as a string in the value slot (`a_capture_xml_challenge_error_single_url`).
  A single underlying error uses tag 2621443 and stores a nested error
  dictionary in the value slot. It traverses code, userinfo and domain in
  the same order as the outer error. The captured errors share their domain
  string, and both halves of the nested empty user info share their zero count
  (`a_capture_xml_challenge_error_single_underlying_error`).
- Decoding those XML fixtures restores the URL value with absolute string
  `https://archive.example/` and the underlying `NSError` with domain
  `NSURLErrorDomain`, code -1001 and empty user info
  (`a_decode_fixture_challenge_error_single_url`,
  `a_decode_fixture_challenge_error_single_underlying_error`).
- An underlying error with one string entry uses the same error dictionary and
  paired-slot layout. Both errors share the domain string, and their user-info
  dictionaries share the integer count of one. Archiving and decoding complete,
  and the restored underlying error has domain `NSURLErrorDomain`, code -1001
  and `reason` equal to `request timed out`
  (`a_capture_xml_challenge_error_underlying_error_with_string`,
  `a_restore_challenge_error_underlying_error_with_string`).

- U-R1–U-R2. The four `a_record_root_calls_challenge_*` goldens record a
  single `encodeObject:forKey:` call under
  `__nsurlauthenticationchallenge_proto_plist`, with a dictionary. The HTTP
  cases add the `response` field. The case with a credential and error also
  includes `proposed` and `error`. The recorder sorts each root dictionary's
  keys. The stable `a_record_calls_challenge_*` goldens record payload values
  directly, including source keys and tags for paired slots.
- U-R3. The plain-response round trip restores URL
  `https://slot.example.com/auth`, MIME type `text/plain`, text encoding
  `utf-8`, content length 17 and nil sender
  (`a_restore_challenge_plain_response`). The HTTP and two-string error
  round trips continue to restore their recorded fields
  (`a_restore_challenge_response_only`, `a_restore_challenge_all_members`,
  `a_restore_challenge_error_user_info_two_strings`).

## Nashi's own layout (not observable)

The oracle did not answer alike on repeated runs for these parts of a challenge archive, so they
have no golden and are Nashi's own. They are named in `docs/known-gaps.md` as not observable, and
no further probe or finding asks for them.

- The payload under `response`. The root records (U-R1) show that an HTTP 401 response, alone or
  with a proposed credential and an error, is encoded as one object under the `response` field of
  the dictionary stored under `__nsurlauthenticationchallenge_proto_plist`. Nashi encodes that
  object by `URLResponse`'s own secure coding (`docs/spec/Foundation/URLResponse.md`), the same for
  a plain `URLResponse`; decoding restores what it archived (U-R3).
- The slot assignment of an error's `userInfo` with several entries. Nashi assigns the paired
  slots in sorted source-key order and writes each dictionary's count before its indexed entries,
  as the stable single-entry captures do; decoding restores every entry
  (`a_restore_challenge_error_user_info_two_strings`).
- Encoding completes for these cases. The root recorders show the single keyed
  coder call and report the dictionary's field names in sorted order. The
  stable XML captures above establish traversal order for the layouts they cover.

## Not probed

- Whether `.permanent` or `.synchronizable` puts the credential in the keychain at creation:
  would need reading the keychain or `URLCredentialStorage`, which this area does not cover;
  settled by a probe of `URLCredentialStorage.shared.credentials(for:)` after making such a
  credential, in that area.
- Keychain prompts on reading `password` [CPw]: no prompt is possible in the probe app.
- Credentials with a client identity or a server trust, `serverTrust` and non-`nil`
  `distinguishedNames`: need a `SecIdentity` or `SecTrust` (a PKCS#12 file or a TLS handshake) and
  a Security module on the target; settled by probes that import such an identity from bundled
  test data, once the target has Security.
- Challenges delivered by `URLSession` (the protection space a real 401 or TLS handshake yields):
  needs a server; belongs to `Foundation/URLSession`.

## Probes

The public compile probes follow the `compileProbe` entries in `api-docs/Foundation.json`. The
public behavior probes use the prefixes above and record all four persistence cases, the raw
initializer boundaries, each of the 15 string constants, and the host and proxy matrices.
The compile probes that name Security types and the password credential's identity probe
also import Security. Their subject is a Security-typed API, so they require the Security module
on the target. The six probes compiled on the simulator. They stay in place until the target
can name `SecTrust` and `SecIdentity`, as recorded in `docs/known-gaps.md`. These are
`c_identity_password`, `compile_URLCredential_identity`, `compile_URLCredential_init_trust`,
`compile_URLCredential_init_forTrust`, `compile_URLCredential_init_identity_certificates_persistence`,
and `compile_URLProtectionSpace_serverTrust`.

The direct-call probes (`a_record_root_calls_challenge_*`) record public value kinds
and sorted field names. The stable payload probes (`a_record_calls_challenge_*`)
read the supplied values directly and report paired slots.
The secure round trips `a_restore_challenge_response_only`,
`a_restore_challenge_all_members`, `a_restore_challenge_error_user_info_two_strings`
and `a_restore_challenge_plain_response` check restoration independently.
The `a_decode_fixture_challenge_error_single_url` and
`a_decode_fixture_challenge_error_single_underlying_error` probes decode the
simulator's XML captures directly. They record whether each user-info entry
restores as the expected type, the URL's absolute string, and the nested
error's domain, code and user info.
With a one-string user info dictionary on the underlying error,
`a_capture_xml_challenge_error_underlying_error_with_string` captures the secure
archive as XML. `a_restore_challenge_error_underlying_error_with_string`
records whether secure archiving and decoding complete, and the restored
underlying error's domain, code and user info.

The target area judge reported 284 of 292 public probes passing. The six
Security-dependent probes failed to compile, and the two Swift reflected-name
copy probes failed at runtime. The companion copy probes passed. See
[known gaps](../../known-gaps.md) for the target exceptions.

The holdout also observes coder calls for a challenge with absent optional fields
and stable error metadata for a challenge with two user-info entries. It records
the encoded field counts and the source-key and value-tag pairs sorted by source key.
The holdout repeats public observations with other inputs for password credentials
(empty strings, Unicode, persistence and certificates), invalid persistence integers, host and proxy
fields, scheme spelling and defaults, proxy security, distinguished names, equality, copying,
description, challenge fields and reference identity, sender replacement, and secure coding of
credentials, proxy spaces and challenges. The sources are under `conformance/holdout/`.
