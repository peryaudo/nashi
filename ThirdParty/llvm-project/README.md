# LLDB of the LLVM project in Nashi

Code adapted from LLDB, the debugger of the LLVM project, as Apple's fork
https://github.com/swiftlang/llvm-project has it at the tag `VERSION` names. Nothing here is a copy of
an upstream file: the source is written in Swift from the functions it names, says what Nashi changed,
and is under the license of the project. `LICENSE` is the file `lldb/LICENSE.TXT` of that tag,
unchanged: the Apache License, Version 2.0, with the LLVM Exceptions, and the legacy license of LLDB
below it. `THIRD_PARTY_NOTICES.md` records the file and its upstream files under the row llvm-project
(LLDB).

`Sources/ObjCRuntime/build-frameworks` compiles `Sources/<Module>/` into the module of that name,
together with Nashi's own sources of it.

## What was taken

It is in `Sources/Foundation/`, from `lldb/source/Plugins/Language/ObjC/` of upstream:

- `TaggedPointerBounds.swift`, from `NSString.cpp` (`NSTaggedString_SummaryProvider`): the lengths of
  the strings iOS holds in a tagged pointer and the alphabet of 64 characters; and from `Cocoa.cpp`
  (`NSNumberSummaryProvider`): the types of the integers it holds there, and the four bits that hold
  the type; and from the same file (`decodeTaggedTimeInterval`, `decodeExponent`): the dates it holds
  there.

## What is Nashi's own

In `Sources/Foundation/Notification/ObjectIdentity.swift`, the value `PointerHeldValue` of an object
iOS holds in the pointer, the 60 bits of a payload, and when two objects are one for a notification
center, for the equality of notifications and for the references of a binary property list.
