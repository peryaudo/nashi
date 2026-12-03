// SPDX-License-Identifier: Apache-2.0
// The error class, declared from https://developer.apple.com/documentation/foundation/nserror and
// the pages of its members, with the keys of its user info, the four domains of the system, the
// protocols CustomNSError and RecoverableError and the localized description of every Error
// (docs/spec/Foundation/NSError.md, "What Nashi declares"). LocalizedError is not here: the
// target takes it from FoundationEssentials. The selectors are those of the Objective-C side of
// the same pages; a member whose type Objective-C cannot express here yet carries none.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

public typealias NSErrorDomain = NSString

public let NSCocoaErrorDomain: String = { nashiUnimplemented("NSCocoaErrorDomain") }()
public let NSPOSIXErrorDomain: String = { nashiUnimplemented("NSPOSIXErrorDomain") }()
public let NSOSStatusErrorDomain: String = { nashiUnimplemented("NSOSStatusErrorDomain") }()
public let NSMachErrorDomain: String = { nashiUnimplemented("NSMachErrorDomain") }()

public let NSLocalizedDescriptionKey: String = { nashiUnimplemented("NSLocalizedDescriptionKey") }()
public let NSLocalizedFailureReasonErrorKey: String = { nashiUnimplemented("NSLocalizedFailureReasonErrorKey") }()
public let NSLocalizedRecoverySuggestionErrorKey: String = { nashiUnimplemented("NSLocalizedRecoverySuggestionErrorKey") }()
public let NSLocalizedRecoveryOptionsErrorKey: String = { nashiUnimplemented("NSLocalizedRecoveryOptionsErrorKey") }()
public let NSRecoveryAttempterErrorKey: String = { nashiUnimplemented("NSRecoveryAttempterErrorKey") }()
public let NSHelpAnchorErrorKey: String = { nashiUnimplemented("NSHelpAnchorErrorKey") }()
public let NSLocalizedFailureErrorKey: String = { nashiUnimplemented("NSLocalizedFailureErrorKey") }()
public let NSDebugDescriptionErrorKey: String = { nashiUnimplemented("NSDebugDescriptionErrorKey") }()
public let NSUnderlyingErrorKey: String = { nashiUnimplemented("NSUnderlyingErrorKey") }()
public let NSMultipleUnderlyingErrorsKey: String = { nashiUnimplemented("NSMultipleUnderlyingErrorsKey") }()
public let NSStringEncodingErrorKey: String = { nashiUnimplemented("NSStringEncodingErrorKey") }()
public let NSURLErrorKey: String = { nashiUnimplemented("NSURLErrorKey") }()
public let NSFilePathErrorKey: String = { nashiUnimplemented("NSFilePathErrorKey") }()

@objc(NSError)
open class NSError: NSObject, NSCopying, NSSecureCoding, @unchecked Sendable {
    public typealias UserInfoKey = NSString

    public init(domain: String, code: Int, userInfo dict: [String : Any]? = nil) {
        nashiUnimplemented("NSError.init(domain:code:userInfo:)")
    }

    public convenience override init() {
        nashiUnimplemented("NSError.init()")
    }

    @objc
    open var domain: String { nashiUnimplemented("NSError.domain") }

    @objc
    open var code: Int { nashiUnimplemented("NSError.code") }

    open var userInfo: [String : Any] { nashiUnimplemented("NSError.userInfo") }

    @objc
    open var localizedDescription: String { nashiUnimplemented("NSError.localizedDescription") }

    @objc
    open var localizedFailureReason: String? { nashiUnimplemented("NSError.localizedFailureReason") }

    @objc
    open var localizedRecoverySuggestion: String? { nashiUnimplemented("NSError.localizedRecoverySuggestion") }

    @objc
    open var localizedRecoveryOptions: [String]? { nashiUnimplemented("NSError.localizedRecoveryOptions") }

    @objc
    open var recoveryAttempter: Any? { nashiUnimplemented("NSError.recoveryAttempter") }

    @objc
    open var helpAnchor: String? { nashiUnimplemented("NSError.helpAnchor") }

    open var underlyingErrors: [any Error] { nashiUnimplemented("NSError.underlyingErrors") }

    open class func setUserInfoValueProvider(forDomain errorDomain: String, provider: (@Sendable (any Error, String) -> Any?)? = nil) {
        nashiUnimplemented("NSError.setUserInfoValueProvider(forDomain:provider:)")
    }

    open class func userInfoValueProvider(forDomain errorDomain: String) -> (@Sendable (any Error, String) -> Any?)? {
        nashiUnimplemented("NSError.userInfoValueProvider(forDomain:)")
    }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSError.copy(with:)")
    }

    @objc
    open override func isEqual(_ object: Any?) -> Bool {
        nashiUnimplemented("NSError.isEqual(_:)")
    }

    @objc
    open override var hash: Int { nashiUnimplemented("NSError.hash") }
}

extension NSError: Error {}

public protocol CustomNSError: Error {
    static var errorDomain: String { get }
    var errorCode: Int { get }
    var errorUserInfo: [String : Any] { get }
}

extension CustomNSError {
    public static var errorDomain: String { nashiUnimplemented("CustomNSError.errorDomain") }

    public var errorCode: Int { nashiUnimplemented("CustomNSError.errorCode") }

    public var errorUserInfo: [String : Any] { nashiUnimplemented("CustomNSError.errorUserInfo") }
}

extension CustomNSError where Self: RawRepresentable, Self.RawValue: FixedWidthInteger {
    public var errorCode: Int { nashiUnimplemented("CustomNSError.errorCode") }
}

public protocol RecoverableError: Error {
    var recoveryOptions: [String] { get }
    func attemptRecovery(optionIndex recoveryOptionIndex: Int, resultHandler handler: @escaping (Bool) -> Void)
    func attemptRecovery(optionIndex recoveryOptionIndex: Int) -> Bool
}

extension RecoverableError {
    public func attemptRecovery(optionIndex recoveryOptionIndex: Int, resultHandler handler: @escaping (Bool) -> Void) {
        nashiUnimplemented("RecoverableError.attemptRecovery(optionIndex:resultHandler:)")
    }
}

extension Error {
    public var localizedDescription: String { nashiUnimplemented("Error.localizedDescription") }
}
