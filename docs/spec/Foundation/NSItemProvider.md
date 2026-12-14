<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/NSItemProvider

Spec memo for the class `NSItemProvider` (the initializers from an object, from an item with a type
identifier and from a file URL; the registered type identifiers and the conformance queries; the
registration of data, file and object representations; `loadItem`, `loadDataRepresentation`,
`loadFileRepresentation` and `loadObject` with the thread their completion handlers run on;
`suggestedName`), for the protocols `NSItemProviderWriting` and `NSItemProviderReading` with the
conformances of `NSString`, `NSMutableString`, `NSAttributedString`, `NSURL` and `NSUserActivity`,
and for the class `NSExtensionItem` (attachments, the two attributed strings, `userInfo` and its
three keys) (BACKLOG.md `## M4`, ADR-0142 Decision 2). Every statement under "Documented behavior"
is an own-words summary of the cited page; nothing is quoted. "Unspecified: confirm with a probe"
lists what the pages leave open, each item with the inputs that tell the possible answers apart.
The public oracle recordings used by the implementation are listed under "Oracle answers".

The reference pages frame item providers around drag and drop, the pasteboard and app extensions,
which a headless process cannot show. What a probe can observe is the provider inside one process:
the type identifiers it reports after each initializer and registration, the answers of the
conformance queries, the values and errors its load methods deliver, when and on which thread the
registered handlers and the completion handlers run, and the properties of an extension item.

## Sources

Fetched 2026-12-14, one page at a time, more than one second apart, as the page data the
documentation site renders (`https://developer.apple.com/tutorials/data/documentation/<path>.json`
for the page `https://developer.apple.com/documentation/<path>`). The exact URL of each symbol is
in `api-docs/Foundation.json` under `url`; the Objective-C selectors named in the declarations come
from the Objective-C variant those same pages carry.

| Tag | Source |
|---|---|
| [IP] | https://developer.apple.com/documentation/foundation/nsitemprovider (overview, topic list, inheritance and conformances) |
| [Init0] | https://developer.apple.com/documentation/foundation/nsitemprovider/init() |
| [InitObj] | https://developer.apple.com/documentation/foundation/nsitemprovider/init(object:) |
| [InitItem] | https://developer.apple.com/documentation/foundation/nsitemprovider/init(item:typeidentifier:) |
| [InitURL] | https://developer.apple.com/documentation/foundation/nsitemprovider/init(contentsof:) |
| [Name] | https://developer.apple.com/documentation/foundation/nsitemprovider/suggestedname |
| [Reg] | https://developer.apple.com/documentation/foundation/nsitemprovider/registeredtypeidentifiers |
| [RegOpt] | https://developer.apple.com/documentation/foundation/nsitemprovider/registeredtypeidentifiers(fileoptions:) |
| [Has] | https://developer.apple.com/documentation/foundation/nsitemprovider/hasitemconformingtotypeidentifier(_:) |
| [HasRep] | https://developer.apple.com/documentation/foundation/nsitemprovider/hasrepresentationconforming(totypeidentifier:fileoptions:) |
| [Can] | https://developer.apple.com/documentation/foundation/nsitemprovider/canloadobject(ofclass:)-3eig9 and `…-40grc` (generic form) |
| [RData] | https://developer.apple.com/documentation/foundation/nsitemprovider/registerdatarepresentation(fortypeidentifier:visibility:loadhandler:) |
| [RFile] | https://developer.apple.com/documentation/foundation/nsitemprovider/registerfilerepresentation(fortypeidentifier:fileoptions:visibility:loadhandler:) |
| [RObj] | https://developer.apple.com/documentation/foundation/nsitemprovider/registerobject(_:visibility:) |
| [RCls] | https://developer.apple.com/documentation/foundation/nsitemprovider/registerobject(ofclass:visibility:loadhandler:)-9sndn and `…-133rx` (generic form) |
| [RItem] | https://developer.apple.com/documentation/foundation/nsitemprovider/registeritem(fortypeidentifier:loadhandler:) |
| [LItem] | https://developer.apple.com/documentation/foundation/nsitemprovider/loaditem(fortypeidentifier:options:completionhandler:) |
| [LData] | https://developer.apple.com/documentation/foundation/nsitemprovider/loaddatarepresentation(fortypeidentifier:completionhandler:) |
| [LFile] | https://developer.apple.com/documentation/foundation/nsitemprovider/loadfilerepresentation(fortypeidentifier:completionhandler:) |
| [LPlace] | https://developer.apple.com/documentation/foundation/nsitemprovider/loadinplacefilerepresentation(fortypeidentifier:completionhandler:) |
| [LObj] | https://developer.apple.com/documentation/foundation/nsitemprovider/loadobject(ofclass:completionhandler:)-8ak5d and `…-6pysm` (generic form) |
| [CH] | https://developer.apple.com/documentation/foundation/nsitemprovider/completionhandler |
| [LH] | https://developer.apple.com/documentation/foundation/nsitemprovider/loadhandler |
| [Dom] | https://developer.apple.com/documentation/foundation/nsitemprovider/errordomain |
| [Code] | https://developer.apple.com/documentation/foundation/nsitemprovider/errorcode and its four case pages |
| [FO] | https://developer.apple.com/documentation/foundation/nsitemproviderfileoptions and `…/openinplace` |
| [Vis] | https://developer.apple.com/documentation/foundation/nsitemproviderrepresentationvisibility and its four case pages |
| [W] | https://developer.apple.com/documentation/foundation/nsitemproviderwriting and its five member pages |
| [R] | https://developer.apple.com/documentation/foundation/nsitemproviderreading and its two member pages |
| [EI] | https://developer.apple.com/documentation/foundation/nsextensionitem (topic list, inheritance and conformances) |
| [EIAtt] | https://developer.apple.com/documentation/foundation/nsextensionitem/attachments |
| [EITitle] | https://developer.apple.com/documentation/foundation/nsextensionitem/attributedtitle |
| [EIText] | https://developer.apple.com/documentation/foundation/nsextensionitem/attributedcontenttext |
| [EIInfo] | https://developer.apple.com/documentation/foundation/nsextensionitem/userinfo |
| [EICoder] | https://developer.apple.com/documentation/foundation/nsextensionitem/init(coder:) |
| [Keys] | https://developer.apple.com/documentation/foundation/property-keys and the pages of `NSExtensionItemAttributedTitleKey`, `NSExtensionItemAttributedContentTextKey`, `NSExtensionItemAttachmentsKey` |

No Apple open-source repository holds `NSItemProvider` or `NSExtensionItem`; nothing in this memo
rests on one. The member pages of `NSString`, `NSURL` and the other conforming classes have no
pages for the protocol members (a request for
`…/nsstring/writabletypeidentifiersforitemprovider` and `…/nsurl/readabletypeidentifiersforitemprovider`
answered 404); the conformances are documented only by the "Conforming Types" lists of [W] and [R].

## Scope

### The declarations

`api-docs/Foundation.json` carries 83 entries with `"area": "Foundation/NSItemProvider"`:

- the classes `NSItemProvider` and `NSExtensionItem`, moved here from `Foundation/TypeIndex` as
  ADR-0131 Decision 1 asks, with compile probes in this area;
- 31 entries of `NSItemProvider`'s members (four initializers, `suggestedName`, the two
  `registeredTypeIdentifiers`, the two conformance queries, the two `canLoadObject(ofClass:)`, five
  entries for the four data, file and object registrations (the class-based one has two forms),
  `registerItem`, `loadItem`, `loadDataRepresentation`, `loadFileRepresentation`,
  `loadInPlaceFileRepresentation`, the two `loadObject(ofClass:completionHandler:)`, the two handler
  type aliases, `errorDomain`, `ErrorCode` with its four cases);
- `NSItemProviderFileOptions` with `openInPlace`, `NSItemProviderRepresentationVisibility` with its
  four cases;
- the two protocols and their seven requirements;
- `NSExtensionItem.init(coder:)`, its four properties and the three key constants;
- the conformances [IP] lists for `NSItemProvider` (seven) and [EI] lists for `NSExtensionItem`
  (nine), and the ten conformances of the five classes [W] and [R] list.

### What Nashi declares

The item provider and extension item are open NSObject subclasses with their Objective-C class names.
The writing protocol exports its three optional requirements to Objective-C. The generic
forms of `canLoadObject`, `loadObject` and `registerObject(ofClass:…)` bridge their Swift
value types through the protocol-conforming classes. NSMutableString inherits the string
conformances from NSString.

Notes on the shapes:

- The imported Objective-C visibility enum preserves unlisted raw values and can be returned by
  the optional writing requirements. `group` is marked unavailable on iOS, as [Vis] lists it for
  macOS only. The imported file option set also fits Objective-C method arguments.
  `NSItemProvider.ErrorCode` uses a Swift raw-value wrapper to preserve unlisted values.
- The reading protocol retains the throwing factory's `Self` result in Swift. The target compiler
  rejects exposing that Swift requirement to Objective-C, so the reading protocol and the two
  class-based methods that take it currently have Swift entry points.
- `errorDomain` is a page `class let`; Swift classes cannot hold class stored constants, so it is a
  read-only static computed property.
- `attributedTitle` and `attributedContentText` store copied values as archived attributed strings
  in mutable data entries in userInfo. The secure-decoding path reports a corrupt archive
  when a userInfo field is present, as observed for the metadata inputs below.
- `NSExtensionItem` restates `init()` (the inherited initializer of `NSObject`, no page of its own)
  because declaring `init(coder:)` would otherwise hide it. `NSItemProvider` and `NSExtensionItem`
  declare `copy(with:)` and `NSExtensionItem` the `NSSecureCoding` members for the conformances.
- The load and registration methods return or take `Progress`, which Nashi did not declare.
  `Sources/Foundation/ItemProvider/Progress.swift` declares the class `Progress` (Objective-C name
  `NSProgress`) without members; its entry stays in `Foundation/TypeIndex` and its members belong to
  a later area. Probes of this area must not read members of the returned `Progress`.

### Not in this area

Left out, each with its reason; none has an entry here:

- Everything that takes or returns `UTType` (Uniform Type Identifiers framework):
  `init(contentsOf:contentType:openInPlace:coordinated:visibility:)`,
  `loadDataRepresentation(for:…)`, `loadFileRepresentation(for:openInPlace:…)`,
  `registerDataRepresentation(for:…)`, `registerFileRepresentation(for:visibility:openInPlace:…)`,
  `registeredContentTypes`, `registeredContentTypesForOpenInPlace`,
  `registeredContentTypes(conformingTo:)`.
- The platform's filename-tag and type-conformance registries, including declarations supplied
  by other applications, are outside this area's implementation scope. The string-based APIs
  have the following limits until a registry is available:
  - `init(contentsOf:)` resolves the documented and observed mappings described in
    “Type declarations and registry coverage.” The dynamic-identifier rule applies to the empty
    tag and tags recorded as dynamic in U-T5, including their normalized equivalents.
    Lookup of any other extension outside the recorded mappings is `nashiUnimplemented`.
    Absence from the local table cannot establish that an extension is unregistered on iOS.
  - When a temporary representation has neither a usable suggested name nor a source
    filename, the target uses the preferred extension recorded for
    `public.utf8-plain-text`. Preferred extension lookup for other identifiers traps
    with `nashiUnimplemented`.
  - Identifier queries support case-insensitive equality, the file-option filter, and the
    conformance relationships from “Type declarations and registry coverage.” Object queries also
    support the registered class and its declared identifiers. Return a Boolean when the
    registration, option filter, declared identifiers, or recorded conformance facts settle
    the answer. Any remaining registry-dependent lookup outside the recorded relationships
    is `nashiUnimplemented` in `hasItemConformingToTypeIdentifier`,
    `hasRepresentationConforming`, and `canLoadObject(ofClass:)`. A missing edge in the
    recorded graph cannot by itself settle such a lookup.
- CloudKit shares (`registerCloudKitShare…`, `registerCKShare…`), group activities
  (`registerGroupActivity…`), `Transferable` (`loadTransferable(type:…)`, `register(_:)`), the
  preview image (`previewImageHandler`, `loadPreviewImage(options:…)`), the presentation size and
  style, `teamData`, the macOS frames `sourceFrame` and `containerFrame`, the options-dictionary and
  JavaScript key groups: other frameworks or user-interface concerns, not named by the goal.
- The `async` form of `loadItem` [LItem] and the `init(contentsOfURL:)` listed under
  "Initializers" of [IP]: not named by the goal; a later item may add them.
- `NSExtensionContext` and `NSExtensionRequestHandling`: they need a running extension.
- The payloads that `NSAttributedString` and `NSUserActivity` produce in their
  `loadData(withTypeIdentifier:forItemProviderCompletionHandler:)` and accept in
  `object(withItemProviderData:typeIdentifier:)`: the rich-text, flat and directory RTFD, HTML,
  web-archive and UIKit archive data of an attributed string, and the archive of an activity.
  These are document formats of those two types, owned by their own areas
  (`docs/spec/Foundation/NSAttributedString.md`, `docs/spec/Foundation/NSUserActivity.md`), not
  by this one. What stays in this area for both classes: their conformances, the readable and
  writable type-identifier lists, `writableTypeIdentifiersForItemProvider` of an instance, the
  visibility answer, and `canLoadObject(ofClass:)` for providers made from them or asked about
  them. Producing or reading one of their payloads, directly or through a provider made from
  such an object, is `nashiUnimplemented` in Nashi. The two probes that need a payload,
  `attributed_protocol_round_trip` and `activity_protocol_round_trip`, stay as written and fail
  until those areas implement the formats (`docs/known-gaps.md`); no further probe of these
  payloads is written or requested here. The other probes of the area build providers only from
  `NSString`, `NSURL`, data, file URLs and classes the probes define.

## Documented behavior

### Creating a provider

- `init()` makes a provider with nothing registered, to which representations are added later
  [Init0].
- `init(object:)` makes a provider whose loadable representations are the type identifiers the
  object reports through `NSItemProviderWriting` [InitObj]; [W] says the instance list of
  identifiers is the one used when a provider is made from an object, and the class list when no
  object exists yet.
- `init(item:typeIdentifier:)` (deprecated as of iOS 27.0 in favor of `init(object:)`) registers the
  given item under the given type; a later request for that same type answers with that item. The
  item may be `nil` (types are registered later); when the item is not `nil`, the type must not be
  `nil` [InitItem].
- `init(contentsOf:)` makes a file-backed provider. The type identifier is chosen from the file
  name extension, and `public.data` when no specific type matches the extension. The result is `nil`
  when an error occurs [InitURL].

### Querying

- `registeredTypeIdentifiers` lists the type identifiers in the order they were registered [Reg].
  `registeredTypeIdentifiers(fileOptions:)` lists the subset that matches the file options, also in
  registration order; empty options give all of them [RegOpt].
- `hasItemConformingToTypeIdentifier(_:)` answers whether some registered representation conforms
  to the given identifier, as `hasRepresentationConforming(toTypeIdentifier:fileOptions:)` does with
  empty options [Has][HasRep]. The latter restricts the question to representations matching the
  options (open in place).
- `canLoadObject(ofClass:)` answers whether the provider can produce an object of the class [Can];
  the generic form takes a Swift type bridged to a class that adopts `NSItemProviderReading`.

### Registering

- `registerDataRepresentation` adds a data-backed representation of a type with a visibility; its
  handler receives a completion block to call with the data or an error and returns an optional
  `Progress` [RData].
- `registerFileRepresentation` adds a file-backed representation; its handler's completion takes
  the URL, a flag that the file must be read through a file coordinator, and an error. The open-in-
  place option asks that the file be opened where it is [RFile].
- `registerObject(_:visibility:)` adds the representations the object reports; a type already
  registered keeps its first representation, and duplicates are ignored [RObj].
- `registerObject(ofClass:visibility:loadHandler:)` adds the class's representations lazily: the
  object is produced by the handler only when needed [RCls].
- `registerItem(forTypeIdentifier:loadHandler:)` (deprecated as of iOS 27.0) registers a block for a
  type. The block runs when a client asks `loadItem` for that same type; it receives a completion
  block, the expected class and the options, and must call the completion block once with a value
  or an error [RItem][LH].
- Visibility values say which processes see a representation: all, the team, the app group (macOS
  only) or the own process [Vis].

### Loading and threads

- [IP] says the system calls the completion blocks of the class on an internal queue, so user
  interface work must be sent to the main queue by the caller.
- `loadItem` delivers the item through the completion block asynchronously, possibly on a
  background thread; it may convert between simple types (for example URL to data) and passes an
  error when the value cannot be obtained or converted [LItem]. It is deprecated as of iOS 27.0.
- `loadDataRepresentation` copies the representation into a `Data` asynchronously and returns a
  `Progress`; a folder delivered as a URL arrives as a zip archive [LData].
- `loadFileRepresentation` writes a copy to a temporary file that is deleted when the completion
  block returns [LFile]. `loadInPlaceFileRepresentation` opens the file in place where possible and
  reports whether it did; the URL must be read through a file coordinator [LPlace].
- `loadObject(ofClass:)` produces an object of the class asynchronously and returns a `Progress`
  [LObj].

### Names and errors

- `suggestedName` is the file name to use when the data is written to disk; setting it is advised
  when the provider supplies data or text [Name].
- `errorDomain` is the error domain of item providers [Dom]. `ErrorCode` has four cases: unknown,
  item unavailable, unexpected value class (coercion to the asked class failed), and unavailable
  coercion [Code]. The pages give no raw values.

### The protocols

- `NSItemProviderWriting` [W]: a class list and an optional instance list of writable type
  identifiers, ordered from highest fidelity down; optional class and instance methods that give the
  visibility of a type; `loadData(withTypeIdentifier:forItemProviderCompletionHandler:)`, called
  with one of the writable identifiers, which delivers the data and returns an optional `Progress`.
  For `NSURL`, [W] gives as an example that the instance list may add `public.file-url` to
  `public.url` for a file URL, while the class list holds only `public.url`.
- `NSItemProviderReading` [R]: a class list of readable type identifiers, ordered from highest
  fidelity down, and a throwing class factory that makes an object from data and a type identifier.
- Both lists name `NSAttributedString`, `NSMutableString`, `NSString`, `NSURL` and `NSUserActivity`
  as conforming types [W][R].

### NSExtensionItem

- An extension item is a collection of values describing one item for an extension [EI]; it
  inherits from `NSObject` and adopts `NSCopying`, `NSCoding` and `NSSecureCoding` [EI][EICoder].
- `attachments` is an optional array of item providers, meant as a set of media rather than
  alternative formats [EIAtt]. `attributedTitle` and `attributedContentText` are optional attributed
  strings, kept as copies [EITitle][EIText]. `userInfo` is an optional dictionary [EIInfo].
- Each of the three properties can also be given through `userInfo` under its key
  (`NSExtensionItemAttachmentsKey`, `NSExtensionItemAttributedTitleKey`,
  `NSExtensionItemAttributedContentTextKey`), and setting `userInfo` after one of the properties
  replaces what the property held [EIAtt][EITitle][EIText][EIInfo][Keys].

## Unspecified: confirm with a probe

Each item names the inputs and what to record; the possible answers are listed where they are few.

### Type identifiers (U-T)

- U-T1: `registeredTypeIdentifiers` of `NSItemProvider()`: `[]` or something else.
- U-T2: the identifiers and their order after `init(object:)` with `"hello" as NSString`,
  `NSMutableString(string: "hello")`, `NSAttributedString(string: "hello")`,
  `NSURL(string: "https://example.com/a")!`, `NSURL(fileURLWithPath: "/tmp/a.txt")` and
  `NSUserActivity(activityType: "com.example.a")`. Each class's list is a datum no rule generates:
  the domain is these classes, and each list must be recorded whole, in order.
- U-T3: the class lists `writableTypeIdentifiersForItemProvider` and
  `readableTypeIdentifiersForItemProvider` of the five classes, recorded whole; and for `NSURL`
  whether the instance list of a file URL differs from that of a web URL (as [W]'s example suggests)
  or not.
- U-T4: `init(item: "x" as NSString, typeIdentifier: "public.plain-text")` lists exactly
  `["public.plain-text"]` or more; `init(item: nil, typeIdentifier: nil)` lists `[]`; and
  `init(item: "x" as NSString, typeIdentifier: nil)` ends the process, gives `[]`, or something else
  (bound: the same item with a type succeeds).
- U-T5: `init(contentsOf:)` with an existing file `a.txt`, `a.png`, `a.json` and `a.unknownext`
  in the temporary directory: the listed identifiers (the last expected to be `public.data` [InitURL]);
  with a path that does not exist: `nil` or a provider; with a directory: `nil` or a provider and
  its identifiers; with `nil`: `nil` or the process ends.
- U-T6: order and duplicates: register data for `"com.example.a"`, then `"com.example.b"`, then
  `"com.example.a"` again; the list is `[a, b]`, `[a, b, a]` or `[b, a]`. Same question for
  `registerObject(_:visibility:)` with a type already present (documented to keep the first [RObj]:
  confirm which representation a later load returns).
- U-T7: `registerObject(ofClass: NSString.self, …)`: whether the class's identifiers appear in the
  list at once and whether the handler has run by then (expected not, [RCls]).
- U-T8: `registeredTypeIdentifiers(fileOptions: .openInPlace)` after one data representation and one
  file representation registered with `.openInPlace` and one without: which of them appear.
- U-T9: whether the visibility given at registration (each of `.all`, `.team`, `.ownProcess`)
  changes the list or the loadability inside the same process.

### Conformance queries (U-Q)

- U-Q1: with one data representation of `public.utf8-plain-text`, the answers of
  `hasItemConformingToTypeIdentifier` for `public.utf8-plain-text`, `public.plain-text`,
  `public.text`, `public.data`, `public.item`, `public.content`, `public.url`, `PUBLIC.UTF8-PLAIN-TEXT`
  and `""`. The same for a registered `com.example.custom` (does it conform to `public.data`?).
- U-Q2: `hasRepresentationConforming(toTypeIdentifier:fileOptions: .openInPlace)` for a file
  representation registered with and without `.openInPlace`.
- U-Q3: `canLoadObject(ofClass:)` for `NSString`, `NSAttributedString`, `NSURL` and
  `NSUserActivity` on providers made from each of the U-T2 objects, from `init()`, and from one data
  representation of `public.utf8-plain-text`, `public.url` and `com.example.custom`; and the generic
  form with `String.self` and `URL.self` on the same providers.

### Loading (U-L)

- U-L1 (thread): in the completion handler of each of `loadItem`, `loadDataRepresentation`,
  `loadFileRepresentation` and `loadObject` (both forms), the value of `Thread.isMainThread`,
  whether the handler has already run when the call returns (a flag set in the handler, read right
  after the call), and whether it runs while the main thread waits on a semaphore the handler
  signals (no deadlock within a bounded wait). Record each method separately.
- U-L2 (thread of registered handlers): for handlers given to `registerDataRepresentation`,
  `registerFileRepresentation`, `registerObject(ofClass:…)` and `registerItem`, whether the handler
  runs inside the load call (before it returns), on the main thread or not, and how many times for
  one load and for two loads of the same type (is a result cached?).
- U-L3: `loadDataRepresentation(forTypeIdentifier:)` on a provider made from `"héllo" as NSString`
  for each identifier U-T2 lists: the bytes delivered; for an identifier not registered: the error's
  domain, code and `localizedDescription`, and whether the data is `nil`.
- U-L4: `loadItem` with the identifier of `init(item:typeIdentifier:)`: the delivered value's class
  and whether it is the same object (`===`) as the item; for a data representation: whether the
  value is `NSData`/`Data`; for a provider from `"x" as NSString` asked for `public.plain-text` and
  for `public.utf8-plain-text`: the class of the value; for an unregistered type: the error's
  domain, code and `localizedDescription`. `loadItem` with `completionHandler: nil` does not end the
  process (or does).
- U-L5: `registerItem`'s handler: the `expectedValueClass` and `options` it receives when `loadItem`
  is called from Swift with `options: nil` and with `["k": 1]`.
- U-L6: `loadObject(ofClass: NSString.self)` on a data representation of `public.utf8-plain-text`
  holding valid UTF-8, holding invalid bytes, and on a provider with no text type: the object's
  value or the error's domain, code and `localizedDescription`. The same through `String.self`.
- U-L7: `loadFileRepresentation` on a data representation: the temporary URL's last path component
  with and without `suggestedName` set, whether the file exists inside the handler and after it
  returns, and the file's bytes. On a file representation: whether the URL is the registered one or a
  copy, and the `isInPlace` flag `loadInPlaceFileRepresentation` reports.
- U-L8: a registered handler that calls its completion with an error `NSError(domain: "D", code: 7)`:
  whether the load's completion gets that same error (domain and code) or a wrapped one.
- U-L9: a registered handler that never calls its completion: whether the load's completion runs
  within a bounded wait (expected not).

### Errors and raw values (U-R)

- U-R1: `NSItemProviderRepresentationVisibility.rawValue` of `.all`, `.team` and `.ownProcess`
  (`.group` is unavailable on iOS: the compiler is expected to refuse it), and `init(rawValue:)` for
  those values and for an unused one.
- U-R2: `NSItemProvider.ErrorCode.rawValue` of the four cases, and `init(rawValue:)` for those values
  and for `0`.
- U-R3: `NSItemProvider.errorDomain`, `NSItemProviderFileOptions.openInPlace.rawValue`.
- U-R4: the `localizedDescription` of an `NSError` in `NSItemProvider.errorDomain` for each of the
  four codes, made directly with `NSError(domain:code:)`: the text of each code is a datum no rule
  generates, so the domain (the four codes) must be recorded whole.

### Names, copies and descriptions (U-N)

- U-N1: `suggestedName` of `NSItemProvider()`, of `init(object:)` with a string, and of
  `init(contentsOf:)` with `a.txt` (`nil`, `"a"` or `"a.txt"`); after setting `"b.dat"` it reads back
  `"b.dat"`; after setting `nil` it reads `nil`.
- U-N2: `copy()` of a provider with two representations: a new object or the same one, its
  identifiers, its `suggestedName`, and whether a load from the copy runs the original's handler.

### Protocol members of the conforming classes (U-P)

- U-P1: `NSString.object(withItemProviderData:typeIdentifier:)` with UTF-8 bytes of `"héllo"` and
  `public.utf8-plain-text`, `public.plain-text`, `public.utf16-plain-text` and `com.example.x`: the
  value, or whether it throws (domain and code).
- U-P2: `NSURL.object(withItemProviderData:typeIdentifier:)` with the bytes of
  `"https://example.com/a"` and `public.url`; with the same bytes and `public.plain-text`.
- U-P3: `loadData(withTypeIdentifier:forItemProviderCompletionHandler:)` called directly on
  `"héllo" as NSString` for each of its writable identifiers: the bytes, the thread, whether it runs
  before the call returns, and whether the returned `Progress` is `nil`.

### NSExtensionItem (U-X)

- U-X1: the four properties of `NSExtensionItem()`: each `nil` or an empty value.
- U-X2: `attachments` set to two providers reads back the same two objects (`===`) in order; set to
  `[]` reads `[]` or `nil`.
- U-X3: `attributedTitle` set to an `NSMutableAttributedString`: the read value is a different object
  (`!==`) with an equal string, and a later mutation of the original does not change it. Same for
  `attributedContentText`.
- U-X4: after setting `attributedTitle` (only), `userInfo` reads `nil`, an empty dictionary, or a
  dictionary holding the title under `NSExtensionItemAttributedTitleKey`. Same for the other two
  properties.
- U-X5: after setting `attributedTitle` then `userInfo = ["k": 1]`: `attributedTitle` reads `nil`
  or still the title [EIInfo]; and after `userInfo = [NSExtensionItemAttributedTitleKey:
  NSAttributedString(string: "t")]`: `attributedTitle` reads `"t"` or `nil`. Same for the other two
  keys, with an array of one provider for the attachments key.
- U-X6: the strings `NSExtensionItemAttributedTitleKey`, `NSExtensionItemAttributedContentTextKey`
  and `NSExtensionItemAttachmentsKey` (three data no rule generates; record all three).
- U-X7: `NSExtensionItem.supportsSecureCoding`; a keyed-archive round trip with
  `requiringSecureCoding: true` of an item with a title, content text, `userInfo = ["k": "v"]` and one
  attachment from `"x" as NSString`: which properties survive, and whether the archive fails because
  of the attachment.
- U-X8: `copy()` of an item: a new object or the same, and whether `attachments` of the copy are the
  same provider objects.

## Oracle answers

The probe names below are relative to Foundation/NSItemProvider.

- For U-T1–T3, `empty_identifiers` records an empty array. The `object_identifiers_*`,
  `writable_*` and `readable_*` probes record the lists in full and in order.
  `instance_writable_file_url` adds `public.file-url` ahead of `public.url`;
  `instance_writable_web_url` and `writable_nsurl` list only `public.url`.
- For U-T4–T5, `typed_item_identifiers` reports the supplied identifier alone and
  `nil_item_identifiers` reports no registrations. Contrary to the documented nil-on-error
  and fallback descriptions, `contents_nil` produces an empty provider. The
  `contents_identifiers_*` probes report a filename-derived type followed by
  `public.file-url` and `public.url`, including for a nonexistent path and a directory.
  The three unknown extensions carry dynamic identifiers consistent with a leading version
  digit and a base-32 encoding of the bytes of the filename-extension tag (`1=`
  followed by the extension). This rule reproduces all three observations. The oracle
  has not established whether tags are normalized before encoding.
- For U-T6–T9, `data_duplicate_order` retains the first position, and
  `data_load_duplicate_object` retains the original data loader. `lazy_class_identifiers`
  exposes the class identifiers before calling its loader. `file_option_identifiers` limits
  open-in-place queries to the file registration with that option. `data_visibility_*`
  report the same identifier and load result inside the process for all three iOS values.
- For U-Q1–Q3, `type_conformance_text` records the text ancestry and case-independent
  matching; `type_conformance_custom` shows case-independent equality for its custom type
  and no conformance to data, item or content. `file_option_conformance` requires the
  open-in-place flag. The `can_load_*` probes record the class and value-type query matrix.
- For U-L1–L2, `completion_thread_data`, `completion_thread_file`, and both
  `completion_thread_object_*` record off-main completion observable during a blocking
  main-thread wait. `completion_thread_item` records an off-main completion only after
  the main run loop is driven. `registered_handler_data`, `registered_handler_file` and
  `registered_handler_object` observe their handlers inline on main, once per call in two
  loads. `registered_handler_item` records a main-thread handler after the call returns,
  once per load.
- For U-L3–L6, `provider_string_bytes` records UTF-8. `data_load_missing` and
  `load_item_missing` report error -1000 in the provider domain with a description naming
  the requested type. `load_item_same_item` returns an equivalent distinct string.
  `load_item_registered_data` and `load_item_object_*` return NSData.
  `legacy_handler_options_*` record nil expected class and forward options.
  `load_class_*` and `load_bridged_*` record the decoded value on success and
  error -1200 naming NSString for invalid bytes or a missing representation.
- For U-L7–L9, `load_temporary_file_*` record a temporary text file with the supplied name when
  set, readable bytes during the callback, and removal afterward. `file_load_copy`
  and `file_load_in_place` record copied URLs when the registered callback's flag is false.
  `file_loader_fallback` records a URL and false in-place status for a data representation.
  `data_load_handler_error` records a provider error -1000 naming the type, and
  `data_handler_without_completion` records no delivery during the bounded wait.
- For U-R1–R4, `visibility_raw_values` records 0, 1 and 3 and retains unknown raw value 99.
  `error_raw_values` records -1, -1000, -1100 and -1200 and retains raw value 0.
  `file_option_raw_value` records 1. `error_domain` records NSItemProviderErrorDomain.
  `error_descriptions` records the standard NSError fallback description for each code.
- For U-N1–N2, `suggested_name_default` and `suggested_name_file` report nil.
  `suggested_name_round_trip` and `suggested_name_empty` retain the assigned name,
  including an empty name, and allow clearing. `data_load_copy` records a distinct provider
  with the original name and identifier order, and invokes the original handler on load.
- For U-P1–P3, `reader_string_factory` decodes UTF-8 and plain text, interprets the UTF-16
  sample in little-endian order, and reports Cocoa error 4864 for the unknown type.
  `reader_url_factory` parses the URL bytes for both URL and plain text identifiers.
  `writer_bytes` reports UTF-8, an inline callback on main and nil progress.
- For U-X1–X6, `extension_defaults` records nil title, text and attachments, and an empty
  userInfo. `extension_info_round_trip` records nil after explicitly clearing userInfo.
  `extension_attachment_order` preserves attachment identity and order;
  `extension_empty_attachments` preserves an empty array. The `extension_copies_*`
  probes record copied attributed values. `extension_property_updates_info_*` records
  the matching dictionary entries, and `extension_user_info_replaces_*` records that
  replacement discards old properties and accepts values in the representation written by
  the setter. `extension_keys` records all three strings in full.
- For U-X7–X8, `extension_secure_coding` records true. The combined archive and unarchive
  operations in `extension_archive_metadata` and `extension_archive_attachment` report
  Cocoa errors 4864 and 4866, respectively. `extension_copy` records distinct extension
  item and attachment provider instances.

### Follow-up oracle answers

- For U-T5, `contents_identifiers_mixed_case_known` matches the lowercase known mapping.
  `contents_identifiers_mixed_case_unknown` and `contents_identifiers_lowercase_unknown` give
  the same dynamic identifier. The tag bytes for `contents_identifiers_non_ascii` correspond
  to the lowercase, canonically decomposed extension. `contents_identifiers_extensionless`
  records the dynamic identifier for an empty tag, followed by both URL identifiers.
- For U-L7, `file_load_in_place_coordinated` records a different URL, false in-place status,
  and no error with both open-in-place registration and a true completion flag.
  `directory_load_archive` observes error -1000 naming the empty-tag dynamic identifier from
  the first registered representation of an extensionless directory containing two files.
  The documented directory-to-ZIP behavior does not occur for this request.
- For U-P, `activity_protocol_round_trip` records a binary plist signature and preservation
  of the activity type, title, and userInfo string. `attributed_protocol_round_trip` records
  a binary plist signature and preserves the custom string attribute for the UIKit attributed
  string identifier. The RTFD directory identifier completes without bytes or error. The
  flat RTFD payload matches none of the three tested signatures and is read back with NSFont
  and NSParagraphStyle keys. The UTF-8 bytes are read back with an NSFont key. The latter
  two representations preserve the text and lose the custom attribute.
- For U-X7, `extension_secure_archive_ordinary_info` and
  `extension_secure_archive_title_only` both archive successfully and fail secure decoding
  with Cocoa error 4864. The title entry has the dynamic class NSConcreteMutableData and
  bridges to Data.

## Type declarations and registry coverage

[System-Declared Uniform Type Identifiers (archived)](https://developer.apple.com/library/archive/documentation/Miscellaneous/Reference/UTIRef/Articles/System-DeclaredUniformTypeIdentifiers.html)
lists JPEG, HTML, PDF and RTF extensions and describes their ancestry. The recorded
relationships include JPEG under image, HTML and RTF under text, PDF under data and
composite content, composite content under content, and URL under data. The U-T5
observations above cover TXT, PNG, JSON and the recorded dynamic filename tags.

The follow-up U-T5 probe `contents_identifiers_declared_extensions` records
`public.jpeg` for JPG and JPEG, `public.html` for HTM and HTML, `com.adobe.pdf`
for PDF and `public.rtf` for RTF. Each registration list starts with that type and
ends with `public.file-url` and then `public.url`.

The follow-up U-Q1 and U-Q3 probes `item_conformance_declared_types` and
`open_in_place_conformance_declared_types` both record true for HTML and RTF
queried as `public.text` and for URL queried as `public.data`. Each query uses
a fresh provider with a single representation. These booleans establish
conformance, which may be transitive.

The target treats a missing source declaration in the `public.*` namespace as an
unresolved conformance query. An exact match, a recorded positive match, or a file
option that rules out the representation can settle an availability query without
resolving that source. A load that needs to select a representation also preserves
registration order after checking for an exact match.

The follow-up U-T5 probe `contents_identifiers_media_and_documents` records
`com.compuserve.gif` for GIF, `public.tiff` for TIFF, `com.microsoft.bmp` for BMP,
`public.mp3` for MP3, `public.mpeg-4` for MP4, `public.zip-archive` for ZIP and
`public.xml` for XML. Each list starts with the filename-derived identifier and ends
with `public.file-url` and then `public.url`. The archived declarations also list
TIF as an alias for TIFF and describe GIF, TIFF and BMP as image types and XML as text.

The follow-up U-Q1 and U-Q3 probes `item_conformance_image_types` and
`open_in_place_conformance_image_types` both record true for `public.tiff` queried
as `public.image` and false for the same query with the literal identifier
`public.gif`. The false answer applies to that pair. The simulator uses
`com.compuserve.gif` for GIF filenames.

Neither the archived declarations nor the oracle answers supply a complete registry for
the simulator. In particular, an initializer that receives a filename cannot distinguish an
unregistered tag from a missing system declaration using the available data. A conformance
query for an unrecorded relationship has the same limitation. See the FileManager memo,
“Documented package types” and “Not probed,” for the limits of public registry enumeration.

## Not probed

The compile probes exercise the declarations available on iOS. The macOS-only `.group` case
is outside the simulator compile set.

The thread probes record whether a callback was observed inline on the main thread, its
main-thread flag, and whether a bounded wait can receive it without driving the run loop.
The inline observation is limited to main-thread callbacks so that it does not depend on
whether a background callback races the return of the load method.

Temporary-file probes record the extension, the match with the supplied name, the bytes,
and removal. They do not compare a generated filename literally. Error descriptions are
recorded for the oracle's configured locale.

Apple’s documentation for the string-based APIs describes registry lookups without
defining a closed list of extensions, reverse mappings or ancestry pairs
[InitURL][Has][HasRep][Can]. The complete registry still needs a declaration source.

The activity probe establishes the binary plist signature and public round trip. It does not
establish the plist schema or cross-platform interchange. The attributed-string payload
signature alone does not establish its archive schema.

The attributed-string comparison reports attribute names. The default font and paragraph
style classes and values, the flat RTFD payload structure, and reader behavior for
independently supplied RTF, HTML, and web archives remain open.
These open points, and the activity plist schema above, belong to the areas of
`NSAttributedString` and `NSUserActivity` (see "Not in this area"); this area asks the oracle
nothing further about them. The golden answers recorded above for the two round-trip probes stay
as recorded and are the reference those areas start from.

## Ended the process

The iOS simulator oracle reported these public observations for request
`001797275156447-4045aaf1`:

- Initializing `NSItemProvider(item:typeIdentifier:)` with the non-nil
  `NSString` value “x” and a nil identifier ended the process. Supply a
  non-nil identifier when supplying a non-nil item. Nearby probes cover
  the same item with an identifier, and a nil item with and without one.
- Calling `loadItem(forTypeIdentifier:options:completionHandler:)` on an
  `NSItemProvider` initialized with the `NSString` value “x” and
  `public.plain-text` ended the process when requesting that identifier
  with nil options and a nil completion. Supply a completion when loading
  a registered item. The nearby probes check the registration before loading
  and repeat the request with a completion.
- Reading `attributedTitle` or `attributedContentText` on an
  `NSExtensionItem` ended the process after assigning `userInfo` with an
  `NSAttributedString` value (“t” or “c”) directly under the corresponding
  key. In each case the property was first set through its setter and
  `userInfo` was then replaced with an unrelated dictionary before assigning
  the keyed value. When populating the dictionary directly, use the
  representation produced by the property setter. The nearby probes
  inspect the dictionary before reading the property, and read the
  property after transferring the keyed representation from a donor
  extension item.

The oracle compiler accepted the documented visibility method signatures
and rejected applying optional chaining directly to their returned enum.
The repaired probes first bind the result of the optional call to an
optional enum, then read its raw value. The error-domain compile probe
now checks the documented `String` property as a value.
