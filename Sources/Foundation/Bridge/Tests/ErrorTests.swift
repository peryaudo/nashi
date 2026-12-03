// SPDX-License-Identifier: Apache-2.0

// Tests of NSError and the bridge of a Swift Error on the Nashi target (Sources/Foundation/Error)
// beside the probes of Foundation/NSError, which judge everything the oracle recorded: the
// selectors, the choices the spec memo names as unobserved, the calls that end the process, and
// what the compiler accepts. They lie in this target because it is the one of Foundation that
// the package holds; they share its one build of the modules (FrameworkBuild.swift).

import Foundation
import XCTest

private let errorPrograms = repository.appendingPathComponent("Sources/Foundation/Error/Tests/Programs")

final class ErrorTests: XCTestCase {
    /// The selectors on a plain and on a bridged error, an error made by init(), the functions
    /// the compiler calls, the provider of a bridged domain, both methods of the recovery
    /// attempter, the description, the system domains, equality, and the string members.
    func testSelectorsBridgeAttempterDescriptionDomainsAndEquality() throws {
        try expectChecks(104, of: try FrameworkBuild.made().program("Errors", in: errorPrograms))
    }

    /// A call that breaks a precondition the spec memo states ("Ended the process") ends the
    /// process in that call, with a message that names the member, and is not an unimplemented
    /// member.
    func testBrokenPreconditionsEndTheProcess() throws {
        let program = try FrameworkBuild.made().program("Errors", in: errorPrograms)
        func string(_ member: String, _ key: String) -> String { "NSError.\(member): the value for \(key) must be a string" }
        let options = "NSError.localizedRecoveryOptions: the value for NSLocalizedRecoveryOptionsErrorKey must be an array of strings"
        func domain(_ member: String) -> String { "NSError.\(member): the error must have a domain, and one made by init() has none" }
        let cases = [("description-int", string("localizedDescription", "NSLocalizedDescription")),
                     ("description-array", string("localizedDescription", "NSLocalizedDescription")),
                     ("description-selector", string("localizedDescription", "NSLocalizedDescription")),
                     ("failure-int", string("localizedDescription", "NSLocalizedFailure")),
                     ("reason-int", string("localizedFailureReason", "NSLocalizedFailureReason")),
                     ("suggestion-int", string("localizedRecoverySuggestion", "NSLocalizedRecoverySuggestion")),
                     ("help-int", string("helpAnchor", "NSHelpAnchor")),
                     ("options-string", options), ("options-mixed", options),
                     ("provider-description-int", string("localizedDescription", "NSLocalizedDescription")),
                     ("provider-options-string", options),
                     ("init-description", domain("localizedDescription")), ("init-reason", domain("localizedFailureReason")),
                     ("init-description-selector", domain("localizedDescription")),
                     ("attempter-plain", "attemptRecovery(fromError:optionIndex:): the error must be one made of a RecoverableError"),
                     ("attempter-plain-delegate",
                      "attemptRecovery(fromError:optionIndex:delegate:didRecoverSelector:contextInfo:): the error must be one made of a RecoverableError")]
        for (argument, message) in cases {
            let ended = try execute([program.path, argument], seconds: 120)
            XCTAssertTrue(ended.signalled, "\(argument): status \(ended.status)")
            XCTAssertEqual(ended.output, "", argument)
            XCTAssertTrue(ended.errors.contains("Fatal error: " + message), "\(argument): \(ended.errors)")
            XCTAssertFalse(ended.errors.contains("unimplemented API"), "\(argument): \(ended.errors)")
        }
        try expectUnimplemented("StringProtocol.replacingOccurrences(of:with:options:range:)", of: program, reaching: "replace-options")
    }

    /// A code of a system domain whose text Nashi does not hold is an unimplemented member,
    /// never the default description or nil: a Cocoa code, a member the oracle did not record
    /// for a code it recorded another of, a POSIX error number up to the last and a number
    /// below 1, and every Mach code but the recorded one.
    func testSystemDomainTextsThatAreNotHeldAreUnimplemented() throws {
        let program = try FrameworkBuild.made().program("Errors", in: errorPrograms)
        let cases = [("posix-reason", "NSError.localizedFailureReason"), ("posix-description", "NSError.localizedFailureReason"),
                     ("posix-last", "NSError.localizedFailureReason"), ("posix-zero", "NSError.localizedFailureReason"),
                     ("posix-negative", "NSError.localizedFailureReason"), ("posix-text", "NSError.localizedDescription"),
                     ("cocoa-description", "NSError.localizedDescription"), ("cocoa-description-suggestion-alone", "NSError.localizedDescription"),
                     ("cocoa-reason", "NSError.localizedFailureReason"), ("cocoa-suggestion", "NSError.localizedRecoverySuggestion"),
                     ("mach-description", "NSError.localizedDescription"), ("mach-unknown", "NSError.localizedDescription")]
        for (argument, api) in cases {
            try expectUnimplemented(api, of: program, reaching: argument)
        }
    }

    /// The declarations have the types the documentation states, a subclass written in Swift
    /// overrides the members Objective-C declares, and what the documentation does not declare
    /// is refused.
    func testDeclarationsHaveTheDocumentedSwiftTypes() throws {
        let frameworks = try FrameworkBuild.made()
        let accepted = try frameworks.typeCheck("""
            import Foundation
            func conforms<T: NSObject & NSCopying & NSSecureCoding & NSCoding & Error & Sendable & Hashable & CVarArg & CustomStringConvertible & CustomDebugStringConvertible>(_: T.Type) {}
            conforms(NSError.self)
            let make: (String, Int, [String: Any]?) -> NSError = NSError.init(domain:code:userInfo:)
            let error = NSError(domain: NSCocoaErrorDomain, code: 1)
            let empty: NSError = NSError()
            let read: (String, Int, [String: Any], String, String?, String?, [String]?, Any?, String?, [any Error]) =
                (error.domain, error.code, error.userInfo, error.localizedDescription, error.localizedFailureReason, error.localizedRecoverySuggestion,
                 error.localizedRecoveryOptions, error.recoveryAttempter, error.helpAnchor, error.underlyingErrors)
            let provider: (@Sendable (any Error, String) -> Any?)? = NSError.userInfoValueProvider(forDomain: "d")
            NSError.setUserInfoValueProvider(forDomain: "d", provider: provider)
            NSError.setUserInfoValueProvider(forDomain: "d")
            let keys: [String] = [NSLocalizedDescriptionKey, NSLocalizedFailureReasonErrorKey, NSLocalizedRecoverySuggestionErrorKey, NSLocalizedRecoveryOptionsErrorKey,
                                  NSRecoveryAttempterErrorKey, NSHelpAnchorErrorKey, NSLocalizedFailureErrorKey, NSDebugDescriptionErrorKey, NSUnderlyingErrorKey,
                                  NSMultipleUnderlyingErrorsKey, NSStringEncodingErrorKey, NSURLErrorKey, NSFilePathErrorKey]
            let domains: [String] = [NSCocoaErrorDomain, NSPOSIXErrorDomain, NSOSStatusErrorDomain, NSMachErrorDomain]
            let aliases: (NSError.UserInfoKey.Type, NSErrorDomain.Type) = (NSString.self, NSString.self)
            final class Sub: NSError, @unchecked Sendable {
                override var domain: String { "sub" }
                override var code: Int { 1 }
                override var localizedDescription: String { "sub" }
                override var localizedFailureReason: String? { nil }
                override var localizedRecoverySuggestion: String? { nil }
                override var localizedRecoveryOptions: [String]? { nil }
                override var recoveryAttempter: Any? { nil }
                override var helpAnchor: String? { nil }
            }
            let sub = Sub(domain: "d", code: 2, userInfo: nil)
            enum E: CustomNSError, LocalizedError, RecoverableError {
                case a
                var recoveryOptions: [String] { [] }
                func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool { false }
            }
            let custom: (String, Int, [String: Any], String) = (E.errorDomain, E.a.errorCode, E.a.errorUserInfo, E.a.localizedDescription)
            E.a.attemptRecovery(optionIndex: 0) { (_: Bool) in }
            let bridged: NSError = E.a as NSError
            let back: (any Error, E?) = (error as any Error, (bridged as any Error) as? E)
            func thrown() throws { throw error }
            do { try thrown() } catch let caught as NSError { _ = caught } catch {}
            let object: AnyObject = NSObject()
            let attempted: Bool? = object.attemptRecovery?(fromError: error, optionIndex: 0)
            _ = (make, empty, read, keys, domains, aliases, sub, custom, back, attempted)

            """, name: "error-accepted")
        XCTAssertEqual(accepted.status, 0, accepted.everything)
        XCTAssertEqual(accepted.everything, "")
        for line in ["NSError(domain: \"d\")", "NSError(code: 1)", "NSError(domain: \"d\", code: 1, userInfo: [1: 2])", "NSError(domain: \"d\", code: 1).userInfo = [:]",
                     "NSError(domain: \"d\", code: 1).domain = \"e\"", "NSError.setUserInfoValueProvider(forDomain: \"d\") { (_: String) in nil }",
                     "{ struct S: RecoverableError {} }", "{ struct S: RecoverableError { var recoveryOptions: [String] { [] } } }",
                     "{ final class C: NSError { override var userInfo: [String: Any] { [:] } } }"] {
            let ended = try frameworks.typeCheck("import Foundation\n_ = \(line)\n", name: "error-refused")
            XCTAssertEqual(ended.status, 1, "\(line)\n\(ended.everything)")
            XCTAssertTrue(ended.errors.contains("error:"), "\(line)\n\(ended.errors)")
        }
    }
}
