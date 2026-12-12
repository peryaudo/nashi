// SPDX-License-Identifier: Apache-2.0
// The Swift half of the error class, from
// https://developer.apple.com/documentation/foundation/nserror and the pages of its members,
// with the keys of its user info, the four domains of the system, the protocols CustomNSError
// and RecoverableError and the localized description of every Error, and with the answers of
// the oracle (docs/spec/Foundation/NSError.md). The class itself is declared in NSError.h and
// its storage is in ErrorSupport.m, whose methods ask the functions at the end of this file.
// LocalizedError is not here: the target takes it from FoundationEssentials.
//
// How the localized description and `description` are put together, the order in which the keys
// are looked up, equality and the hash are adapted from Core Foundation's error as Apple
// publishes it (swiftlang/swift-corelibs-foundation, swift-6.4.3-RELEASE,
// Sources/CoreFoundation/CFError.c); the oracle's answers agree with it. The default members of
// CustomNSError and RecoverableError are adapted from the Foundation overlay as Apple published
// it (swiftlang/swift, swift-5.4-RELEASE, stdlib/public/Darwin/Foundation/NSError.swift). The
// record of both is in THIRD_PARTY_NOTICES.md.
//
// A member here may be working on the object the Swift runtime makes of a Swift error, whose
// class answers `domain`, `code` and the user info itself; they are read by their messages.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

public typealias NSErrorDomain = NSString

public let NSCocoaErrorDomain: String = "NSCocoaErrorDomain"
public let NSPOSIXErrorDomain: String = "NSPOSIXErrorDomain"
public let NSOSStatusErrorDomain: String = "NSOSStatusErrorDomain"
public let NSMachErrorDomain: String = "NSMachErrorDomain"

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
    fileprivate var hasDomain: Bool { errorHasDomain(self) != 0 }

    // MARK: Values

    /// What the user info holds for a key or, without an entry, what the domain answers.
    fileprivate func value(_ key: String) -> Any? {
        userInfo[key] ?? providedValue(key)
    }

    /// What the provider of the domain answers for a key and, where it answers nothing, what
    /// the system knows of the domain. No lock is held during the call.
    fileprivate func providedValue(_ key: String) -> Any? {
        let domain = self.domain
        if let provider = ErrorProviders.provider(for: domain), let answer = provider(self, key) {
            return answer
        }
        return SystemErrorDomains.value(for: key, domain: domain, code: code)
    }

    fileprivate func string(_ value: Any, _ member: String, _ key: String) -> String {
        guard let text = value as? String else {
            fatalError("NSError.\(member): the value for \(key) must be a string")
        }
        return text
    }

    fileprivate func requireDomain(_ member: String) {
        if !hasDomain {
            fatalError("NSError.\(member): the error must have a domain, and one made by init() has none")
        }
    }

    // MARK: The localized members

    fileprivate func makeLocalizedDescription() -> String {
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
            return ErrorText.notCompleted + " " + ErrorText.of(reason)
        }
        let name = SystemErrorDomains.localizedName(of: domain)
        if let description = value(errorDescriptionKey) {
            return ErrorText.notCompleted + " (\(name) error \(code) - \(ErrorText.of(description)))"
        }
        return ErrorText.notCompleted + " (\(name) error \(code).)"
    }

    fileprivate func makeLocalizedFailureReason() -> String? {
        requireDomain("localizedFailureReason")
        return value(NSLocalizedFailureReasonErrorKey).map { string($0, "localizedFailureReason", NSLocalizedFailureReasonErrorKey) }
    }

    fileprivate func makeLocalizedRecoveryOptions() -> [String]? {
        value(NSLocalizedRecoveryOptionsErrorKey).map {
            guard let options = $0 as? [String] else {
                fatalError("NSError.localizedRecoveryOptions: the value for NSLocalizedRecoveryOptionsErrorKey must be an array of strings")
            }
            return options
        }
    }

    // MARK: Equality

    /// Equal are two errors of the same code, domain and user info; an error without a domain
    /// equals only itself.
    fileprivate func equals(_ object: AnyObject?) -> Bool {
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
            } else {
                entries.append("\(key)=\(ErrorText.of(value))")
            }
        }
        return result + " UserInfo={" + entries.joined(separator: ", ") + "}"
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
    error.makeLocalizedDescription()._bridgeToObjectiveC()
}

@_cdecl("_NashiErrorLocalizedFailureReason")
internal func errorLocalizedFailureReason(_ error: NSError) -> NSString? {
    error.makeLocalizedFailureReason()?._bridgeToObjectiveC()
}

@_cdecl("_NashiErrorLocalizedRecoverySuggestion")
internal func errorLocalizedRecoverySuggestion(_ error: NSError) -> NSString? {
    error.value(NSLocalizedRecoverySuggestionErrorKey).map { error.string($0, "localizedRecoverySuggestion", NSLocalizedRecoverySuggestionErrorKey)._bridgeToObjectiveC() }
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

/// Made of the domain and the code alone.
@_cdecl("_NashiErrorHash")
internal func errorHash(_ error: NSError) -> UInt {
    UInt(bitPattern: error.domain.hashValue &+ error.code)
}

/// The texts an error is printed with.
internal enum ErrorText {
    static let notCompleted = "The operation couldn\u{2019}t be completed."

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
