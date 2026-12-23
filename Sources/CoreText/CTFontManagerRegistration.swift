// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import NashiRuntime

@frozen
public enum CTFontManagerError: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    case fileNotFound
    case insufficientPermissions
    case unrecognizedFormat
    case invalidFontData
    case alreadyRegistered
    case exceededResourceLimit
    case assetNotFound
    case notRegistered
    case inUse
    case systemRequired
    case registrationFailed
    case missingEntitlement
    case insufficientInfo
    case cancelledByUser
    case duplicatedName
    case invalidFilePath
    case unsupportedScope

    public init?(rawValue: CFIndex) {
        nashiUnimplemented("CTFontManagerError.init(rawValue:)")
    }

    public var rawValue: CFIndex { nashiUnimplemented("CTFontManagerError.rawValue") }
}

public var kCTFontManagerErrorDomain: CFString { nashiUnimplemented("kCTFontManagerErrorDomain") }

public var kCTFontManagerErrorFontURLsKey: CFString { nashiUnimplemented("kCTFontManagerErrorFontURLsKey") }

public func CTFontManagerRegisterFontURLs(
    _ fontURLs: CFArray, _ scope: CTFontManagerScope, _ enabled: Bool,
    _ registrationHandler: ((CFArray, Bool) -> Bool)?
) {
    nashiUnimplemented("CTFontManagerRegisterFontURLs(_:_:_:_:)")
}

public func CTFontManagerUnregisterFontURLs(
    _ fontURLs: CFArray, _ scope: CTFontManagerScope,
    _ registrationHandler: ((CFArray, Bool) -> Bool)?
) {
    nashiUnimplemented("CTFontManagerUnregisterFontURLs(_:_:_:)")
}

public func CTFontManagerCopyAvailablePostScriptNames() -> CFArray {
    nashiUnimplemented("CTFontManagerCopyAvailablePostScriptNames()")
}

public func CTFontManagerCopyAvailableFontFamilyNames() -> CFArray {
    nashiUnimplemented("CTFontManagerCopyAvailableFontFamilyNames()")
}
