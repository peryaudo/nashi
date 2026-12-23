// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import NashiRuntime
internal import NashiFontBackend

@frozen
public struct CTFontManagerScope: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public static let none = CTFontManagerScope(rawValue: 0)!
    public static let process = CTFontManagerScope(rawValue: 1)!
    public static let persistent = CTFontManagerScope(rawValue: 2)!
    public static var user: CTFontManagerScope { .persistent }
    public let rawValue: UInt32

    public init?(rawValue: UInt32) {
        self.rawValue = rawValue
    }
}

public func CTFontManagerRegisterFontsForURL(
    _ fontURL: CFURL, _ scope: CTFontManagerScope,
    _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?
) -> Bool {
    guard scope == .process else { nashiUnimplemented("CTFontManagerRegisterFontsForURL(_:_:_:)") }
    guard fontURL.isFileURL else {
        nashiUnimplemented("CTFontManagerRegisterFontsForURL(_:_:_:)")
    }
    guard let failure = FontRegistry.shared.register(fontURL.path) else { return true }
    if let error {
        let value = NSError(domain: "com.apple.CoreText.CTFontManagerErrorDomain", code: failure.rawValue, userInfo: nil)
        error.pointee = Unmanaged.passRetained(unsafeBitCast(value, to: CFError.self))
    }
    return false
}

public func CTFontManagerUnregisterFontsForURL(
    _ fontURL: CFURL, _ scope: CTFontManagerScope,
    _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?
) -> Bool {
    // The error of a URL that nothing was registered from is not observed.
    guard scope == .process, fontURL.isFileURL, FontRegistry.shared.unregister(fontURL.path) else {
        nashiUnimplemented("CTFontManagerUnregisterFontsForURL(_:_:_:)")
    }
    return true
}
