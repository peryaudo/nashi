# Core Foundation types: one home, aliases or reference types

A trial for ADR-0266 and ADR-0282: how the Core Foundation type names get one
home, and whether they stay aliases of value types or become reference types.
Two designs were built in the item's worktree for `x86_64-nashi-linux-gnu` and
judged against the public goldens. Nothing under `Sources/` is changed by the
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

**B, reference types below `CoreGraphics`.** A module `CoreFoundation` with a C
header declaring `CFStringRef`, `CFDataRef`, `CFMutableDataRef`, `CFURLRef`,
`CFArrayRef` and `CFDictionaryRef` as pointers to opaque structs marked
`objc_bridge` with the Foundation class, a small Objective-C file with the
functions, which answer by messaging the object, and a Swift overlay that
declares `_CFObject: Hashable`. `CoreGraphics` exports it again. `NSData` and
`NSMutableData` are declared in an Objective-C header and implemented with
`@objc @implementation` in Swift.

## What the compiler does with a bridged C type

Measured with single files against Nashi's compiler.

| Case | Result |
|---|---|
| `as` between a bridged type and a class declared in an Objective-C header, both directions | accepted |
| the same through `String`, `URL`, `Array`, `Dictionary`, whose classes have such headers | accepted |
| the bridged class is a Swift class (`NSData`, `NSMutableData`, `NSAttributedString` today), or only forward-declared | rejected |
| the bridged class is an Objective-C superclass of the Swift class | only toward the Core Foundation type |
| class declared in a header, implemented with `@objc @implementation`, subclassed in Swift | works, including an override |
| the bridged type in a module that does not declare the class | works |
| `String(reflecting:)` of the type | `__C.TFDataRef` for a trial `TFDataRef`, the recorded form |
| `Equatable` and `Hashable` | given by a `_CFObject` protocol of the module named `CoreFoundation` |
| `Sendable` | given by `swift_attr("@Sendable")` on the typedef |

No compiler change is needed for a class that a header declares. It is needed,
or a port is, for the classes Nashi writes in Swift.

**The coding obstacle.** `NSData` conforms to `NSSecureCoding`, whose
`init?(coder:)` must be a `required` initializer of the class itself. Under
`@objc @implementation` that initializer must be in the header, and the header
cannot name `NSCoder`, a Swift class of `FoundationEssentials`: `@class NSCoder`
did not resolve to it, with or without an `external_source_symbol` attribute.
B was therefore built **without `NSCoding` on `NSData` and `NSMutableData`**.

## Results on the probes that name a Core Foundation type

2,388 public probes hold one of the names `CFString`, `CFData`, `CFMutableData`,
`CFURL`, `CFDictionary`, `CFArray`, `CFAttributedString`, `CFTypeRef`,
`CFTypeID`, `CFIndex`, `CFRange`, `CFError`, `CFRunLoop`, `CFRunLoopMode` or
`CFStringBuiltInEncodings`. All were built for the target, whether or not their
area is in `conformance/TARGET_AREAS.txt`. "c" is compiled, "p" is passed.

| Module | probes | main c / p | A c / p | B c / p |
|---|---:|---:|---:|---:|
| Combine | 3 | 0 / 0 | 0 / 0 | 0 / 0 |
| CoreGraphics | 759 | 466 / 336 | 468 / 338 | 468 / 343 |
| CoreText | 98 | 98 / 98 | 98 / 97 | 98 / 98 |
| Foundation | 1 | 1 / 1 | 1 / 1 | 1 / 1 |
| ImageIO | 1061 | 350 / 258 | 636 / 267 | 639 / 270 |
| QuartzCore | 125 | 125 / 123 | 125 / 123 | 125 / 123 |
| SwiftUI | 105 | 105 / 88 | 105 / 88 | 105 / 88 |
| UIKit | 236 | 219 / 130 | 219 / 130 | 219 / 130 |
| **All** | 2388 | **1364 / 1034** | **1652 / 1044** | **1655 / 1053** |

Of these probes B passes every one that A passes, and nine more. Most of what does not
compile in any design lacks an API of its area (`CGImageDestination`, masks,
gradients), not a type. Most of what compiles and does not pass ends in
`nashiUnimplemented`.

### Reflected class names and the mutable provider

| Probe | main | A | B |
|---|---|---|---|
| `reflected_CFData`, `reflected_CFURL`, `reflect_CFString` | fail (`Foundation.Data`, `Foundation.URL`, `Swift.String`) | fail, same | pass |
| `provider_mutable_true`, `provider_mutable_false` | fail (the copy keeps 1) | fail | pass |

No design changes the names of Core Graphics and ImageIO classes (`CGColor`,
`CGColorSpace`, `CGImage`, `CGDataProvider`, `CGImageSource`): their probes
still fail, since those are Swift classes of Nashi. The same technique, a type
declared in a header, is what their recorded `__C.…Ref` names point to; it was
not tried.

## What it costs in the modules above

### Regressions

All 49,223 public probes of the areas in `conformance/TARGET_AREAS.txt`, run on
the target.

| Tree | pass | lost against main | gained |
|---|---:|---:|---:|
| main | 47,487 | | |
| A | 47,496 | 1 | 10 |
| B as built | 47,336 | 167 | 16 |

A loses `CoreText/LineMeasure/object_equality`: two equal `[AnyHashable]` arrays
of lines hash differently, where `NSArray` did not.

B's 167 are all in `Foundation`, in `ValueClasses` (25), `PropertyList` (20),
`NSCoding` (18), `NSAttributedString` (17), `IndexPath` (14), `URLRequest` (11),
the formatters, calendar and time zone areas and `NSItemProvider` among others.
The causes read in the diagnostics come from the trial's simplification of
`NSData`: no coding (archives and `copy`/`encode` members missing, some probes
end in signal 4), initializers that moved to extensions are no longer
inherited, and one stubbed `NSItemProvider` path. A finished B has to remove
all of them.

### Changed lines

| Part | A (added / removed) | B (added / removed) |
|---|---:|---:|
| `CoreGraphics` | 22 / 0 | 77 / 65 |
| `CoreText` | 1 / 22 | 10 / 29 |
| `ImageIO` | 0 / 4 | 125 / 126 |
| `UIKit` | none | 5 / 3 |
| `Foundation` | none | 172 / 289 |
| build (`build-frameworks`) | 2 / 0 | 11 / 2 |
| new files | about 30 lines | about 130 lines |

In B:

- `CoreGraphics` is below `Foundation`, so it converts at its boundary with
  Core Foundation functions, and makes `NSData` and `NSString` objects by
  looking the class up at run time. A provider reads its `CFData` again at
  each read, which copies.
- `ImageIO`, `CoreText` and `UIKit` import `Foundation` and convert with `as`
  at their boundaries.
- Client code changes as on Apple's platforms: a string literal or a `String`
  is no longer a `CFString` without `as`.
- `NSData`'s members that have no header declaration moved to extensions and
  can no longer be overridden. Declaring them all in the header is the rest of
  the port.
- `NSAttributedString` was **not** ported. `CFAttributedString` stayed an alias
  of the class in `CoreText`. The same port applies (279 and 131 lines in two
  files, coding and subclass overrides included) and was not measured.

In A, `CFDataGetBytePtr` of a `Data` has no pointer that stays valid; the trial
kept a copy of every value it was asked about, which no product can do.

## Not built, not measured

- A compiler change by which the importer finds a Swift `@objc` class for an
  `objc_bridge` name. It would need no port of `NSData` or
  `NSAttributedString`, so no coding obstacle. Whether it works and what a
  toolchain job costs for it are unverified.
- Declaring `NSCoder` and `NSCoding` in Objective-C headers, the other way past
  the coding obstacle.
- `CFNumber`, `CFBoolean`, the other container functions, `CFSTR`-like
  constants, memory management (`Unmanaged` beyond what `CoreText` has).
- aarch64.

## Recommendation

1. **The home is a module `CoreFoundation` below `CoreGraphics` with imported
   reference types** (B's shape). Only it gives the recorded names and the
   recorded mutable provider, and it passes no less than the aliases on the
   probes that name the types. Aliases cannot be made to give either.
2. **Do not land B with the port.** First establish the compiler change: a
   header of `CoreFoundation` then bridges to Nashi's Swift classes as they
   are. If it cannot be done, the port needs `NSCoder` and `NSCoding` in
   headers first, and then `NSData`, `NSMutableData`, `NSAttributedString` and
   `NSMutableAttributedString` whole, with no probe lost.
   `CoreGraphics/CFDataBridge` depends on this step.
3. **Until then keep aliases, with one home** (A): move `CFArray`, `CFTypeID`,
   `CFIndex` and `CFRange` into `CoreGraphics` and add the module of ADR-0282.
   Those declarations are what B later replaces; the module's users do not
   change. Choose `CFArray = [AnyHashable]`; `[Any]` loses eight conformance
   probes.
