# swift-corelibs-foundation in Nashi

Code adapted from Apple's swift-corelibs-foundation at the tag `VERSION` names. Nothing here is a
copy of an upstream file: each source is written in Swift or Objective-C from the C functions it
names, says what Nashi changed, and is under the license of the project. `LICENSE` is the file of
the tag, unchanged: the Apache License, Version 2.0, with the Runtime Library Exception.
`THIRD_PARTY_NOTICES.md` records each file and its upstream files.

`Sources/ObjCRuntime/build-frameworks` compiles `Sources/<Module>/` into the module of that name,
together with Nashi's own sources of it.

## What was taken

The string functions of CoreFoundation behind `NSString`. In `Sources/Foundation/`, from
`Sources/CoreFoundation/`:

- `CFStringComparison.swift`, from `CFString.c` (`CFStringCompareWithOptionsAndLocale`,
  `CFStringFindWithOptionsAndLocale`, `__CFStringFoldCharacterClusterAtIndex`) and
  `CFUnicodeDecomposition.c` (`CFUniCharPrioritySort`): comparing and searching with options, the
  folding of a cluster of characters and the order of its marks;
- `CFStringClusters.swift`, from `CFString.c` (`CFStringGetRangeOfCharacterClusterAtIndex`,
  `_CFStringInlineBufferGetComposedRange`): the range of a composed character sequence;
- `CFStringCase.swift`, from `CFString.c` (`CFStringCapitalize`) and `CFUniChar.c`
  (`CFUniCharGetConditionalCaseMappingFlags`): where a word begins when capitalizing, and the
  condition of the final sigma;
- `CFStringHash.m`, from `CFString.c` (`__CFStrHashCharacters`, `__CFStrHashEightBit`,
  `CFStringHashNSString`): the hash of a string.

## What is Nashi's own

In `Sources/Foundation/String/`, what the Swift files here use: `StringComparison.swift` (the code
units of a text, the properties of characters, the options), `StringClusters.swift` (the categories
of characters, the sequences of pictographs), `StringCase.swift` (the mappings of characters),
`StringCaseTables.swift` (the sets of characters the oracle recorded), `StringUnicodeData.swift` and
`StringWidth.swift`. `Sources/Foundation/Bridge/Collections.h` declares the functions of
`CFStringHash.m`, which `NSString.m` and `StandardLibrary.m` beside it call.
