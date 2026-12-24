// SPDX-License-Identifier: Apache-2.0

// DCAppAttestService, DCDevice and the errors they end with, as on a simulator, where no key
// can be made and no token had (docs/spec/DeviceCheck/AppAttest.md).
@_exported import Foundation
import NashiDeviceCheckTypes
internal import Dispatch

/// What every operation ends with: an NSError, which casts to DCError.
private func unsupported() -> NSError {
    NSError(domain: DCErrorDomain, code: DCError.Code.featureUnsupported.rawValue)
}

/// Calls a completion handler after its method has returned, away from the main thread.
private func fail<Value>(_ completionHandler: @escaping @Sendable (Value?, (any Error)?) -> Void) {
    DispatchQueue.global().async {
        completionHandler(nil, unsupported())
    }
}

open class DCAppAttestService: NSObject {
    private nonisolated(unsafe) static let sharedService = DCAppAttestService()

    open class var shared: DCAppAttestService { sharedService }

    // False on a simulator: docs/spec/DeviceCheck/AppAttest.md, U1.
    open var isSupported: Bool { false }

    open func generateKey(completionHandler: @escaping @Sendable (String?, (any Error)?) -> Void) {
        fail(completionHandler)
    }

    open nonisolated(nonsending) func generateKey() async throws -> String {
        throw unsupported()
    }

    open func attestKey(_ keyId: String, clientDataHash: Data,
                        completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) {
        fail(completionHandler)
    }

    open nonisolated(nonsending) func attestKey(_ keyId: String, clientDataHash: Data) async throws -> Data {
        throw unsupported()
    }

    open func generateAssertion(_ keyId: String, clientDataHash: Data,
                                completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) {
        fail(completionHandler)
    }

    open nonisolated(nonsending) func generateAssertion(_ keyId: String, clientDataHash: Data) async throws -> Data {
        throw unsupported()
    }
}

open class DCDevice: NSObject {
    private nonisolated(unsafe) static let currentDevice = DCDevice()

    open class var current: DCDevice { currentDevice }

    // False on a simulator: docs/spec/DeviceCheck/AppAttest.md, U1.
    open var isSupported: Bool { false }

    open func generateToken(completionHandler completion: @escaping @Sendable (Data?, (any Error)?) -> Void) {
        fail(completion)
    }

    open nonisolated(nonsending) func generateToken() async throws -> Data {
        throw unsupported()
    }
}

public let DCErrorDomain: String = "com.apple.devicecheck.error"

public struct DCError: _BridgedStoredNSError, CustomNSError, Hashable, Sendable {
    public typealias Code = DCErrorCode

    public static var unknownSystemFailure: DCError.Code { .unknownSystemFailure }
    public static var featureUnsupported: DCError.Code { .featureUnsupported }
    public static var invalidInput: DCError.Code { .invalidInput }
    public static var invalidKey: DCError.Code { .invalidKey }
    public static var serverUnavailable: DCError.Code { .serverUnavailable }

    public static var errorDomain: String { DCErrorDomain }

    private let _nsError: NSError

    public init(_ code: DCError.Code, userInfo: [String: Any] = [:]) {
        _nsError = NSError(domain: DCErrorDomain, code: code.rawValue, userInfo: userInfo)
    }

    private init(_ source: NSError) {
        _nsError = source
    }

    public var code: DCError.Code { DCErrorCode(rawValue: _nsError.code)! }
    public var errorCode: Int { _nsError.code }
    public var userInfo: [String: Any] { _nsError.userInfo }
    public var errorUserInfo: [String: Any] { userInfo }

    /// The value is its NSError, user info and all, where an error is made one.
    public func _getEmbeddedNSError() -> AnyObject? { _nsError }
}

// `catch DCError.featureUnsupported` matches by the code of a thrown error.
extension DCErrorCode: @retroactive _ErrorCodeProtocol<DCError> {}

// Swift's cast between an error and DCError goes through the Objective-C bridge.
@_spi(Nashi) extension DCError: _ObjectiveCBridgeable {
    public func _bridgeToObjectiveC() -> NSError { _nsError }

    public static func _conditionallyBridgeFromObjectiveC(_ source: NSError, result: inout DCError?) -> Bool {
        guard source.domain == DCErrorDomain else {
            result = nil
            return false
        }
        result = DCError(source)
        return true
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSError, result: inout DCError?) {
        guard _conditionallyBridgeFromObjectiveC(source, result: &result) else {
            preconditionFailure("DCError requires DCErrorDomain")
        }
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSError?) -> DCError {
        guard let source else { preconditionFailure("DCError requires an NSError") }
        var result: DCError?
        _forceBridgeFromObjectiveC(source, result: &result)
        return result!
    }
}
