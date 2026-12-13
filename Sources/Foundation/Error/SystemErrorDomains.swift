// SPDX-License-Identifier: Apache-2.0
// What the four domains of the system (https://developer.apple.com/documentation/foundation/nserrordomain)
// answer for an error that holds no value of its own: the name the default description gives
// the domain, and the texts of its codes. Every text is one the oracle recorded
// (docs/spec/Foundation/NSError.md, "Observed", P11); what a code that no record holds answers
// is stated there under "Not probed", N16.
//
// How a code is read: a POSIX and a Mach code by its low 32 bits, as the oracle recorded for
// codes past them (P11 (e) and (f)) and as Apple's published source hands the code to the C
// library (swiftlang/swift-corelibs-foundation, Sources/CoreFoundation/CFError.c); a Mach code
// as a system, a subsystem, and a number (apple-oss-distributions/xnu, osfmk/mach/error.h).
// Which of them have a text is the oracle's record alone (MachErrorTexts.swift).

#if canImport(Glibc)
import Glibc
#else
import Darwin
#endif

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
    static func value(for key: String, domain: String, code: Int, userInfo: [String: Any]) -> Any? {
        switch domain {
        case NSCocoaErrorDomain: return cocoaValue(for: key, code: code, userInfo: userInfo)
        case NSPOSIXErrorDomain: return posixValue(for: key, code: code)
        case NSMachErrorDomain: return key == errorDescriptionKey ? machText(code) : nil
        default: return nil
        }
    }

    // Named file errors recorded by Foundation/FileManager (spec memo U9 and U26).
    static func namedFileDescription(_ error: NSError) -> String? {
        let info = error.userInfo
        guard error.domain == NSCocoaErrorDomain,
              let underlying = info[NSUnderlyingErrorKey] as? NSError,
              underlying.domain == NSPOSIXErrorDomain,
              let path = info[NSFilePathErrorKey] as? String,
              !path.isEmpty else { return nil }
        let url = URL(filePath: path)
        let name = url.lastPathComponent
        let variant = (info["NSUserStringVariant"] as? [String])?.first
        if variant == "Remove" {
            switch error.code {
            case 4: return "“\(name)” couldn’t be removed."
            case 513: return "“\(name)” couldn’t be removed because you don’t have permission to access it."
            default: return nil
            }
        }
        if let destination = info["NSDestinationFilePath"] as? String {
            let folder = URL(filePath: destination).deletingLastPathComponent().lastPathComponent
            let verb: String
            switch variant {
            case "Copy": verb = "copied"
            case "Move": verb = "moved"
            case "Link": verb = "linked"
            default: return nil
            }
            switch error.code {
            case 4 where variant == "Move":
                return "“\(name)” couldn’t be moved to “\(folder)” because either the former doesn’t exist, or the folder containing the latter doesn’t exist."
            case 4 where variant == "Copy":
                return "The file “\(name)” doesn’t exist."
            case 516:
                return "“\(name)” couldn’t be \(verb) to “\(folder)” because an item with the same name already exists."
            default: return nil
            }
        }
        switch error.code {
        case 4: return "The file “\(name)” doesn’t exist."
        case 256: return "The file “\(name)” couldn’t be opened."
        case 260 where variant == "Folder": return "The folder “\(name)” doesn’t exist."
        case 260: return "The file “\(name)” couldn’t be opened because there is no such file."
        case 513 where info["NSURLKeysOfUnsetValuesKey"] != nil:
            let folder = url.deletingLastPathComponent().lastPathComponent
            return "You don’t have permission to save the file “\(name)” in the folder “\(folder)”."
        case 512, 516:
            let folder = url.deletingLastPathComponent().lastPathComponent
            let message = "The file “\(name)” couldn’t be saved in the folder “\(folder)”"
            return message + (error.code == 516 ? " because a file with the same name already exists." : ".")
        default: return nil
        }
    }

    // MARK: Cocoa

    private struct CocoaTexts {
        var description: String
        var failureReason: String?
        var recoverySuggestion: String?
    }

    /// The codes the oracle recorded a text for; a number that is not here has none.
    private static let cocoaTexts: [Int: CocoaTexts] = [
        4: CocoaTexts(description: "The file doesn\u{2019}t exist.", failureReason: "The file doesn\u{2019}t exist."),
        255: CocoaTexts(
            description: "The file couldn\u{2019}t be locked.",
            failureReason: "The file couldn\u{2019}t be locked.",
            recoverySuggestion: "The file might already be locked, or you may not have permission to lock it."),
        256: CocoaTexts(description: "The file couldn\u{2019}t be opened."),
        257: CocoaTexts(
            description: "The file couldn\u{2019}t be opened because you don\u{2019}t have permission to view it.",
            failureReason: "You don\u{2019}t have permission.",
            recoverySuggestion: "To view or change permissions, select the item in the Finder and choose File > Get Info."),
        258: CocoaTexts(description: "The file name is invalid.", failureReason: "The file name is invalid."),
        259: CocoaTexts(
            description: "The file couldn\u{2019}t be opened because it isn\u{2019}t in the correct format.",
            failureReason: "The file isn\u{2019}t in the correct format.",
            recoverySuggestion: "The file might be corrupted, truncated, or in an unexpected format."),
        260: CocoaTexts(
            description: "The file couldn\u{2019}t be opened because it doesn\u{2019}t exist.",
            failureReason: "The file doesn\u{2019}t exist."),
        261: CocoaTexts(
            description: "The file couldn\u{2019}t be opened using the specified text encoding.",
            failureReason: "The specified text encoding isn\u{2019}t applicable.",
            recoverySuggestion: "The file may have been saved using a different text encoding, or it may not be a text file."),
        262: CocoaTexts(
            description: "The file couldn\u{2019}t be opened because the specified URL type isn\u{2019}t supported.",
            failureReason: "The specified URL type isn\u{2019}t supported."),
        263: CocoaTexts(description: "The item couldn\u{2019}t be opened because it is too large.", failureReason: "The item is too large."),
        264: CocoaTexts(
            description: "The file couldn\u{2019}t be opened because the text encoding of the contents couldn\u{2019}t be determined.",
            failureReason: "The text encoding of the contents couldn\u{2019}t be determined.",
            recoverySuggestion: "You may be able to open the file by specifying a text encoding."),
        512: CocoaTexts(description: "The file couldn\u{2019}t be saved."),
        513: CocoaTexts(
            description: "The file couldn\u{2019}t be saved because you don\u{2019}t have permission.",
            failureReason: "You don\u{2019}t have permission.",
            recoverySuggestion: "To view or change permissions, select the item in the Finder and choose File > Get Info."),
        514: CocoaTexts(
            description: "The item couldn\u{2019}t be saved because the file name is invalid.",
            failureReason: "The file name is invalid."),
        516: CocoaTexts(
            description: "The file couldn\u{2019}t be saved because a file with the same name already exists.",
            failureReason: "A file with the same name already exists.",
            recoverySuggestion: "To save the file, either provide a different name, or move aside or delete the existing file, and try again."),
        517: CocoaTexts(
            description: "The file couldn\u{2019}t be saved using the specified text encoding.",
            failureReason: "The specified text encoding isn\u{2019}t applicable.",
            recoverySuggestion: "If possible, select a different text encoding."),
        518: CocoaTexts(
            description: "The file couldn\u{2019}t be saved because the specified URL type isn\u{2019}t supported.",
            failureReason: "The specified URL type isn\u{2019}t supported."),
        640: CocoaTexts(
            description: "The file couldn\u{2019}t be saved because there isn\u{2019}t enough space.",
            failureReason: "There isn\u{2019}t enough space.",
            recoverySuggestion: "Remove some files from the volume, and then try again."),
        642: CocoaTexts(
            description: "The file couldn\u{2019}t be saved because the volume is read only.",
            failureReason: "The volume is read only.",
            recoverySuggestion: "Try saving the file to another volume."),
        768: CocoaTexts(description: "The disk could not be ejected because it is in use."),
        769: CocoaTexts(description: "The disk could not be ejected."),
        1024: CocoaTexts(
            description: "The value is invalid.",
            failureReason: "The value is invalid.",
            recoverySuggestion: "Please provide a valid value."),
        2048: CocoaTexts(
            description: "The value is invalid.",
            failureReason: "The value is invalid.",
            recoverySuggestion: "Please provide a valid value."),
        3072: CocoaTexts(description: "The operation was cancelled.", failureReason: "The operation was cancelled."),
        3328: CocoaTexts(
            description: "The requested operation couldn\u{2019}t be completed because the feature is not supported.",
            failureReason: "The requested operation is not supported."),
        3840: CocoaTexts(
            description: "The data couldn\u{2019}t be read because it isn\u{2019}t in the correct format.",
            failureReason: "The data is not in the correct format."),
        3841: CocoaTexts(
            description: "The data couldn\u{2019}t be read because it is in a format that this application doesn\u{2019}t understand.",
            failureReason: "The data is in a format that this application doesn\u{2019}t understand."),
        3842: CocoaTexts(
            description: "The data couldn\u{2019}t be read because of an error in the source of the data.",
            failureReason: "An error occurred in the source of the data."),
        3851: CocoaTexts(
            description: "The data couldn\u{2019}t be written because of an error in the destination for the data.",
            failureReason: "An error occurred in the destination for the data."),
        3852: CocoaTexts(
            description: "The data couldn\u{2019}t be written because of an error in the content of the data.",
            failureReason: "An error occurred in the content of the data."),
        4097: CocoaTexts(
            description: "Couldn\u{2019}t communicate with a helper application.",
            recoverySuggestion: "Try your operation again. If that fails, quit and relaunch the application and try again."),
        4099: CocoaTexts(
            description: "Couldn\u{2019}t communicate with a helper application.",
            recoverySuggestion: "Try your operation again. If that fails, quit and relaunch the application and try again."),
        4101: CocoaTexts(
            description: "Couldn\u{2019}t communicate with a helper application.",
            recoverySuggestion: "Try your operation again. If that fails, quit and relaunch the application and try again."),
        4353: CocoaTexts(
            description: "Couldn\u{2019}t retrieve the contents of the file because it is not available on iCloud yet.",
            failureReason: "The file is not available on iCloud yet.",
            recoverySuggestion: "Please wait for the device which created this document to upload it to iCloud."),
        4354: CocoaTexts(
            description: "Couldn\u{2019}t upload the file to iCloud because there isn\u{2019}t enough space in your account.",
            failureReason: "There isn\u{2019}t enough space in your account.",
            recoverySuggestion: "Please visit iCloud Settings to make more space available on your account."),
        4355: CocoaTexts(
            description: "Couldn\u{2019}t access your iCloud account. The iCloud servers might be unreachable or your settings might be incorrect.",
            failureReason: "The iCloud servers might be unreachable or your settings might be incorrect.",
            recoverySuggestion: "Please check your network and your iCloud settings."),
        4608: CocoaTexts(description: "Handoff couldn\u{2019}t be completed."),
        4609: CocoaTexts(
            description: "Handoff couldn\u{2019}t be completed because the network is not available.",
            recoverySuggestion: "Please enable network connectivity and try again."),
        4610: CocoaTexts(description: "Handoff couldn\u{2019}t be completed because the application on your other device did not respond in time."),
        4611: CocoaTexts(description: "Handoff couldn\u{2019}t be completed because the application on your other device sent too much information."),
        4864: CocoaTexts(
            description: "The data couldn\u{2019}t be read because it isn\u{2019}t in the correct format.",
            failureReason: "The data isn\u{2019}t in the correct format."),
        4865: CocoaTexts(description: "The data couldn\u{2019}t be read because it is missing.", failureReason: "The data is missing."),
        4866: CocoaTexts(
            description: "The data couldn\u{2019}t be written because it isn\u{2019}t in the correct format.",
            failureReason: "The data isn\u{2019}t in the correct format."),
    ]

    private static func cocoaValue(for key: String, code: Int, userInfo: [String: Any]) -> Any? {
        guard var texts = cocoaTexts[code] else {
            return nil
        }
        // NSRegularExpression.md, E1, E5 and E6.
        if code == 2048, let invalid = userInfo["NSInvalidValue"] {
            let rendered: String?
            switch invalid {
            case let string as String:
                rendered = "“\(string)”"
            case let number as Float where type(of: invalid) == Float.self:
                rendered = floatingFormattingText(number, significantDigits: 7, fixedIntegerLimit: 1e7)
            case let number as NSNumber:
                switch number.contents {
                case .float(let value):
                    rendered = floatingFormattingText(value, significantDigits: 7, fixedIntegerLimit: 1e7)
                case .double(let value):
                    rendered = floatingFormattingText(value, significantDigits: 16, fixedIntegerLimit: 1e16)
                case .integer, .unsigned:
                    rendered = number.stringValue
                }
            case let number as any BinaryFloatingPoint:
                rendered = floatingFormattingText(number)
            case is any BinaryInteger:
                rendered = ErrorText.of(invalid)
            default:
                rendered = nil
            }
            if let rendered {
                let text = "The value \(rendered) is invalid."
                texts.description = text
                texts.failureReason = text
            }
        }
        switch key {
        case NSLocalizedDescriptionKey: return texts.description
        case NSLocalizedFailureReasonErrorKey: return texts.failureReason
        case NSLocalizedRecoverySuggestionErrorKey: return texts.recoverySuggestion
        default: return nil
        }
    }

    private static func floatingFormattingText(
        _ number: any BinaryFloatingPoint, significantDigits: Int32? = nil, fixedIntegerLimit: Double = 1e16
    ) -> String {
        if number.isNaN { return "NaN" }
        if number.isInfinite { return number.sign == .minus ? "-INF" : "INF" }
        if number.isZero { return number.sign == .minus ? "-0" : "0" }
        let value = Double(number)
        if value.magnitude <= fixedIntegerLimit {
            if let integer = Int64(exactly: number) {
                return String(integer)
            }
            if let significantDigits, number is Double {
                let whole = Int64(value.rounded(.toNearestOrEven))
                if whole != 0 {
                    let digits = String(whole.magnitude).count
                    let decimalUnit = pow(10.0, Double(digits - Int(significantDigits)))
                    if abs(value - Double(whole)) <= decimalUnit / 2 {
                        return String(whole)
                    }
                }
            }
        }
        if let significantDigits {
            return String(format: "%.*G", significantDigits, value)
        }
        return String(describing: number).replacingOccurrences(of: "e", with: "E")
    }

    // MARK: POSIX

    /// The text of every error number from 0, by its number.
    private static let posixTexts: [String] = [
        "Undefined error: 0",
        "Operation not permitted",
        "No such file or directory",
        "No such process",
        "Interrupted system call",
        "Input/output error",
        "Device not configured",
        "Argument list too long",
        "Exec format error",
        "Bad file descriptor",
        "No child processes",
        "Resource deadlock avoided",
        "Cannot allocate memory",
        "Permission denied",
        "Bad address",
        "Block device required",
        "Resource busy",
        "File exists",
        "Cross-device link",
        "Operation not supported by device",
        "Not a directory",
        "Is a directory",
        "Invalid argument",
        "Too many open files in system",
        "Too many open files",
        "Inappropriate ioctl for device",
        "Text file busy",
        "File too large",
        "No space left on device",
        "Illegal seek",
        "Read-only file system",
        "Too many links",
        "Broken pipe",
        "Numerical argument out of domain",
        "Result too large",
        "Resource temporarily unavailable",
        "Operation now in progress",
        "Operation already in progress",
        "Socket operation on non-socket",
        "Destination address required",
        "Message too long",
        "Protocol wrong type for socket",
        "Protocol not available",
        "Protocol not supported",
        "Socket type not supported",
        "Operation not supported",
        "Protocol family not supported",
        "Address family not supported by protocol family",
        "Address already in use",
        "Can't assign requested address",
        "Network is down",
        "Network is unreachable",
        "Network dropped connection on reset",
        "Software caused connection abort",
        "Connection reset by peer",
        "No buffer space available",
        "Socket is already connected",
        "Socket is not connected",
        "Can't send after socket shutdown",
        "Too many references: can't splice",
        "Operation timed out",
        "Connection refused",
        "Too many levels of symbolic links",
        "File name too long",
        "Host is down",
        "No route to host",
        "Directory not empty",
        "Too many processes",
        "Too many users",
        "Disc quota exceeded",
        "Stale NFS file handle",
        "Too many levels of remote in path",
        "RPC struct is bad",
        "RPC version wrong",
        "RPC prog. not avail",
        "Program version wrong",
        "Bad procedure for program",
        "No locks available",
        "Function not implemented",
        "Inappropriate file type or format",
        "Authentication error",
        "Need authenticator",
        "Device power is off",
        "Device error",
        "Value too large to be stored in data type",
        "Bad executable (or shared library)",
        "Bad CPU type in executable",
        "Shared library version mismatch",
        "Malformed Mach-o file",
        "Operation canceled",
        "Identifier removed",
        "No message of desired type",
        "Illegal byte sequence",
        "Attribute not found",
        "Bad message",
        "EMULTIHOP (Reserved)",
        "No message available on STREAM",
        "ENOLINK (Reserved)",
        "No STREAM resources",
        "Not a STREAM",
        "Protocol error",
        "STREAM ioctl timeout",
        "Operation not supported on socket",
        "Policy not found",
        "State not recoverable",
        "Previous owner died",
        "Interface output queue is full",
        "Capabilities insufficient",
    ]

    /// The error numbers from 0 up to this one have their text as the failure reason too.
    private static let lastErrorNumberWithReason = 106

    /// The text of an error number is the description that is not localized; a number that is
    /// none has a description that says so. Only the first has a failure reason.
    private static func posixValue(for key: String, code: Int) -> Any? {
        let number = Int(Int32(truncatingIfNeeded: code))
        let known = posixTexts.indices.contains(number)
        switch key {
        case NSLocalizedFailureReasonErrorKey:
            return known && number <= lastErrorNumberWithReason ? posixTexts[number] : nil
        case errorDescriptionKey:
            return known ? posixTexts[number] : "Unknown error: \(number)"
        default:
            return nil
        }
    }

    // MARK: Mach

    /// The text of a code as the description that is not localized, or nil. The low 32 bits of
    /// a code are a system (6 bits), a subsystem (12 bits), and a number (14 bits). A system
    /// recorded without a text answers nil, but for the codes below zero recorded with one.
    /// In a system recorded with texts, a subsystem recorded with numbered texts answers the
    /// text of the number or that the code is unknown, and any other subsystem one text that
    /// names the system.
    private static func machText(_ code: Int) -> String? {
        let error = Int32(truncatingIfNeeded: code)
        if let text = MachErrorTexts.codesBelowZero[error] {
            return text
        }
        if MachErrorTexts.unknownCodesBelowZero.contains(error) {
            return MachErrorTexts.unknownCode
        }
        guard let system = MachErrorTexts.systems[(error >> 26) & 0x3f] else {
            return nil
        }
        let subsystem = (error >> 14) & 0xfff
        guard system.numbered.contains(where: { $0.contains(subsystem) }) else {
            return "(\(system.name)/?) unknown subsystem error"
        }
        return system.subsystems[subsystem]?[error & 0x3fff] ?? MachErrorTexts.unknownCode
    }
}
