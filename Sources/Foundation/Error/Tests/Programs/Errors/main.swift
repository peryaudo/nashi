// SPDX-License-Identifier: Apache-2.0
// The program Errors: what the probes of Foundation/NSError do not observe of NSError and the
// bridge of a Swift Error on the Nashi target (docs/spec/Foundation/NSError.md, "Not probed",
// "Ended the process" and "What Nashi declares"): the selectors of the Objective-C names, on
// a plain error and on the object the runtime makes of a Swift error; the choices recorded as
// unobserved; the second method of the recovery attempter; the two functions the compiler
// calls; and the string members the probes are written with. Without an argument it prints one
// line for every check that fails and, last, the number of checks made, which the test states.
// With an argument it reaches the call the argument names and must not come back.

import Foundation

nonisolated(unsafe) var checks = 0

func check(_ holds: Bool, _ what: String, line: Int = #line) {
    checks += 1
    if !holds {
        print("main.swift:\(line): \(what)")
    }
}

func same<T: Equatable>(_ got: T, _ expected: T, _ what: String, line: Int = #line) {
    checks += 1
    if got != expected {
        print("main.swift:\(line): \(what): got \(got), expected \(expected)")
    }
}

let notCompleted = "The operation couldn\u{2019}t be completed."

enum Plain: Error {
    case first, second
}

struct Described: LocalizedError, CustomNSError {
    static var errorDomain: String { "tests.Errors.Described" }
    var errorCode: Int { 9 }
    var errorDescription: String? { "DESCRIBED" }
    var failureReason: String? { "REASON" }
}

/// States its texts in errorUserInfo and none as a LocalizedError.
struct KeptInCocoa: LocalizedError, CustomNSError {
    static var errorDomain: String { NSCocoaErrorDomain }
    var errorCode: Int { 123_456_789 }
    var errorUserInfo: [String: Any] { [NSLocalizedDescriptionKey: "KEPT", NSHelpAnchorErrorKey: "HELP"] }
}

/// States a description both ways.
struct TwiceInCocoa: LocalizedError, CustomNSError {
    static var errorDomain: String { NSCocoaErrorDomain }
    var errorCode: Int { 123_456_789 }
    var errorUserInfo: [String: Any] { [NSLocalizedDescriptionKey: "INFO", NSHelpAnchorErrorKey: "HELP"] }
    var errorDescription: String? { "MEMBER" }
}

struct InCocoa: LocalizedError, CustomNSError, RecoverableError {
    static var errorDomain: String { NSCocoaErrorDomain }
    var errorCode: Int { 123_456_789 }
    var errorDescription: String? { "IN-COCOA" }
    var recoveryOptions: [String] { ["One"] }
    func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool { true }
}

final class Log: @unchecked Sendable {
    var indexes: [Int] = []
}

struct Recoverable: RecoverableError {
    let log: Log
    var recoveryOptions: [String] { ["Retry", "Cancel"] }
    func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool {
        log.indexes.append(recoveryOptionIndex)
        return recoveryOptionIndex == 0
    }
}

final class Attempter: NSObject {}

func made(_ userInfo: [String: Any]?, code: Int = 3, domain: String = "tests.Errors") -> NSError {
    NSError(domain: domain, code: code, userInfo: userInfo)
}

if CommandLine.arguments.count > 1 {
    let argument = CommandLine.arguments[1]
    let providerDomain = "tests.Errors.wrong-provider"
    switch argument {
    case "description-int": _ = made([NSLocalizedDescriptionKey: 5]).localizedDescription
    case "description-array": _ = made([NSLocalizedDescriptionKey: ["a", "b"]]).localizedDescription
    case "description-selector": _ = ErrorsLocalizedDescription(made([NSLocalizedDescriptionKey: 5]))
    case "failure-int": _ = made([NSLocalizedFailureErrorKey: 5]).localizedDescription
    case "reason-int": _ = made([NSLocalizedFailureReasonErrorKey: 5]).localizedFailureReason
    case "suggestion-int": _ = made([NSLocalizedRecoverySuggestionErrorKey: 5]).localizedRecoverySuggestion
    case "help-int": _ = made([NSHelpAnchorErrorKey: 5]).helpAnchor
    case "options-string": _ = made([NSLocalizedRecoveryOptionsErrorKey: "Retry"]).localizedRecoveryOptions
    case "options-mixed": _ = made([NSLocalizedRecoveryOptionsErrorKey: ["Retry", 5] as [Any]]).localizedRecoveryOptions
    case "provider-description-int":
        NSError.setUserInfoValueProvider(forDomain: providerDomain) { _, key in key == NSLocalizedDescriptionKey ? 5 : nil }
        _ = made(nil, domain: providerDomain).localizedDescription
    case "provider-options-string":
        NSError.setUserInfoValueProvider(forDomain: providerDomain) { _, key in key == NSLocalizedRecoveryOptionsErrorKey ? "Retry" : nil }
        _ = made(nil, domain: providerDomain).localizedRecoveryOptions
    case "init-description": _ = NSError().localizedDescription
    case "init-reason": _ = NSError().localizedFailureReason
    case "init-description-selector": _ = ErrorsLocalizedDescription(NSError())
    case "attempter-plain":
        let attempter = (Recoverable(log: Log()) as NSError).recoveryAttempter as AnyObject
        _ = ErrorsAttempt(attempter, made(nil), 0)
    case "attempter-plain-delegate":
        let attempter = (Recoverable(log: Log()) as NSError).recoveryAttempter as AnyObject
        ErrorsAttemptWithDelegate(attempter, made(nil), 0, nil, false, nil)
    case "replace-options": print("abc".replacingOccurrences(of: "B", with: "x", options: .caseInsensitive))
    case "range-options":
        let text = "abc"
        print(text.range(of: "B", options: .caseInsensitive).map { text.utf16.distance(from: text.startIndex, to: $0.lowerBound) } ?? -1)
    case "range-locale":
        let text = "abc"
        print(text.range(of: "b", locale: Locale(identifier: "en_US")).map { text.utf16.distance(from: text.startIndex, to: $0.lowerBound) } ?? -1)
    default: fatalError("no such call: \(argument)")
    }
    print("returned")
    exit(0)
}

// The selectors of a plain error.
do {
    let attempter = Attempter()
    let error = made([NSLocalizedDescriptionKey: "D", NSLocalizedFailureReasonErrorKey: "R", NSLocalizedRecoverySuggestionErrorKey: "S",
                      NSLocalizedRecoveryOptionsErrorKey: ["A", "B"], NSRecoveryAttempterErrorKey: attempter, NSHelpAnchorErrorKey: "H"])
    same(ErrorsDomain(error), "tests.Errors", "domain")
    same(ErrorsCode(error), 3, "code")
    same(ErrorsLocalizedDescription(error), "D", "localizedDescription")
    same(ErrorsLocalizedFailureReason(error), "R", "localizedFailureReason")
    same(ErrorsLocalizedRecoverySuggestion(error), "S", "localizedRecoverySuggestion")
    same(ErrorsLocalizedRecoveryOptions(error) as? [String], ["A", "B"], "localizedRecoveryOptions")
    check(ErrorsRecoveryAttempter(error) as AnyObject? === attempter, "recoveryAttempter")
    same(ErrorsHelpAnchor(error), "H", "helpAnchor")
    same(ErrorsDescription(error), error.description, "description")
    same(ErrorsDebugDescription(error), error.description, "debugDescription")
    check(ErrorsUserInfo(error) != nil, "userInfo answers an object")
    let copy = ErrorsCopy(error) as AnyObject
    check(copy !== error && ErrorsIsEqual(error, copy) && ErrorsIsEqual(copy, error), "copyWithZone: gives another, equal error")
    check(type(of: copy) == NSError.self, "the copy is an NSError")
    same(ErrorsHash(copy), ErrorsHash(error), "equal errors have one hash")
    same(Int(bitPattern: ErrorsHash(error)), error.hash, "hash is the Swift hash")
    check(!ErrorsIsEqual(error, nil) && !ErrorsIsEqual(error, "tests.Errors" as NSString), "isEqual: with nil and with a string")
    let bare = made(nil)
    check(ErrorsLocalizedFailureReason(bare) == nil && ErrorsLocalizedRecoverySuggestion(bare) == nil && ErrorsLocalizedRecoveryOptions(bare) == nil
          && ErrorsRecoveryAttempter(bare) == nil && ErrorsHelpAnchor(bare) == nil, "the optional members are nil without their keys")
    for selector in ["attemptRecoveryFromError:optionIndex:", "attemptRecoveryFromError:optionIndex:delegate:didRecoverSelector:contextInfo:"] {
        check(!ErrorsResponds(attempter, selector), "an object of another class does not answer \(selector)")
    }
}

// The selectors of the object the runtime makes of a Swift error.
do {
    let bridged = Described() as NSError
    same(ErrorsDomain(bridged), "tests.Errors.Described", "bridged domain")
    same(ErrorsCode(bridged), 9, "bridged code")
    same(ErrorsLocalizedDescription(bridged), "DESCRIBED", "bridged localizedDescription")
    same(ErrorsLocalizedFailureReason(bridged), "REASON", "bridged localizedFailureReason")
    check(ErrorsLocalizedRecoverySuggestion(bridged) == nil && ErrorsRecoveryAttempter(bridged) == nil, "bridged members without a value")
    same(ErrorsDescription(bridged), String(reflecting: Described()), "bridged description")
    check(ErrorsCopy(bridged) as AnyObject === bridged, "the copy of a bridged error is the error")
    let plain = made(nil, code: 9, domain: "tests.Errors.Described")
    check(ErrorsIsEqual(bridged, plain) && ErrorsIsEqual(plain, bridged), "a bridged error equals the plain error of its domain and code")
    same(ErrorsHash(bridged), ErrorsHash(plain), "and has its hash")
    same(plain.localizedDescription, notCompleted + " (tests.Errors.Described error 9.)", "the plain error of a bridged domain has the default description")
}

// An error made by init(): what does not end the process.
do {
    let none = NSError()
    check(ErrorsDomain(none) == nil, "the domain selector of an error made by init() answers nil")
    same(none.domain, "", "which Swift reads as the empty string")
    same(none.code, 0, "code of an error made by init()")
    same(none.userInfo.count, 0, "userInfo of an error made by init()")
    check(none.localizedRecoverySuggestion == nil && none.helpAnchor == nil && none.localizedRecoveryOptions == nil && none.recoveryAttempter == nil,
          "the members that need no domain")
    same(none.description, "Error Domain= Code=0 \"(null)\"", "description of an error made by init()")
    let copy = none.copy() as! NSError
    check(copy !== none && copy != none && ErrorsDomain(copy) == nil, "its copy is another error without a domain")
    check(none == none && none != NSError() && none != made(nil, code: 0, domain: ""), "it equals itself alone")
    same(none.hash, made(nil, code: 0, domain: "").hash, "its hash is that of the empty domain")
    check((none as any Error) as NSError === none, "it is its own NSError")
}

// The two functions the compiler calls.
do {
    let error = made(nil)
    check(_convertNSErrorToError(error) as NSError === error, "_convertNSErrorToError keeps the object")
    let missing = _convertNSErrorToError(nil) as NSError
    check(!missing.isMember(of: NSError.self) && missing.code == 0, "_convertNSErrorToError(nil) is a Swift error")
    check(_convertErrorToNSError(error) === error, "_convertErrorToNSError keeps an NSError")
    let converted = _convertErrorToNSError(Plain.second)
    check(converted.code == 1 && converted.domain == String(reflecting: Plain.self) && !converted.isMember(of: NSError.self), "_convertErrorToNSError bridges")
    check((converted as any Error) as? Plain == .second, "and the value comes back")
}

// The bridge provider and the Cocoa domain.
do {
    check(NSError.userInfoValueProvider(forDomain: NSCocoaErrorDomain) == nil, "the Cocoa domain has no provider")
    let cocoa = InCocoa() as NSError
    check(NSError.userInfoValueProvider(forDomain: NSCocoaErrorDomain) == nil, "and bridging into it sets none")
    same(cocoa.userInfo.keys.sorted(), [NSLocalizedDescriptionKey, NSLocalizedRecoveryOptionsErrorKey, NSRecoveryAttempterErrorKey], "the values are in the user info")
    same(cocoa.localizedDescription, "IN-COCOA", "and read from it")
    same(cocoa.localizedRecoveryOptions, ["One"], "the options too")
    check(cocoa.recoveryAttempter != nil && (cocoa.recoveryAttempter as AnyObject) === (cocoa.recoveryAttempter as AnyObject), "the attempter of the user info is one object")
    let kept = KeptInCocoa() as NSError
    same(kept.userInfo.keys.sorted(), [NSHelpAnchorErrorKey, NSLocalizedDescriptionKey], "a member that is nil leaves the entry of errorUserInfo")
    check(kept.localizedDescription == "KEPT" && kept.helpAnchor == "HELP" && kept.localizedFailureReason == nil, "and its value is read")
    let twice = TwiceInCocoa() as NSError
    check(twice.userInfo.count == 2 && twice.localizedDescription == "MEMBER" && twice.helpAnchor == "HELP", "a member that has a value replaces the entry")
    _ = Described() as NSError
    guard let provider = NSError.userInfoValueProvider(forDomain: Described.errorDomain) else {
        fatalError("no provider for a bridged domain")
    }
    same(provider(Described(), NSLocalizedDescriptionKey) as? String, "DESCRIBED", "the provider of a bridged domain reads the value")
    check(provider(Described(), NSDebugDescriptionErrorKey) == nil && provider(Described(), "NSDescription") == nil && provider(made(nil), NSLocalizedDescriptionKey) == nil,
          "and answers nothing for another key or for a plain error")
}

// The recovery attempter: both methods.
do {
    let log = Log()
    let error = Recoverable(log: log) as NSError
    let attempter = error.recoveryAttempter as AnyObject
    for selector in ["attemptRecoveryFromError:optionIndex:", "attemptRecoveryFromError:optionIndex:delegate:didRecoverSelector:contextInfo:"] {
        check(ErrorsResponds(attempter, selector), "the attempter answers \(selector)")
    }
    check(ErrorsAttempt(attempter, error, 0) && !ErrorsAttempt(attempter, error, 1), "attemptRecoveryFromError:optionIndex:")
    let delegate = ErrorsDelegate()
    let context = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
    defer { context.deallocate() }
    ErrorsAttemptWithDelegate(attempter, error, 0, delegate, true, context)
    check(delegate.calls == 1 && delegate.recovered && delegate.context == context, "the delegate is told of a recovery, with the context")
    ErrorsAttemptWithDelegate(attempter, error, 7, delegate, true, nil)
    check(delegate.calls == 2 && !delegate.recovered && delegate.context == nil, "and of a failure")
    ErrorsAttemptWithDelegate(attempter, error, 2, nil, true, nil)
    ErrorsAttemptWithDelegate(attempter, error, 3, delegate, false, nil)
    same(delegate.calls, 2, "no delegate or no selector: nobody is told")
    same(log.indexes, [0, 1, 0, 7, 2, 3], "every attempt reached the value")
}

// Description uses the user-info spellings observed in NSRegularExpression.md, E7.
do {
    same(made(["b": 1, "a": true, "c": "x y", "d": 1.5]).description, "Error Domain=tests.Errors Code=3 \"(null)\" UserInfo={a=true, b=1, c=x y, d=1.5}",
         "the entries in key order with a distinct Boolean spelling")
    let inner = made([NSLocalizedDescriptionKey: "IN"], code: 2, domain: "tests.Errors.inner")
    let outer = made([NSUnderlyingErrorKey: inner])
    let address = "0x" + String(UInt(bitPattern: Unmanaged.passUnretained(inner).toOpaque()), radix: 16)
    same(outer.description, "Error Domain=tests.Errors Code=3 \"(null)\" UserInfo={NSUnderlyingError=\(address) {\(inner.description)}}", "an underlying error inside its outer one")
    var chain = made(["k": "v"], code: 0)
    for level in 1...4 {
        chain = made([NSUnderlyingErrorKey: chain], code: level)
    }
    let text = chain.description
    check(text.contains("Code=1 \"(null)\" UserInfo=0x") && text.hasSuffix(" (not displayed)}}}}}}") && !text.contains("Code=0"), "the fourth level is not displayed: \(text)")
    same(made([NSDebugDescriptionErrorKey: "DEBUG", "NSDescription": "PLAIN"]).description,
         "Error Domain=tests.Errors Code=3 \"PLAIN\" (DEBUG) UserInfo={NSDebugDescription=DEBUG, NSDescription=PLAIN}", "the debug description beside another text")
    same(made([NSDebugDescriptionErrorKey: "SAME", "NSDescription": "SAME"]).description,
         "Error Domain=tests.Errors Code=3 \"SAME\" UserInfo={NSDebugDescription=SAME, NSDescription=SAME}", "and not beside the same text")
    same(made(nil, code: 4, domain: NSCocoaErrorDomain).description, "Error Domain=NSCocoaErrorDomain Code=4 \"The file doesn\u{2019}t exist.\"", "the text of a system domain")
}

// The system domains: the recorded texts, the numbers that are no codes, and the user info.
do {
    let posix = made(nil, code: 2, domain: NSPOSIXErrorDomain)
    same(posix.localizedFailureReason, "No such file or directory", "a POSIX error number has its text as the reason")
    same(posix.localizedDescription, notCompleted + " No such file or directory", "and in the description")
    for code in [108, 100_000, 987_654_321, -1, -2, Int(Int32.max), Int(Int32.min)] {
        let unknown = made(nil, code: code, domain: NSPOSIXErrorDomain)
        check(unknown.localizedFailureReason == nil, "POSIX \(code) has no reason")
        same(unknown.localizedDescription, notCompleted + " (POSIX error \(code) - Unknown error: \(code))", "POSIX \(code)")
    }
    // The C library reads the code as an int: the description keeps the code and the text is of its low 32 bits.
    let wide = made(nil, code: (1 << 32) | 13, domain: NSPOSIXErrorDomain)
    same(wide.localizedFailureReason, "Permission denied", "a POSIX code beyond 32 bits has the reason of its low bits")
    same(made(nil, code: Int.max, domain: NSPOSIXErrorDomain).localizedDescription, notCompleted + " (POSIX error \(Int.max) - Unknown error: -1)",
         "and the number of its low bits where that is no error number")
    let zero = made(nil, code: 0, domain: NSPOSIXErrorDomain)
    same(zero.localizedFailureReason, "Undefined error: 0", "POSIX 0 has a reason")
    same(zero.localizedDescription, notCompleted + " Undefined error: 0", "POSIX 0")
    same(made(nil, code: 1, domain: NSPOSIXErrorDomain).localizedFailureReason, "Operation not permitted", "POSIX 1")
    same(made(nil, code: 35, domain: NSPOSIXErrorDomain).localizedDescription, notCompleted + " Resource temporarily unavailable", "POSIX 35 has Darwin's text")
    same(made(nil, code: 13, domain: NSPOSIXErrorDomain).description, "Error Domain=NSPOSIXErrorDomain Code=13 \"Permission denied\"", "the description of a POSIX error")
    let beforeLast = made(nil, code: 106, domain: NSPOSIXErrorDomain)
    same(beforeLast.localizedFailureReason, "Interface output queue is full", "POSIX 106 is the last with a reason")
    let last = made(nil, code: 107, domain: NSPOSIXErrorDomain)
    check(last.localizedFailureReason == nil, "POSIX 107 has no reason")
    same(last.localizedDescription, notCompleted + " (POSIX error 107 - Capabilities insufficient)", "POSIX 107 has a text all the same")
    let noCode = made(nil, code: 123_456_789, domain: NSCocoaErrorDomain)
    same(noCode.localizedDescription, notCompleted + " (Cocoa error 123456789.)", "a number that is no Cocoa code")
    check(noCode.localizedFailureReason == nil && noCode.localizedRecoverySuggestion == nil, "has no reason and no suggestion")
    for code in [0, 3, 5, 254, 265, 3584, 3588, -1] {
        let none = made(nil, code: code, domain: NSCocoaErrorDomain)
        same(none.localizedDescription, notCompleted + " (Cocoa error \(code).)", "Cocoa \(code) has no text")
        check(none.localizedFailureReason == nil && none.localizedRecoverySuggestion == nil, "Cocoa \(code) has no reason and no suggestion")
    }
    let opened = made(nil, code: 256, domain: NSCocoaErrorDomain)
    same(opened.localizedDescription, "The file couldn\u{2019}t be opened.", "a Cocoa code with a description alone")
    check(opened.localizedFailureReason == nil && opened.localizedRecoverySuggestion == nil, "has no reason and no suggestion")
    let permission = made(nil, code: 257, domain: NSCocoaErrorDomain)
    same(permission.localizedDescription, "The file couldn\u{2019}t be opened because you don\u{2019}t have permission to view it.", "a Cocoa code with all three")
    same(permission.localizedFailureReason, "You don\u{2019}t have permission.", "its reason")
    same(permission.localizedRecoverySuggestion, "To view or change permissions, select the item in the Finder and choose File > Get Info.", "its suggestion")
    let helper = made(nil, code: 4097, domain: NSCocoaErrorDomain)
    check(helper.localizedFailureReason == nil, "a Cocoa code with a suggestion and no reason")
    same(helper.localizedRecoverySuggestion, "Try your operation again. If that fails, quit and relaunch the application and try again.", "its suggestion")
    check(made(nil, code: 3840, domain: NSCocoaErrorDomain).localizedRecoverySuggestion == nil, "a Cocoa code recorded without a suggestion")
    check(permission.helpAnchor == nil, "a Cocoa code has no help anchor")
    check(permission.localizedRecoveryOptions == nil, "no recovery options")
    check(permission.recoveryAttempter == nil, "and no attempter")
    check(permission.userInfo.isEmpty, "and reading its texts leaves the user info empty")
    func mach(_ code: Int) -> String { made(nil, code: code, domain: NSMachErrorDomain).localizedDescription }
    same(mach(5), notCompleted + " (Mach error 5 - (os/kern) failure)", "a return code of the kernel")
    same(mach(0), notCompleted + " (Mach error 0 - (os/kern) successful)", "the first")
    same(mach(56), notCompleted + " (Mach error 56 - (os/kern) result not found)", "the last")
    for code in [57, 256, 999, 1100, 1599, 1700, (1 << 14) - 1] {
        same(mach(code), notCompleted + " (Mach error \(code) - unknown error code)", "a number of the kernel past its last code")
    }
    for code in [-1, -99, -400, 987_654_321, 5 << 26, 6 << 26, 8 << 26, 0x36 << 26, (0x39 << 26) | 5, Int(Int32.min) | (1 << 26)] {
        same(mach(code), notCompleted + " (Mach error \(code).)", "a system without texts")
    }
    same(mach((1 << 32) | 5), notCompleted + " (Mach error \((1 << 32) | 5) - (os/kern) failure)", "a Mach code beyond 32 bits is read by its low bits")
    func machText(_ code: Int) -> String? {
        let text = mach(code), start = notCompleted + " (Mach error \(code) - "
        return text.hasPrefix(start) && text.hasSuffix(")") ? String(text.dropFirst(start.count).dropLast()) : nil
    }
    func code(_ system: Int, _ subsystem: Int, _ number: Int) -> Int { (system << 26) | (subsystem << 14) | number }
    let unknownCode = "unknown error code"
    // Recorded by the oracle (P11 (e) to (h)).
    same(machText(code(0, 1, 0)), unknownCode, "a subsystem whose numbers are read and have no text")
    same(machText(code(0, 4095, 16383)), "(operating system/?) unknown subsystem error", "a subsystem whose numbers are not read")
    same(machText(code(4, 0, 3)), "(ipc/send) invalid destination port", "a number of another system")
    same(machText(code(56, 0, 0)), unknownCode, "the first code of the last system with texts")
    same(machText(code(56, 1, 97)), "(iokit/usb) pipe ref not recognized", "the last number of a subsystem")
    same(machText(code(56, 1, 90)), unknownCode, "a number between two that have a text")
    same(machText(code(56, 16, 0)), "(iokit/?) unknown subsystem error", "the subsystem 16 of the system 56")
    same(machText(code(56, 4095, 0)), unknownCode, "its last subsystem is read by number")
    same(machText(code(7, 0, 1)), "(ipc/send) send in progress", "a subsystem named for another system")
    same(machText(code(2, 1, 7)), "(server/env_mgr) attempting to enter a null port ", "a text that ends with a space")
    same(machText(-100), "(ipc/send) unknown error", "a code below zero with a text")
    same(machText(-399), unknownCode, "the lowest code below zero with a text")
    same(machText(-309), "(ipc/mig) unknown trailer format", "a code below zero with a text of its own")
    same(machText(1000), "(server/netname) name is not yours", "a number of the kernel's subsystem with the text of a server")
    same(machText(1099), unknownCode, "a number near it without one")
    same(machText(1600), unknownCode, "1600")
    same(machText(1607), "(server/env_mgr) attempting to enter a null port ", "1607")
    same(machText(27603), "(server/execd) fork failed", "a number of the subsystem 1 with the text of a server")
    same(made(nil, code: 1000, domain: NSMachErrorDomain).description, "Error Domain=NSMachErrorDomain Code=1000 \"(server/netname) name is not yours\"",
         "the description of such an error")
    let server = made(nil, code: code(2, 6, 17), domain: NSMachErrorDomain)
    same(server.localizedDescription, notCompleted + " (Mach error \(code(2, 6, 17)) - (server/ns) entry not reserved)", "a code of a server")
    check(server.localizedFailureReason == nil && server.localizedRecoverySuggestion == nil && server.userInfo.isEmpty, "has no reason and no suggestion")
    // Every subsystem of the system 56 answers by the class recorded for it (P11 (h1)): none is
    // unimplemented, read as a code below zero, beyond 32 bits, or through `description`.
    let unknownSubsystem = "(iokit/?) unknown subsystem error"
    for subsystem in [10, 17, 2000, 2047, 2048, 4093] {
        for number in [0, 1, 3, 16383] {
            same(machText(code(56, subsystem, number)), unknownSubsystem, "a subsystem of the system 56 whose numbers have one text")
        }
    }
    for number in [0, 1, 3, 255, 256, 16382, 16383] {
        same(machText(code(56, 4094, number)), unknownCode, "the subsystem before its last has numbered texts and none of its own")
        same(machText(code(56, 4095, number)), unknownCode, "and so has its last")
        same(machText(code(56, 9, number)), unknownCode, "and its subsystem 9")
    }
    same(machText(Int(Int32(truncatingIfNeeded: code(56, 2000, 1)))), unknownSubsystem, "such a subsystem as a code below zero")
    same(machText((1 << 32) | code(56, 17, 0)), unknownSubsystem, "and beyond 32 bits")
    same(machText((1 << 32) | code(56, 4094, 7)), unknownCode, "the subsystem before the last beyond 32 bits")
    same(made(nil, code: code(56, 17, 0), domain: NSMachErrorDomain).description,
         "Error Domain=NSMachErrorDomain Code=\(code(56, 17, 0)) \"\(unknownSubsystem)\"", "and through description")
    same(machText(code(56, 0, 700)), "(iokit/common) general error", "a number past 255 with a text of its own")
    same(machText(code(56, 0, 699)), unknownCode, "the number before the first of them")
    same(machText(code(56, 2, 2000)), "(iokit/firewire) device offline, please close device object", "a number far from the others of its subsystem")
    same(machText(code(0, 1, 11217)), "(server/execd) could not find file to run", "a number of the subsystem 1 of the kernel")
    for number in [-16384, -401, -400, -99, -1] {
        check(machText(number) == nil, "a code below zero recorded without a text")
    }
    same(machText(-310), unknownCode, "a code below zero between two with a text of their own")
    // Recorded by (h) for the pairs it read, and otherwise what the spec memo states under N16.
    for number in [256, 300, 16382] {
        same(machText(code(0, 0, number)), unknownCode, "a number of a subsystem with texts past those recorded")
        same(machText(code(2, 0, number)), unknownCode, "of another system")
        same(machText(code(0, 4, number)), "(operating system/?) unknown subsystem error", "of a subsystem whose numbers are not read")
        check(machText(code(5, 0, number)) == nil, "of a system without texts")
    }
    for subsystem in [17, 2000, 4094] {
        same(machText(code(0, subsystem, 1)), "(operating system/?) unknown subsystem error", "a subsystem between those recorded, which agree")
        same(machText(code(55, subsystem, 16383)), "(libkern/?) unknown subsystem error", "of a system past 31 bits")
        check(machText(code(5, subsystem, 1)) == nil && machText(code(63, subsystem, 1)) == nil, "of a system without texts")
    }
    for code in [-98, -401, -100_000, Int(Int32.min)] {
        same(mach(code), notCompleted + " (Mach error \(code).)", "a code below zero outside those recorded with a text")
    }
    same(machText(Int(Int32(truncatingIfNeeded: code(56, 1, 97)))), "(iokit/usb) pipe ref not recognized", "a code below zero is read by its low 32 bits")
    same(machText((1 << 32) | code(1, 0, 0)), unknownCode, "a code beyond 32 bits of another subsystem")
    same(machText((1 << 32) | code(56, 1, 97)), "(iokit/usb) pipe ref not recognized", "and of another system")
    same(mach((3 << 32) | code(5, 0, 0)), notCompleted + " (Mach error \((3 << 32) | code(5, 0, 0)).)", "and of a system without texts")
    same(machText(-(1 << 32) - 100), "(ipc/send) unknown error", "a code below zero beyond 32 bits is read by its low bits too")
    let kernel = made(nil, code: 6, domain: NSMachErrorDomain)
    check(kernel.localizedFailureReason == nil && kernel.localizedRecoverySuggestion == nil, "a Mach code has no reason and no suggestion")
    same(kernel.description, "Error Domain=NSMachErrorDomain Code=6 \"(os/kern) resource shortage\"", "the description of a Mach error")
    same(made([NSLocalizedDescriptionKey: "OWN"], code: 256, domain: NSCocoaErrorDomain).localizedDescription, "OWN",
         "the user info wins over the system's description")
    same(made([NSLocalizedFailureReasonErrorKey: "OWN."], code: 13, domain: NSPOSIXErrorDomain).localizedDescription, notCompleted + " OWN.",
         "for a POSIX error number too")
    same(made([NSLocalizedDescriptionKey: "OWN"], code: 4, domain: NSCocoaErrorDomain).localizedDescription, "OWN", "the user info wins over the system's text")
    let domain = NSPOSIXErrorDomain + ".tests"
    NSError.setUserInfoValueProvider(forDomain: domain) { _, key in key == NSLocalizedFailureReasonErrorKey ? "PROVIDED" : nil }
    same(made(nil, code: 2, domain: domain).localizedDescription, notCompleted + " PROVIDED", "a provider's reason in the description")
    NSError.setUserInfoValueProvider(forDomain: domain, provider: nil)
}

// Equality of the user info.
do {
    let one: [String: Any] = ["a": [1, 2], "d": ["k": "v"], "s": "x", "e": made(nil, code: 1)]
    check(made(one) == made(one), "collections and errors compare by their contents")
    check(made(one) != made(one.merging(["a": [1, 3]]) { $1 }) && made(one) != made(one.merging(["d": ["k": "w"]]) { $1 }) && made(one) != made(one.merging(["x": 1]) { $1 }),
          "and differ where the contents do")
    let object = Attempter()
    check(made(["o": object]) == made(["o": object]) && made(["o": object]) != made(["o": Attempter()]), "objects compare as isEqual says")
    same(made(one).hash, made(nil).hash, "the hash leaves the user info out")
    check(made(nil).hash != made(nil, code: 4).hash, "and holds the code")
}

// underlyingErrors keeps only errors.
do {
    let inner = made(nil, code: 1)
    let error = made([NSUnderlyingErrorKey: Plain.second, NSMultipleUnderlyingErrorsKey: [inner, "text", 5, Plain.first] as [Any]])
    let found = error.underlyingErrors
    same(found.count, 3, "the values that are no errors are left out")
    check(found.first as? Plain == .second && (found[1] as NSError) === inner && found[2] as? Plain == .first, "the single one first, then the array in its order")
    same(made([NSMultipleUnderlyingErrorsKey: "text"]).underlyingErrors.count, 0, "a value that is no array")
}

// The string members the probes are written with.
do {
    let literal: NSString = "h\u{E9}llo"
    same(literal as String, "h\u{E9}llo", "an NSString from a literal")
    same(NSString(string: "a\u{1F600}b") as String, "a\u{1F600}b", "NSString.init(string:)")
    same(NSString(string: "").length, 0, "of an empty string")
    check(NSString(string: "x").isEqual("x" as NSString) && NSString(string: literal as String) !== literal, "it is another, equal string")
    same("a.b.a".replacingOccurrences(of: "a", with: "xy"), "xy.b.xy", "replacingOccurrences")
    same("aaa".replacingOccurrences(of: "aa", with: "X"), "Xa", "occurrences do not overlap")
    same("abc".replacingOccurrences(of: "", with: "X"), "abc", "an empty target occurs nowhere")
    same("abc".replacingOccurrences(of: "abcd", with: "X"), "abc", "a target longer than the string")
    same("abc".replacingOccurrences(of: "b", with: ""), "ac", "an empty replacement")
    same("a\r\nb".replacingOccurrences(of: "\r", with: ""), "a\nb", "remove CR inside a line ending")
    same("a\r\nb".replacingOccurrences(of: "\n", with: "|"), "a\r|b", "replace LF inside a line ending")
    same("\r\r\nb".replacingOccurrences(of: "\r\n", with: "|"), "\r|b", "match CRLF after a lone CR")
    same("e\u{301}e".replacingOccurrences(of: "e", with: "x"), "e\u{301}x", "preserve combining sequences")
    same("é".replacingOccurrences(of: "e\u{301}", with: "x"), "x", "match canonical equivalents")
    let text = "a-a-a"
    same(text.replacingOccurrences(of: "a", with: "b", range: text.index(after: text.startIndex)..<text.endIndex), "a-b-b", "inside a range")
    same(text.dropFirst(2).replacingOccurrences(of: "a", with: "b"), "b-b", "of a Substring")
    same("K=12 z=3".replacingOccurrences(of: "([a-z])=([0-9]+)", with: "$2:$1", options: [.regularExpression, .caseInsensitive]),
         "12:K 3:z", "regex captures preserve case")
    same("aaa-b".replacingOccurrences(of: "a+", with: "[$0]", options: [.regularExpression, .anchored]), "[aaa]-b", "anchored whole match")
    same("-aa".replacingOccurrences(of: "a+", with: "x", options: [.regularExpression, .anchored]), "-aa", "no prefix match")
    same("abc".replacingOccurrences(of: "x*", with: "-", options: .regularExpression), "-a-b-c-", "empty matches")
    same("a(b".replacingOccurrences(of: "(", with: "-", options: .regularExpression), "a(b", "invalid expression")
    same(text.dropFirst().replacingOccurrences(of: "a+", with: "x", options: .regularExpression,
                                               range: text.index(text.startIndex, offsetBy: 3)..<text.endIndex), "-a-x", "regex range in substring")
    func place(_ found: Range<String.Index>?, in string: String) -> [Int]? {
        found.map { [string.distance(from: string.startIndex, to: $0.lowerBound), string.distance(from: string.startIndex, to: $0.upperBound)] }
    }
    same(place("abcabc".range(of: "bc"), in: "abcabc"), [1, 3], "range(of:) is the first occurrence")
    same(place("abc".range(of: "abc"), in: "abc"), [0, 3], "the whole string")
    same(place("abc".range(of: "c"), in: "abc"), [2, 3], "at the end")
    check("abc".range(of: "") == nil && "".range(of: "") == nil, "an empty string occurs nowhere")
    check("abc".range(of: "abcd") == nil && "abc".range(of: "x") == nil && "".range(of: "a") == nil, "a string that does not occur")
    same(place("aab".range(of: "ab"), in: "aab"), [1, 3], "an occurrence that starts inside a failed one")
    same(place("h\u{E9}llo-9".range(of: "9"), in: "h\u{E9}llo-9"), [6, 7], "after a character of two code units")
    same(place(text.range(of: "a", range: text.index(after: text.startIndex)..<text.endIndex), in: text), [2, 3], "inside a range")
    check(text.range(of: "a-a", range: text.index(after: text.startIndex)..<text.index(before: text.endIndex)) == nil, "an occurrence that passes the end of the range")
    same(place("abcabc".range(of: "bc", options: .backwards), in: "abcabc"), [4, 6], "backwards: the last occurrence")
    same(place(text.range(of: "a-a", options: .backwards), in: text), [2, 5], "backwards: the last of overlapping occurrences")
    same(place(text.range(of: "a", options: .backwards, range: text.startIndex..<text.index(before: text.endIndex)), in: text), [2, 3], "backwards inside a range")
    check("abc".range(of: "x", options: .backwards) == nil && "abc".range(of: "", options: .backwards) == nil, "backwards: no occurrence, an empty string")
    let part = text.dropFirst(2)
    check(part.range(of: "a-a") == part.startIndex..<part.endIndex && part.range(of: "a" as Substring) == part.startIndex..<part.index(after: part.startIndex),
          "of a Substring, and with one")
}

print("checks: \(checks)")
