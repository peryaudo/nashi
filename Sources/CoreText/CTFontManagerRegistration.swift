// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import NashiRuntime
internal import NashiFontBackend

// An imported C enumeration: every raw value makes a value (error_raw_value_init).
@frozen
public struct CTFontManagerError: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public static let fileNotFound = CTFontManagerError(rawValue: 101)!
    public static let insufficientPermissions = CTFontManagerError(rawValue: 102)!
    public static let unrecognizedFormat = CTFontManagerError(rawValue: 103)!
    public static let invalidFontData = CTFontManagerError(rawValue: 104)!
    public static let alreadyRegistered = CTFontManagerError(rawValue: 105)!
    public static let exceededResourceLimit = CTFontManagerError(rawValue: 106)!
    public static let assetNotFound = CTFontManagerError(rawValue: 107)!
    public static let notRegistered = CTFontManagerError(rawValue: 201)!
    public static let inUse = CTFontManagerError(rawValue: 202)!
    public static let systemRequired = CTFontManagerError(rawValue: 203)!
    public static let registrationFailed = CTFontManagerError(rawValue: 301)!
    public static let missingEntitlement = CTFontManagerError(rawValue: 302)!
    public static let insufficientInfo = CTFontManagerError(rawValue: 303)!
    public static let cancelledByUser = CTFontManagerError(rawValue: 304)!
    public static let duplicatedName = CTFontManagerError(rawValue: 305)!
    public static let invalidFilePath = CTFontManagerError(rawValue: 306)!
    public static let unsupportedScope = CTFontManagerError(rawValue: 307)!
    public let rawValue: CFIndex

    public init?(rawValue: CFIndex) {
        self.rawValue = rawValue
    }
}

public let kCTFontManagerErrorDomain: CFString = "com.apple.CoreText.CTFontManagerErrorDomain"

public let kCTFontManagerErrorFontURLsKey: CFString = "CTFontManagerErrorFontURLs"

public func CTFontManagerRegisterFontURLs(
    _ fontURLs: CFArray, _ scope: CTFontManagerScope, _ enabled: Bool,
    _ registrationHandler: ((CFArray, Bool) -> Bool)?
) {
    // `enabled` false leaves the fonts findable and listed (disabled_registration).
    perform(fontURLs, scope, registrationHandler, member: "CTFontManagerRegisterFontURLs(_:_:_:_:)", register)
}

public func CTFontManagerUnregisterFontURLs(
    _ fontURLs: CFArray, _ scope: CTFontManagerScope,
    _ registrationHandler: ((CFArray, Bool) -> Bool)?
) {
    perform(fontURLs, scope, registrationHandler, member: "CTFontManagerUnregisterFontURLs(_:_:_:)", unregister)
}

public func CTFontManagerCopyAvailablePostScriptNames() -> CFArray {
    fontRegistry.registeredFaces().map(\.postScript).sorted() as NSArray
}

public func CTFontManagerCopyAvailableFontFamilyNames() -> CFArray {
    Set(fontRegistry.registeredFaces().map(\.family)).sorted() as NSArray
}

// The handler is called once, on the calling thread, before the call returns, so its answer has
// nothing left to stop (register_handler_false_bad_first).
private func perform(
    _ fontURLs: CFArray, _ scope: CTFontManagerScope, _ handler: ((CFArray, Bool) -> Bool)?,
    member: String, _ operation: (URL) -> CTFontManagerError?
) {
    let urls = (fontURLs as [AnyObject]).map { element -> URL in
        guard let url = element as? URL else { nashiUnimplemented(member) }
        return url
    }
    let errors: [NSError]
    if urls.isEmpty {
        errors = [NSError(domain: NSPOSIXErrorDomain, code: Int(EINVAL), userInfo: nil)]
    } else if scope == .persistent {
        errors = urls.map { fontError(.missingEntitlement, $0) }
    } else if let refused = refusal(of: scope, member: member) {
        errors = urls.map { fontError(refused, $0) }
    } else {
        errors = urls.compactMap { url in operation(url).map { fontError($0, url) } }
    }
    _ = handler?(errors as NSArray, true)
}

// Scopes `none` and `process` are accepted, `persistent` and 3 refused (scope_none to
// scope_raw_three). No other raw value is observed.
func refusal(of scope: CTFontManagerScope, member: String) -> CTFontManagerError? {
    switch scope.rawValue {
    case 0, 1: nil
    case 2, 3: .unsupportedScope
    default: nashiUnimplemented(member)
    }
}

func register(_ url: URL) -> CTFontManagerError? {
    guard url.isFileURL else { return .fileNotFound }
    return fontRegistry.register(url.path).flatMap { CTFontManagerError(rawValue: $0.rawValue) }
}

func unregister(_ url: URL) -> CTFontManagerError? {
    url.isFileURL && fontRegistry.unregister(url.path) ? nil : .notRegistered
}

// The descriptions are Nashi's own words: the goldens record only the keys.
func fontError(_ code: CTFontManagerError, _ url: URL) -> NSError {
    let description = switch code {
    case .fileNotFound: "The font file was not found."
    case .insufficientPermissions: "The font file cannot be read."
    case .invalidFontData: "The file holds no usable font."
    case .alreadyRegistered: "The font file is already registered."
    case .notRegistered: "The font file is not registered."
    case .missingEntitlement: "Registering the font needs an entitlement."
    case .duplicatedName: "A font of the same name is already registered."
    default: "The registration scope is not supported."
    }
    var userInfo: [String: Any] = [kCTFontManagerErrorFontURLsKey as String: [url], NSLocalizedDescriptionKey: description]
    if code == .missingEntitlement {
        userInfo[NSLocalizedFailureReasonErrorKey] = "The app lacks the entitlement."
    }
    return NSError(domain: kCTFontManagerErrorDomain as String, code: code.rawValue, userInfo: userInfo)
}
