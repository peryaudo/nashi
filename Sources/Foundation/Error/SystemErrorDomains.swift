// SPDX-License-Identifier: Apache-2.0
// What the four domains of the system (https://developer.apple.com/documentation/foundation/nserrordomain)
// answer for an error that holds no value of its own: the name the default description gives
// the domain, and the texts of its codes. Nashi holds a text only where the oracle recorded it
// (docs/spec/Foundation/NSError.md, "Observed", P11); a code of a domain whose text it does not
// hold is unimplemented and traps ("Not probed", N16).
//
// Which numbers are codes at all is taken from Apple's published sources:
// - Cocoa: the codes that swift-foundation gives a constant
//   (ThirdParty/swift-foundation/Sources/FoundationEssentials/Error/ErrorCodes.swift).
// - POSIX: every number from 1 to ELAST of apple-oss-distributions/xnu, bsd/sys/errno.h.

internal import NashiRuntime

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
        case NSMachErrorDomain: return key == errorDescriptionKey ? machText(code) : nil
        default: return nil
        }
    }

    // MARK: Cocoa

    /// What the oracle recorded for one member of one code.
    private enum Recorded {
        case text(String)
        case absent
    }

    /// The three members the oracle recorded; nil where it recorded nothing for the member.
    private struct CocoaTexts {
        var description: Recorded?
        var failureReason: Recorded?
        var recoverySuggestion: Recorded?
    }

    private static let cocoaCodes: Set<Int> = [
        4, 255, 256, 257, 258, 259, 260, 261, 262, 263, 264, 512, 513, 514, 516, 517, 518, 640, 642, 768, 769,
        1024, 2048, 3072, 3328, 3584, 3585, 3586, 3587, 3588, 3840, 3841, 3842, 3851, 3852, 4097, 4099, 4101,
        4353, 4354, 4355, 4608, 4609, 4610, 4611, 4864, 4865, 4866,
    ]

    private static let noSuchFile = Recorded.text("The file doesn\u{2019}t exist.")
    private static let permissions = Recorded.text("To view or change permissions, select the item in the Finder and choose File > Get Info.")

    private static let cocoaTexts: [Int: CocoaTexts] = [
        4: CocoaTexts(description: noSuchFile, failureReason: noSuchFile, recoverySuggestion: .absent),
        260: CocoaTexts(description: .text("The file couldn\u{2019}t be opened because it doesn\u{2019}t exist."), failureReason: noSuchFile,
                        recoverySuggestion: .absent),
        257: CocoaTexts(recoverySuggestion: permissions),
        513: CocoaTexts(recoverySuggestion: permissions),
        642: CocoaTexts(recoverySuggestion: .text("Try saving the file to another volume.")),
        3840: CocoaTexts(recoverySuggestion: .absent),
        4865: CocoaTexts(recoverySuggestion: .absent),
    ]

    /// A number that is no code of the domain has no text; a member of a code that the oracle
    /// did not record is unimplemented.
    private static func cocoaValue(for key: String, code: Int) -> Any? {
        guard cocoaCodes.contains(code) else {
            return nil
        }
        let texts = cocoaTexts[code]
        switch key {
        case NSLocalizedDescriptionKey:
            guard let recorded = texts?.description else {
                nashiUnimplemented("NSError.localizedDescription")
            }
            return text(recorded)
        case NSLocalizedFailureReasonErrorKey:
            guard let recorded = texts?.failureReason else {
                nashiUnimplemented("NSError.localizedFailureReason")
            }
            return text(recorded)
        case NSLocalizedRecoverySuggestionErrorKey:
            guard let recorded = texts?.recoverySuggestion else {
                nashiUnimplemented("NSError.localizedRecoverySuggestion")
            }
            return text(recorded)
        default:
            return nil
        }
    }

    private static func text(_ recorded: Recorded) -> String? {
        switch recorded {
        case .text(let text): return text
        case .absent: return nil
        }
    }

    // MARK: POSIX

    /// ELAST of errno.h.
    private static let lastErrorNumber = 107

    private static let posixTexts: [Int: String] = [
        2: "No such file or directory",
    ]

    /// An error number has its text as the failure reason and as the description that is not
    /// localized; a number above the last one has no reason and a description that says so.
    /// An error number whose text is not held, and a number below 1, is unimplemented.
    private static func posixValue(for key: String, code: Int) -> Any? {
        switch key {
        case NSLocalizedFailureReasonErrorKey:
            if code > lastErrorNumber {
                return nil
            }
            guard let text = posixTexts[code] else {
                nashiUnimplemented("NSError.localizedFailureReason")
            }
            return text
        case errorDescriptionKey:
            if code > lastErrorNumber {
                return "Unknown error: \(code)"
            }
            guard let text = posixTexts[code] else {
                nashiUnimplemented("NSError.localizedDescription")
            }
            return text
        default:
            return nil
        }
    }

    // MARK: Mach

    private static let machTexts: [Int: String] = [
        5: "(os/kern) failure",
    ]

    /// The text of a code as the description that is not localized; a code whose text is not
    /// held is unimplemented.
    private static func machText(_ code: Int) -> String {
        guard let text = machTexts[code] else {
            nashiUnimplemented("NSError.localizedDescription")
        }
        return text
    }
}
