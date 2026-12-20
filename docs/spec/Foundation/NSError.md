<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSError

Spec memo for the class `NSError` (domain, code, `userInfo` and its keys, `localizedDescription`
and the other localized members with and without the keys, the user info value providers,
equality, description, copying), for the three protocols `CustomNSError`, `LocalizedError`, and
`RecoverableError`, and for the bridging of a Swift `Error` to `NSError` and back (PROMPT.md §7.6
step 2). Every statement under "Documented behavior" is an own-words summary of the cited source;
nothing is quoted. "Unspecified" marks what the sources do not say; each such item states the
inputs that make the open answers differ and the value that tells them apart. What the oracle
has answered so far is under "Observed" and "Ended the process", and nowhere else: the
statements under "Documented behavior" stay what the sources say, and where "Observed" differs
from one of them the observation decides (PROMPT.md §3).

The area was a baseline unit (cycle 45: this memo, the `api-docs` entries, the probes, and their
goldens). The unit that implements it under `Sources/Foundation/Error/` added the declarations
("What Nashi declares"), what the goldens of the baseline unit answered ("Observed"), and the
items the review of that unit and those answers left open (P16, P17, Q5, R14, B16, X8), which the
oracle answered in cycle 52. The area is listed in `conformance/TARGET_AREAS.txt` and judged on
the target.

The revision of cycle 53 widens two items and changes no statement of behavior: P11 names the
codes of the Cocoa, POSIX, and Mach domains whose default texts no golden holds yet (N16), and
Q5 says how `description` is recorded for a `userInfo` of several entries so that the record
does not depend on their order (N18). The oracle answered both in cycle 53; the answers are
under "Observed" (P11, Q5), and what they still leave open is under "Not probed" (N16, N18).

The revision of cycle 54 follows the second sendback of the unit and changes no
statement of behavior. P11 gains the lists (e) to (g): the Mach and POSIX codes that N16 named
as settling its items and that nothing had read, and for the Mach domain the codes that show,
field by field, which of them have a text. N16 no longer says which Mach systems and ranges have
a text: that was taken from published source files under the APSL and is now left to the
goldens of those lists. The oracle answered them in cycle 54; the answers are under "Observed"
(P11 (e) to (g)), and what they leave open is under "Not probed" (N16).

The revision after the third sendback of the unit changes no statement of behavior
either. (The revision above that this memo calls "of cycle 54" was written and run in the
project's cycle 53; this one is written in cycle 54 and is called "the whole-field
revision" wherever the memo names it.) It does two things. P11 gains the list (h): the lists
(e) to (g) read a sample of each field of a Mach code (eighteen of the 4096 subsystems, 257 of
the 16384 numbers), and what the sample left between its points had to be answered by a rule
over the sample or by a trap; (h) reads each field whole where a whole field can be read, so
that what is answered is a table of what was recorded. And Q5 goes back to recording the whole
`description` of its error with two entries, as the oracle first recorded it, with the facts
that no order decides in a record of their own: whether a text differs between runs is for the
oracle's repeated runs to show, and this memo no longer infers it. The oracle answered (h) and
recorded the text of Q5 again in cycle 54; the answers are under "Observed" (P11 (h), Q5), and
what they leave open is under "Not probed" (N16, N18).

The reference pages say little. For `NSError` they give: the initializer, that each localized
member is the value of one key of `userInfo`, that `localizedDescription` falls back to a string
made from the domain and the code, and when a user info value provider is called. For the three
protocols they give the members and that defaults exist. How a Swift error becomes an `NSError`
(its domain, its code, its `userInfo`, where the localized strings come from) is on no reference
page: it is known from the Swift evolution proposal and from Apple's published sources, which
describe an implementation and not a contract, so every such statement is repeated as an
Unspecified item for the oracle.

## Sources

Fetched 2026-11-30, one page at a time, more than one second apart. The developer.apple.com
reference pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`); the archived guide was read as the HTML page
named; the files of Apple's open-source repositories were read at the URLs named. The exact URL
of each symbol is in `api-docs/Foundation.json` under `url`.

| Tag | Source |
|---|---|
| [E] | https://developer.apple.com/documentation/foundation/nserror (overview, subclassing note, the lists of members and conformances) |
| [Einit] | https://developer.apple.com/documentation/foundation/nserror/init(domain:code:userinfo:) |
| [Einit0] | https://developer.apple.com/documentation/foundation/nserror/init() |
| [Eprop] | the three pages under [E] `domain`, `code`, `userinfo` |
| [Eloc] | the six pages under [E] `localizeddescription`, `localizedfailurereason`, `localizedrecoverysuggestion`, `localizedrecoveryoptions`, `recoveryattempter`, `helpanchor` |
| [Eund] | https://developer.apple.com/documentation/foundation/nserror/underlyingerrors |
| [Eprov] | the two pages under [E] `setuserinfovalueprovider(fordomain:provider:)`, `userinfovalueprovider(fordomain:)` |
| [Key] | https://developer.apple.com/documentation/foundation/nserror/userinfokey and the 13 pages of the constants it lists (`foundation/nslocalizeddescriptionkey`, `nslocalizedfailurereasonerrorkey`, `nslocalizedrecoverysuggestionerrorkey`, `nslocalizedrecoveryoptionserrorkey`, `nsrecoveryattemptererrorkey`, `nshelpanchorerrorkey`, `nslocalizedfailureerrorkey`, `nsdebugdescriptionerrorkey`, `nsunderlyingerrorkey`, `nsmultipleunderlyingerrorskey`, `nsstringencodingerrorkey`, `nsurlerrorkey`, `nsfilepatherrorkey`) |
| [Dom] | https://developer.apple.com/documentation/foundation/nserrordomain and the four pages `foundation/nscocoaerrordomain`, `nsposixerrordomain`, `nsosstatuserrordomain`, `nsmacherrordomain` |
| [Ptr] | the two pages `foundation/errorpointer`, `foundation/nserrorpointer`, and https://developer.apple.com/documentation/foundation/erroruserinfokey (read to decide the scope) |
| [CNE] | https://developer.apple.com/documentation/foundation/customnserror, its three member pages `errordomain`, `errorcode`, `erroruserinfo`, and the four pages of the default implementations they list (`errordomain-84tuj`, `errorcode-2opgi`, `errorcode-839wu`, `erroruserinfo-1aas5`) |
| [LE] | https://developer.apple.com/documentation/foundation/localizederror, its four member pages `errordescription`, `failurereason`, `recoverysuggestion`, `helpanchor`, and the four pages of the default implementations they list (`errordescription-5o849`, `failurereason-3iucu`, `recoverysuggestion-7xzo1`, `helpanchor-7ij2f`) |
| [RE] | https://developer.apple.com/documentation/foundation/recoverableerror, its three member pages `recoveryoptions`, `attemptrecovery(optionindex:)`, `attemptrecovery(optionindex:resulthandler:)`, and the page of the default implementation `attemptrecovery(optionindex:resulthandler:)-1zbgz` |
| [RA] | https://developer.apple.com/documentation/foundation/nserrorrecoveryattempting and the two pages it lists, `objectivec/nsobject-swift.class/attemptrecovery(fromerror:optionindex:)` and `objectivec/nsobject-swift.class/attemptrecovery(fromerror:optionindex:delegate:didrecoverselector:contextinfo:)` |
| [SErr] | https://developer.apple.com/documentation/swift/error |
| [SLoc] | https://developer.apple.com/documentation/swift/error/localizeddescription |
| [HCE] | https://developer.apple.com/documentation/swift/handling-cocoa-errors-in-swift |
| [ICE] | https://developer.apple.com/documentation/swift/about-imported-cocoa-error-parameters |
| [OEq] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/isequal(_:) |
| [OHash] | https://developer.apple.com/documentation/objectivec/nsobjectprotocol/hash |
| [ODesc] | the two pages `objectivec/nsobjectprotocol/description`, `objectivec/nsobjectprotocol/debugdescription` |
| [Guide] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ErrorHandlingCocoa/ErrorObjectsDomains/ErrorObjectsDomains.html (archived "Error Handling Programming Guide", chapter on error objects, domains, and codes) |
| [SE112] | https://github.com/swiftlang/swift-evolution/blob/main/proposals/0112-nserror-bridging.md (Swift evolution proposal SE-0112) |
| [Ovl] | https://github.com/swiftlang/swift/blob/swift-5.4-RELEASE/stdlib/public/Darwin/Foundation/NSError.swift (the Foundation overlay for `NSError` as Apple published it in the Swift repository; read up to the declaration of the protocols for imported error types) |
| [Std] | https://github.com/swiftlang/swift/blob/swift-6.2-RELEASE/stdlib/public/core/ErrorType.swift (the standard library's `Error` protocol) |
| [RT] | https://github.com/swiftlang/swift/blob/swift-6.2-RELEASE/stdlib/public/runtime/ErrorObject.mm and https://github.com/swiftlang/swift/blob/swift-6.2-RELEASE/stdlib/public/runtime/ErrorDefaultImpls.cpp (the Swift runtime's error box on platforms with Objective-C, and the default error code) |
| [CEC] | https://developer.apple.com/documentation/foundation/cocoaerror/code (fetched 2026-12-02; read only for the list of the names of the codes of the Cocoa domain and which are deprecated: 100 names that are not, 103 that are; the page and the member page `foundation/cocoaerror/code/filenosuchfile` give no numbers; the type itself is not in this area) |
| [SFC] | https://github.com/swiftlang/swift-foundation/blob/swift-6.4.3-RELEASE/Sources/FoundationEssentials/Error/ErrorCodes.swift (the numbers of 48 of the names of [CEC]; the copy in `ThirdParty/swift-foundation/` was read) |
| [Errno] | https://github.com/apple-oss-distributions/xnu/blob/main/bsd/sys/errno.h (fetched 2026-12-02; read only for the range of the error numbers, 1 to 107) |
| [Kern] | https://github.com/apple-oss-distributions/xnu/blob/main/osfmk/mach/kern_return.h (fetched 2026-12-02; read only for the range of the kernel's return codes, 0 to 56, and their bound, 256) |
| [CFErr] | https://github.com/swiftlang/swift-corelibs-foundation/blob/main/Sources/CoreFoundation/CFError.c (fetched 2026-12-02 for the two functions that answer for the POSIX and the Mach domain: which keys each answers, that the code reaches the C library as an `int`, and that a text that is absent or empty is no answer) |
| [MErr] | https://github.com/apple-oss-distributions/xnu/blob/main/osfmk/mach/error.h, and `libsyscall/mach/mach_error_string.c` and `libsyscall/mach/error_codes.c` of the same repository (fetched 2026-12-02; read only for how a Mach code is split into a system, a subsystem, and a number, in which order the three are looked up, which systems have a table of texts, and which numbers are read as codes of other subsystems) |

[CEC] is a reference page; [SFC], [Errno], [Kern], [CFErr], and [MErr] are Apple's official
open-source repositories and are used for numbers and for the order of a lookup only: which
numbers are codes and how a code is read. No text of an error comes from them; the texts have
no source but the oracle (P11, N16). Of [MErr] only the three fields of a Mach code are used,
to build the inputs of P11 (e) and (g); which systems, subsystems, and numbers have a text is
not taken from it but from the goldens of those inputs.

[SE112], [Ovl], [Std], and [RT] are Apple's official open-source repositories (PROMPT.md §2.1
item 4). [SE112] describes a design, partly as code "for exposition". [Ovl] is the last published
state of an overlay that has since left that repository: the simulator's Foundation may have
changed since. [Std] and [RT] are the runtime of one toolchain release, not necessarily the one
in the oracle's simulator. Every statement taken from these four is therefore repeated under
"Unspecified" as an item for the oracle, and where the simulator disagrees the simulator decides
(PROMPT.md §3).

## Scope

### The declarations

61 entries of `api-docs/Foundation.json` carry `"area": "Foundation/NSError"`:

- `NSError`, kind `class` [E]; 14 members: `init(domain:code:userInfo:)`, `init()`, `domain`,
  `code`, `userInfo`, `localizedDescription`, `localizedFailureReason`,
  `localizedRecoverySuggestion`, `localizedRecoveryOptions`, `recoveryAttempter`, `helpAnchor`,
  `underlyingErrors`, `setUserInfoValueProvider(forDomain:provider:)`,
  `userInfoValueProvider(forDomain:)`; the type alias `NSError.UserInfoKey`; and 12 conformances
  [E] lists: `CVarArg`, `CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`,
  `Error`, `Hashable`, `NSCoding`, `NSCopying`, `NSObjectProtocol`, `NSSecureCoding`,
  `Sendable`, `SendableMetatype`.
- 13 global constants of type `String`, the keys of `userInfo` [Key]:
  `NSLocalizedDescriptionKey`, `NSLocalizedFailureReasonErrorKey`,
  `NSLocalizedRecoverySuggestionErrorKey`, `NSLocalizedRecoveryOptionsErrorKey`,
  `NSRecoveryAttempterErrorKey`, `NSHelpAnchorErrorKey`, `NSLocalizedFailureErrorKey`,
  `NSDebugDescriptionErrorKey`, `NSUnderlyingErrorKey`, `NSMultipleUnderlyingErrorsKey`,
  `NSStringEncodingErrorKey`, `NSURLErrorKey`, `NSFilePathErrorKey`. They are recorded with the
  kind `property` and the declaration `let <name>: String`.
- 4 global constants of type `String`, the domains [Dom]: `NSCocoaErrorDomain`,
  `NSPOSIXErrorDomain`, `NSOSStatusErrorDomain`, `NSMachErrorDomain`; and the type alias
  `NSErrorDomain`.
- `CustomNSError`, kind `protocol` [CNE], with `errorDomain` (static), `errorCode`,
  `errorUserInfo`, and a second entry `errorCode` with the `where` clause of the default
  implementation that exists only for a type with an integer raw value.
- `LocalizedError`, kind `protocol` [LE], with `errorDescription`, `failureReason`,
  `recoverySuggestion`, `helpAnchor`.
- `RecoverableError`, kind `protocol` [RE], with `recoveryOptions`,
  `attemptRecovery(optionIndex:)`, `attemptRecovery(optionIndex:resultHandler:)`.
- `Error.localizedDescription` [SLoc]: the page is under the Swift module, with availability
  from iOS 8.0; [Ovl] shows that Foundation declares it as an extension of `Error`, so the entry
  is in `api-docs/Foundation.json` and the member exists only where Foundation is imported.

### What Nashi declares

`Sources/Foundation/Error/` holds the implementation, with what is adapted from [Ovl] in
`ThirdParty/swift-overlay/Sources/Foundation/ErrorBridging.swift` (the bridging, `CustomNSError`,
`RecoverableError`) and from `CFError.c` in
`ThirdParty/swift-corelibs-foundation/Sources/Foundation/CFError.swift` (the lookup of a key, the
localized description, equality, the hash, the description). The `api-docs` entries of the Scope list
are unchanged: the oracle's compiler accepted the compile probe of each. Seven entries without a
documentation page were added for the last point below.

- **The class is an Objective-C class.** `NSError` is declared in
  `include/Foundation/NSError.h` as a subclass of `NSObject` with `NSCopying`, its storage and
  one method per member are in `ErrorSupport.m`, and each method asks the Swift half
  (`NSError.swift`) for its answer. It cannot be a class written in Swift: the Swift runtime
  casts a value that conforms to `Error` to `NSError` (`as? NSError` through `Any`, `catch let x
  as NSError`), and unwraps a bridged value again, only where the class is an Objective-C class
  ([RT], and `stdlib/public/runtime/DynamicCast.cpp` of the same release). The storage is the
  four words [RT] states for the class of a bridged error, which the runtime makes a subclass of
  this one: a reserved word, the code, the domain, the user info. `NSSecureCoding` (and through
  it `NSCoding`), `Sendable` (unchecked, which `Error` requires), and `Error` are stated in
  extensions in Swift; `CVarArg`, `CustomStringConvertible`, `CustomDebugStringConvertible`,
  `Equatable`, `Hashable`, and `NSObjectProtocol` come by inheritance from `NSObject`.
- **Selectors.** Declared in the header under the selector of their own name, and so `open` in
  Swift and overridable by a subclass: `domain`, `code`, `localizedDescription`,
  `localizedFailureReason`, `localizedRecoverySuggestion`, `localizedRecoveryOptions`,
  `recoveryAttempter`, `helpAnchor`; implemented without a declaration of their own:
  `copyWithZone:`, `isEqual:`, `hash`, `description` (`debugDescription` is the root class's,
  which answers `description`), and `init`.
- **Members declared in Swift alone.** The target has no Objective-C class for a dictionary, an
  array of errors, or a block that takes an error, so `init(domain:code:userInfo:)`, `userInfo`,
  `underlyingErrors`, and the two provider methods are members of an extension in Swift, without
  a selector. Two consequences differ from an imported class and are not probed (N17): a
  subclass cannot override them, and `init(domain:code:userInfo:)` is a convenience initializer,
  so a subclass that declares a designated initializer of its own cannot call it on `super`. A
  subclass without initializers of its own inherits it (`b12_subclass_override`).
- **The user info is one object.** The dictionary given is kept inside an object of a class of
  Foundation's own. The header declares, for Foundation's own use and marked private for Swift,
  the designated initializer that takes that object (`initWithDomain:code:nashiUserInfo:`) and
  the property `userInfo` that answers it; the selector `userInfo` is the one the runtime's class
  of a bridged error answers itself [RT]. The selector `initWithDomain:code:userInfo:` of [Einit]
  does not exist.
- **`init()`** is the root class's initializer, a convenience initializer as [Einit0] declares
  it, without a deprecation attribute, since the oracle's runtime is older than the version the
  page names. The error it makes has no domain: the selector `domain` answers `nil`, which Swift
  reads as `""` (X8).
- **The constants.** The 13 keys and the four domains are global `let` constants of type
  `String` with the values of V1 and V2. `NSErrorDomain` is a global alias and
  `NSError.UserInfoKey` a member alias, both of `NSString`. The first app inventory
  follow-up also declares `NSUserCancelledError` as a global `let` of type `Int`
  (see the observation at the end of this memo).
- **`LocalizedError` is not declared.** The value types of the target are Apple's
  swift-foundation (ADR-0041), whose module `FoundationEssentials` declares the protocol with its
  four members and gives each a default that returns `nil` (`ThirdParty/swift-foundation`,
  `Sources/FoundationEssentials/Error/CocoaError.swift`), and `Foundation` exports that module
  again. A second protocol of that name in `Foundation` would make the name ambiguous for every
  client, so `import Foundation` gives the one of swift-foundation. In the same file
  `CustomNSError`, its defaults, and `Error.localizedDescription` exist only in the build for
  Apple's own framework, which the target's build is not; they are declared here, with
  `RecoverableError`, which swift-foundation does not have.
- **The protocols.** `CustomNSError` and `RecoverableError` refine `Error`, with the defaults of
  D25 to D27. `Error.localizedDescription` is an extension of `Error` (D35).
- **The recovery attempter and Core Foundation's name.** The header declares the two methods of
  [RA] on `NSObject`, without an implementation, so that an object answers them only if its
  class does; the attempter of D34 is a class of Foundation's own that implements both. The
  header also declares the reference type `CFErrorRef` of
  https://developer.apple.com/documentation/corefoundation/cferror, alone and without a
  function: the runtime finds the conformance of an `NSError` to `Error` under that type's name
  [RT].
- **Without a documentation page** (PROMPT.md §2.3a; `ThirdParty/swift-overlay/Sources/Foundation/ErrorBridging.swift` names the
  file each is known from, and `api-docs` has an entry for each with that file as its URL): the
  requirements of `Error` that [Std] shows (`_domain`, `_code`, `_userInfo`,
  `_getEmbeddedNSError()`) as `NSError` and a `CustomNSError` answer them; the two functions the
  compiler calls for `as NSError` and for an `NSError` used as an `Error`
  (`_convertErrorToNSError`, `_convertNSErrorToError`, [Ovl]); and the function the runtime
  looks up in `Foundation` by name for the default `userInfo` of a bridged error
  (`_getErrorDefaultUserInfo`, [Ovl], [RT]), which is where the registration of D33 happens.
- **Members of other areas.** The public probes of this area are written with four members
  that `Foundation/NSString` and `Foundation/String` own, and the target had none of them:
  `NSString.init(string:)`, `NSString.init(stringLiteral:)`,
  `StringProtocol.replacingOccurrences(of:with:options:range:)`, and
  `StringProtocol.range(of:options:range:locale:)` (the probes of P11 (h) find with it where
  a description holds the code). They are implemented in `Sources/Foundation/Bridge/` as far
  as these probes use them (the last two without options, the last one without a locale;
  with either it is unimplemented), and those areas judge and complete them. What the
  probes of this area do not show of `range(of:)` is of the implementation's own choosing
  and unobserved: the first occurrence is returned, characters match as `==` of `Character`
  says, and an empty string occurs nowhere; the probes of `Foundation/String` settle it.

### Decisions taken from the pages

- [E] gives `NSObject` as the superclass. Availability of the class and of every member is from
  iOS 2.0, except: the two provider methods from iOS 9.0; `underlyingErrors` and
  `NSMultipleUnderlyingErrorsKey` from iOS 14.5; `NSLocalizedFailureErrorKey` from iOS 11.0. The
  three protocols and their members are listed from iOS 8.0.
- `init()` is declared `convenience init()` and marked deprecated from version 27.0 of every
  platform [Einit0]. The oracle's runtime is iOS 26.2 (DECISIONS.md), where it is not yet
  deprecated; the entry records what the page says (`"deprecated": true` with `deprecatedAt`).
  The page has no description (X5).
- The declaration of `init(domain:code:userInfo:)` gives the third parameter the internal name
  `dict` and the default value `nil`; the two provider methods take and return a closure marked
  `@Sendable` of the type `(any Error, String) -> Any?`, and the `provider` parameter has the
  default value `nil` [Einit], [Eprov]. The entries keep those spellings.
- A protocol requirement and its unconstrained default implementation have one declaration and
  would be one identity in `api-docs`, so each such pair is one entry, with the URL of the
  requirement. The defaults that exist are: all three members of `CustomNSError` [CNE], all four
  of `LocalizedError` [LE], and `attemptRecovery(optionIndex:resultHandler:)` of
  `RecoverableError` [RE]. `recoveryOptions` and `attemptRecovery(optionIndex:)` have none.
- The three protocols are each declared as refining `Error`; the pages also list `Sendable` and
  `SendableMetatype` as inherited, which come with `Error` [SErr]. No conformance entry is
  written for a protocol.
- `NSError.UserInfoKey` and `NSErrorDomain` are both aliases of `NSString` [Key], [Dom], while
  the constants themselves are declared `String`.

### Not in this area

- `init(coder:)` and the members of `NSCoding` and `NSSecureCoding`: `Foundation/NSCoding`.
  Here the two conformances are entries and nothing is archived.
- `CocoaError`, `POSIXError`, `MachError`, `URLError` (the conforming types [CNE] lists), their
  code types, the error codes of the Cocoa domain, and with them the cast of an `NSError` to one
  of those structures and the `catch` patterns over their codes that [HCE] shows: an area of
  their own. This area uses the four domain constants only as strings.
- `NSURLErrorDomain`, `NSStreamSOCKSErrorDomain`, `NSStreamSocketSSLErrorDomain` [E]: the areas
  of URL loading and of streams.
- `ErrorPointer` and `NSErrorPointer` [Ptr], and the import of Objective-C methods with an error
  parameter as throwing methods [ICE]: they need `AutoreleasingUnsafeMutablePointer` and an
  Objective-C method to call; the bridge milestone.
- `ErrorUserInfoKey` [Ptr]: a structure whose ten static members are all marked deprecated; the
  BACKLOG line names the keys of `userInfo`, which are the constants of [Key].
- `fileProviderErrorForCollision(with:)` and the two other type methods [E] lists for the File
  Provider framework; `new()`, which belongs to `NSObject` (`Foundation/NSObject`).
- The two methods of the informal protocol [RA] are declared on `NSObject` in the Objective-C
  module and get no entry here. Item A4 calls the first of them on the recovery attempter of a
  bridged error, because that is the only way the object can be observed.
- The conformances [E] lists that every class type has (`Copyable`, `Escapable`).
- The toll-free bridging to `CFError` [E]: CoreFoundation.
- `_domain`, `_code`, `_userInfo`, and `_getEmbeddedNSError()`, the requirements of `Error`
  that [Std] shows, and the protocols `_ObjectiveCBridgeableError`, `_BridgedNSError`, and
  `_BridgedStoredNSError` of [Ovl]: they have no documentation page and get no entry
  (`nashi-spec-author.md` R6); probes reach them only through `as`, `as?`, `is`, `throw`, and
  `catch`. The unit that implements this area under `Sources/Foundation/` will need them, known from
  [Std], [RT], and [Ovl] (PROMPT.md §2.3a).
- Presenting an error (alerts, sheets, the layout of buttons [Eloc], [Guide]): UIKit and AppKit.

## Documented behavior

### NSError: creation and the three stored properties

- D1. `init(domain:code:userInfo:)` is the designated initializer. The domain is one of the
  predefined domains or any string naming a domain of the caller's own, and must not be absent;
  the code is the error's code; the dictionary may be `nil` [Einit]. The declaration's default
  for `userInfo` is `nil`, so the call with two arguments is the call with `nil`.
- D2. `domain` is the domain string and `code` the code [Eprop]. A code is a signed integer and
  has a meaning only within its domain [Eprop], [Guide]. The recommended form of an own domain
  is a reverse-DNS string ending in `ErrorDomain` [Guide]; nothing requires it.
- D3. `userInfo` is the dictionary given. [Eprop] says of an error created without one both
  that the property is `nil` and that, from macOS 10.8 on, it is an empty dictionary; the Swift
  type is not optional. It says nothing of iOS (P1).
- D4. Every error object has a `userInfo` dictionary, which may carry any information of the
  caller's besides the predefined keys [Guide].

### NSError: the members read from userInfo

- D5. `localizedDescription` is the value `userInfo` holds for `NSLocalizedDescriptionKey`;
  when there is none, a default string is built from the domain and the code [Eloc]. It is never
  absent [Guide]. For a well-known domain such as the Cocoa domain, the class instead tries to
  obtain a fitting string from that domain [Guide]. The text of the default string is not given
  (P5, P11). The description often includes the failure reason [Guide] (P7).
- D6. `localizedFailureReason` is the value for `NSLocalizedFailureReasonErrorKey` [Eloc]; it
  can be absent [Guide]. The page does not say what the property is without the key (P8).
- D7. `localizedRecoverySuggestion` is the value for `NSLocalizedRecoverySuggestionErrorKey`,
  and `nil` when `userInfo` has none [Eloc].
- D8. `localizedRecoveryOptions` is the value for `NSLocalizedRecoveryOptionsErrorKey`, an
  array of button titles, and `nil` when `userInfo` has none [Eloc].
- D9. `recoveryAttempter` is the value for `NSRecoveryAttempterErrorKey`, and `nil` when
  `userInfo` has none. The object is expected to implement the informal protocol of [RA] and to
  understand an index into the recovery options [Eloc], [Key].
- D10. `helpAnchor` is the value for `NSHelpAnchorErrorKey`, and `nil` when `userInfo` has none
  [Eloc].
- D11. `underlyingErrors` has the type `[any Error]` and no description [Eund]. The value for
  `NSUnderlyingErrorKey` is an error of an underlying layer that caused the receiver's error;
  `NSMultipleUnderlyingErrorsKey` has no description [Key] (P12).
- D12. The remaining keys name values this class has no member for: `NSStringEncodingErrorKey`
  (a number holding a string encoding), `NSURLErrorKey` (a URL object), `NSFilePathErrorKey` (a
  path string); `NSDebugDescriptionErrorKey` and `NSLocalizedFailureErrorKey` have no
  description [Key] (P7, P10).
- D13. None of the 13 key pages and none of the four domain pages gives the string the constant
  holds [Key], [Dom] (V1, V2). [Guide] lists the four domains from the lowest layer up: Mach,
  POSIX, OSStatus, Cocoa.
- D14. A caller should read the localized members through the properties and not through the
  dictionary, because an error may compose a string on demand instead of storing it; many errors
  of the Cocoa domain do [Guide].

### NSError: user info value providers

- D15. `setUserInfoValueProvider(forDomain:provider:)` names a closure for one domain. The six
  properties `localizedDescription`, `localizedFailureReason`, `localizedRecoverySuggestion`,
  `localizedRecoveryOptions`, `recoveryAttempter`, and `helpAnchor` call it when `userInfo` of
  an error of that domain has no value for the property's key [Eprov].
- D16. The closure receives the error being read and the key that belongs to the property read
  (for `localizedDescription`, `NSLocalizedDescriptionKey`), and returns the value or `nil` for
  a key it cannot answer or does not know [Eprov].
- D17. The closure runs synchronously, at the time the property is read, and its result is not
  cached [Eprov].
- D18. A provider is optional. Only the owner of a domain is expected to set one, at most once;
  the method is not meant for changing what the errors of a system domain report [Eprov]. What a
  second call for the same domain does, and what a call with `nil` does, is not stated (R7, R8).
- D19. `userInfoValueProvider(forDomain:)` returns the provider of the domain, or `nil` when
  none was set [Eprov].

### NSError: as an object

- D20. [E] lists the conformances of the Scope section and says nothing of when two errors are
  equal, of `hash`, or of the text of `description`. By the root protocol, equal objects have
  equal hashes [OEq], [OHash], and `debugDescription` is by default the same as `description`
  [ODesc] (Q1, Q2).
- D21. An error object can be copied and archived [Guide]; whether a copy is the same object is
  not stated (Q3).
- D22. A subclass may override `localizedDescription` to give better strings [E].

### The three protocols

- D23. `LocalizedError` refines `Error` with four optional strings: `errorDescription` (what
  went wrong), `failureReason` (why), `recoverySuggestion` (how one might recover), `helpAnchor`
  (help text) [LE]. Each has a default implementation [LE]; by [Ovl] each default returns `nil`.
- D24. `RecoverableError` refines `Error` with `recoveryOptions`, the options to offer, and two
  methods that attempt recovery with the option at an index: `attemptRecovery(optionIndex:)`
  returns whether recovery succeeded, and `attemptRecovery(optionIndex:resultHandler:)` must
  call the handler with that answer [RE]. The first is meant for errors handled for the whole
  application, the second for errors handled for one document [RE].
- D25. The default `attemptRecovery(optionIndex:resultHandler:)` uses the method that returns a
  `Bool` [RE]; by [Ovl] it calls that method with the same index and passes the result to the
  handler before it returns.
- D26. `CustomNSError` refines `Error` with a domain for the type (`errorDomain`, static), a
  code within that domain (`errorCode`), and a dictionary (`errorUserInfo`) [CNE]. Each has a
  default [CNE]. By [Ovl]: the default domain is the type's fully qualified name
  (`String(reflecting:)` of the type); the default code is the runtime's default code of D30;
  the default dictionary is empty.
- D27. For a conforming type that is `RawRepresentable` with a raw value of a fixed-width
  integer type, a second default `errorCode` exists [CNE]; by [Ovl] it is the raw value, a
  signed raw value converted to `Int` and an unsigned one taken through `UInt` by its bit
  pattern.

### Bridging a Swift error to NSError

- D28. Every type that conforms to `Error` is bridged to `NSError` implicitly; `error as
  NSError` always succeeds [SE112]. `Error` itself has no public requirement [SErr].
- D29. The domain of the bridged error: for a `CustomNSError`, `errorDomain` [SE112], [Ovl];
  otherwise a name of the type, which [SE112] calls the mangled name and [Std] computes as the
  qualified type name (C6).
- D30. The code of the bridged error: for a `CustomNSError`, `errorCode` [Ovl]; otherwise, for
  a type with a fixed-width integer raw value, that raw value (converted as in D27) [Std];
  otherwise the runtime's default, which is the case's tag for an enumeration and 1 for every
  other kind of type [RT]. [SE112] says only that the code follows the enumeration's
  discriminator.
- D31. The `userInfo` of the bridged error starts from `errorUserInfo` of a `CustomNSError`
  and is empty otherwise; it is never absent [SE112], [Ovl], [RT].
- D32. The localized members of the bridged error come from the protocols: `errorDescription`
  for `NSLocalizedDescriptionKey`, `failureReason` for `NSLocalizedFailureReasonErrorKey`,
  `recoverySuggestion` for `NSLocalizedRecoverySuggestionErrorKey`, `helpAnchor` for
  `NSHelpAnchorErrorKey`, `recoveryOptions` for `NSLocalizedRecoveryOptionsErrorKey`, and, for a
  `RecoverableError`, an object that implements [RA] for `NSRecoveryAttempterErrorKey` [SE112].
- D33. How D32 is done differs between the sources. [SE112] first shows the values written into
  the dictionary (a `nil` string left out), then says the population should be lazy, through a
  user info value provider registered for the type's domain the first time an error of the type
  is bridged. [Ovl] does the latter: when the default `userInfo` of an error is computed and the
  domain is not the Cocoa domain, it sets a provider for the domain unless one is already set,
  and leaves the six keys out of the dictionary; for the Cocoa domain it writes the values into
  the dictionary instead. The provider of [Ovl] answers the six keys from the error it is given
  (cast to `LocalizedError` or `RecoverableError`) and `nil` for every other key (L4, C9 to
  C11).
- D34. The recovery attempter of D32 forwards `attemptRecovery(fromError:optionIndex:)` to the
  error's `attemptRecovery(optionIndex:)` and the delegate form to
  `attemptRecovery(optionIndex:resultHandler:)`, after casting the error it is given to
  `RecoverableError` [SE112], [Ovl], [RA].
- D35. `Error.localizedDescription` retrieves the error's localized description [SLoc]; by
  [Ovl] it is `localizedDescription` of the error bridged to `NSError`.
- D36. The bridged object is an instance of a subclass of `NSError` that only the runtime
  creates [RT]. By [RT]: its domain, code, and `userInfo` are computed once, the first time the
  box is used as an `NSError`, and kept; its `description` is the description of the Swift
  value; copying it returns the same instance; it archives as an `NSError`. The description is
  made by the standard library's `_getDescription`, which is `String(reflecting:)` of the value
  (`stdlib/public/core/StringBridge.swift` of the same repository, read in the release
  `toolchain/SWIFT_VERSION` names), not `String(describing:)` (B8, B16).
- D37. Equality of bridged errors by [RT]: an object equals itself; compared with an `NSError`
  that holds no Swift value, the rule of `NSError` decides; two bridged errors whose Swift types
  share one `Hashable` conformance compare by that conformance (`==` of the Swift values);
  otherwise the rule of `NSError` decides. `hash` is not overridden, so that a bridged value and
  a plain `NSError` of the same domain and code can be equal with equal hashes.

### Bridging an NSError to a Swift error

- D38. `NSError` conforms to `Error` [E]. An `NSError` used as an `Error` is the same object:
  converting it back with `as NSError` yields it, not a wrapper [Ovl], [RT].
- D39. An error thrown from Cocoa code can be caught with `catch let error as NSError`, and an
  `NSError` can be thrown with `throw` [HCE].
- D40. An `NSError` that was made by bridging a Swift value can be cast back to that value's
  type and yields the value [SE112], [RT]. An `NSError` that holds no Swift value casts to a
  Swift error type only if that type declares itself bridged from a domain, which the error
  types imported from Objective-C do through protocols without a documentation page [SE112],
  [RT]; a type of the probe's own cannot (B4).

## Means of observation

What a probe needs in order to record these behaviors on both platforms; nothing here is a
statement about Apple's behavior.

- Record Swift values only: `Bool`, `Int`, `String`, arrays and string-keyed dictionaries of
  them. Never hand an `NSError`, an `Error`, or a `userInfo` dictionary to the recorder. Record
  a `userInfo` as its keys sorted, and each value after a cast to the Swift type the probe put
  in (`as? String`, `as? Int`, `as? [String]`), with a separate `Bool` for "the cast succeeded".
- Record an optional string as the string and a separate `Bool` for `nil`, or as a one-element
  or empty array, so that `nil` and `""` differ in the record.
- Domains of the probe's own are string literals that hold the probe's name
  (`"probe.NSError.<name>"`), never one of the four system domains unless the item names it.
  Providers and the registration of D33 are state of the process, keyed by domain, and stay
  after the probe returns: a domain or an error type shared between two probes would let one
  probe change what the other records.
- For the same reason every error type of a probe is declared by that probe alone, with a name
  that holds the probe's name. Declare it at file scope and not `private` or `fileprivate`: the
  default domain is a qualified type name (D26, D29), and the qualified name of a private or
  local type can hold a context that is not a stable name.
- The qualified name of a type starts with the name of the module the probe was built into,
  which need not be the same on the two platforms. Record a default domain as a `Bool`, its
  equality with `String(reflecting: T.self)`, and as the text after the last `.` of the domain;
  never the whole string. Record a text that holds a default domain with that domain replaced
  by the text after its last `.`.
- An item that records what holds before the first bridging of a type (C11) is true once per
  process. Such a probe records the state before, does the cast, records the state after, and
  ends by setting the provider of its domain to `nil`; whether that restores the first state is
  R8, and if the oracle's repeated runs of the probe disagree, that disagreement is the answer
  to how long the registration lasts.
- A provider closure is `@Sendable`: a log it writes to is a final class of the probe with
  `@unchecked Sendable` and mutable arrays, used on the probe's thread only.
- Count calls of a protocol member (`errorDescription`, `errorCode`) with such a class too,
  held by the error value, since a value of a structure or enumeration is copied into the
  bridged object.
- The default texts (P5, P11, L5) may depend on the language the process runs in, which a probe
  cannot set. Record the text in a probe of its own, and beside it, in another, the facts that
  do not depend on the language: whether the text contains the domain, whether it contains the
  code in decimal, whether two errors give the same text.
- Texts of `description` and `debugDescription` (Q2) may hold an address. Record them in a
  probe of their own, and the facts without the full text (contains the domain, contains the
  code) in another.
- Identity is observed with `===` on values typed `NSError` or `AnyObject`; the items that use
  it say so. Never record a class name of a bridged error: the class is not public (D36).
- Hash values are recorded as equalities between two hashes.
- For a cast that the compiler knows always succeeds or always fails (`e as? NSError` for an
  `Error`, `is NSError`), route the value through `Any` (`(e as Any) as? NSError`) so that the
  cast is made at run time and builds without a diagnostic that would stop the build.
- The method of [RA] is called on the recovery attempter through `AnyObject` (`let o =
  attempter as AnyObject`, then `o.attemptRecovery?(fromError:optionIndex:)`); whether that
  spelling builds is decided by the oracle's build, not by this memo.
- Statements that may not build on Linux: until the implementing unit lists the area in
  `conformance/TARGET_AREAS.txt` a probe is built there against the toolchain's Foundation,
  which lacks members this area lists, and afterwards against Nashi's, where the call through
  `AnyObject` above needs the method of [RA] to be declared. Whether each builds is found by
  building, not from this memo.
- Items marked "may end the process" can raise an Objective-C exception or trap on iOS: each is
  alone in its probe, records every other value before the call in question, and is handled by
  `nashi-probe-author.md` R64 if it does end the process.

## Unspecified: confirm with a probe

### K: what the compiler decides

- K1. Whether `NSError(domain:code:)`, without the third argument, builds and gives the same
  error as with `userInfo: nil` (D1). Build both; record `domain`, `code`, and the count of
  `userInfo` of each.
- K2. Whether `NSError()` builds on the oracle's SDK, where the deprecation of [Einit0] has not
  yet begun. The build of the probe of X5 answers it.
- K3. Whether a type can adopt each protocol with the fewest members the pages allow: an
  enumeration that declares `CustomNSError` and nothing else; one that declares `LocalizedError`
  and nothing else; one that declares `RecoverableError` with only `recoveryOptions` and
  `attemptRecovery(optionIndex:)`. Build each and record one member read from a value.
- K4. Whether `NSError.UserInfoKey` and `NSErrorDomain` name the type `NSString`: bind a value
  of `NSString` to a constant of each alias type. Whether a key constant is accepted as a key of
  a `[String: Any]` literal and where a `String` is expected: build
  `[NSLocalizedDescriptionKey: "x"]` as the `userInfo` argument.
- K5. Whether `setUserInfoValueProvider(forDomain:)` builds without the second argument (the
  default `nil` of [Eprov]) (R8 uses the answer).
- K6. Whether `localizedDescription` is available on a value of a concrete Swift error type and
  on `any Error` alike (D35): read it from an enumeration value and from the same value held as
  `any Error`; record both strings, each with the bridged `domain` replaced by the text after
  its last `.` (Means of observation), and whether the two full strings are equal.

### V: the values of the constants

- V1. The string each of the 13 keys holds (D13). Record each constant as a string, one key per
  recorded entry.
- V2. The string each of the four domains holds (D13). Record each.
- V3. Whether a literal with the same text works as the key: an error created with the literal
  V1 records for `NSLocalizedDescriptionKey` as its only key, read with `localizedDescription`;
  and whether keys are case-sensitive: the same literal with its first letter in the other case,
  read with `localizedDescription` and compared with the default string of P5. The probe takes
  the literal by computing it from the constant (`NSLocalizedDescriptionKey.lowercased()` and
  the like), so that it holds no text this memo does not know.

### P: the properties of a plain NSError

"Plain" means created with `init(domain:code:userInfo:)` in a domain of the probe's own, with
no provider set for it.

- P1. `userInfo` of an error created with `nil`: its count (D3). The same for one created with
  `[:]`, and whether the two errors are equal (Q1).
- P2. Whether `userInfo` returns what was given: keys of the probe's own beside predefined
  ones, and values of the kinds `String`, `Int`, `Bool`, `[String]`, a nested `[String: Int]`,
  and another `NSError`. Record the sorted keys, each value after the cast back, and for the
  nested error `===` with the one put in.
- P3. Extremes of the code: `0`, `-1`, `Int.max`, `Int.min` read back from `code` (as strings
  beyond ±2^53).
- P4. The domain at its boundaries: the empty string, a string with spaces and non-ASCII
  characters, and a long one (1,000 characters) read back from `domain`; for each also whether
  `localizedDescription` is non-empty. The empty domain may end the process: it is alone in its
  probe.
- P5. The default `localizedDescription` (D5). Inputs: domain `"probe.NSError.<name>"` with the
  codes `42`, `0`, `-7`, and `Int.max`, no `userInfo`. Record each text; whether it contains the
  domain; whether it contains the code in decimal; whether the texts of two errors that differ
  only in the code differ; whether two errors with equal domain and code give the same text.
- P6. `localizedDescription` with the key (D5): the value is returned unchanged for an ordinary
  string, for a string with non-ASCII characters and a newline, and for the empty string
  (record whether `""` comes back or the default of P5). A value that is not a string (`5`, an
  array) may end the process: one probe per kind of value, recording `domain` and `code` first
  and then the description and whether it equals the default.
- P7. Whether the default description uses the other keys (D5, D12). Four errors of one domain
  and code, with `userInfo` holding: only `NSLocalizedFailureReasonErrorKey` = `"REASON."`; only
  `NSLocalizedFailureErrorKey` = `"FAILURE."`; both; neither. Record for each the
  `localizedDescription`, whether it contains `REASON.`, whether it contains `FAILURE.`, whether
  it equals the text of the fourth error, and `localizedFailureReason`.
- P8. `localizedFailureReason` without its key (D6): `nil` or a string, for a plain error of an
  own domain with no `userInfo` and with only `NSLocalizedDescriptionKey`.
- P9. The four members D7 to D10 give `nil` without their keys and the value with them; each
  with its key present and absent. Boundaries: an empty array of options (`[]` or `nil` comes
  back); an empty string for the suggestion and the help anchor. A value of the wrong type under
  each key (a `String` where the array belongs, an `Int` where a string belongs) may end the
  process: one probe per key, the other values recorded first.
- P10. What `NSDebugDescriptionErrorKey` changes (D12). Two errors of one domain and code, one
  with only that key = `"DEBUGTEXT"`, one without `userInfo`. Record whether their
  `localizedDescription` are equal, whether `description` and `debugDescription` of the first
  contain `DEBUGTEXT`, and `localizedFailureReason` of the first.
- P11. The default members in the four system domains (D5, D14). Inputs, no `userInfo`:
  `NSCocoaErrorDomain` with the codes `4`, `260`, and `987654321`; `NSPOSIXErrorDomain` with
  `2` and `987654321`; `NSOSStatusErrorDomain` with `-50` and `987654321`; `NSMachErrorDomain`
  with `5`. (The codes are arbitrary integers; this memo does not claim what they denote, except
  that [Guide] lists 2 among the POSIX codes.) Record for each the `localizedDescription`,
  whether it contains the domain string, `localizedFailureReason`, `localizedRecoverySuggestion`,
  and the count of `userInfo` before and after those reads. Whether a system domain supplies a
  recovery suggestion at all: `NSCocoaErrorDomain` with the codes `257`, `513`, `642`, `3840`,
  and `4865`, recording `localizedRecoverySuggestion` and the count of `userInfo` before and
  after (`p11_cocoa_suggestion_text` and `_facts`).
  The inputs above left most codes of three of the domains without an answer (N16), so the
  item also has the inputs that follow. Each is an `NSError` of the system domain named, with
  the code named and no `userInfo`. For every such error record, under a key that holds the
  code in decimal (so that the answer of each code can be read from the record by its number):
  `localizedDescription`; `localizedFailureReason` and `localizedRecoverySuggestion`, each so
  that `nil` and `""` differ (Means of observation); whether `helpAnchor`,
  `localizedRecoveryOptions`, and `recoveryAttempter` are `nil`, one `Bool` each; and the count
  of `userInfo` after those reads. These are texts in the language of the process (N4): they
  are recorded as texts, and beside them, apart from the texts, the facts that hold in any
  language: whether the description equals that of the code `987654321` of the same domain
  with the one number replaced, and whether the failure reason and the suggestion are `nil`.
  An error that ends the process on one of these reads is handled by `nashi-probe-author.md` R64,
  the code being the input.
  - (a) `NSCocoaErrorDomain`, every code to which [CEC] gives a name and [SFC] a number. [CEC]
    lists the names and no numbers; [SFC] gives a number to 48 of the names that are not
    deprecated, and these are the 48 inputs: `4`; `255` to `264`, each; `512`, `513`, `514`,
    `516`, `517`, `518`; `640`, `642`; `768`, `769`; `1024`; `2048`; `3072`; `3328`; `3584` to
    `3588`, each; `3840`, `3841`, `3842`, `3851`, `3852`; `4097`, `4099`, `4101`; `4353`,
    `4354`, `4355`; `4608` to `4611`, each; `4864`, `4865`, `4866`. The 52 other names of
    [CEC] that are not deprecated (those of Core Data, of services, of text documents, of
    sharing, and of font download) have no number in a source this memo may use and are not
    inputs.
  - (b) `NSCocoaErrorDomain`, numbers to which [SFC] gives no name, next to those of (a): `0`,
    `1`, `3`, `5`, `254`, `265`, `515`, `519`, `641`, `643`, `4098`, `4100`, `4867`, and `-1`.
    Whether each answers as the code `987654321` does is the fact recorded.
  - (c) `NSPOSIXErrorDomain`, every integer from `0` to `108`, and `-1`. [Errno] numbers the
    errors from 1 to 107 and names 107 as the last; 0, 108, and -1 are the numbers on either
    side of that range.
  - (d) `NSMachErrorDomain`, every integer from `0` to `60`, and `255`, `256`, `-1`, and
    `987654321`. [Kern] names the codes 0 to 56 and gives 256 as the bound of the codes of the
    kernel; 57 to 60, 255, -1, and 987654321 are numbers it names no code for. Codes of the
    other subsystems are the inputs of (e) and (g).
  The lists (a) to (d) left the items of N16 open, so the item also has the lists (e) to (g)
  (cycle 54). They are recorded as (a) to (d) are, the texts apart from the facts, with what
  each list adds. The numbers are written here as Swift expressions of type `Int` and are
  the codes as given to `init(domain:code:userInfo:)`; a key holds the code in decimal as
  `String(code)` gives it. This memo does not claim what any of these numbers denotes: [MErr]
  says only that a Mach code is read as three fields, the system (6 bits from bit 26), the
  subsystem (12 bits from bit 14), and the number (the low 14 bits), and the lists are built
  on those fields so that the goldens show which of them have a text. "The form without a
  text" below is the `localizedDescription` of the code `987654321` of the same domain with
  each `987654321` replaced by the code in decimal.
  - (e) `NSMachErrorDomain`, single codes: `1000`, `-100`, `-400`, `1 << 14`, `16383`,
    `(1 << 26) - 1`, `1 << 26`, `5 << 26`, `1650`, `27650`, `(1 << 32) + 5`, and
    `(1 << 32) + 61`. Besides the record of (a) to (d), the facts: whether the description is
    the form without a text; and for the two codes past 32 bits whether the description
    contains the whole code in decimal and whether, with the whole code replaced by the low
    word (`5`, `61`), it equals the description of that low word.
  - (f) `NSPOSIXErrorDomain`, codes outside 32 bits and at their edge: `(1 << 32) + 13`,
    `(1 << 32) + 108`, `1 << 32`, `(1 << 31) - 1`, `1 << 31`, `Int.max`, and `Int.min`.
    Besides the record of (a) to (d), the facts: whether the description contains the whole
    code in decimal; whether the failure reason is `nil`; and for `(1 << 32) + 13` whether
    its failure reason equals that of the code `13`, for `(1 << 32) + 108` and `1 << 32`
    whether the description, with the whole code replaced by the low word (`108`, `0`),
    equals the description of that low word.
  - (g) `NSMachErrorDomain`, the fields one by one, to find which have a text. The code of
    the system `s`, the subsystem `b`, and the number `n` is `(s << 26) | (b << 14) | n`.
    - (g1) For every `s` from `0` to `63`, every `b` of `0` to `16` and `4095`, and every
      `n` from `0` to `3`: 4608 codes.
    - (g2) For every pair of `s` and `b` of (g1) in which at least one of the four codes has
      a description that is not the form without a text (found by the probe as it runs):
      every `n` from `4` to `255`, and `16383`.
    - (g3) Every integer from `-400` to `-99`, from `999` to `1100`, from `1599` to `1700`,
      and from `27599` to `27700`: 608 codes.
    Recorded for (g1) to (g3), since most of these codes are expected to have no text. The
    texts: under the code in decimal, the `localizedDescription` of every code whose
    description is not the form without a text, and of no other. The facts: the codes whose
    description is not the form without a text, as an array of integers in ascending order;
    the count of the codes read; and the codes whose `localizedFailureReason` or
    `localizedRecoverySuggestion` is not `nil`, as such an array. For (g2) also the pairs
    found, each as the code of its `n` = 0, in ascending order. The codes of one list may
    be divided among several records (by ranges of `s` for (g1) and (g2), by range for
    (g3)) so that each is made within the time a probe has; each record then holds the
    values above for its own codes.
  The lists (e) to (g) read a sample of the subsystems and of the numbers, and N16 had to say
  what a code between two points of the sample gives. The list (h) (the whole-field revision)
  reads each field whole wherever that is a number of codes a set of records can hold, so
  that the answer for such a code is a recorded one. It is built on the same three fields
  and claims nothing of what a code denotes. Its terms:
  - *The rest* of a description. Let `P` and `S` be the parts of the `localizedDescription`
    of the Mach code `987654321` before and after the one place where it holds `987654321`.
    For a code `c` whose description starts with `P` followed by `String(c)`, the rest is
    everything after that. A description that does not start so has no rest, and such a code
    is recorded by itself in every list below (its code among the facts, its whole
    description among the texts); none is expected.
  - A code has *no text* when its rest is `S` (the form without a text of (e)); it has *the
    unknown-code text* when its rest equals the rest of the Mach code `16383` (which (e)
    recorded as a text that says the code is unknown); it has *the text of its pair* when its
    rest equals the rest of the number `16383` of its own system and subsystem; otherwise it
    has *a text of its own*. The four are told apart by comparing strings read in the same
    process, so the facts hold in any language.
  - *Runs.* Where a list records which codes, subsystems, or numbers have a property and
    most of them may have it, they are recorded as runs: a flat array of integers, two per
    run, the first and the last of each maximal stretch of consecutive values that have the
    property, ascending. Where few are expected they are an ascending array, as in (g).
  Every code of (h) is an `NSError` of `NSMachErrorDomain` with no `userInfo`, and of every
  code `localizedDescription`, `localizedFailureReason`, and `localizedRecoverySuggestion`
  are read. Every record of the facts of (h) holds, besides what its list names: the count
  of the codes it read, and the codes whose failure reason or suggestion is not `nil`, as an
  ascending array (none is expected). As for (g), the codes of one list may be divided among
  as many records as the time of a probe requires (by system, by ranges of the subsystem, by
  ranges of the number); a record then holds the values of its list for its own codes, and
  the division is such that every code of the list is in exactly one record of the facts and
  one of the texts.
  - (h1) The subsystem field of the systems that have a text. A system `s` from `0` to `63`
    is read when the code `s << 26` does not have no text (found by the probe as it runs;
    (g1) shows eight). For each such system, every subsystem `b` from `0` to `4095`, with the
    numbers `0`, `1`, `2`, `3`, and `16383`: 20480 codes a system. The facts, for each
    system read: the class of every subsystem, as a flat array of three integers per maximal
    stretch of consecutive subsystems of one class (first subsystem, last subsystem, class),
    where the class of a subsystem is decided by the rest of its number `16383`: `0` for no
    text, `1` for the unknown-code text, and `2`, `3`, and so on for each other rest, numbered
    in the order in which the ascending subsystems of that system first show it; the count of
    those other rests; and the subsystems in which one of the numbers `0` to `3` does not
    have the text of its pair, as an ascending array. Also the systems read, as an ascending
    array. The texts, for each system read: the other rests, in the order of their classes.
  - (h2) The subsystem field of the systems that have no text: every system from `0` to `63`
    that (h1) does not read, every subsystem from `0` to `4095`, with the numbers `0` and
    `16383`: 8192 codes a system. The facts: the codes that do not have no text, as an
    ascending array (none is expected from (g1)). The texts: the description of each such
    code, under the code in decimal.
  - (h3) The low numbers of every pair that can have texts of its own. The pairs are, of
    every system of (h1): each subsystem of the class `1`, and each subsystem of the array
    of (h1) in which a number from `0` to `3` does not have the text of its pair. For each
    pair, every number from `0` to `255`. The facts: the pairs, each as the code of its
    number `0`, ascending; the codes that have a text of their own, ascending; the codes that
    have no text, ascending. The texts: under the code in decimal, the description of every
    code that has a text of its own, and of no other.
  - (h4) The rest of the number field. For every pair of (h3) whose subsystem is at most
    `16` or is `4095`, and for every other pair of (h3) in which (h3) found a code with a
    text of its own: every number from `256` to `16382`. The facts and the texts as in (h3),
    except that the codes that have no text are recorded as runs.
  - (h5) The codes just below zero: every integer from `-16384` to `-1`. In their low 32 bits
    these are all the numbers of the system 63 and the subsystem 4095, a pair that (g1)
    shows without a text and in which (g3) found 300 codes with one. The facts: the codes
    that have a text of their own, ascending; the codes that have the unknown-code text, as
    runs. The texts: under the code in decimal, the description of every code that has a
    text of its own, and of no other.
  With (h) every subsystem of every system is read at its number `0` and its number `16383`,
  and, if the subsystems `0` and `1` of the system `0` are of the class `1` as (g2) lets one
  expect, so is every code from `-16384` to `32767`. What (h) still does not read is under
  N16.
- P12. `underlyingErrors` (D11): with neither key (count); with only `NSUnderlyingErrorKey`;
  with only `NSMultipleUnderlyingErrorsKey` holding two errors; with both, where the single one
  has code 1 and the array holds codes 2 and 3: record the codes in the order returned, and
  `===` of each element (cast to `NSError`) with the object put in. An empty array under the
  second key. A value of the wrong type (a `String` under `NSUnderlyingErrorKey`, an array
  holding a `String` under the other) may end the process: one probe each.
- P13. `recoveryAttempter` returns the object stored: `===` with an instance of a class of the
  probe put under the key, and what comes back for a value that is not an object of a class (a
  `String`): record whether it is `nil` and its cast to `String`.
- P14. Reading the localized members does not change `userInfo`: the sorted keys before and
  after reading all six of D15 and `underlyingErrors`, for an error with one key of the probe's
  own.
- P15. Whether the dictionary given is copied: build the error from a `var` dictionary of
  strings and numbers, add a key to the variable afterwards, and record the sorted keys of the
  error's `userInfo`.

- P16. A value that is not a string under the two failure keys (P7, "Ended the process"). Two
  errors of one domain and code, one with only `NSLocalizedFailureReasonErrorKey` = `5`, one
  with only `NSLocalizedFailureErrorKey` = `5`. One step short of the reads in question, for
  each: `domain`, `code`, the count of `userInfo`, the stored value after `as? Int`, whether it
  is a `String`, and the members of the other keys (`localizedRecoverySuggestion`, `helpAnchor`:
  `nil` or not). Then, each alone in a probe of its own with a value recorded before it,
  because it may end the process: `localizedFailureReason` of the first; `localizedDescription`
  of the first; `localizedDescription` of the second; `localizedFailureReason` of the second
  (which the key of the second may not concern at all: `nil` is the other answer).
- P17. The fourth key `localizedDescription` asks a provider for (Observed, R2), whose string is
  `"NSDescription"` and for which no constant is documented. Three errors of one domain and
  code with no provider: `userInfo` holding only `"NSDescription"` = `"DESC4"`; holding it and
  `NSLocalizedFailureReasonErrorKey` = `"REASON."`; holding none. Record each
  `localizedDescription`, whether it contains `DESC4`, whether it equals `DESC4`, whether it
  equals the text of the third; and of the first, `localizedFailureReason` (as a one-element or
  empty array) and whether `description` contains `DESC4`.

### Q: equality, hash, description, copying

- Q1. When two plain errors are equal (D20). Pairs: same domain, code, and `userInfo`
  (`["k": "v"]` in both); same domain and code, both without `userInfo`; codes differ; domains
  differ; only `userInfo` differs (`["k": "v"]` against `["k": "w"]`, and against none); `nil`
  against `[:]`; an error against itself. Record for each pair `==`, `isEqual(_:)` in both
  directions, and whether the two `hash` values are equal. Also `isEqual(_:)` with `nil` and
  with an object of another class (a string).
- Q2. The text of `description` and `debugDescription`, and of `String(describing:)` and
  `String(reflecting:)`, for a plain error with domain `"probe.NSError.<name>"`, code `7`, and
  (a) no `userInfo`, (b) the one entry `["k": "v"]`, (c) only `NSLocalizedDescriptionKey` =
  `"DESC"`. Record whether each contains the domain, the code in decimal, `k`, `v`, `DESC`;
  whether `description` equals `debugDescription`; whether `String(describing:)` equals
  `description` and `String(reflecting:)` equals `debugDescription`; and, in a probe of its own,
  the four texts.
- Q3. `copy()` of a plain error (D21): `===` with the receiver, and `==`; its domain, code, and
  `userInfo` keys, for an error without `userInfo` and for one with three keys
  (`q3_copy_userInfo_keys`).
- Q5. The text of `description` when `userInfo` holds the keys that `description` asks a
  provider for (Observed, R11; Q2 has only `NSLocalizedDescriptionKey`). Errors of domain
  `"probe.NSError.<name>"` and code `7` with no provider, whose `userInfo` is: (a) only
  `NSDebugDescriptionErrorKey` = `"DEBUGTEXT"`; (b) that and `NSLocalizedDescriptionKey` =
  `"DESC"`; (c) only `NSLocalizedFailureReasonErrorKey` = `"REASON."`; (d) only
  `"NSDescription"` = `"DESC4"`; (e) two keys of the probe's own, `"a"` = `1` and `"b"` =
  `"two words"` (how several entries and a value with a space are written; the order of the two
  entries may vary, so the text is recorded with the facts beside it: contains `a=1`, contains
  `two words`). Record each `description`, whether it equals `debugDescription`, and for (a) to
  (d) which of the texts it contains and where the text between the first pair of quotation
  marks comes from (equal to `DEBUGTEXT`, `DESC`, `REASON.`, `DESC4`, or `(null)`).
  How the two errors with two entries, (b) and (e), are recorded (the whole-field revision,
  which withdraws what the revision of cycle 53 said here: that the order of the entries is
  taken to differ from one process to the next and that no text with two entries is
  recorded). Whether a text is the same in every run is not for this memo to infer: the
  oracle runs every probe several times and quarantines the one whose runs disagree
  (PROMPT.md §7.2). So the whole text is recorded, and the facts that no order decides are
  recorded apart from it, in a record that holds no whole text, so that they have a golden
  whatever becomes of the text:
  - of (e), the whole `description`, with the four facts first recorded beside it (contains
    `a=1`, contains `two words`, contains `"two words"` in quotation marks, equals
    `debugDescription`): this is the record of cycle 52, which the oracle's runs agreed on,
    and it is kept as it was, inputs and keys;
  - of (e), in a record of its own, each as a `Bool` or an `Int`: whether the text starts
    with the text of the same error up to and including `UserInfo={` (the domain, the code,
    and `"(null)"`, as Q2 gives them), whether it ends with `}`, whether it contains `a=1`,
    whether it contains `b=two words`, whether it contains the separator `, `, the count of
    characters of the text, whether the text equals one of the two texts that differ only in
    the order of the two entries (one `Bool` for "either of them", never which), and whether
    it equals `debugDescription`. Every value of this record is the same whichever entry is
    written first; it holds no text, not the part after `UserInfo=`, not which entry comes
    first, and no position of an entry;
  - of (b), the whole text in the record of the whole texts of (a) to (d), as first written;
    and in a record of its own the facts the item already names (which values the text
    contains, what the first quoted part equals, whether it equals `debugDescription`) and
    the count of characters.
  The whole `description` of the errors with exactly one entry is recorded as well: (a),
  (c), (d), and two more, (f) only `"a"` = `1` and (g) only `"b"` = `"two words"`, which show
  how a number and a string with a space are written without any order entering the record.
- Q4. Errors as hashed values: two equal errors by Q1 inserted into a `Set<NSError>` (count),
  and `AnyHashable` of each compared; the same for two that differ in code.

### R: user info value providers

Each item sets a provider for a domain of the probe's own and sets it to `nil` at its end.

- R1. `userInfoValueProvider(forDomain:)` for a domain nothing has used: whether it is `nil`
  (D19); after setting a provider: non-`nil`; and what the returned closure gives when the probe
  calls it itself with an error and `NSLocalizedDescriptionKey` (the provider's value).
- R2. Which keys the provider is asked for by each property (D15, D16). A provider that logs
  every key and answers `nil`; read, one at a time and with the log cleared between,
  `localizedDescription`, `localizedFailureReason`, `localizedRecoverySuggestion`,
  `localizedRecoveryOptions`, `recoveryAttempter`, `helpAnchor`. Record the keys of each read in
  order (more than one key for a read, such as the failure keys of P7 during
  `localizedDescription`, is an answer), and whether the error passed is the one read (`===`
  after a cast to `NSError`).
- R3. Each of the six properties returns what the provider answers for its key: a provider that
  answers every one of the six keys with a distinct value (strings, an array of two strings, an
  object of the probe); record the six properties.
- R4. The dictionary wins (D15): for an error whose `userInfo` holds
  `NSLocalizedDescriptionKey`, record the description and how often the provider was called for
  that key (0 or more); the same for the other five keys.
- R5. No caching (D17): a provider that answers `"A"` the first time and `"B"` the second;
  record two successive reads of `localizedDescription` and the number of calls.
- R6. A provider's answer `nil` (D16): the six properties compared with those of an error of a
  domain without provider (the default description of P5 with the domain replaced, `nil` for the
  others).
- R7. The answers do not enter the dictionary: the sorted keys of `userInfo` before and after
  the reads of R3.
- R8. A second provider for the same domain (D18): which of the two answers afterwards (record
  the description and each provider's call count). Then `nil` as the provider: what
  `userInfoValueProvider(forDomain:)` returns, the description (the default again or not), and
  whether the first two providers are called.
- R9. Domains are matched exactly: with a provider for `"probe.NSError.<name>"`, the
  description and the call count for an error of that domain, of the same string in another
  letter case, of the string with a suffix, and of an unrelated domain.
- R10. Whether an error created before the provider was set uses it: create, read the
  description, set the provider, read again; record both.
- R11. Whether members outside the six ask the provider: with the logging provider of R2, read
  `description`, `debugDescription`, `underlyingErrors`, `userInfo`, `domain`, `code`, `hash`,
  and compare two errors with `==`; record the keys logged for each (an empty log is an answer).
- R12. A provider's answer of the wrong type (an `Int` for `NSLocalizedDescriptionKey`, a
  `String` for `NSLocalizedRecoveryOptionsErrorKey`) may end the process: one probe per key,
  everything else recorded first.
- R13. A provider that itself reads a property of the error it is given: reading `domain` and
  `code` inside the provider (record them); reading `localizedFailureReason` from inside the
  call for `NSLocalizedDescriptionKey` (record the log of keys). Reading the same property from
  inside its own call would recurse and is not probed (N8).

- R14. What `description` does with a provider's answers (Observed, R11). A provider that
  answers exactly one of the four keys `description` asks for, one error per key:
  `NSDebugDescriptionErrorKey` with `"P-DEBUG"`, `"NSDescription"` with `"P-DESC4"`,
  `NSLocalizedDescriptionKey` with `"P-DESC"`, `NSLocalizedFailureReasonErrorKey` with
  `"P-REASON"`; each error in a domain of its own with its own provider. Record `description`
  with the domain replaced by the text after its last `.`, whether it contains the answer,
  the keys the provider was asked for in order (whether an answer ends the asking, as it does
  for `localizedDescription` in R13), and the sorted keys of `userInfo` afterwards.

### L: LocalizedError

- L1. The defaults (D23): for an enumeration that adopts `LocalizedError` and declares no
  member, whether each of the four properties is `nil`, read from the value directly.
- L2. `localizedDescription` of a `LocalizedError` (D32, D35): for a value whose
  `errorDescription` is `"E-DESC"`, read on the value, on the value as `any Error`, and on the
  value cast to `NSError`; record the three strings.
- L3. The other three: for a value with `failureReason` `"E-REASON"`, `recoverySuggestion`
  `"E-SUGGEST"`, `helpAnchor` `"E-HELP"`, record `localizedFailureReason`,
  `localizedRecoverySuggestion`, `helpAnchor` of the bridged error; and for a value that
  declares none, whether each is `nil`.
- L4. Whether the strings are in the dictionary (D33): the sorted keys of `userInfo` of the
  bridged error of L3 (all four declared), read before any localized member and again after all
  of them. [Ovl] gives no key; the first sketch of [SE112] gives the four keys.
- L5. `localizedDescription` of an error that gives none: (a) an enumeration that conforms to
  `Error` only; (b) a `LocalizedError` whose `errorDescription` is `nil`. Record each text
  with the bridged `domain` replaced by the text after its last `.` (Means of observation);
  whether it contains the type's name (the text after the last `.` of the domain); whether it
  contains the code in decimal; and whether it equals the description of a plain `NSError`
  created with the bridged error's `domain` and `code` (created and read after the cast, so
  that the registration of D33, if any, is the same for both).
- L6. Whether the description uses the failure reason (P7 for a bridged error): a
  `LocalizedError` with `failureReason` `"E-REASON"` and no `errorDescription`; record
  `localizedDescription` and whether it contains `E-REASON`.
- L7. How often the protocol member is read (D17, D33): an error type whose `errorDescription`
  counts its calls; bridge one value once, read `localizedDescription` of that `NSError` twice,
  and record the count after the cast, after the first read, and after the second.
- L8. An empty `errorDescription` (`""`): whether `localizedDescription` is `""` or the default
  of L5.
- L9. A class as the error type: a final class that adopts `LocalizedError` and whose
  `errorDescription` returns a stored variable; bridge it, change the variable, and record
  `localizedDescription` before and after the change.

### C: CustomNSError and the default domain and code

- C1. The defaults of `CustomNSError` (D26), read from the value and the type directly, for an
  enumeration with the cases `a`, `b`, `c` that declares no member: whether `errorDomain` equals
  `String(reflecting:)` of the type, the text after its last `.`, `errorCode` of each case, the
  count of `errorUserInfo`. The same for a structure and for a final class (one value each).
- C2. The default code of an enumeration with payloads (D30): cases declared in the order
  `a`, `b(Int)`, `c`, `d(String)`, `e`; record `errorCode` of one value of each case (two values
  of `b` with different payloads included). [RT] says the tag decides; no source here says how
  tags are numbered when some cases carry values.
- C3. The code from a raw value (D27, D30): a `CustomNSError` enumeration with `Int` raw values
  `10` and `-20`; one with `UInt8` raw values `0` and `255`; one with `Int8` raw value `-128`;
  one with `UInt` raw value `UInt.max` (the bit-pattern rule gives `-1`; a trap is the other
  answer, so this value is alone in its probe: may end the process); one with `String` raw
  values (no integer: the default of C1). Record `errorCode` and the bridged `code` of each.
- C4. A type that declares all three members: `errorDomain` `"probe.NSError.<name>"`,
  `errorCode` `77`, `errorUserInfo` `["k": "v", "n": 3]`. Record `domain`, `code`, and the
  sorted keys and values of `userInfo` of the bridged error.
- C5. Which description wins when both are given (D33): a type that is `CustomNSError` and
  `LocalizedError`, with `errorUserInfo` `[NSLocalizedDescriptionKey: "FROM-USERINFO"]` and
  `errorDescription` `"FROM-PROTOCOL"`. Record `localizedDescription` of the bridged error and
  the value under the key in its `userInfo`. By [Ovl] the dictionary's value is returned; by the
  first sketch of [SE112] the protocol's value overwrites it.
- C6. The domain and code of an error that is not a `CustomNSError` (D29, D30): an enumeration
  without raw values (cases `a`, `b`): whether `domain` equals `String(reflecting:)` of the
  type, the text after its last `.`, the code of each case; an enumeration with `Int` raw
  values `10` and `20`: the codes; a structure: the code; a final class: the code.
- C7. The domain of nested and generic types: an error type nested in another type of the
  probe, and a generic structure `G<T>: Error` used as `G<Int>` and `G<String>`. Record for each
  whether `domain` equals `String(reflecting:)` of the type, and whether the two instantiations
  of `G` have the same domain.
- C8. When and how often the members are read (D36): a `CustomNSError` whose `errorCode`,
  `errorUserInfo`, and static `errorDomain` count their calls. (a) Hold one value as
  `any Error`, cast that existential to `NSError` twice, read `code` and `userInfo` of each
  twice; record the three counts after each step and whether the two casts give the same object
  (`===`). (b) Cast the concrete value twice; record the same.
- C9. `errorDomain` equal to `NSCocoaErrorDomain` (D33): a type that is `CustomNSError` with
  that domain and code `987654321`, and `LocalizedError` with all four strings. Record the
  sorted keys of `userInfo` of the bridged error and its four localized members. By [Ovl] the
  four keys are in the dictionary for this domain only.
- C10. A provider set before the first bridging (D33): the probe sets its own provider (which
  answers `"PROBE-PROVIDER"` for `NSLocalizedDescriptionKey`) for the domain of a type that is
  `CustomNSError` and `LocalizedError` with `errorDescription` `"FROM-PROTOCOL"`, then bridges a
  value for the first time. Record `localizedDescription` and the provider's call count. By
  [Ovl] the probe's provider stays and answers.
- C11. Whether bridging registers a provider (D33): for a `LocalizedError` type with an own
  `errorDomain`, and for a type that conforms to `Error` only (domain read from the bridged
  error), record whether `userInfoValueProvider(forDomain:)` is `nil` before the first cast,
  after the cast alone, after reading `userInfo`, and after reading `localizedDescription`.
- C12. A plain `NSError` in the domain of a bridged Swift type: after bridging a
  `LocalizedError` value with `errorDescription` `"FROM-PROTOCOL"`, create
  `NSError(domain: <that domain>, code: <that code>)`. Record its `localizedDescription`,
  whether it equals `"FROM-PROTOCOL"`, and whether it equals the default of P5 for that domain
  and code.

### B: bridging there and back

- B1. An `NSError` as an `Error` and back (D38): `(e as Error) as NSError === e`, for a plain
  error; `domain` and `code` read through the round trip.
- B2. Throwing and catching (D39): a function of the probe throws a plain `NSError`; caught
  with `catch let x as NSError`, record `x === e`; caught with a bare `catch`, record
  `(error as NSError) === e`. The same function throwing an enumeration value, caught with
  `catch let x as NSError`: record `domain` (as in C6) and `code`.
- B3. The round trip of a Swift value (D40): an enumeration with a case carrying an `Int` and a
  `String`; `((v as NSError) as Error) as? E`; record whether the cast succeeds and the payload;
  and the cast to another error type of the probe (`nil`). The same through `Any`
  (`(v as NSError) as Any as? E`).
- B4. A plain `NSError` cast to a Swift error type (D40): `NSError(domain: <the domain C6
  records for E>, code: 0) as Error as? E`, for an enumeration `E` whose first case would have
  that code. Record whether it is `nil`.
- B5. The dynamic casts (D28): for an enumeration value `v` held as `any Error`, record
  `(v as Any) is NSError`, whether `(v as Any) as? NSError` is non-`nil`, and whether
  `v as AnyObject` cast with `as? NSError` is non-`nil` with the same `domain` and `code` as
  `v as NSError`.
- B6. The class of the bridged object (D36): for `n = v as NSError`, record `n.isKind(of:
  NSError.self)`, `n.isMember(of: NSError.self)`, and `type(of: n) == NSError.self`. For a plain
  error, the same three.
- B7. Equality of bridged errors (D37). Record `==`, `isEqual(_:)` in both directions, and the
  equality of the hashes for: (a) two casts of equal values of a `Hashable` enumeration; (b) two
  different cases of it; (c) two values of the same case with different payloads; (d) two values
  of a structure that is not `Equatable`, with equal fields; (e) a bridged enumeration value
  against a plain `NSError` with its domain and code; (f) a type whose `==` calls every two
  values equal while their `errorCode` differ; (g) a type whose `==` calls no two values equal
  while domain, code, and `userInfo` agree.
- B8. `description` of a bridged error (D36): whether `(v as NSError).description` equals
  `String(describing: v)`, for an enumeration case with a payload and for a type with its own
  `CustomStringConvertible` text `"CUSTOM-TEXT"`; and whether `debugDescription` equals
  `String(reflecting: v)` for a type with its own `CustomDebugStringConvertible` text. Record
  the equalities; record the texts only for the types with a text of their own.
- B9. `copy()` of a bridged error (D36): `===` with the receiver.
- B10. `userInfo` of a bridged error that has none (D31): its count, for an `Error`-only
  enumeration and for a `CustomNSError` with the default dictionary.
- B11. A class instance as the error: a final class that conforms to `Error`; `((c as NSError)
  as Error) as? C` compared with `===` to the instance.
- B12. A subclass of `NSError` written in Swift that overrides `localizedDescription` to return
  `"OVERRIDDEN"` (D22): record `(s as Error).localizedDescription`, `((s as Error) as NSError)
  === s`, and `domain` and `code` as given to the initializer of the superclass.
- B13. `Error.localizedDescription` of an `NSError` held as `any Error` (D35), with and without
  `NSLocalizedDescriptionKey`: equal to the `NSError`'s own.
- B14. The description of an error interpolated or printed as an `Error`: for a plain `NSError`
  `e` held as `any Error`, whether `String(describing: x)` equals `e.description`.
- B15. An optional or a `Result`: `Result<Int, any Error>.failure(v)` taken apart and cast to
  `NSError` gives the same `domain` and `code` as `v as NSError`.

- B16. The text of `description` of a bridged error that has no text of its own (D36;
  Observed, B8: it is not `String(describing:)` of the value). For an enumeration case with a
  payload `p(1)`, a case without payload, and a structure with one stored property, none of
  them `CustomStringConvertible`: whether `(v as NSError).description` equals
  `String(reflecting: v)`, whether it equals `String(describing: v)`, whether
  `debugDescription` equals `description`, and the text with the module name removed (the text
  after the first `.` when the text starts with the module's name, found as the prefix of
  `String(reflecting:)` of the type up to its first `.`). The same equalities for
  `String(describing: v as NSError)` and for `"\(v as NSError)"`.

### A: RecoverableError

- A1. The default handler form (D25), called on the value directly: a type whose
  `attemptRecovery(optionIndex:)` logs the index and returns `true` for index 0 and `false`
  otherwise. Call `attemptRecovery(optionIndex:resultHandler:)` with 0 and with 1; record the
  log of the whole call in order (method entered with which index, handler called with which
  value, call returned), which shows that the handler runs once and before the call returns.
- A2. A type that implements the handler form itself: called directly, record that its own
  implementation ran and the `Bool` form did not.
- A3. The index is passed through unchecked: `-1` and `99` with two options; record the index
  the method received (direct call, both forms).
- A4. The bridged error (D32): for a type with `recoveryOptions` `["Retry", "Cancel"]`, record
  `localizedRecoveryOptions`, whether `recoveryAttempter` is `nil`, and the sorted keys of
  `userInfo` (D33). For `recoveryOptions` `[]`: whether `localizedRecoveryOptions` is `nil` or
  empty. The attempter (D34): `attemptRecovery?(fromError:optionIndex:)` called through
  `AnyObject` with the bridged error and the indexes 0 and 1; record whether the optional call
  found the method, its results, and the type's log of indexes.
- A5. Whether the attempter is one object: `recoveryAttempter` read twice from one bridged
  error, compared with `===` (as `AnyObject`). By [Ovl] each read makes a new object.
- A6. An error that is not recoverable: for a bridged `Error`-only enumeration and a bridged
  `LocalizedError`, whether `localizedRecoveryOptions` and `recoveryAttempter` are `nil`.
- A7. A type that is `RecoverableError`, `LocalizedError`, and `CustomNSError` at once, with
  `errorUserInfo` holding `NSLocalizedRecoveryOptionsErrorKey` = `["FROM-USERINFO"]` and
  `recoveryOptions` `["FROM-PROTOCOL"]`: which array `localizedRecoveryOptions` gives (C5 for
  the options).

### X: together

- X1. A bridged Swift error as an underlying error: a plain `NSError` whose `userInfo` holds
  an enumeration value (cast to `NSError`) under `NSUnderlyingErrorKey`; record whether
  `underlyingErrors.first as? E` gives the value, and the same when the value is stored without
  the cast (`v as Any`).
- X2. `errorUserInfo` that carries `NSUnderlyingErrorKey`: `underlyingErrors` of the bridged
  error (count, and the code of the first).
- X3. A chain: an error whose underlying error has an underlying error; `underlyingErrors` of
  the outer one holds one element (not two): record the count and the codes one level at a time.
- X4. A plain `NSError` and a provider and a bridged type sharing one domain: C10 and C12 are
  this interaction; here, a `CustomNSError` whose `errorUserInfo` has
  `NSLocalizedFailureReasonErrorKey` and whose domain has the probe's provider answering
  `NSLocalizedDescriptionKey`: record both members.
- X5. `NSError()` (K2, [Einit0]): `domain`, `code`, the count of `userInfo`, and whether
  `localizedDescription` is non-empty. May end the process: alone in its probe, with a value
  recorded before the call.
- X6. Equality with nested errors (Q1): two outer errors with the same domain and code whose
  `userInfo` hold, under `NSUnderlyingErrorKey`, two separately created errors that are equal,
  and two that differ in code; record `==` of the outer pair in each case.
- X7. A Swift error bridged, stored in an `[NSError]`, and sorted or searched: `firstIndex(of:)`
  with another cast of an equal value (B7 (a) through `Equatable` of the array). The cases carry
  payloads and have one code (`p(1)`, `p(2)`, `p(3)`), so that equality by `Hashable` gives the
  indexes 1 and 2 and equality by domain and code alone gives 0 for both; record also that the
  codes are equal.

- X8. `domain` of an error made by `NSError()` (X5, "Ended the process"): a probe that
  records a value, makes the error, and records `domain` (the string, and whether it is
  empty). May end the process: alone in its probe. Beside it, each alone in a probe as well
  and with a value recorded first: whether `localizedFailureReason` is `nil`; the count of
  `underlyingErrors`; and `==` of two such errors with the equality of their hashes.

## Boundaries and interactions of each symbol

Where the three kinds of case of §7.6 step 4 lie for each symbol; the item names are those above.

| Symbols | Normal | Boundary | Interaction |
|---|---|---|---|
| `NSError.init(domain:code:userInfo:)` | D1, K1, P2 | P1, P3, P4 | P15, Q1, B1 |
| `NSError.init()` | X5, X8 | X5 (the only call) | K2, X8 (equality) |
| `domain`, `code` | D2, P2 | P3, P4 | C4, C6, B2 |
| `userInfo` | D3, P2 | P1, P15 | P14, R7, L4, C4, B10 |
| `localizedDescription` | D5, P5, P6 | P6 (empty, wrong type), P11, P16 | P7, P17, R3 to R6, L2, C5, B12 |
| `localizedFailureReason` | D6, P7 | P8, P9, P16 | R2, R3, L3, L6 |
| `localizedRecoverySuggestion`, `helpAnchor` | D7, D10, P9 | P9 (empty, wrong type) | R3, L3 |
| `localizedRecoveryOptions` | D8, P9 | P9 (empty array, wrong type) | R3, A4, A7 |
| `recoveryAttempter` | D9, P13 | P13 (a value that is no object) | R3, A4, A5 |
| `underlyingErrors` | D11, P12 | P12 (neither key, empty array, wrong type) | X1 to X3, R11 |
| `setUserInfoValueProvider(forDomain:provider:)` | D15, R3 | R8 (second provider, `nil`), R9 | R4, R10, C10, X4 |
| `userInfoValueProvider(forDomain:)` | D19, R1 | R1 (unused domain), R8 | C11 |
| the 13 keys | V1 | V3 | P6 to P13, R2 |
| the 4 domains | V2 | P11 (unknown codes) | C9 |
| `NSError.UserInfoKey`, `NSErrorDomain` | K4 | none (aliases) | K4 |
| conformances `Equatable`, `Hashable`, `NSObjectProtocol` | Q1 | Q1 (`nil` against `[:]`, another class) | Q4, B7, X6, X7 |
| conformances `CustomStringConvertible`, `CustomDebugStringConvertible` | Q2, Q5 | Q2 (no `userInfo`) | P10, R14, B8, B14, B16 |
| conformance `NSCopying` | Q3 | none | B9 |
| conformance `Error` | B1, B2 | B4 | B12, B13, B15 |
| conformances `CVarArg`, `NSCoding`, `NSSecureCoding`, `Sendable`, `SendableMetatype` | the conformance builds | none | none (N5, N6) |
| `CustomNSError` and its members | D26, C1, C4 | C2, C3 | C5, C8 to C12, X2 |
| `CustomNSError.errorCode` (raw value) | D27, C3 | C3 (`UInt8` 255, `Int8` -128, `UInt.max`) | C6 |
| `LocalizedError` and its members | D23, L2, L3 | L1, L5, L8 | L4, L6, L7, L9, C5 |
| `RecoverableError` and its members | D24, A1, A4 | A3, A4 (no options) | A2, A5, A7 |
| `Error.localizedDescription` | D35, L2 | L5, L8 | K6, B12, B13 |

## Observed

Source: the oracle's runs of this area in cycles 44, 45, 52, 53, and 54 (iOS 26.2 simulator), as the goldens
of the area's public probes under `conformance/goldens/Foundation/NSError/` hold them. Each line
names the item whose inputs were recorded; the inputs are those the item states. A text in
quotation marks is the recorded value; the apostrophe in the default texts is U+2019. The texts
are those of the language the oracle's process ran in (N4).

### What the compiler accepted (K)

- K1 to K6: every form built. The call with two arguments gives an error equal to the one with
  `userInfo: nil`, both with an empty `userInfo`. `setUserInfoValueProvider(forDomain:)` without
  the second argument builds and removes the provider (R8). `localizedDescription` of a concrete
  enumeration value and of the same value as `any Error` are the same text.

### The constants (V)

- V1. `NSLocalizedDescriptionKey` = `"NSLocalizedDescription"`,
  `NSLocalizedFailureReasonErrorKey` = `"NSLocalizedFailureReason"`,
  `NSLocalizedRecoverySuggestionErrorKey` = `"NSLocalizedRecoverySuggestion"`,
  `NSLocalizedRecoveryOptionsErrorKey` = `"NSLocalizedRecoveryOptions"`,
  `NSRecoveryAttempterErrorKey` = `"NSRecoveryAttempter"`, `NSHelpAnchorErrorKey` =
  `"NSHelpAnchor"`, `NSLocalizedFailureErrorKey` = `"NSLocalizedFailure"`,
  `NSDebugDescriptionErrorKey` = `"NSDebugDescription"`, `NSUnderlyingErrorKey` =
  `"NSUnderlyingError"`, `NSMultipleUnderlyingErrorsKey` = `"NSMultipleUnderlyingErrorsKey"`
  (this one alone keeps the suffix), `NSStringEncodingErrorKey` = `"NSStringEncoding"`,
  `NSURLErrorKey` = `"NSURL"`, `NSFilePathErrorKey` = `"NSFilePath"`.
- V2. Each of the four domains holds its own name: `"NSCocoaErrorDomain"`,
  `"NSPOSIXErrorDomain"`, `"NSOSStatusErrorDomain"`, `"NSMachErrorDomain"`.
- V3. A literal with the same text is the key. Keys are case-sensitive: the key in another
  letter case is ignored and the default description comes back.

### A plain error (P)

- P1. `userInfo` of an error created with `nil` is empty, never absent (D3 for iOS); that error
  equals one created with `[:]`.
- P2, P15. `userInfo` gives back every key and value put in, a stored error as the same object;
  an `Int` comes back as an `Int` and a `Bool` as a `Bool`. The dictionary is copied at creation:
  a key added to the caller's variable afterwards is not in the error.
- P3, P4. Every code, `Int.max` and `Int.min` included, and every domain (empty, with spaces
  and non-ASCII characters, 1,000 characters) reads back unchanged. The empty domain does not
  end the process and still gives a non-empty `localizedDescription`.
- P5. The default description is `"The operation couldn’t be completed. (<domain> error
  <code>.)"`, the code in decimal with its sign.
- P6. A string under `NSLocalizedDescriptionKey` is returned unchanged, the empty string
  included (no default for `""`).
- P7. Without `NSLocalizedDescriptionKey`: with only the failure reason, `"The operation
  couldn’t be completed. REASON."` (the first sentence of the default, a space, the reason);
  with only `NSLocalizedFailureErrorKey`, that value alone, `"FAILURE."`; with both, `"FAILURE.
  REASON."` (the failure, a space, the reason); with neither, the default of P5.
  `localizedFailureReason` is the value of its own key only: `nil` when only
  `NSLocalizedFailureErrorKey` is present.
- P8. `localizedFailureReason` of an error of an own domain without the key is `nil`, with or
  without `NSLocalizedDescriptionKey`.
- P9. The four members D7 to D10 are `nil` without their keys and the stored value with them.
  An empty string and an empty array come back as they are, not as `nil`.
- P10. `NSDebugDescriptionErrorKey` does not change `localizedDescription` or
  `localizedFailureReason`; `description` and `debugDescription` contain its value (Q5).
- P11. The system domains, without `userInfo`; `userInfo` stays empty after every read, and
  `localizedRecoverySuggestion` is `nil` except where given:
  - Cocoa, code 4: description `"The file doesn’t exist."`, failure reason the same text.
  - Cocoa, code 260: description `"The file couldn’t be opened because it doesn’t exist."`,
    failure reason `"The file doesn’t exist."`.
  - Cocoa, code 987654321: `"The operation couldn’t be completed. (Cocoa error 987654321.)"`,
    no failure reason.
  - Cocoa, codes 257 and 513: suggestion `"To view or change permissions, select the item in
    the Finder and choose File > Get Info."`; code 642: `"Try saving the file to another
    volume."`; codes 3840 and 4865: `nil`.
  - POSIX, code 2: `"The operation couldn’t be completed. No such file or directory"`, failure
    reason `"No such file or directory"`; code 987654321: `"The operation couldn’t be
    completed. (POSIX error 987654321 - Unknown error: 987654321)"`, no failure reason.
  - OSStatus, codes -50 and 987654321: `"The operation couldn’t be completed. (OSStatus error
    <code>.)"`, no failure reason.
  - Mach, code 5: `"The operation couldn’t be completed. (Mach error 5 - (os/kern) failure)"`,
    no failure reason.
  So the default text names the system domains `Cocoa`, `POSIX`, `OSStatus`, and `Mach` and not
  by their domain strings.
- P11 (a) to (d) (cycle 53). For every code of the four lists `helpAnchor`,
  `localizedRecoveryOptions`, and `recoveryAttempter` are `nil` and `userInfo` is empty after
  the reads (`p11_cocoa_named_facts`, `p11_cocoa_unnamed_facts`, `p11_posix_codes_facts`,
  `p11_mach_codes_facts`). The texts are in the goldens of the four `_text` probes, by code.
  - (a) Cocoa, the 48 codes with a name. 43 have a description of their own, which is the
    whole `localizedDescription`; of those, 32 have a failure reason and 19 a suggestion, in
    every combination (256 has a description alone, 4097 a description and a suggestion, 258
    a description and a reason, 255 all three). The five codes 3584 to 3588 answer as a number
    that is no code does: the default description of P5 with the name `Cocoa`, no reason, no
    suggestion (`p11_cocoa_named_text`).
  - (b) Cocoa, the 14 numbers without a name: each answers as 987654321 does
    (`p11_cocoa_unnamed_text`).
  - (c) POSIX. Each number from 0 to 106 has a text, which is its failure reason, and its
    description is the first sentence of the default, a space, and that text; 0 is among them
    (its text says that the error is undefined and ends with the number). 107 has a text and
    no failure reason: its description is the default with ` - ` and the text after the code,
    as P17 shows for a value under `"NSDescription"`. 108 and -1 answer as 987654321 does, a
    text that says the error is unknown and ends with the number, and no failure reason. No
    number has a suggestion (`p11_posix_codes_text`). This is what [CFErr] describes: the
    text of the C library is the description that is not localized, and the failure reason
    is that text only where a table of the system translates it.
  - (d) Mach. Each code from 0 to 56 has a text that starts with `(os/kern) `, written into
    the default after the code and ` - `; 57 to 60, 255, and 256 have one text in its place
    that says the code is unknown and names no subsystem; -1 and 987654321 have the default
    description with nothing after the code. No code has a failure reason or a suggestion
    (`p11_mach_codes_text`). By the fields of [MErr], 0 to 256 are numbers of the system 0
    and the subsystem 0, and -1 and 987654321 have the systems 63 and 14 in their low 32
    bits. So three forms are on record: a text of the code's own, one text for a number
    that is unknown where others are known, and the form without a text. Which systems
    and subsystems give which form is not concluded from these goldens and is taken from no
    source: it is what P11 (g) asks.
  - (e) to (g) (cycle 54). No code of these lists has a failure reason or a suggestion, and
    `helpAnchor`, `localizedRecoveryOptions`, and `recoveryAttempter` are `nil` and `userInfo`
    is empty after the reads, except that the POSIX codes of (f) whose low word is an error
    number with a reason have that reason.
  - (f) POSIX, the seven codes (`p11_posix_wide_text`, `p11_posix_wide_facts`). Each answers
    as its low 32 bits do, read as a signed number, and the default description around the
    text names the whole code: `(1 << 32) + 13` has the description and the failure reason of
    13, with no code in the description; `1 << 32` and `Int.min` answer as 0 does;
    `(1 << 32) + 108` has the text that says the error is unknown and ends with `108`;
    `(1 << 31) - 1` has it ending with that number, `1 << 31` with `-2147483648`, and
    `Int.max` with `-1`. One rule of the low word fits all seven, which is what [CFErr]
    describes.
  - (e) Mach, the twelve codes (`p11_mach_single_text`, `p11_mach_single_facts`). The two
    codes past 32 bits answer as their low words 5 and 61 do, the description naming the whole
    code. `1 << 14`, `16383`, `1 << 26`, `1650`, and `27650` have the text that says the code is
    unknown; `(1 << 26) - 1` has the text of an unknown subsystem ((g2) below); `5 << 26` and
    `-400` have the form without a text; `1000` and `-100` have a text of their own that names a subsystem
    other than the one their fields give ((g3) below).
  - (g1) Mach, the fields (`p11_mach_fields_s00`, `_s16`, `_s32`, `_s48`, each `_text` and
    `_facts`). Eight systems have a text: 0, 1, 2, 3, 4, 7, 55, and 56, each in every one of
    the eighteen subsystems read and in all four numbers. The 56 other systems have the form
    without a text in every subsystem and number read.
  - (g2) Mach, the numbers 4 to 255 and 16383 of every pair of those eight systems (the
    sixteen `p11_mach_numbers_s<NN>` probes, `_text` and `_facts`). Every code read has a
    text. A pair is of one of two kinds. In the first, a number has a text of its own, which
    starts with a name in parentheses, or the one text of (d) that says the code is unknown;
    16383 has that one text in every such pair, and so has every number of a pair in which
    no number has a text of its own. In the second, every number has one text, which names
    the system, puts `?` for the subsystem, and says the subsystem is unknown; the name is
    `operating system` for the system 0, `user space` for 1, `server` for 2, `ipc` for 3 and
    for 4, `vm` for 7, `libkern` for 55, and `iokit` for 56. The pairs of the first kind are
    the subsystems 0 to 3 of the system 0; 0 of 1; 0 to 15 of 2; 0 to 2 of 3 and of 4; 0 and
    1 of 7; 0 to 2 of 55; and 0 to 9 and 4095 of 56. Every other subsystem read, up to 16
    and 4095, is of the second kind: so the subsystems 16 and 4095 are of one kind in seven
    of the systems and of two kinds in the system 56. The numbers with a text of their own
    are not always a range from 0 (the subsystem 1 of the system 56 has them between 1 and
    97 with gaps), a text may be that of two numbers, and the name in parentheses is not
    always of the system the code is in (the subsystem 0 of the system 7 names `ipc/send`).
  - (g3) Mach, the four ranges (`p11_mach_ranges_text`, `p11_mach_ranges_facts`). Each code
    from -399 to -100 has a text, though the system 63 and the subsystem 4095 that its low 32
    bits give have none in (g1): 31 of them a text of their own (-111 to -100, -208 to -200,
    -309 to -300, naming `ipc/send`, `ipc/rcv`, and `ipc/mig`) and the others the text that
    says the code is unknown. -400 and -99 have the form without a text, as -1 has (d). 1000
    to 1003, 1601 to 1607, and 27601 to 27603 have texts of their own that name `server/...`
    subsystems, though by their fields they are numbers of the subsystems 0 and 1 of the
    system 0; every other code of the three ranges above zero has the text that says the code
    is unknown, as 16383 has in those two subsystems.
  - (h) (cycle 54). No code of these lists has a failure reason or a suggestion, and every
    description starts with `P` and the code, so every code has a rest. No golden of (h)
    differs from one of (d), (e), or (g) for a code that both hold.
  - (h1) Mach, every subsystem of the eight systems with a text (the sixteen
    `p11_mach_h1_s<NN>_<half>` probes, `_text` and `_facts`). The systems read are 0, 1, 2,
    3, 4, 7, 55, and 56. Each has one other rest, the text of an unknown subsystem that
    names the system as (g2) gives the names. The subsystems of the class `1` are 0 to 3 of
    the system 0; 0 of 1; 0 to 15 of 2; 0 to 2 of 3 and of 4; 0 and 1 of 7; 0 to 2 of 55;
    and 0 to 9, 4094, and 4095 of 56. Every other subsystem of the eight is of the class
    `2`, and none is of the class `0`. So the subsystems 17 to 4093 of the system 56 are as
    its subsystem 16 is, and its subsystem 4094 is as its last. The subsystems in which a
    number from 0 to 3 does not have the text of its pair are all of the class `1`.
  - (h2) Mach, every subsystem of the 56 other systems (the 28 `p11_mach_h2_s<NN>` probes).
    No code read has a text.
  - (h3) Mach, the numbers 0 to 255 of the 44 pairs of the class `1`
    (`p11_mach_h3_s<NN>_<half>`). No code has no text; the codes with a text of their own
    are those (g1) and (g2) recorded, and the two pairs 4094 and 4095 of the system 56 have none.
  - (h4) Mach, the numbers 256 to 16382 of the 43 pairs of (h3) other than the subsystem
    4094 of the system 56, which (h4) does not read by its rule (the `p11_mach_h4_s<SS>_b<BB>`
    probes; the `p11_mach_h4_others` probes found no pair). No code has no text. Four pairs
    have numbers with a text of their own, and every other number read has the unknown-code
    text: in the subsystem 0 of the system 0 the numbers 1000 to 1003 and 1601 to 1607, and
    in its subsystem 1 the numbers 11217 to 11219, which are the codes (g3) recorded; in
    the subsystem 0 of the system 56 the numbers 700 to 752, with texts that start with
    `(iokit/common) `; and in its subsystem 2 the numbers 257 to 260 and 2000 to 2002, with
    texts that start with `(iokit/firewire) `.
  - (h5) Mach, the codes -16384 to -1 (`p11_mach_h5_text`, `p11_mach_h5_facts`). The 31
    codes of (g3) have a text of their own, the other codes from -399 to -100 the
    unknown-code text, and every code from -16384 to -400 and from -99 to -1 has neither,
    which with a rest for every code is the form without a text, the text of their pair.
  What a code outside these lists gives is under "Not probed" (N16).
- P12. `underlyingErrors` is empty with neither key and with an empty array; with both keys it
  is the single error first and then the array in its order, the stored objects themselves. A
  `String` under `NSUnderlyingErrorKey` is left out (count 0); of an array that holds an error
  and a `String` under `NSMultipleUnderlyingErrorsKey` the error alone is returned (count 1:
  `p12_wrong_type_array_string`). Neither ends the process.
- P13. `recoveryAttempter` returns the stored object itself, and a stored `String` as a string.
- P14. Reading the localized members and `underlyingErrors` leaves `userInfo` unchanged.
- P16 (cycle 52). A number under a failure key is stored and read back as it is
  (`p16_failure_keys_int_stored`). With `5` under `NSLocalizedFailureReasonErrorKey`,
  `localizedDescription` is `"The operation couldn’t be completed. 5"`: the description writes
  the reason as a format would, whatever its type (`p16_reason_int_description`). With `5` under
  `NSLocalizedFailureErrorKey`, `localizedFailureReason` is `nil`
  (`p16_failure_int_failureReason`). The two other reads ended the process ("Ended the
  process").
- P17 (cycle 52). A value under `"NSDescription"` enters the default description after the
  code: `"The operation couldn’t be completed. (<domain> error 17 - DESC4)"`; a failure reason
  beside it wins (`"The operation couldn’t be completed. REASON."`); `localizedFailureReason`
  stays `nil`, and `description` contains the value (`p17_nsdescription_key_text`, `_facts`).

### Equality, hash, description, copying (Q)

- Q1. Two plain errors are equal exactly when domain, code, and `userInfo` are equal; `==` and
  `isEqual(_:)` in both directions agree. `nil` and `[:]` as `userInfo` are equal. The hashes
  are equal whenever domain and code agree, whatever the `userInfo`, and differed where only
  the code or only the domain differed. `isEqual(_:)` is `false` for `nil`, a string, and a
  number.
- X6. The comparison of `userInfo` compares stored errors by equality, not identity.
- Q2. `description` is `Error Domain=<domain> Code=<code> "<text>"`, followed, when `userInfo`
  is not empty, by a space and `UserInfo={<key>=<value>}`. `<text>` is the value of
  `NSLocalizedDescriptionKey` and `(null)` without it: not the default description of P5.
  `debugDescription`, `String(describing:)`, and `String(reflecting:)` give the same text.
- Q5 (cycle 52). The text between the quotation marks of `description`, as far as
  `q5_description_facts` shows it: the value of `NSDebugDescriptionErrorKey` alone and also
  beside `NSLocalizedDescriptionKey` (the localized description is then not the quoted text);
  the failure reason alone; the value of `"NSDescription"` alone. Which of
  `NSDebugDescriptionErrorKey` and `"NSDescription"` is quoted when both are there is not
  recorded (N18). An entry is written as `<key>=<value>`, a number by its digits and a
  string without quotation marks
  (`q5_description_one_entry_text`, cycle 53, whose golden holds the whole text of five
  errors with one entry each: `UserInfo={a=1}`, `UserInfo={b=two words}`, and the three keys
  above, each quoted and written again among the entries).
  With two entries: the text is the part up to `UserInfo={`, the two entries joined by `, `,
  and `}`, in one of the two orders and with nothing else, 107 characters for the error of
  `q5_description_several_entries_facts` (the inputs of (e) under that probe's own domain);
  for (b) it holds both values, quotes the debug description, and has 150 characters, which
  is the same form with no text in parentheses after the quoted one
  (`q5_description_debug_and_desc_facts`).
  The order of the entries: the whole text of (e) is on record again (cycle 54,
  `q5_description_several_entries`, the probe of cycle 52 and the golden its runs agreed
  on): it ends with `UserInfo={a=1, b=two words}`, `a=1` before `b=two words`. The record
  of the whole texts of (a) to (d) was quarantined because three runs of the oracle did not
  agree on it; the runs' values are not on record, so which of its texts differed is not
  known, and this memo concludes nothing from it about the order (N18).
  The quarantined probe was discarded. Its replacement for (b),
  `q5_description_two_entry_format`, records whether the entire description matches the
  observed format with either entry order. It checks the quoted debug value, both rendered
  key-value pairs, and their punctuation together. The oracle golden records
  `matches_either_entry_order` as `true` under §7.2. It does not establish which order the
  simulator used in any run (N18). `q5_description_one_entry_text` continues to record the
  complete texts of (a), (c), and (d).
- Q3 (D21). `copy()` of a plain error is another object, an `NSError`, equal to the receiver,
  with the same domain, code, and keys.
- Q4. Equal errors are one element of a `Set` and equal as `AnyHashable`; errors that differ in
  code are two.

### Providers (R)

- R1. `userInfoValueProvider(forDomain:)` is `nil` for an unused domain and, after a provider
  is set, a closure that answers as the provider does when called directly.
- R2. With a provider that answers `nil`, one read of `localizedDescription` asks, in this
  order, for `"NSLocalizedDescription"`, `"NSLocalizedFailure"`, `"NSLocalizedFailureReason"`,
  and `"NSDescription"`; the last has no documented constant (P17). Each of the other five
  properties asks once, for its own key. The error passed is the receiver itself.
- R3, R7. Each of the six properties returns the provider's answer for its key (the attempter
  as the same object); the answers do not enter `userInfo`.
- R4. A value in `userInfo` wins and the provider is not called for that key, for all six.
- R5. Nothing is cached: two reads call the provider twice and return its two answers.
- R6. A provider that answers `nil` gives what no provider gives: the default description and
  `nil` for the other five.
- R8. A second provider for a domain replaces the first, which is not called again. Setting
  `nil` removes it: `userInfoValueProvider(forDomain:)` is `nil` and the default description
  returns.
- R9. Domains match exactly: another letter case, a suffix, and an unrelated domain do not
  reach the provider.
- R10. An error created before the provider was set uses it from then on.
- R11. With a provider that answers `nil`, `description` and `debugDescription` each ask it
  once for each of four keys, in this order: `"NSDebugDescription"`, `"NSDescription"`,
  `"NSLocalizedDescription"`, `"NSLocalizedFailureReason"`. What an answer changes in the text
  is R14. `underlyingErrors`, `userInfo`, `domain`, `code`, `hash`, and `==` ask for nothing.
- R14 (cycle 52). An answer of the provider for one of the four keys of R11 becomes the text
  between the quotation marks, and nothing enters `userInfo`. The asking ends early only at the
  second key: the provider is asked for `"NSDebugDescription"` and `"NSDescription"` whatever it
  answers for the first, for `"NSLocalizedDescription"` only when it answered neither, and for
  `"NSLocalizedFailureReason"` only when it answered none of the three
  (`r14_provider_debug_description`, `_nsdescription`, `_localized_description`,
  `_failure_reason`, `r14_provider_text`).
- R13. A provider may read `domain`, `code`, and another localized member of the error it is
  given; the read of `localizedFailureReason` from inside the call for the description arrives
  as a second call, for `"NSLocalizedFailureReason"`.

### LocalizedError (L)

- L1. Each of the four defaults is `nil`.
- L2, L3. The bridged error's `localizedDescription`, `localizedFailureReason`,
  `localizedRecoverySuggestion`, and `helpAnchor` are the four members of the value;
  `Error.localizedDescription` on the value and on the existential give the same text.
- L4 (D33). `userInfo` of the bridged error is empty before and after the localized members
  are read: the strings come through a provider, as [Ovl] does it, not from the dictionary.
- L5. A bridged error without a description gives the default of P5 with the bridged domain
  and code, equal to the description of a plain `NSError` of that domain and code.
- L6. A `failureReason` without `errorDescription` gives `"The operation couldn’t be
  completed. E-REASON"`, as P7.
- L7. `errorDescription` is not read by the cast; each read of `localizedDescription` reads it
  once.
- L8. An empty `errorDescription` gives `""`, not the default.
- L9. A class instance is read at each read: a change of its stored text after the cast shows.

### CustomNSError and the defaults (C)

- C1, C6. The default domain equals `String(reflecting:)` of the type, with and without
  `CustomNSError`. The default code is the case's number for an enumeration without payloads
  (0, 1, 2 in the order declared) and 1 for a structure and for a class. The default
  `errorUserInfo` is empty.
- C2. In an enumeration with payloads the cases that carry a value are numbered first, in the
  order declared, and the cases without after them: for `a`, `b(Int)`, `c`, `d(String)`, `e`
  the codes are `b` 0, `d` 1, `a` 2, `c` 3, `e` 4, whatever the payload.
- C3. An integer raw value is the code, read from the member and from the bridged error alike:
  10, -20, `UInt8` 255 as 255, `Int8` -128, and `UInt.max` as -1 without ending the process. A
  `String` raw value gives the numbers of the cases.
- C4, B10. A type that declares the three members gives exactly them; `userInfo` of a bridged
  error that has none is empty.
- C5, A7 (D33). A value in `errorUserInfo` wins over the protocol member for the same key, for
  the description and for the recovery options.
- C7. A nested type's domain holds the outer type's name; two instantiations of a generic
  type have different domains.
- C8 (D36). Casting a concrete value reads `errorDomain` twice and `errorCode` and
  `errorUserInfo` once each, at the cast; reading `code` and `userInfo` of the result reads
  nothing more. A second cast of the concrete value makes another object and reads all three
  again. A value held as `any Error` and cast twice gives one object, and the members are read
  once.
- C9 (D33). For `errorDomain` equal to `NSCocoaErrorDomain` the four strings of a
  `LocalizedError` are in `userInfo` under their keys.
- C10. A provider the caller set before the first bridging stays and answers.
- C11 (D33). Bridging registers a provider for the domain: `userInfoValueProvider(forDomain:)`
  is `nil` before the first cast and not `nil` right after the cast alone, for a
  `LocalizedError` with its own domain and for a type that conforms to `Error` only.
- C12. A plain `NSError` created in the domain of a bridged `LocalizedError` type gives the
  default description, not the protocol's text.

### Bridging there and back (B)

- B1, B2, B5. An `NSError` as an `Error` and back is the same object, also when thrown and
  caught. A Swift value held as `any Error` is an `NSError` to `is`, to `as?` through `Any`,
  and through `AnyObject`, with the same domain and code.
- B3, B11. A bridged value casts back to its own type with its payload (a class instance as
  the same object), directly and through `Any`, and to no other error type.
- B4. A plain `NSError` with the domain and a code of a Swift enumeration does not cast to it.
- B6 (D36). A bridged error is a kind of `NSError` but not a member of that class; a plain
  error is a member.
- B7 (D37). As D37 says: equal values of a `Hashable` type are equal and others of it are not,
  whatever domain, code, and `userInfo` say (a type whose `==` is always true makes errors of
  different codes equal with different hashes; one whose `==` is always false makes errors
  unequal that agree in all three, with equal hashes); values of a type that is not `Equatable`
  compare by domain, code, and `userInfo`; a bridged value equals a plain error of its domain
  and code in both directions, with equal hashes.
- B8 (D36). `description` of a bridged enumeration case with a payload is not
  `String(describing:)` of the value (B16); for a type with its own `description` it is that
  text, and for a type with its own `debugDescription` the bridged `debugDescription` is that
  text.
- B16 (cycle 52, D36). `description` of a bridged value without a text of its own equals
  `String(reflecting:)` of the value and not `String(describing:)`, for an enumeration case
  with and without a payload and for a structure; `debugDescription`, `String(describing:)` of
  the `NSError`, and its interpolation give the same text (`b16_description_facts`, `_text`).
- B9 (D36). `copy()` of a bridged error is the same object.
- B12. A Swift subclass's override of `localizedDescription` answers
  `Error.localizedDescription`, and the round trip keeps the object.
- B13, B14, B15. `Error.localizedDescription`, `String(describing:)`, and interpolation of an
  `NSError` held as `any Error` give the `NSError`'s own texts; an error taken out of a
  `Result` bridges as the value does.

### RecoverableError (A)

- A1 to A3. The default handler form calls the `Bool` form with the same index and then the
  handler with its result, once, before it returns. A type's own handler form is used instead.
  Indexes outside the options (-1, 99) are passed through.
- A4. The bridged error gives `recoveryOptions` as `localizedRecoveryOptions` (an empty array
  as an empty array, not `nil`) and a `recoveryAttempter` that is not `nil` in both cases, with
  an empty `userInfo`. The attempter answers `attemptRecovery(fromError:optionIndex:)` with
  the type's own result for the index.
- A5. Each read of `recoveryAttempter` gives another object.
- A6. A bridged error that is not recoverable has neither options nor attempter.

### Together (X)

- X1. `underlyingErrors` of a plain error gives the Swift value back from under
  `NSUnderlyingErrorKey`, stored as an `NSError` or as the bare value.
- X2, X3. `errorUserInfo` may carry the underlying error; `underlyingErrors` holds one level
  only.
- X4. A reason from `errorUserInfo` and a description from the caller's provider of the same
  domain are both returned, the provider called once.
- X5. An error made by `NSError()` has the code 0 and an empty `userInfo`; making it and
  reading those two does not end the process.
- X7. `firstIndex(of:)` over bridged errors uses the equality of B7.
- X8 (cycle 52). `domain` of an error made by `NSError()` is `""`; its `underlyingErrors` is
  empty; two such errors are not equal and have equal hashes (`x8_init_domain`,
  `x8_init_underlyingErrors`, `x8_init_equality`). Reading `localizedFailureReason` ended the
  process ("Ended the process").

## Not probed

Each case is left unobserved on purpose; the inputs that would settle it are named
(`nashi-implementer.md` R62).

- N1. A forced cast that fails (`plainError as! E`), and the recovery attempter of D34 handed an
  error that is not a `RecoverableError` (by [Ovl] a forced cast): the program stops, and
  nothing else can be recorded from it.
- N2. The delegate form of [RA],
  `attemptRecovery(fromError:optionIndex:delegate:didRecoverSelector:contextInfo:)`, on the
  bridged attempter: it calls back a method of a delegate by selector with a C Boolean and a raw
  pointer, which a probe would have to declare `@objc`. The implementation does what [Ovl]
  does: it calls the error's `attemptRecovery(optionIndex:resultHandler:)` and, from the
  handler, the delegate's method with the result and the context; without a delegate or a
  selector nobody is told. It would be settled by a delegate class of the probe with such a
  method, the indexes of A4, and the log of what the delegate received.
- N3. Setting a provider for one of the four system domains, or for a domain a framework owns:
  [Eprov] says not to, and it would change what every later probe of the process records.
- N4. The language of the default texts: P5, P11, and L5 record them in the language the
  oracle's process runs in. Another language would be settled by the same inputs in a process
  started with another preferred language, which a probe cannot choose.
- N5. Archiving an error (`NSCoding`, `NSSecureCoding`), and with it the statement of D36 that
  a bridged error archives as an `NSError`: `Foundation/NSCoding`, with a keyed archiver and a
  round trip of a plain and of a bridged error.
- N6. An error passed as a `CVarArg` (formatting with `%@`): the area of `NSString`, with
  `String(format: "%@", e)` compared with `e.description`.
- N7. Use from several threads: providers set or errors bridged concurrently (the lock [Ovl]
  takes around the registration). Probes run on one thread.
- N8. A provider that reads, from inside its call, the property being computed for the same
  error (unbounded recursion by D17).
- N9. What the build rejects: a type that adopts `RecoverableError` without
  `attemptRecovery(optionIndex:)` or without `recoveryOptions` (D24 says they have no default).
  A probe that does not build records nothing; the compile probes show only what builds.
- N10. `userInfo` values that are mutable objects changed after the error is created
  (`NSMutableString`, `NSMutableArray`): the areas of those classes.
- N11. The casts between an `NSError` and the structures of the system domains (`CocoaError`,
  `POSIXError`, `URLError`), including an `NSError` of the Cocoa domain cast with `as?
  CocoaError`: the area of those types.
- N12. `localizedDescription` for a domain or a code so long or so large that the default text
  would be cut or reformatted, beyond the 1,000 characters of P4 and the `Int.max` of P5.
- N13. An error type that is `private`, `fileprivate`, or declared inside a function: its
  default domain may hold a context that differs between runs, so no golden can hold it. It
  would be settled by recording only whether `domain` equals `String(reflecting:)` of the type
  for such a type.
- N14. An error made by `init()` beyond X5 and X8. The implementation keeps such an error
  without a domain, ends the process in `localizedDescription` and `localizedFailureReason` by
  the precondition of "Ended the process", calls it equal to itself alone, gives it the hash of
  an error of the domain `""` and the code 0, and copies it to another error without a domain.
  Unobserved: the four other localized members (the implementation answers `nil`, as for an
  error without their keys), `description` (written with an empty domain), whether it equals
  itself, its copy, and what the cast `NSError() as any Error as NSError` leaves (by [RT] the
  runtime may write a domain into it). Settled by a probe for each of those reads alone, each
  after a recorded value.
- N15. A value that is not a string under a failure key, beyond P16: an array, an object, or a
  provider's answer of another type for `NSLocalizedFailureErrorKey` and
  `NSLocalizedFailureReasonErrorKey`. The implementation applies the precondition of "Ended
  the process" to every such value where the member returns the value itself, and writes any
  value into the description as `p16_reason_int_description` shows for a number (a number by
  its digits, any other value by its Swift description). Settled by the inputs of P16 with an
  array and with a provider.
- N16. The system domains beyond the codes of P11. Every text Nashi holds is one the oracle
  recorded, and which codes have a text is read from the goldens of P11 and from no other
  source. A code that a public golden answers is answered as recorded and never
  traps. For a code that no golden answers, each domain below says what is answered and from
  which recorded codes that is taken; where the goldens around such a code do not agree with
  each other, the member is unimplemented for it and traps, naming the member that was read
  (PROMPT.md §2.3 item 2). With the goldens of P11 (h) no code of any of the four domains is in that
  case, and none traps.
  - Cocoa. The 43 codes of P11 (a) with a text answer as recorded. Every other number gets
    the default description and `nil`, as recorded for 987654321, for the 14 numbers of (b),
    and for 3584 to 3588. The 52 names of [CEC] without a number in a source this memo may
    use are among those other numbers, and for them this answer is unobserved; they would
    be settled by the inputs of P11 once a source gives their numbers. The debug description
    of a code is answered `nil`, unobserved: settled by `description` of an error of (a).
  - POSIX. The numbers 0 to 107 answer as recorded, and every other number as 108, -1, and
    987654321 were recorded to: the text that names the number, and no failure reason. By
    [CFErr] the code reaches the C library as an `int`, which would make a code outside 32
    bits be read by its low 32 bits (the text names that number, the default description
    around it the whole code). That is a published source of another platform's library and
    not an observation; P11 (f) asked it, and its seven codes agree with that reading
    (Observed). They answer as recorded, and every other code outside 32 bits by its low 32
    bits read as a signed number, unobserved. Settled further by other codes of (f).
  - Mach. [MErr] gives the three fields of a code (P11). That the fields are taken from the
    low 32 bits is [CFErr]'s and is asked by P11 (e) with the two codes past 32 bits. Which
    systems, subsystems, numbers, and ranges have a text was stated here in cycle 53 from
    the files of [MErr] that hold the tables; those statements are withdrawn, and
    nothing of them may decide what the implementation answers. What decides is the goldens
    of P11 (d), (e), and (g), read as follows once they exist:
    - a code of (d), (e), or (g): as recorded;
    - a pair of system and subsystem that (g1) shows without a text in all four numbers: the
      form without a text for every number of the pair, unobserved beyond those four;
    - a pair that (g1) shows with a text: the numbers 0 to 255 and 16383 as (g2) recorded,
      and the numbers between as 16383 was recorded with the number replaced, unobserved,
      except where (g3) or (e) recorded one of them;
    - the subsystems 17 to 4094 of a system: as its subsystems 16 and 4095 were recorded,
      where those two give the same form, unobserved; where they differ, a trap;
    - a negative code or one past 32 bits: by its low 32 bits where the two codes of (e)
      past 32 bits and the codes of (g3) below zero agree with that reading, and a trap for
      the codes not recorded where they do not.
    The goldens of (e) to (g) were read so until (h) was recorded; what they gave beyond
    their own codes (a rule over the subsystems 16 and 4095 for those between, and a trap
    where the two differed, in the system 56) is replaced by the reading of (h) below, and
    was settled by the record of a pair of a subsystem between 17 and 4094 and by numbers
    between 256 and 16382 of a pair with a text.
    P11 (h) asks exactly that (the whole-field revision), and once its goldens exist they
    replace the five readings above wherever they speak of the same code. They are a table,
    and are read as one: what is answered for a code that a golden of (h) covers is what
    that golden holds for it, and no rule drawn from the eighteen subsystems of (g1) or
    the 257 numbers of (g2) decides a code that (h) read. In particular the subsystems 17
    to 4094 of each system answer by the class (h1) recorded for each of them, so the trap
    on the subsystems 17 to 4094 of the system 56 ends, and nothing of it remains once
    (h1) has a golden. Read so:
    - a subsystem of the class `0` in (h1), or any subsystem of a system of (h2) with no
      code recorded: no text, for its numbers `0` and `16383` as recorded and for the
      numbers between unobserved, except the codes (h5), (g1), and (g3) recorded;
    - a subsystem of a class from `2` on: the rest (h1) recorded for that class, for the
      five numbers read as recorded, for the numbers `4` to `255` as (g2) recorded where it
      read the pair, and for every other number unobserved;
    - a pair of (h3) that (h4) read: every number as recorded;
    - a pair of (h3) that (h4) did not read: the numbers `0` to `255` and `16383` as
      recorded, the numbers between as the number `16383` of the pair, unobserved;
    - a code from `-16384` to `-1`: as (h5) recorded;
    - a code below `-16384` or past 32 bits: by its low 32 bits, unobserved except for the
      codes of (e), where every recorded code below zero and past 32 bits agrees with that
      reading once the codes of (h5) with a text are answered as recorded; if a code of
      (h5) or (e) does not agree with it, a trap for the codes below `-16384` or past 32
      bits that are not recorded.
    If a golden of (h) contradicts one of (d), (e), or (g) for the same code, neither is
    answered by choice: that is a finding for the probe author and the oracle (PROMPT.md
    §7.2), not something the implementation settles.
    The goldens of (h) exist (Observed, P11 (h); cycle 54), none contradicts an earlier one,
    and read so they give, which is what `Sources/Foundation/Error/MachErrorTexts.swift`
    holds:
    - the 56 systems of (h2): no text for any subsystem and number, unobserved beyond the
      numbers `0` and `16383` of each subsystem and the subsystems 0 to 16 and 4095 at the
      numbers 1 to 3, except the codes -399 to -100, which answer as (h5) recorded;
    - the eight systems of (h1): a subsystem of the class `2` answers the text of an
      unknown subsystem that names its system, for every number; recorded for the numbers
      0 to 3 and 16383 of each and for 4 to 255 of the subsystems up to 16 that (g2) read,
      unobserved for the others;
    - the 43 pairs of the class `1` that (h4) read: every number as recorded, a text of its
      own or the unknown-code text, nothing unobserved;
    - the subsystem 4094 of the system 56, of the class `1` and not read by (h4): the
      unknown-code text for every number, recorded for 0 to 255 and 16383 and unobserved
      for 256 to 16382;
    - a code below zero or past 32 bits: by its low 32 bits. Every code recorded so agrees
      with that reading (the two codes of (e) past 32 bits, and the codes of (h5), of which
      those from -399 to -100 are held as recorded and the others have no text, as the
      system 63 has none), so no such code traps; unobserved for the codes below `-16384`
      and past 32 bits beyond those of (e).
    What (h) leaves unread, and what would settle it: the numbers `1` to `16382` of the
    subsystems of a class other than `1` beyond the numbers (g) and (h1) read (settled by
    the record of (h4) for such a pair); the numbers `256` to `16382` of a pair of (h3) that
    (h4) did not read (settled by (h4) for it); the numbers `1` to `16382` of the
    subsystems of the systems of (h2) other than the pair of (h5) (settled by the record of
    (h5) for another such pair, taken as the 16384 codes of its system and subsystem); and
    the codes below `-16384` and past 32 bits beyond those of (e) (settled by the lists of
    (h) with `1 << 32` added to each code, and with each code of the systems 32 to 63
    written as the negative number of the same low 32 bits).
  - OSStatus: no text for any code, as recorded for -50 and 987654321.
  Whether `userInfoValueProvider(forDomain:)` is `nil` for the four system domains is
  unobserved too (N3); the implementation answers `nil`.
- N17. What differs from an imported class in the members declared in Swift alone ("What Nashi
  declares"): a subclass that overrides `userInfo` or `underlyingErrors`, and a subclass with a
  designated initializer of its own that calls `super.init(domain:code:userInfo:)`. Both build
  for the oracle and not for the target; a probe would record what the members of such a
  subclass return.
- N18. `description` beyond Q5 and R14. From Core Foundation's published source (the file
  `NSError.swift` names) and unobserved: a debug description beside another text between the
  quotation marks follows it in parentheses; an error under `NSUnderlyingErrorKey` is written
  as its address and its own description in braces, and from the fourth level the user info is
  named by its address and not displayed. Also from that source and unobserved: where both
  `"NSDescription"` and `NSDebugDescriptionErrorKey` are there, the first is the quoted text
  and the second follows in parentheses. The order of the entries of `userInfo`: no source
  states one. The one whole text with two entries that the oracle's runs agreed on (Observed,
  Q5) has the key `a` before the key `b`, which is the order of the keys and also the order
  in which the literal names them, so it does not tell those two apart, nor either from an
  order that the storage of the dictionary decides. Of the implementation's own choosing,
  and matching that text: the entries are written in the order of their keys. A value that
  is neither a string nor a number is written as its Swift description (an array as
  `["a", "b"]`). Settled by the inputs of Q5 with both `NSDebugDescriptionErrorKey` and
  `"NSDescription"`, with an underlying error four levels deep, with an array and a nested
  dictionary as values, each recorded with the address replaced; and, for the order, by
  errors of two, three, and five or more entries whose keys are named in the literal in an
  order that is not that of the keys, each whole text in a record of its own, so that a text
  the oracle's runs disagree on is quarantined alone.
- N19. Equality of `userInfo` beyond Q1 and X6: the implementation compares arrays and
  dictionaries by their elements, hashable values by `==`, and any other two objects by
  `isEqual(_:)`. Unobserved: values of different types that are equal as numbers (`1` and
  `1.0`), and values that are neither hashable nor objects. Settled by the pairs of Q1 with
  such values.
- N20. The copy of an instance of a subclass of `NSError` written in Swift: the implementation
  answers an `NSError` with the same domain, code, and `userInfo`, not an instance of the
  subclass. Settled by Q3 on the subclass of B12, recording `type(of:)` of the copy against the
  two classes.

## Ended the process

Source: the oracle's first run of this area (cycle 44). Each public probe below ended the oracle
host's process during the call named; the probe was removed and the probes named beside the
case bound it (`nashi-probe-author.md` R64).

- Reading a localized member of a plain `NSError` whose `userInfo` holds, under the member's
  key, a value that is not of the member's Swift type: `localizedDescription` with `5` and with
  `["a", "b"]` under `NSLocalizedDescriptionKey` (probes `p6_description_key_int` and
  `p6_description_key_array`, removed); `localizedRecoverySuggestion` and `helpAnchor` with `5`
  under their keys (`p9_wrong_type_suggestion_int`, `p9_wrong_type_help_int`, removed);
  `localizedRecoveryOptions` with `"Retry"` under its key (`p9_wrong_type_options_string`,
  removed). The same read where the value is the answer of the domain's user info value
  provider instead: `localizedDescription` answered with `5`, `localizedRecoveryOptions`
  answered with `"Retry"` (`r12_wrong_type_description_int`, `r12_wrong_type_options_string`,
  removed). Precondition: the value under the member's key, from `userInfo` or from the
  provider, is a string for the four string members and an array of strings for
  `localizedRecoveryOptions`. D5 to D10 say each member is the value of its key and say nothing
  of another type; every recorded case breaks it, and no golden contradicts it: every golden
  that reads one of these members has a value of the member's type or none under its key (P6,
  P9, R3), and `underlyingErrors`, whose wrong-type cases P12 recorded without ending the
  process, is not one of these members. Bounded by the probes that stop one step short, with
  the same inputs, recording the stored value, whether it is a string, and
  `localizedFailureReason` (a member of another key): `p6_description_key_int_stored`,
  `p6_description_key_array_stored`, `p9_wrong_type_suggestion_int_stored`,
  `p9_wrong_type_help_int_stored`, `p9_wrong_type_options_string_stored`; for the provider,
  recording the provider's answer read through `userInfoValueProvider(forDomain:)` and
  `localizedFailureReason`: `r12_wrong_type_description_int_answer`,
  `r12_wrong_type_options_string_answer`. On the other side the values of the right type bound
  it: `p6_description_key_strings`, `p9_members_with_and_without_keys`,
  `p9_members_empty_values`, and `r3_provider_answers`.
- `NSError()` followed by reading `domain`, `code`, the count of `userInfo`, and
  `localizedDescription` (probe `x5_init_empty`, removed): the value recorded before the call
  came back, nothing after it. Of the probes that took its place, the oracle's next run
  recorded a golden for `x5_init_only` (the creation alone), `x5_init_code`, and
  `x5_init_userInfo_count`, and `x5_init_description` (the creation, then whether
  `localizedDescription` is non-empty, with `true` recorded before) ended the process after the
  value recorded before it; it was removed. So the call that ends the process is
  `localizedDescription` of an `NSError` made by `init()`, whose `code` and `userInfo` count the
  goldens show; the creation and those two reads do not end it. Precondition: none can be given:
  the documentation says nothing of the domain of such an error, and no probe records it.
  Bounded by the three probes above, which stop one step short, and by `p4_domain_empty`, the
  nearest other state, where an error with the domain `""` gives a non-empty
  `localizedDescription`. `domain` of an `NSError` made by `init()` is item X8.

Source: the oracle's run of the items P16 and X8 (cycle 52). Each probe below ended the oracle
host's process; it was removed and the probes named beside the case bound it
(`nashi-probe-author.md` R64).

- Reading a member of a plain `NSError` with no provider whose `userInfo` holds `5`, a number,
  under a failure key that the member reads (P16): `localizedFailureReason` with only
  `NSLocalizedFailureReasonErrorKey` = `5` (probe `p16_reason_int_failureReason`, removed), and
  `localizedDescription` with only `NSLocalizedFailureErrorKey` = `5`
  (`p16_failure_int_description`, removed). Precondition: the value under
  `NSLocalizedFailureReasonErrorKey`, when `localizedFailureReason` reads it, and the value
  under `NSLocalizedFailureErrorKey`, when `localizedDescription` reads it, is a string. This is
  the precondition of the first case above carried to the two failure keys; both recorded cases
  break it and no golden contradicts it. Bounded by `p16_failure_keys_int_stored`, which stops
  one step short with the same inputs (the stored value, whether it is a string, the other
  members); by the two reads of the same errors that did not end the process, the nearest other
  inputs: `p16_reason_int_description` (`localizedDescription` with `5` under the reason key
  gives a text that contains `5` and differs from the default) and
  `p16_failure_int_failureReason` (`localizedFailureReason` with `5` under the failure key is
  `nil`); and on the other side by the string values of `p7_failure_keys_facts` and
  `p8_failure_reason_without_key`.
- `NSError()` followed by reading `localizedFailureReason` (X8; probe `x8_init_failureReason`,
  removed). Precondition: the error was not made by `init()`; the recorded case breaks it, and
  no golden contradicts it: no golden reads `localizedFailureReason` or `localizedDescription`
  of such an error. Bounded by the probes that read other members of such an error without
  ending the process: `x5_init_only`, `x5_init_code`, `x5_init_userInfo_count`,
  `x8_init_domain` (the domain is `""`), `x8_init_underlyingErrors`, and `x8_init_equality`; and
  by the nearest other states: `p4_domain_empty`, an error made with the domain `""`, which
  ends nothing when read, and `p8_failure_reason_without_key`, where `localizedFailureReason`
  of an error made with a domain and no failure key is `nil`.

## Probes

Of the baseline unit (cycle 45), before the items this revision adds.

258 probes: 206 public and 52 holdout (20.2%). Of the probes first written, the eight public
probes of "Ended the process" ended the oracle host's process in its first run and were replaced
by the eleven probes named there, of which `x5_init_description` ended the process as well and
was removed.

- Compile probes (PROMPT.md §7.5 item 2; `api-docs` names each under `compileProbe`): one per
  entry of the area, 61 in all, named `compile_<member>`, `compile_constant_<name>`,
  `compile_typealias_<name>`, `compile_conforms_<protocol>`, `compile_protocol_<protocol>`,
  `compile_customnserror_<member>`, `compile_localizederror_<member>`,
  `compile_recoverableerror_<member>`, and `compile_error_localizedDescription`. An initializer
  or class method is bound to a constant of its function type, a property to a `KeyPath` of its
  type, a global constant to a `String` constant, a type alias to `NSString.Type`, and a
  conformance to a generic function that requires the protocol. A protocol member is reached
  through a generic function over the protocol and, where it is an instance property, through a
  `KeyPath` on a type of the probe that takes the default; the second `errorCode` entry is a
  `KeyPath` on an enumeration with an `Int` raw value.
- Behavior probes: each name starts with the item it answers (`k1_`, `v3_`, `p12_`, `q2_`,
  `r8_`, `l5_`, `c11_`, `b7_`, `a4_`, `x6_`, ...), and every item of "Unspecified" has at least
  one public probe with the inputs the item names (R59). K2 is answered by the build of
  `compile_init` and the three `x5_init_` probes. Where an item names separate cases they have a probe each:
  C1 and C6 per kind of type, C3 per raw-value type, C8 (a) and (b), C11 per type, B2 for the
  `NSError` and the enumeration, the seven pairs of B7 (`b7_hashable_equal`,
  `b7_hashable_different_cases`, `b7_payloads_differ`, `b7_not_equatable_struct`,
  `b7_against_plain`, `b7_eq_always_true`, `b7_eq_always_false`), P11 per domain, P12 per
  content of the two keys, and A4 as `a4_bridged_options`, `a4_bridged_empty_options`, and
  `a4_attempter_call`.
- The default texts are in probes of their own beside the facts that do not depend on the
  language (Means of observation): `p5_default_description_text` and `_facts`,
  `p7_failure_keys_text` and `_facts`, `p11_<domain>_text` and `_facts`,
  `p11_cocoa_suggestion_text` and `_facts`, `l5_default_text` and `_facts`,
  `l6_failure_reason_in_description_text` and `_facts`, `q2_description_text` and
  `q2_description_facts`.
- The items marked "may end the process" have their own probes, each recording a value before
  the call in question: `p4_domain_empty`, `p12_wrong_type_single_string`,
  `p12_wrong_type_array_string`, `c3_raw_uint_max`, and, in place of the probes of "Ended the
  process", `p6_description_key_int_stored`, `p6_description_key_array_stored`,
  `p9_wrong_type_suggestion_int_stored`, `p9_wrong_type_options_string_stored`,
  `p9_wrong_type_help_int_stored`, `r12_wrong_type_description_int_answer`,
  `r12_wrong_type_options_string_answer`, `x5_init_only`, `x5_init_code`, and
  `x5_init_userInfo_count`.
- Means of observation as applied: every domain is `"probe.NSError.<probe name>"` or made from
  it, and every error type is declared at file scope by one probe, named `PE_<probe name>_<X>`;
  a default domain is recorded only as its equality with `String(reflecting:)` and the text
  after its last `.`, and a text that holds a default domain (`k6_`, `l5_default_text`) is
  recorded with that domain replaced by the text after its last `.`; an optional string is recorded as a one-element or empty array; every
  probe that sets a provider sets it to `nil` at its end, and so do C10 to C12, whose domains
  bridging may register; the counts of C8 are recorded as differences from the probe's start,
  because the counter of the static `errorDomain` lives as long as the process; an instance of
  a class that conforms to `Error` is converted to `NSError` through `any Error`.
- The holdout repeats items with other inputs: other codes, values, strings, and options for P2
  to P15, Q1 to Q4, L2, L3, L7, L9, C4, C5, A1, A3, A4, X1, X3, and X6; another key for V3 (the
  failure reason); other provider answers, read counts, and domain variants for R3 to R5 and R9;
  other case lists and raw-value types for C1 to C3 and C6 (`Int16`, other `UInt8` values,
  non-negative `Int` raw values); other payloads and kinds of type for B1, B3, B7 (a) and (c),
  B9 to B13, and A6. Each holdout probe was checked against the public probes of its item, and
  each behavior it observes is observed by a public probe of the same item with other inputs
  (R60). No compile probe is in the holdout.

### Probes of the items this revision adds

23 probes, 18 public and 5 holdout; with those of the baseline unit the area has 284 probe
files, 227 public and 57 holdout (20.1%). Three probes of these items ended the process and
were removed (see "Ended the process"). Each item has public probes with the inputs it names
(R59):

- P16: `p16_failure_keys_int_stored`, one step short for both errors; then each read alone, with
  `domain` and `code` recorded first, of the reads that did not end the process:
  `p16_reason_int_description`, `p16_failure_int_failureReason`.
  A description read records the text, whether it equals the default of the same domain and
  code, and whether it contains `5`.
- P17: `p17_nsdescription_key_text` (the three texts) and `p17_nsdescription_key_facts`.
- Q5 (historical): `q5_description_text` ((a) to (d), since discarded), `q5_description_facts` ((a) to (d): equality with
  `debugDescription`, which of the values the text contains, whether it has a quoted part, and
  which value the first quoted part equals, `null` standing for `(null)`), and
  `q5_description_several_entries` ((e): the whole text and four facts; rewritten in cycle 53
  and restored by the whole-field revision, see below).
- R14: one probe per key, recording whether `description` contains the answer, the keys asked
  in order, and the sorted keys of `userInfo`: `r14_provider_debug_description`,
  `r14_provider_nsdescription`, `r14_provider_localized_description`,
  `r14_provider_failure_reason`; the four texts, each domain replaced by the text after its last
  `.`, in `r14_provider_text`.
- B16: `b16_description_facts` (for `description`, `String(describing:)` of the `NSError`, and
  interpolation: equality with `String(reflecting:)` and with `String(describing:)` of the
  value; `debugDescription` against `description`) and `b16_description_text` (the texts with
  the module removed).
- X8: each alone, with a value recorded first, of the reads that did not end the process:
  `x8_init_domain`, `x8_init_underlyingErrors`, `x8_init_equality`.

The holdout repeats, with other inputs, the step one short of P16 (another integer), the facts
of P17 (another value), the facts of Q5 (other values under the four keys), R14 for
`NSLocalizedDescriptionKey` (another answer), and the facts of B16 (another payload type, a
structure of two properties). Each holdout probe records the same keys as the public probe named
above for its item, which observes the same behavior with the inputs of the item (R60). No
probe of X8 is in the holdout.

### Probes of the cycle 53 revision

13 new probe files, 10 public and 3 holdout, and one public probe rewritten; with the earlier
ones the area has 297 probe files, 237 public and 60 holdout (20.2%). Each widened item has
public probes with the inputs it names (R59):

- P11 (a) to (d): one probe of the texts and one of the facts per list, `p11_cocoa_named_text`
  and `_facts` (a), `p11_cocoa_unnamed_text` and `_facts` (b), `p11_posix_codes_text` and
  `_facts` (c), `p11_mach_codes_text` and `_facts` (d), with every code the list names. Every
  key starts with the code in decimal. A text probe records, per code, `localizedDescription`
  and `localizedFailureReason` and `localizedRecoverySuggestion` as a one-element or empty
  array. A facts probe records, per code, whether the description equals that of the code
  `987654321` of the same domain with each `987654321` replaced by the code, whether the
  failure reason, the suggestion, `helpAnchor`, `localizedRecoveryOptions`, and
  `recoveryAttempter` are `nil`, and the count of `userInfo` after those reads.
- Q5 (a), (c), (d), (f), (g): `q5_description_one_entry_text`, the whole `description` of each
  and whether it equals `debugDescription`.
- Q5 (e): `q5_description_several_entries` was rewritten in this revision so that it no
  longer recorded the whole text; the whole-field revision restored it as it was (below), and
  the order-free facts that the rewrite added are now `q5_description_several_entries_facts`.
- Q5 (b): `q5_description_debug_and_desc_facts`, which values the text contains, whether it has
  a quoted part and which value the first one equals, equality with `debugDescription`, and the
  count of characters. `q5_description_text`, which records the whole text of (b) among others,
  stayed quarantined in that revision.

The holdout repeats, with other inputs, the facts of P11 for POSIX numbers above the range of
(c) and below it, the texts of P11 for Mach numbers that (d) does not name, and the one-entry
texts of Q5 with other values under the same three keys and another number and string under
keys of the probe's own. Each holdout probe records the same keys as the public probe of its
list or item named above, which observes the same behavior with the inputs the item names
(R60).

### Probes of the cycle 54 revision

58 new probe files, 46 public and 12 holdout (20.7%); with the earlier ones the area has 355
probe files, 283 public and 72 holdout (20.3%). The lists (e) to (g) of P11 have public probes
with every input they name (R59). As for (a) to (d), the texts are in probes of their own
beside the facts, every key holds the code in decimal as `String(code)` gives it, and "the form
without a text" is computed in the probe as the `localizedDescription` of the code `987654321`
of the same domain with each `987654321` replaced by the code.

- (e): `p11_mach_single_text` and `p11_mach_single_facts`, the twelve codes. The text probe
  records per code what the text probes of (a) to (d) do. The facts probe records per code what
  the facts probes of (a) to (d) do (`<code>_matches_unknown` is whether the description is the
  form without a text), and for `(1 << 32) + 5` and `(1 << 32) + 61` also whether the
  description contains the whole code (`<code>_contains_code`) and whether, with the whole code
  replaced by the low word, it equals the description of that low word
  (`<code>_low_word_description_matches`).
- (f): `p11_posix_wide_text` and `p11_posix_wide_facts`, the seven codes. The facts probe
  records per code the facts of (a) to (d) and `<code>_contains_code`;
  `<code>_low_word_failureReason_matches` for `(1 << 32) + 13` against `13`; and
  `<code>_low_word_description_matches` for `(1 << 32) + 108` against `108` and `1 << 32`
  against `0`.
- (g1): `p11_mach_fields_s<NN>_text` and `_facts` for the systems `NN` to `NN + 15`, `NN` being
  `00`, `16`, `32`, and `48`: each reads the 1,152 codes of its systems, the subsystems `0` to
  `16` and `4095`, and the numbers `0` to `3`.
- (g2): `p11_mach_numbers_s<NN>_text` and `_facts` for the systems `NN` to `NN + 3`, `NN` from
  `00` to `60` in steps of 4. Each first reads the four codes of (g1) of every pair of its
  systems, and for each pair in which one of them is not the form without a text reads the
  numbers `4` to `255` and `16383`.
- (g3): `p11_mach_ranges_text` and `_facts`, the 608 codes.

For (g1) to (g3) a text probe records `<code>_description` only for the codes whose description
is not the form without a text, and `codes_read`; a facts probe records `with_text` (those
codes, ascending), `codes_read`, and `with_failureReason_or_suggestion` (the codes whose
`localizedFailureReason` or `localizedRecoverySuggestion` is not `nil`, ascending), and for
(g2) first `pairs`, each pair found as its code of the number `0`, ascending. For (g2)
`codes_read` counts the codes of the numbers `4` to `255` and `16383` only, not the reads that
find the pairs.

The holdout repeats each of the five lists with other inputs, and records for each the keys the
public probes of that list named above record: (e) with other Mach codes, two of them past 32
bits with their low words; (f) with other POSIX codes past 32 bits and at the edge of 32 bits,
with the low-word comparisons for two of them each; (g1) with other subsystems below `4095`
and above `16`, in two halves of the systems; (g2) with other numbers above `255` of the pairs
of the first sixteen systems; (g3) with four other ranges. Each holdout probe was checked
against the public probes of its list, which observe the same behavior with the inputs the item
names (R60). No compile probe is added: the revision adds no declaration.

### Probes of the whole-field revision

303 new probe files, 241 public and 62 holdout (20.5%), and one public probe restored; with the
earlier ones the area has 658 probe files, 524 public and 134 holdout (20.4%). No compile probe
is added: the revision adds no declaration.

- Q5 (e): `q5_description_several_entries` is again the probe of cycle 52, byte for byte, with
  its inputs and keys (`contains_a_1`, `contains_two_words`, `contains_quoted_two_words`,
  `equals_debugDescription`, `description`). `q5_description_several_entries_facts` holds the
  order-free facts and no text: `starts_with_prefix` (the text of the same error up to and
  including `UserInfo={`, written as `Error Domain=<domain> Code=7 "(null)" UserInfo={`),
  `ends_with_brace`, `contains_a_1`, `contains_b_two_words`, `contains_separator`,
  `character_count`, `equals_either_ordering`, and `equals_debugDescription`; its domain is
  made from its own name, so its count of characters is not that of the first probe.
- Q5 (b) remained unchanged in that revision. Its whole text was in `q5_description_text`,
  and its facts and character count remain in `q5_description_debug_and_desc_facts`.
- P11 (h): every list has public probes that read every code it names (R59), each list in a
  `_facts` and a `_text` probe of the same inputs, so that each code is in one record of the
  facts and one of the texts. All of them compute the terms of P11 in the probe: `P` and `S`
  from the description of `987654321`, the rest of a code `c` after `P` and `String(c)`, and
  the unknown-code text as the rest of `16383`. Every code is read for the three members.
  Every facts probe records `codes_read`, `with_failureReason_or_suggestion`, and
  `without_rest` (the codes with no rest, ascending); every text probe records `codes_read`
  and `<code>_description` for each code with no rest and for each code its list names
  among the texts. The reads that find which systems and pairs a list reads (the code
  `s << 26`, the numbers `0` to `3` and `16383` of a pair) are not counted in `codes_read`
  unless the list itself reads those codes. The division into probes was chosen from the
  goldens of (g1) and (g2) so that each probe is expected to read about one system half or
  one pair; which systems and pairs a probe reads is still decided as it runs, so a division
  that the goldens of (h) contradict changes the time of a probe and not what it records.
  - (h1): `p11_mach_h1_s<NN>_<half>`, `<half>` `lo` for the subsystems `0` to `2047` and `hi`
    for `2048` to `4095`, `NN` naming the first system of the probe: the systems `00` to `03`
    and `55` each alone, and the ranges `04` to `06`, `07` to `54`, and `56` to `63`. Facts: `systems_read`, and per system read
    `s<s>_classes`, `s<s>_other_rests_count`, `s<s>_low_numbers_differ`; the classes are
    numbered within the probe's half, and a subsystem whose number `16383` has no rest has
    the class `-1`. Texts: `systems_read` and `s<s>_other_rests`.
  - (h2): `p11_mach_h2_s<NN>`, 28 ranges of systems that each hold two systems that (g1)
    shows without a text. Facts: `systems_read` and
    `with_text`; texts: `systems_read` and the descriptions of those codes.
  - (h3): `p11_mach_h3_s<NN>_<half>`, the ranges and halves of (h1). Facts: `systems_read`,
    `pairs`, `with_own_text`, `with_no_text`; texts: `systems_read`, `pairs`, and the
    descriptions of the codes with a text of their own.
  - (h4), the subsystems `0` to `16` and `4095`: `p11_mach_h4_s<SS>_b<BB>`, one probe for each
    pair that (g2) shows of its first kind, which considers that pair and, in the last probe
    of each system, the other subsystems of that system and the systems up to the next
    system that (g1) shows with a text. Facts: `systems_read`, `pairs`, `with_own_text`,
    `no_text_runs`; texts: `systems_read`, `pairs`, and the descriptions of the codes with
    a text of their own.
  - (h4), the subsystems `17` to `4094`: `p11_mach_h4_others_s<NN>_<half>`, the ranges of
    (h1), `lo` for `17` to `2047` and `hi` for `2048` to `4094`. Each finds the pairs of
    (h3) in its half, reads their numbers `0` to `255` to find a code with a text of its
    own or with no rest, and reads the numbers `256` to `16382` of those pairs; the keys are
    those of the other (h4) probes.
  - (h5): `p11_mach_h5_facts` (`with_own_text`, `unknown_code_text_runs`) and
    `p11_mach_h5_text`. The text of the pair of these codes is taken as the rest of `-1`,
    the code of the list whose number field is `16383`.

The holdout repeats the lists (h1) to (h4) with `1 << 32` added to every code a probe reads,
the codes that find systems and pairs included, for systems below 32 only, and records the
keys of the public probe of the same name that reads the codes without it; the reference codes
`987654321` and `16383` are not shifted. Each holdout probe was checked against that public
probe, which observes the same subsystems and numbers, and against `p11_mach_single_text` and
`_facts`, which observe that a Mach code past 32 bits answers as its low word does (R60). No
probe of (h5) or of Q5 is added to the holdout.


## First app inventory follow-up

The public golden `Foundation/NSError/compile_ownership_constant_NSUserCancelledError`
records `compiles = true` for assigning the qualified Foundation global to an `Int`.
`Foundation/FirstAppInventory/compile_ownership_constant_NSUserCancelledError`
records the same observation. The inventory entry in `api-docs/Foundation.json` uses
the oracle-confirmed readable `Int` reference and links to related Cocoa error code
documentation [CEC]. The standalone global documentation page could not be confirmed,
and platform introduction versions are left unspecified.

Observed: `Foundation/NSError/nsusercancellederror_value` records the global constant
and `CocoaError.Code.userCancelled.rawValue` both as 3072, and equality as true.
Apple's vendored Swift Foundation OSS
`ThirdParty/swift-foundation/Sources/FoundationEssentials/Error/ErrorCodes.swift`
also defines the Cocoa code with raw value 3072. Nashi declares the constant as the
raw value of that existing code. The target judge reported 526/526 public probes
passing for `Foundation/NSError`, including both the compile and value witnesses.
