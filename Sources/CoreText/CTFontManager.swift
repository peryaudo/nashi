// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import NashiRuntime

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

// Domain and codes observed by registration_error_details (spec memo U4).
internal enum FontRegistrationFailure: Int {
    case fileNotFound = 101
    case invalidFontData = 104
    case alreadyRegistered = 105
}

internal final class FontRegistry: @unchecked Sendable {
    static let shared = FontRegistry()
    private let lock = NSLock()
    private var faces: [String: FontFace] = [:]

    func register(_ path: String) -> FontRegistrationFailure? {
        guard let face = FontFace(path: path) else {
            return FileManager.default.fileExists(atPath: path) ? .invalidFontData : .fileNotFound
        }
        lock.lock()
        defer { lock.unlock() }
        guard faces[face.postScript.lowercased()] == nil else { return .alreadyRegistered }
        faces[face.postScript.lowercased()] = face
        return nil
    }

    func match(_ name: String) -> FontFace {
        lock.lock()
        defer { lock.unlock() }
        let key = name.lowercased()
        if let exact = faces[key] { return exact }
        if let full = faces.values.first(where: { $0.fullName.lowercased() == key }) { return full }
        let family = faces.values.filter { $0.family.lowercased() == key }
        if let regular = family.first(where: { $0.subfamily.lowercased() == "regular" }) { return regular }
        if let first = family.sorted(by: { $0.postScript < $1.postScript }).first { return first }
        // Use the installed Linux sans-serif fallback for unavailable names.
        if let fallback = FontFace(path: "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf") { return fallback }
        nashiUnimplemented("CTFontCreateWithName(_:_:_:)")
    }
}

public func CTFontManagerRegisterFontsForURL(
    _ fontURL: CFURL, _ scope: CTFontManagerScope,
    _ error: UnsafeMutablePointer<Unmanaged<CFError>?>?
) -> Bool {
    guard scope == .process else { nashiUnimplemented("CTFontManagerRegisterFontsForURL(_:_:_:)") }
    guard let path = fontURL.path, fontURL.isFileURL else {
        nashiUnimplemented("CTFontManagerRegisterFontsForURL(_:_:_:)")
    }
    guard let failure = FontRegistry.shared.register(path) else { return true }
    if let error {
        let value = NSError(domain: "com.apple.CoreText.CTFontManagerErrorDomain", code: failure.rawValue, userInfo: nil)
        error.pointee = Unmanaged.passRetained(unsafeBitCast(value, to: CFError.self))
    }
    return false
}
