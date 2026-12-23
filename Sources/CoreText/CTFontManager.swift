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
    let failure = refusal(of: scope, member: "CTFontManagerRegisterFontsForURL(_:_:_:)") ?? register(fontURL)
    return answer(failure, fontURL, error)
}

public func CTFontManagerUnregisterFontsForURL(
    _ fontURL: CFURL, _ scope: CTFontManagerScope,
    _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?
) -> Bool {
    let failure = refusal(of: scope, member: "CTFontManagerUnregisterFontsForURL(_:_:_:)") ?? unregister(fontURL)
    return answer(failure, fontURL, error)
}

private func answer(
    _ failure: CTFontManagerError?, _ url: URL, _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?
) -> Bool {
    guard let failure else { return true }
    // The pointer is left alone on success (error_pointer_prefilled_on_success).
    error?.pointee = Unmanaged.passRetained(unsafeBitCast(fontError(failure, url), to: CFError.self))
    return false
}
