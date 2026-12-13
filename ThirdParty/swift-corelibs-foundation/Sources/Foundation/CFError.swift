// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2006-2019, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// Where an error looks for the value of a key, its localized description, failure reason and recovery
// suggestion, its equality, its description and its hash. Adapted from
// swiftlang/swift-corelibs-foundation at the tag swift-6.4.3-RELEASE: `_CFErrorCopyUserInfoKey`,
// `_CFErrorCreateLocalizedDescription`, `_CFErrorCreateLocalizedFailureReason`,
// `_CFErrorCreateLocalizedRecoverySuggestion`, `__CFErrorEqual`, `__CFErrorHash`,
// `_CFErrorFormatDebugDescriptionAux` and `userInfoKeyValueShow` of
// `Sources/CoreFoundation/CFError.c`. Changed by Nashi: written in Swift, as members of NSError;
// a value that must be a string and is none, and an error without a domain where one is needed, end
// the process; an error without a domain equals only itself; the entries of the user info are shown
// in the order of their keys; and what the system knows of its domains is asked after the provider
// (SystemErrorDomains). The class NSError is Nashi's, in Sources/Foundation/Error. What an error
// answers is in docs/spec/Foundation/NSError.md.

import ObjectiveC
import FoundationEssentials

private let notCompleted = "The operation couldn\u{2019}t be completed."

extension NSError {
    // MARK: Values

    /// What the user info holds for a key or, without an entry, what the domain answers.
    internal func value(_ key: String) -> Any? {
        userInfo[key] ?? providedValue(key)
    }

    /// What the provider of the domain answers for a key and, where it answers nothing, what
    /// the system knows of the domain. No lock is held during the call.
    internal func providedValue(_ key: String) -> Any? {
        let domain = self.domain
        if let provider = ErrorProviders.provider(for: domain), let answer = provider(self, key) {
            return answer
        }
        return SystemErrorDomains.value(for: key, domain: domain, code: code, userInfo: userInfo)
    }

    internal func makeLocalizedDescription() -> String {
        requireDomain("localizedDescription")
        // Twice for the description and the failure: first what the user info holds, then what
        // the provider of the domain answers, so that an entry wins over a provider.
        for provided in [false, true] {
            if let description = provided ? providedValue(NSLocalizedDescriptionKey) : userInfo[NSLocalizedDescriptionKey] {
                return string(description, "localizedDescription", NSLocalizedDescriptionKey)
            }
            if let failure = provided ? providedValue(NSLocalizedFailureErrorKey) : userInfo[NSLocalizedFailureErrorKey] {
                let text = string(failure, "localizedDescription", NSLocalizedFailureErrorKey)
                guard let reason = value(NSLocalizedFailureReasonErrorKey) else {
                    return text
                }
                return text + " " + ErrorText.of(reason)
            }
        }
        if let reason = value(NSLocalizedFailureReasonErrorKey) {
            return notCompleted + " " + ErrorText.of(reason)
        }
        let name = SystemErrorDomains.localizedName(of: domain)
        if let description = value(errorDescriptionKey) {
            return notCompleted + " (\(name) error \(code) - \(ErrorText.of(description)))"
        }
        return notCompleted + " (\(name) error \(code).)"
    }

    internal func makeLocalizedFailureReason() -> String? {
        requireDomain("localizedFailureReason")
        return value(NSLocalizedFailureReasonErrorKey).map { string($0, "localizedFailureReason", NSLocalizedFailureReasonErrorKey) }
    }

    // MARK: Equality

    /// Equal are two errors of the same code, domain and user info; an error without a domain
    /// equals only itself.
    internal func equals(_ object: AnyObject?) -> Bool {
        guard let other = object as? NSObject, other.isKind(of: NSError.self) else {
            return false
        }
        let error = unsafeDowncast(other, to: NSError.self)
        if error === self {
            return true
        }
        if !hasDomain || !error.hasDomain {
            return false
        }
        return code == error.code && domain == error.domain && ErrorValues.equal(userInfo, error.userInfo)
    }

    // MARK: Description

    /// `Error Domain=<domain> Code=<code> "<text>"`, then the debug description between
    /// parentheses where it is another text, then the user info between braces, its entries
    /// in the order of their keys. The text is the first there is of: the description that is
    /// not localized, the debug description, the localized description, the failure reason.
    internal func describe(depth: Int = 0) -> String {
        var debug = value(NSDebugDescriptionErrorKey).map(ErrorText.of)
        var text = value(errorDescriptionKey).map(ErrorText.of)
        if text == nil {
            text = debug
            debug = nil
            if text == nil {
                text = (value(NSLocalizedDescriptionKey) ?? value(NSLocalizedFailureReasonErrorKey)).map(ErrorText.of)
            }
        }
        var result = "Error Domain=\(domain) Code=\(code) \"\(text ?? "(null)")\""
        if let text, let debug, !debug.isEmpty, debug != text {
            result += " (\(debug))"
        }
        let held = userInfo
        guard !held.isEmpty else {
            return result
        }
        // An underlying error is shown inside its outer error three levels deep.
        guard depth < 3 else {
            return result + " UserInfo=\(ErrorText.address(of: __userInfo as AnyObject)) (not displayed)"
        }
        var entries: [String] = []
        for (key, value) in held.sorted(by: { $0.key < $1.key }) {
            if key == NSUnderlyingErrorKey, let underlying = value as? any Error {
                let error = underlying as NSError
                entries.append("\(key)=\(ErrorText.address(of: error)) {\(error.describe(depth: depth + 1))}")
            } else if key == "NSInvalidValue", domain == NSCocoaErrorDomain, code == 2048 {
                entries.append("\(key)=\(ErrorText.invalidFormattingValue(value))")
            } else {
                entries.append("\(key)=\(ErrorText.of(value))")
            }
        }
        return result + " UserInfo={" + entries.joined(separator: ", ") + "}"
    }
}

@_cdecl("_NashiErrorLocalizedRecoverySuggestion")
internal func errorLocalizedRecoverySuggestion(_ error: NSError) -> NSString? {
    error.value(NSLocalizedRecoverySuggestionErrorKey).map { error.string($0, "localizedRecoverySuggestion", NSLocalizedRecoverySuggestionErrorKey)._bridgeToObjectiveC() }
}

/// Made of the domain and the code alone.
@_cdecl("_NashiErrorHash")
internal func errorHash(_ error: NSError) -> UInt {
    UInt(bitPattern: error.domain.hashValue &+ error.code)
}
