# Core Foundation types: one home, aliases or reference types

A trial for ADR-0266 and ADR-0282: how the Core Foundation type names get one
home, and whether they stay aliases of value types or become reference types.
Three designs were built in the item's worktree for
`x86_64-nashi-linux-gnu` and judged against the public goldens: the aliases, and
two forms of a module below `CoreGraphics` with reference types. Nothing under `Sources/` is changed by the
trial. Tree measured: main at 63ffef6e05, 2026-12-22.

## What the oracle records

All from public goldens.

| Probe | Recorded on the simulator |
|---|---|
| `CoreGraphics/CGImage/reflected_CFData`, `reflected_CFURL` | `__C.CFDataRef`, `__C.CFURLRef` |
| `CoreGraphics/CGColor/reflect_CFString` | `__C.CFStringRef` |
| `CoreGraphics/CGImage/provider_mutable_true`, `provider_mutable_false` | a provider made from an `NSMutableData` shows a byte the caller changed afterwards (99) |

So the simulator's types are imported reference types, and at least `CFData` is
the same object as the `NSData` it was made from, or shares its storage.

## The designs

**main** is the state measured for reference: aliases in
`Sources/CoreGraphics/CFTypes.swift`, `Sources/CoreText/CFTypes.swift` and
`Sources/ImageIO/ImageIO.swift`, no module `CoreFoundation`, `CFArray` declared
twice with different types, no `CFMutableData`.

**A, value-type aliases with one home.** `CFString = String`, `CFData = Data`,
`CFURL = URL`, `CFDictionary = [AnyHashable: Any]`, `CFArray = [AnyHashable]`,
`CFTypeRef = AnyObject`, `CFTypeID`, `CFIndex` and `CFRange` all declared in
`CoreGraphics`. A module `CoreFoundation` above `Foundation` exports
`CoreGraphics` and `Foundation` again, adds `CFMutableData = NSMutableData`
(`CoreGraphics` cannot name it) and four functions (`CFGetTypeID`,
`CFBooleanGetTypeID`, `CFDataGetLength`, `CFDataGetBytePtr`).

B and C share a module `CoreFoundation` below `CoreGraphics`, which exports it
again: a C header, a small Objective-C file whose functions answer by messaging
the object, and a Swift overlay. In both a `CF` reference and the Foundation
object made from it are one object. They differ in what the type is.

**B, imported Core Foundation types.** The header declares `CFStringRef`,
`CFDataRef`, `CFMutableDataRef`, `CFURLRef`, `CFArrayRef`, `CFDictionaryRef`
and `CFAttributedStringRef` as pointers to opaque structs marked `objc_bridge`
with the Foundation class, and the overlay declares `_CFObject: Hashable`. The
compiler imports each as a class of its own and bridges it with that class.
`NSData`, `NSMutableData`, `NSAttributedString` and `NSMutableAttributedString`,
which are Swift classes today, are declared in Objective-C headers and
implemented with `@objc @implementation`, coding included.

**C, root classes of Core Foundation that Foundation's classes subclass.** The
header declares Objective-C classes `CFStringRef`, `CFDataRef`, `CFURLRef`,
`CFArrayRef`, `CFDictionaryRef` and `CFAttributedStringRef` (Swift names without
`Ref`). `NSString`, `NSURL`, `NSArray` and `NSDictionary` name them as their
superclass in their headers; the Swift classes `NSData` and `NSAttributedString`
subclass them. `CFMutableData` is a Swift alias of `CFData`. Nothing is ported.
Classes written in Swift in `CoreFoundation` were not tried: the Objective-C
headers of `NSString` and the other three would have to name them as superclass.

## What the compiler does

Measured with single files against Nashi's compiler.

| Case | Result |
|---|---|
| `as` between an `objc_bridge` type and a class declared in an Objective-C header, both directions | accepted |
| the same through `String`, `URL`, `Array`, `Dictionary`, whose classes have such headers | accepted |
| the `objc_bridge` class is a Swift class (`NSData`, `NSAttributedString` today), or only forward-declared | rejected |
| class declared in a header, implemented with `@objc @implementation`, subclassed in Swift | works, including an override |
| the bridged type in a module that does not declare the class | works |
| a subclass of a Core Foundation class (C) to that class, from `String`, `Data`, `URL`, arrays, dictionaries too | `as` accepted |
| a Core Foundation class (C) back to `String`, `Data` or `URL` | `as` rejected, `as?` and `as!` accepted |
| `String(reflecting:)` of an `objc_bridge` type | `__C.TFDataRef` for a trial `TFDataRef`, the recorded form |
| `Equatable` and `Hashable` of an `objc_bridge` type | given by a `_CFObject` protocol of the module named `CoreFoundation` |
| `Sendable` of an `objc_bridge` type | given by `swift_attr("@Sendable")` on the typedef |

No compiler change is needed for any design.

**Coding under B.** `init?(coder:)` of a header-declared class must be in its
header, which has to name `NSCoder`, a Swift class of `FoundationEssentials`.
The tree already does this for `NSIndexPath`: `Foundation/NSCoder.h` declares
`NSCoder` with `swift_bridge`, and a protocol in the class's header makes the
initializer required. `NSData` and `NSAttributedString` take the same form.

## Results on the probes that name a Core Foundation type

2,388 public probes hold one of the names `CFString`, `CFData`, `CFMutableData`,
`CFURL`, `CFDictionary`, `CFArray`, `CFAttributedString`, `CFTypeRef`,
`CFTypeID`, `CFIndex`, `CFRange`, `CFError`, `CFRunLoop`, `CFRunLoopMode` or
`CFStringBuiltInEncodings`. All were built for the target, whether or not their
area is in `conformance/TARGET_AREAS.txt`. "c" is compiled, "p" is passed.

| Module | probes | main c / p | A c / p | B c / p | C c / p |
|---|---:|---:|---:|---:|---:|
| Combine | 3 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| CoreGraphics | 759 | 466 / 336 | 468 / 338 | 468 / 343 | 217 / 121 |
| CoreText | 98 | 98 / 98 | 98 / 97 | 98 / 98 | 39 / 39 |
| Foundation | 1 | 1 / 1 | 1 / 1 | 1 / 1 | 1 / 1 |
| ImageIO | 1061 | 350 / 258 | 636 / 267 | 639 / 270 | 359 / 175 |
| QuartzCore | 125 | 125 / 123 | 125 / 123 | 125 / 123 | 125 / 123 |
| SwiftUI | 105 | 105 / 88 | 105 / 88 | 105 / 88 | 104 / 87 |
| UIKit | 236 | 219 / 130 | 219 / 130 | 219 / 130 | 173 / 96 |
| **All** | 2388 | **1364 / 1034** | **1652 / 1044** | **1655 / 1053** | **1018 / 642** |

Of these probes B passes every one that A passes, and nine more. C loses most of
its probes at compile time, to `as Data`, `as String` and `as String?`. Most of
what does not compile under A and B lacks an API of its area
(`CGImageDestination`, masks, gradients), not a type. Most of what compiles and
does not pass under A and B ends in `nashiUnimplemented`.

### Reflected class names and the mutable provider

| Probe | main | A | B | C |
|---|---|---|---|---|
| `reflected_CFData`, `reflected_CFURL`, `reflect_CFString` | fail (`Foundation.Data`, `Foundation.URL`, `Swift.String`) | fail, same | pass | fail (`CFDataRef`, `CFURLRef`, `CFStringRef`, no `__C.`) |
| `provider_mutable_true`, `provider_mutable_false` | fail (the copy keeps 1) | fail, same | pass | do not compile (`$0 as Data`) |

No design changes the names of Core Graphics and ImageIO classes (`CGColor`,
`CGColorSpace`, `CGImage`, `CGDataProvider`, `CGImageSource`): their probes
still fail, since those are Swift classes of Nashi. A type declared in a header,
as in B, is what their recorded `__C.…Ref` names point to; it was not tried.

## What it costs in the modules above

### Regressions

All 49,223 public probes of the areas in `conformance/TARGET_AREAS.txt`, run on
the target.

| Tree | pass | lost against main | gained |
|---|---:|---:|---:|
| main | 47,487 | | |
| A | 47,496 | 1 | 10 |
| B | 47,502 | 1 | 16 |
| C | 46,653 | 835 | 1 |

A loses `CoreText/LineMeasure/object_equality`: two equal `[AnyHashable]` arrays
of lines hash differently, where `NSArray` did not.

B's one loss was in `Foundation/ValueClasses`: `NSMutableData` did not inherit
the initializer of `NSData` that takes a deallocator while it sat in an
extension. It was then declared in the header, and the 1,351 probes of
`Foundation/Data` and `Foundation/ValueClasses` were run again with none lost.
The full set was not run again after that change.

C loses 756 probes to a rejected `as` from a Core Foundation type, and 79 to the
added superclass: keyed archives and property lists list the classes of an
object, and now list `CFURLRef`, `CFDictionaryRef` and the others.

### Changed lines

Added / removed.

| Part | A | B | C |
|---|---:|---:|---:|
| `CoreGraphics` | 22 / 0 | 77 / 65 | 77 / 65 |
| `CoreText` | 1 / 22 | 12 / 36 | 12 / 36 |
| `ImageIO` | 0 / 4 | 125 / 126 | 125 / 126 |
| `UIKit` | none | 5 / 3 | 5 / 3 |
| `Foundation`, existing files | none | 252 / 215 | 13 / 9 |
| build (`build-frameworks`) | 2 / 0 | 11 / 2 | 11 / 2 |
| new files | 26 lines | 138 lines | 117 lines |

In B and C:

- `CoreGraphics` is below `Foundation`, so it converts at its boundary with
  Core Foundation functions, and makes `NSData` and `NSString` objects by
  looking the class up at run time. A provider reads its `CFData` again at
  each read, which copies.
- `ImageIO`, `CoreText` and `UIKit` import `Foundation` and convert at their
  boundaries, with `as` in B and `as!` in C.
- A string literal or a `String` is no longer a `CFString` without `as`.
- `Foundation/Bridge/StandardLibrary.m` already defines `CFGetTypeID`; the
  new module defines it too. A product keeps one.

In B only:

- The members of `NSData` and `NSAttributedString` that have no selector (those
  taking a block or a `URL`) moved to
  extensions and can no longer be overridden.

In C only:

- Source that Apple's compiler takes, `cfData as Data`, does not compile.
- Every Foundation string, data, URL, array, dictionary and attributed string
  has a superclass that it has not on the simulator.
- The classes are not `Sendable`: the annotation makes every Swift subclass
  restate the conformance.

In A, `CFDataGetBytePtr` of a `Data` has no pointer that stays valid; the trial
kept a copy of every value it was asked about, which no product can do.

## Not built, not measured

- `CFNumber`, `CFBoolean`, `CFSet`, the other container functions, `CFSTR`-like
  constants, memory management (`Unmanaged` beyond what `CoreText` has).
- Core Graphics, Core Text and ImageIO types as imported types.
- aarch64.

## Recommendation

1. **Take B: a module `CoreFoundation` below `CoreGraphics` with imported
   reference types.** It alone gives the recorded names and the recorded mutable
   provider, keeps `as` in both directions, passes the most probes of both sets,
   and needs no compiler change.
2. **Do not take C**, although it ports nothing: it rejects source that compiles
   on Apple's platforms and changes the class chain that archives record.
3. `CoreGraphics/CFDataBridge` can be B's `NSData` part with the module. A
   product still has to finish what the trial simplified: one definition of
   each function, the module's inventory, and tests of the ported classes
   beyond their probes.
4. If the planner wants `import CoreFoundation` before that, A's module is a
   small step that B later replaces; with it `CFArray` is `[AnyHashable]`
   (`[Any]` loses eight conformance probes).
