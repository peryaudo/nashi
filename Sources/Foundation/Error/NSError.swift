// SPDX-License-Identifier: Apache-2.0
// The Swift half of the error class, from
// https://developer.apple.com/documentation/foundation/nserror and the pages of its members,
// with the keys of its user info and the four domains of the system, and with the answers of
// the oracle (docs/spec/Foundation/NSError.md). The class itself is declared in NSError.h and
// its storage is in ErrorSupport.m, whose methods ask the functions at the end of this file.
// LocalizedError is not here: the target takes it from FoundationEssentials.
//
// How the localized description and `description` are put together, the order in which the keys are
// looked up, the failure reason, the recovery suggestion, equality and the hash are in
// ThirdParty/swift-corelibs-foundation/Sources/Foundation/CFError.swift; the protocols CustomNSError
// and RecoverableError, the bridging between Error and NSError and the localized description of
// every Error are in ThirdParty/swift-overlay/Sources/Foundation/ErrorBridging.swift.
//
// A member here may be working on the object the Swift runtime makes of a Swift error, whose
// class answers `domain`, `code` and the user info itself; they are read by their messages.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

// PropertyList.md D11, E1. The CocoaError value already holds the user info.
public typealias NSErrorPointer = AutoreleasingUnsafeMutablePointer<NSError?>?

extension CocoaError {
    public var errorCode: Int { code.rawValue }
}

public typealias NSErrorDomain = NSString

public let NSCocoaErrorDomain: String = "NSCocoaErrorDomain"
public let NSPOSIXErrorDomain: String = "NSPOSIXErrorDomain"
public let NSOSStatusErrorDomain: String = "NSOSStatusErrorDomain"
public let NSMachErrorDomain: String = "NSMachErrorDomain"

// docs/spec/Foundation/NSError.md, First app inventory follow-up.
public let NSUserCancelledError: Int = CocoaError.Code.userCancelled.rawValue

public let NSLocalizedDescriptionKey: String = "NSLocalizedDescription"
public let NSLocalizedFailureReasonErrorKey: String = "NSLocalizedFailureReason"
public let NSLocalizedRecoverySuggestionErrorKey: String = "NSLocalizedRecoverySuggestion"
public let NSLocalizedRecoveryOptionsErrorKey: String = "NSLocalizedRecoveryOptions"
public let NSRecoveryAttempterErrorKey: String = "NSRecoveryAttempter"
public let NSHelpAnchorErrorKey: String = "NSHelpAnchor"
public let NSLocalizedFailureErrorKey: String = "NSLocalizedFailure"
public let NSUnderlyingErrorKey: String = "NSUnderlyingError"
public let NSMultipleUnderlyingErrorsKey: String = "NSMultipleUnderlyingErrorsKey"
public let NSStringEncodingErrorKey: String = "NSStringEncoding"
public let NSURLErrorKey: String = "NSURL"
public let NSFilePathErrorKey: String = "NSFilePath"

/// The key of a description that is not localized, which Core Foundation's error names
/// kCFErrorDescriptionKey; it has no constant in Foundation.
internal let errorDescriptionKey = "NSDescription"

/// The user info of an error as the object its slot holds.
internal final class ErrorUserInfo: NSObject {
    let entries: [String: Any]

    init(_ entries: [String: Any]) {
        self.entries = entries
        super.init()
    }
}

extension NSError: NSSecureCoding {}

extension NSError: @unchecked Sendable {}

@_silgen_name("_NashiErrorHasDomain")
private func errorHasDomain(_ error: NSError) -> CInt

extension NSError {
    public typealias UserInfoKey = NSString

    public convenience init(domain: String, code: Int, userInfo dict: [String : Any]? = nil) {
        self.init(__domain: domain, code: code, nashiUserInfo: ErrorUserInfo(dict ?? [:]))
    }

    @nonobjc
    public var userInfo: [String : Any] {
        (__userInfo as? ErrorUserInfo)?.entries ?? [:]
    }

    /// The error under NSUnderlyingErrorKey and then those of the array under
    /// NSMultipleUnderlyingErrorsKey; a value that is no error is left out.
    @nonobjc
    public var underlyingErrors: [any Error] {
        let held = userInfo
        var errors: [any Error] = []
        if let single = held[NSUnderlyingErrorKey] as? any Error {
            errors.append(single)
        }
        if let several = held[NSMultipleUnderlyingErrorsKey] as? [Any] {
            errors += several.compactMap { $0 as? any Error }
        }
        return errors
    }

    @nonobjc
    public class func setUserInfoValueProvider(forDomain errorDomain: String, provider: (@Sendable (any Error, String) -> Any?)? = nil) {
        ErrorProviders.set(provider, for: errorDomain)
    }

    @nonobjc
    public class func userInfoValueProvider(forDomain errorDomain: String) -> (@Sendable (any Error, String) -> Any?)? {
        ErrorProviders.provider(for: errorDomain)
    }

    /// Whether the error has a domain: one made by `init()` has none.
    internal var hasDomain: Bool { errorHasDomain(self) != 0 }

    internal func string(_ value: Any, _ member: String, _ key: String) -> String {
        guard let text = value as? String else {
            fatalError("NSError.\(member): the value for \(key) must be a string")
        }
        return text
    }

    internal func requireDomain(_ member: String) {
        if !hasDomain {
            fatalError("NSError.\(member): the error must have a domain, and one made by init() has none")
        }
    }

    // MARK: The localized members

    fileprivate func makeLocalizedRecoveryOptions() -> [String]? {
        value(NSLocalizedRecoveryOptionsErrorKey).map {
            guard let options = $0 as? [String] else {
                fatalError("NSError.localizedRecoveryOptions: the value for NSLocalizedRecoveryOptionsErrorKey must be an array of strings")
            }
            return options
        }
    }
}

// MARK: What the methods of ErrorSupport.m ask

@_cdecl("_NashiErrorEmptyUserInfo")
internal func errorEmptyUserInfo() -> AnyObject {
    ErrorUserInfo([:])
}

@_cdecl("_NashiErrorDescription")
internal func errorDescription(_ error: NSError) -> NSString {
    error.describe()._bridgeToObjectiveC()
}

@_cdecl("_NashiErrorLocalizedDescription")
internal func errorLocalizedDescription(_ error: NSError) -> NSString {
    return error.makeLocalizedDescription()._bridgeToObjectiveC()
}

@_cdecl("_NashiErrorLocalizedFailureReason")
internal func errorLocalizedFailureReason(_ error: NSError) -> NSString? {
    error.makeLocalizedFailureReason()?._bridgeToObjectiveC()
}

@_cdecl("_NashiErrorLocalizedRecoveryOptions")
internal func errorLocalizedRecoveryOptions(_ error: NSError) -> NSArray? {
    error.makeLocalizedRecoveryOptions()?._bridgeToObjectiveC()
}

@_cdecl("_NashiErrorRecoveryAttempter")
internal func errorRecoveryAttempter(_ error: NSError) -> AnyObject? {
    error.value(NSRecoveryAttempterErrorKey).map { $0 as AnyObject }
}

@_cdecl("_NashiErrorHelpAnchor")
internal func errorHelpAnchor(_ error: NSError) -> NSString? {
    error.value(NSHelpAnchorErrorKey).map { error.string($0, "helpAnchor", NSHelpAnchorErrorKey)._bridgeToObjectiveC() }
}

@_cdecl("_NashiErrorIsEqual")
internal func errorIsEqual(_ error: NSError, _ object: AnyObject?) -> Bool {
    error.equals(object)
}

/// The texts an error is printed with.
internal enum ErrorText {
    /// A value as a format with `%@` writes it: a string as it is, a number by its digits.
    static func of(_ value: Any) -> String {
        if let text = value as? String {
            return text
        }
        if let number = value as? NSNumber {
            return number.description
        }
        return String(describing: value)
    }

    // User-info entries use the spellings observed in NSRegularExpression.md, E6–E7.
    static func userInfoValue(_ value: Any) -> String {
        if let number = value as? NSNumber {
            if number.isBoolean { return String(number.boolValue) }
            let scalar = number.doubleValue
            if scalar.isNaN { return "nan" }
            if scalar.isInfinite { return scalar.sign == .minus ? "-infinity" : "+infinity" }
            switch number.contents {
            case .float, .double:
                if scalar == 0 { return "0.0" }
                return String(format: "%.17g", scalar)
            case .integer, .unsigned:
                break
            }
        }
        return of(value)
    }

    static func address(of object: AnyObject) -> String {
        "0x" + String(UInt(bitPattern: Unmanaged.passUnretained(object).toOpaque()), radix: 16)
    }
}

/// Equality of the values a user info holds.
internal enum ErrorValues {
    static func equal(_ one: [String: Any], _ other: [String: Any]) -> Bool {
        guard one.count == other.count else {
            return false
        }
        for (key, value) in one {
            guard let match = other[key], equal(value, match) else {
                return false
            }
        }
        return true
    }

    /// Collections by their elements, hashable values by `==`, any other two objects as the
    /// first says of the second.
    static func equal(_ one: Any, _ other: Any) -> Bool {
        if let one = one as? [String: Any], let other = other as? [String: Any] {
            return equal(one, other)
        }
        if let one = one as? [Any], let other = other as? [Any] {
            return one.count == other.count && zip(one, other).allSatisfy { equal($0, $1) }
        }
        if let one = one as? AnyHashable, let other = other as? AnyHashable {
            return one == other
        }
        guard let one = one as AnyObject as? NSObject else {
            return false
        }
        return one.isEqual(other)
    }
}

/// The user info value providers, by domain.
internal enum ErrorProviders {
    typealias Provider = @Sendable (any Error, String) -> Any?

    private static let mutex: UnsafeMutablePointer<pthread_mutex_t> = {
        let mutex = UnsafeMutablePointer<pthread_mutex_t>.allocate(capacity: 1)
        pthread_mutex_init(mutex, nil)
        return mutex
    }()

    nonisolated(unsafe) private static var providers: [String: Provider] = [:]

    static func provider(for domain: String) -> Provider? {
        pthread_mutex_lock(mutex)
        defer { pthread_mutex_unlock(mutex) }
        return providers[domain]
    }

    static func set(_ provider: Provider?, for domain: String) {
        pthread_mutex_lock(mutex)
        defer { pthread_mutex_unlock(mutex) }
        providers[domain] = provider
    }

    /// Sets the provider of a domain that has none; one that is there stays.
    static func setUnlessPresent(_ provider: @escaping Provider, for domain: String) {
        pthread_mutex_lock(mutex)
        defer { pthread_mutex_unlock(mutex) }
        if providers[domain] == nil {
            providers[domain] = provider
        }
    }
}
