// SPDX-License-Identifier: Apache-2.0

// Registration of font files (docs/spec/CoreText/LineMeasure.md).
import CoreGraphics
import Foundation
internal import NashiRuntime

public enum CTFontManagerScope: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    case none
    case process
    case persistent

    public static var user: CTFontManagerScope {
        nashiUnimplemented("CTFontManagerScope.user")
    }

    public init?(rawValue: UInt32) {
        nashiUnimplemented("CTFontManagerScope.init(rawValue:)")
    }

    public var rawValue: UInt32 {
        nashiUnimplemented("CTFontManagerScope.rawValue")
    }
}

public func CTFontManagerRegisterFontsForURL(
    _ fontURL: CFURL,
    _ scope: CTFontManagerScope,
    _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?
) -> Bool {
    nashiUnimplemented("CTFontManagerRegisterFontsForURL(_:_:_:)")
}
