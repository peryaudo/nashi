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
    perform(fontURLs, scope, registrationHandler, .registration,
            member: "CTFontManagerRegisterFontURLs(_:_:_:_:)", register)
}

public func CTFontManagerUnregisterFontURLs(
    _ fontURLs: CFArray, _ scope: CTFontManagerScope,
    _ registrationHandler: ((CFArray, Bool) -> Bool)?
) {
    perform(fontURLs, scope, registrationHandler, .unregistration,
            member: "CTFontManagerUnregisterFontURLs(_:_:_:)", unregister)
}

public func CTFontManagerCopyAvailablePostScriptNames() -> CFArray {
    fontRegistry.registeredFaces().map(\.postScript).sorted() as NSArray
}

public func CTFontManagerCopyAvailableFontFamilyNames() -> CFArray {
    Set(fontRegistry.registeredFaces().map(\.family)).sorted() as NSArray
}

enum FontManagerAction: String {
    case registration, unregistration
}

// The handler is called once, on the calling thread, before the call returns, so its answer has
// nothing left to stop (register_handler_false_bad_first).
private func perform(
    _ fontURLs: CFArray, _ scope: CTFontManagerScope, _ handler: ((CFArray, Bool) -> Bool)?,
    _ action: FontManagerAction, member: String, _ operation: (URL) -> CTFontManagerError?
) {
    let urls = (fontURLs as [AnyObject]).map { element -> URL in
        guard let url = element as? URL else { nashiUnimplemented(member) }
        return url
    }
    let errors: [NSError]
    if urls.isEmpty {
        // Only the persistent scope takes no files without an error (register_array_empty).
        errors = scope == .persistent ? [] : [NSError(domain: NSPOSIXErrorDomain, code: Int(EINVAL), userInfo: nil)]
    } else if scope == .persistent {
        // One error holds every file (scope_persistent).
        errors = [fontError(.missingEntitlement, urls, action)]
    } else if let refused = refusal(of: scope) {
        errors = urls.map { fontError(refused, [$0], action) }
    } else {
        errors = urls.compactMap { url in operation(url).map { fontError($0, [url], action) } }
    }
    _ = handler?(errors as NSArray, true)
}

// `none` and `process` are one accepted scope (cross_scope_*); every other value sampled is
// refused (scope_persistent, scope_raw_three).
func refusal(of scope: CTFontManagerScope) -> CTFontManagerError? {
    scope == .none || scope == .process ? nil : .unsupportedScope
}

func register(_ url: URL) -> CTFontManagerError? {
    guard url.isFileURL else { return .fileNotFound }
    return fontRegistry.register(url.path).flatMap { CTFontManagerError(rawValue: $0.rawValue) }
}

func unregister(_ url: URL) -> CTFontManagerError? {
    url.isFileURL && fontRegistry.unregister(url.path) ? nil : .notRegistered
}

func fontError(_ code: CTFontManagerError, _ urls: [URL], _ action: FontManagerAction) -> NSError {
    let unsuccessful = "Font \(action.rawValue) was unsuccessful."
    var userInfo: [String: Any] = [kCTFontManagerErrorFontURLsKey as String: urls,
                                   NSLocalizedDescriptionKey: unsuccessful]
    if code == .missingEntitlement {
        let subject = urls.count == 1 ? "The file" : "\(urls.count) files"
        userInfo[NSLocalizedDescriptionKey] =
            "\(subject) could not be processed because the provider does not have a necessary entitlement."
        userInfo[NSLocalizedFailureReasonErrorKey] = unsuccessful
    }
    return NSError(domain: kCTFontManagerErrorDomain as String, code: code.rawValue, userInfo: userInfo)
}
