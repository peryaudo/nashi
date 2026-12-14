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
No golden of this area exists yet, so this memo states no oracle answer; "Oracle answers" stays
empty until the probe author's probes have goldens.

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

`Sources/Foundation/ItemProvider/NSItemProvider.swift` declares every entry above that needs a
declaration, each body `nashiUnimplemented("<Type.member>")`: the two classes as `open` subclasses
of `NSObject` exported to Objective-C under their own names, the two `@objc` protocols (the
instance `writableTypeIdentifiersForItemProvider` and both visibility methods `optional`, as [W]
declares them), the generic forms of `canLoadObject`, `loadObject` and `registerObject(ofClass:…)`
in an extension, and the conformances of the five classes as extensions in the same file, with the
four required members of each (`NSMutableString` gets them from `NSString`).

Notes on the shapes:

- `NSItemProviderRepresentationVisibility` must be an `@objc` enumeration because optional
  requirements of the `@objc` protocol return it; its `rawValue` and `init(rawValue:)` are declared
  explicitly with unimplemented bodies, since no page gives the raw values (U-R1). `group` is
  marked unavailable on iOS, as [Vis] lists it for macOS only. `NSItemProvider.ErrorCode` likewise
  declares `RawRepresentable` by hand (U-R2).
- `errorDomain` is a page `class let`; Swift classes cannot hold class stored constants, so it is a
  read-only static computed property.
- `attributedTitle` and `attributedContentText` are `@NSCopying` on the pages; the declarations are
  computed, so the implementation must store a copy (U-X3 checks that).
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
- CloudKit shares (`registerCloudKitShare…`, `registerCKShare…`), group activities
  (`registerGroupActivity…`), `Transferable` (`loadTransferable(type:…)`, `register(_:)`), the
  preview image (`previewImageHandler`, `loadPreviewImage(options:…)`), the presentation size and
  style, `teamData`, the macOS frames `sourceFrame` and `containerFrame`, the options-dictionary and
  JavaScript key groups: other frameworks or user-interface concerns, not named by the goal.
- The `async` form of `loadItem` [LItem] and the `init(contentsOfURL:)` listed under
  "Initializers" of [IP]: not named by the goal; a later item may add them.
- `NSExtensionContext` and `NSExtensionRequestHandling`: they need a running extension.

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

None yet. Every item above stays open until a golden of this area records it.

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

The holdout coverage in `conformance/holdout/` samples registration order and file options,
type conformance, object identifiers and loads, data and file loads, protocol conversions,
suggested names, and extension-item attachment identity, copied strings and keyed properties.
Each behavior is also observed in the public set.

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
