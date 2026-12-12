// SPDX-License-Identifier: Apache-2.0
// How a Swift Error becomes an NSError and an NSError an Error
// (docs/spec/Foundation/NSError.md, D28 to D40). None of what is here has a documentation page;
// all of it is known from Apple's published sources (PROMPT.md §2.1 item 1):
//
// - swiftlang/swift, stdlib/public/core/ErrorType.swift: the requirements of Error (`_domain`,
//   `_code`, `_userInfo`, `_getEmbeddedNSError()`), which the runtime reads when it makes an
//   Error an NSError.
// - swiftlang/swift, stdlib/public/runtime/ErrorObject.mm: the runtime finds, by their names in
//   the process, the conformance of Core Foundation's error type to Error and the function
//   `_getErrorDefaultUserInfo` of Foundation.
//
// The two functions the compiler calls, the default user info of an error, the provider that is
// set for the domain of a bridged error, the domain and code of a CustomNSError, the conformances
// to Error and the recovery attempter are adapted from the Foundation overlay as Apple published
// it (swiftlang/swift, swift-5.4-RELEASE, stdlib/public/Darwin/Foundation/NSError.swift); the
// record is in THIRD_PARTY_NOTICES.md.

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
