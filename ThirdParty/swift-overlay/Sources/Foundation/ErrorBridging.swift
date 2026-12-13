// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2014 - 2017 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// How a Swift Error becomes an NSError and an NSError an Error, the protocols CustomNSError and
// RecoverableError with their default members, and the localized description of every Error. Adapted
// from swiftlang/swift, tag swift-5.4-RELEASE, `stdlib/public/Darwin/Foundation/NSError.swift`: the
// two functions the compiler calls, the default user info of an error with the provider that is set
// for the domain of a bridged error, the domain and code of a CustomNSError, the conformances of
// NSError and CFError to Error, the recovery attempter, and the two protocols. Changed by Nashi: the
// user info is the object an NSError's slot holds (ErrorUserInfo) and the provider is set in Nashi's
// table (ErrorProviders), both of Sources/Foundation/Error/NSError.swift; a CocoaError gives its own
// user info; and the attempter calls the method of the delegate's selector itself.
//
// What the runtime reads of these has no documentation page and is known from Apple's published
// sources (docs/spec/Foundation/NSError.md, D28 to D40):
//
// - swiftlang/swift, stdlib/public/core/ErrorType.swift: the requirements of Error (`_domain`,
//   `_code`, `_userInfo`, `_getEmbeddedNSError()`), which the runtime reads when it makes an
//   Error an NSError.
// - swiftlang/swift, stdlib/public/runtime/ErrorObject.mm: the runtime finds, by their names in
//   the process, the conformance of Core Foundation's error type to Error and the function
//   `_getErrorDefaultUserInfo` of Foundation.

import ObjectiveC
import FoundationEssentials

extension NSError: Error {
    public var _domain: String { domain }

    public var _code: Int { code }

    public var _userInfo: AnyObject? { __userInfo as AnyObject }

    /// An NSError is its own NSError: the runtime wraps nothing.
    public func _getEmbeddedNSError() -> AnyObject? { self }
}

/// The same object under the name of Core Foundation; the runtime uses this conformance for
/// every NSError that holds no Swift value.
extension CFError: Error {
    private var error: NSError { unsafeBitCast(self, to: NSError.self) }

    public var _domain: String { error.domain }

    public var _code: Int { error.code }

    public var _userInfo: AnyObject? { error.__userInfo as AnyObject }

    public func _getEmbeddedNSError() -> AnyObject? { self }
}

/// What an Objective-C method that reports failure without an error is taken to have thrown.
internal enum _GenericObjCError: Error {
    case nilError
}

/// Called by the compiler where an NSError of Objective-C becomes an Error.
public func _convertNSErrorToError(_ error: NSError?) -> any Error {
    error ?? _GenericObjCError.nilError
}

/// Called by the compiler for `error as NSError`.
public func _convertErrorToNSError(_ error: any Error) -> NSError {
    unsafeDowncast(_bridgeErrorToNSError(error), to: NSError.self)
}

extension Error where Self: CustomNSError {
    public var _domain: String { Self.errorDomain }

    public var _code: Int { errorCode }
}

extension Error where Self: CustomNSError, Self: RawRepresentable, Self.RawValue: FixedWidthInteger {
    public var _code: Int { errorCode }
}

/// Answers for the error of a bridged domain what the protocols of its Swift value give.
@Sendable
private func bridgedValue(_ error: any Error, _ key: String) -> Any? {
    switch key {
    case NSLocalizedDescriptionKey:
        return (error as? any LocalizedError)?.errorDescription
    case NSLocalizedFailureReasonErrorKey:
        return (error as? any LocalizedError)?.failureReason
    case NSLocalizedRecoverySuggestionErrorKey:
        return (error as? any LocalizedError)?.recoverySuggestion
    case NSHelpAnchorErrorKey:
        return (error as? any LocalizedError)?.helpAnchor
    case NSLocalizedRecoveryOptionsErrorKey:
        return (error as? any RecoverableError)?.recoveryOptions
    case NSRecoveryAttempterErrorKey:
        return error is any RecoverableError ? ErrorRecoveryAttempter() : nil
    default:
        return nil
    }
}

/// The user info of an Error that states none, which the runtime asks for once when it makes
/// the error an NSError. Outside the Cocoa domain the localized strings and the recovery are
/// left to a provider, set for the domain unless it has one; in the Cocoa domain, which takes
/// no provider, they are written into the dictionary. A CocoaError, a structure of
/// swift-foundation that is not a CustomNSError, gives its own user info.
public func _getErrorDefaultUserInfo<T: Error>(_ error: T) -> AnyObject? {
    let domain = error._domain
    var entries = (error as? any CustomNSError)?.errorUserInfo ?? (error as? CocoaError)?.userInfo ?? [:]
    if error is CocoaError, let keys = entries["NSURLKeysOfUnsetValuesKey"] as? [URLResourceKey] {
        entries["NSURLKeysOfUnsetValuesKey"] = keys.map { $0._bridgeToObjectiveC() } as NSArray
    }
    if domain != NSCocoaErrorDomain {
        ErrorProviders.setUnlessPresent(bridgedValue, for: domain)
    } else {
        if let localized = error as? any LocalizedError {
            // Only a member that has a value is written: an entry of errorUserInfo stays
            // where the member is nil.
            if let description = localized.errorDescription {
                entries[NSLocalizedDescriptionKey] = description
            }
            if let reason = localized.failureReason {
                entries[NSLocalizedFailureReasonErrorKey] = reason
            }
            if let suggestion = localized.recoverySuggestion {
                entries[NSLocalizedRecoverySuggestionErrorKey] = suggestion
            }
            if let anchor = localized.helpAnchor {
                entries[NSHelpAnchorErrorKey] = anchor
            }
        }
        if let recoverable = error as? any RecoverableError {
            entries[NSLocalizedRecoveryOptionsErrorKey] = recoverable.recoveryOptions
            entries[NSRecoveryAttempterErrorKey] = ErrorRecoveryAttempter()
        }
    }
    return ErrorUserInfo(entries)
}

/// The recovery attempter of a bridged RecoverableError: it hands each of the two messages of
/// https://developer.apple.com/documentation/foundation/nserrorrecoveryattempting to the
/// Swift value of the error it is given.
internal final class ErrorRecoveryAttempter: NSObject {
    private func recoverable(_ error: NSError, _ member: String) -> any RecoverableError {
        guard let recoverable = error as any Error as? any RecoverableError else {
            fatalError("\(member): the error must be one made of a RecoverableError")
        }
        return recoverable
    }

    override func attemptRecovery(fromError error: NSError, optionIndex recoveryOptionIndex: Int) -> Bool {
        recoverable(error, "attemptRecovery(fromError:optionIndex:)").attemptRecovery(optionIndex: recoveryOptionIndex)
    }

    /// Tells the delegate the outcome by the method of its selector, which takes whether the
    /// recovery succeeded and the context.
    override func attemptRecovery(fromError error: NSError, optionIndex recoveryOptionIndex: Int, delegate: Any?,
                                  didRecoverSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) {
        let member = "attemptRecovery(fromError:optionIndex:delegate:didRecoverSelector:contextInfo:)"
        recoverable(error, member).attemptRecovery(optionIndex: recoveryOptionIndex) { success in
            guard let delegate, let didRecoverSelector else {
                return
            }
            let receiver = delegate as AnyObject
            typealias DidRecover = @convention(c) (AnyObject, Selector, ObjCBool, UnsafeMutableRawPointer?) -> Void
            guard let method = class_getMethodImplementation(type(of: receiver), didRecoverSelector) else {
                fatalError("\(member): the delegate must implement the method of the selector")
            }
            unsafeBitCast(method, to: DidRecover.self)(receiver, didRecoverSelector, ObjCBool(success), contextInfo)
        }
    }
}

public protocol CustomNSError: Error {
    static var errorDomain: String { get }
    var errorCode: Int { get }
    var errorUserInfo: [String : Any] { get }
}

extension CustomNSError {
    public static var errorDomain: String { String(reflecting: self) }

    public var errorCode: Int { _getDefaultErrorCode(self) }

    /// D26: the default dictionary is empty.
    public var errorUserInfo: [String : Any] { [:] }
}

extension CustomNSError where Self: RawRepresentable, Self.RawValue: FixedWidthInteger {
    /// The raw value; an unsigned one by its bits.
    public var errorCode: Int {
        if Self.RawValue.isSigned {
            return numericCast(rawValue)
        }
        let unsigned: UInt = numericCast(rawValue)
        return Int(bitPattern: unsigned)
    }
}

public protocol RecoverableError: Error {
    var recoveryOptions: [String] { get }
    func attemptRecovery(optionIndex recoveryOptionIndex: Int, resultHandler handler: @escaping (Bool) -> Void)
    func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool
}

extension RecoverableError {
    public func attemptRecovery(optionIndex recoveryOptionIndex: Int, resultHandler handler: @escaping (Bool) -> Void) {
        handler(attemptRecovery(optionIndex: recoveryOptionIndex))
    }
}

extension Error {
    public var localizedDescription: String { (self as NSError).localizedDescription }
}
