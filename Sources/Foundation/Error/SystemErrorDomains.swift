// SPDX-License-Identifier: Apache-2.0
// What the four domains of the system (https://developer.apple.com/documentation/foundation/nserrordomain)
// answer for an error that holds no value of its own: the name the default description gives
// the domain, and the texts of the codes the oracle recorded
// (docs/spec/Foundation/NSError.md, "Observed", P11). A code the oracle did not record has no
// text here and gets the default description ("Not probed", N16).

import Glibc

internal enum SystemErrorDomains {
    /// The name the default description writes for a domain: a short one for the four of the
    /// system, the domain itself for any other.
    static func localizedName(of domain: String) -> String {
        switch domain {
        case NSCocoaErrorDomain: return "Cocoa"
        case NSPOSIXErrorDomain: return "POSIX"
        case NSOSStatusErrorDomain: return "OSStatus"
        case NSMachErrorDomain: return "Mach"
        default: return domain
        }
    }

    /// What the domain knows for a key of an error with this code, or nil.
    static func value(for key: String, domain: String, code: Int) -> Any? {
        switch domain {
        case NSCocoaErrorDomain: return cocoaValue(for: key, code: code)
        case NSPOSIXErrorDomain: return posixValue(for: key, code: code)
        case NSMachErrorDomain: return key == errorDescriptionKey ? machTexts[code] : nil
        default: return nil
        }
    }

    // MARK: Cocoa

    private struct CocoaTexts {
        var description: String?
        var failureReason: String?
        var recoverySuggestion: String?
    }

    private static let permissionsSuggestion = "To view or change permissions, select the item in the Finder and choose File > Get Info."

    private static let cocoaTexts: [Int: CocoaTexts] = [
        4: CocoaTexts(description: "The file doesn\u{2019}t exist.", failureReason: "The file doesn\u{2019}t exist."),
        260: CocoaTexts(description: "The file couldn\u{2019}t be opened because it doesn\u{2019}t exist.", failureReason: "The file doesn\u{2019}t exist."),
        257: CocoaTexts(recoverySuggestion: permissionsSuggestion),
        513: CocoaTexts(recoverySuggestion: permissionsSuggestion),
        642: CocoaTexts(recoverySuggestion: "Try saving the file to another volume."),
    ]

    private static func cocoaValue(for key: String, code: Int) -> Any? {
        guard let texts = cocoaTexts[code] else {
            return nil
        }
        switch key {
        case NSLocalizedDescriptionKey: return texts.description
        case NSLocalizedFailureReasonErrorKey: return texts.failureReason
        case NSLocalizedRecoverySuggestionErrorKey: return texts.recoverySuggestion
        default: return nil
        }
    }

    // MARK: POSIX

    /// The text of the C library for an error number it knows.
    private static func posixText(_ code: Int) -> String? {
        guard let number = Int32(exactly: code), number > 0, let text = strerror(number) else {
            return nil
        }
        let message = String(cString: text)
        return message.hasPrefix("Unknown error") ? nil : message
    }

    /// A known error number has its text as the failure reason; every code has a description
    /// that is not localized.
    private static func posixValue(for key: String, code: Int) -> Any? {
        switch key {
        case NSLocalizedFailureReasonErrorKey: return posixText(code)
        case errorDescriptionKey: return posixText(code) ?? "Unknown error: \(code)"
        default: return nil
        }
    }

    // MARK: Mach

    private static let machTexts: [Int: String] = [
        5: "(os/kern) failure",
    ]
}
