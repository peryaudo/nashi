// SPDX-License-Identifier: Apache-2.0

// CoreFoundation is built by Sources/ObjCRuntime/build-frameworks. It shows the Core Foundation
// type names that CoreGraphics declares, and declares functions over them.
@_exported import typealias CoreGraphics.CFData
@_exported import typealias CoreGraphics.CFDictionary
@_exported import typealias CoreGraphics.CFIndex
@_exported import typealias CoreGraphics.CFString
@_exported import typealias CoreGraphics.CFTypeID
@_exported import typealias CoreGraphics.CFTypeRef
@_exported import typealias CoreGraphics.CFURL
internal import NashiRuntime

public func CFGetTypeID(_ cf: CFTypeRef!) -> CFTypeID {
    nashiUnimplemented("CFGetTypeID")
}

public func CFBooleanGetTypeID() -> CFTypeID {
    nashiUnimplemented("CFBooleanGetTypeID")
}

public func CFDataGetTypeID() -> CFTypeID {
    nashiUnimplemented("CFDataGetTypeID")
}

public func CFDataGetLength(_ theData: CFData!) -> CFIndex {
    nashiUnimplemented("CFDataGetLength")
}

public func CFDataGetBytePtr(_ theData: CFData!) -> UnsafePointer<UInt8>! {
    nashiUnimplemented("CFDataGetBytePtr")
}
