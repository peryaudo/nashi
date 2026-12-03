// SPDX-License-Identifier: Apache-2.0
// What the four domains of the system (https://developer.apple.com/documentation/foundation/nserrordomain)
// answer for an error that holds no value of its own: the name the default description gives
// the domain, and the texts of its codes. Every text is one the oracle recorded
// (docs/spec/Foundation/NSError.md, "Observed", P11); a code whose text Nashi knows to exist
// and does not hold is unimplemented and traps ("Not probed", N16).
//
// How a code is read is taken from Apple's published sources:
// - POSIX and Mach: the code is handed to the C library as an `int`, and a text that is absent
//   or empty is no answer (swiftlang/swift-corelibs-foundation, Sources/CoreFoundation/CFError.c).
// - Mach: the parts of a code, the systems that have texts, and the numbers that stand for a
//   code of another subsystem (apple-oss-distributions/xnu, osfmk/mach/error.h and
//   libsyscall/mach/mach_error_string.c, error_codes.c). No text is taken from them.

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

    /// The texts of the return codes of the kernel, by their number, without the name of the
    /// subsystem before them.
    private static let kernelTexts: [String] = [
        "successful",
        "invalid address",
        "protection failure",
        "no space available",
        "invalid argument",
        "failure",
        "resource shortage",
        "not receiver",
        "no access",
        "memory failure",
        "memory error",
        "already in set",
        "not in set",
        "name exists",
        "aborted",
        "invalid name",
        "invalid task",
        "invalid right",
        "invalid value",
        "urefs overflow",
        "invalid capability",
        "right exists",
        "invalid host",
        "memory present",
        "memory data moved",
        "memory restart copy",
        "invalid processor set",
        "policy limit",
        "invalid policy",
        "invalid object",
        "already waiting",
        "default set",
        "exception protected",
        "invalid ledger",
        "invalid memory control",
        "invalid security",
        "not depressed",
        "object terminated",
        "lock set destroyed",
        "lock unstable",
        "lock owned by another",
        "lock owned by self",
        "semaphore destroyed",
        "RPC terminated",
        "terminate orphan",
        "let orphan continue",
        "service not supported",
        "remote node down",
        "thread not waiting",
        "operation timed out",
        "code signing error",
        "policy is static",
        "insufficient input buffer size",
        "denied by security policy",
        "missing kernel collection",
        "invalid kernel collection",
        "result not found",
    ]


    /// The systems of error.h that error_codes.c gives texts: the kernel, user space, servers,
    /// the two of IPC, virtual memory, libkern, and IOKit.
    private static let machSystemsWithTexts: Set<Int32> = [0, 1, 2, 3, 4, 7, 0x37, 0x38]

    /// The numbers mach_error_string.c reads as codes of IPC and of three servers.
    private static let machCodesOfOtherSubsystems: [ClosedRange<Int32>] = [-399 ... -100, 1000 ... 1099, 1600 ... 1699, 27600 ... 27699]

    /// The text of a code as the description that is not localized. A code is a system (6
    /// bits), a subsystem (12 bits), and a number (14 bits). A system without texts answers
    /// nothing; a return code of the kernel answers its text, and a number past the last one
    /// that it is unknown; the text of any other subsystem is not held.
    private static func machText(_ code: Int) -> String? {
        let error = Int32(truncatingIfNeeded: code)
        if machCodesOfOtherSubsystems.contains(where: { $0.contains(error) }) {
            nashiUnimplemented("NSError.localizedDescription")
        }
        let system = (error >> 26) & 0x3f
        let subsystem = (error >> 14) & 0xfff
        let number = Int(error & 0x3fff)
        guard machSystemsWithTexts.contains(system) else {
            return nil
        }
        guard system == 0, subsystem == 0 else {
            nashiUnimplemented("NSError.localizedDescription")
        }
        return number < kernelTexts.count ? "(os/kern) " + kernelTexts[number] : "unknown error code"
    }
}
