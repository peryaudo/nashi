// SPDX-License-Identifier: Apache-2.0

// DCAppAttestService, DCDevice and the errors they end with (docs/spec/DeviceCheck/AppAttest.md).
@_exported import Foundation
internal import NashiRuntime

open class DCAppAttestService: NSObject {
    open class var shared: DCAppAttestService { nashiUnimplemented("DCAppAttestService.shared") }

    open var isSupported: Bool { nashiUnimplemented("DCAppAttestService.isSupported") }

    open func generateKey(completionHandler: @escaping @Sendable (String?, (any Error)?) -> Void) {
        nashiUnimplemented("DCAppAttestService.generateKey(completionHandler:)")
    }

    open func generateKey() async throws -> String {
        nashiUnimplemented("DCAppAttestService.generateKey()")
    }

    open func attestKey(_ keyId: String, clientDataHash: Data,
                        completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) {
        nashiUnimplemented("DCAppAttestService.attestKey(_:clientDataHash:completionHandler:)")
    }

    open func attestKey(_ keyId: String, clientDataHash: Data) async throws -> Data {
        nashiUnimplemented("DCAppAttestService.attestKey(_:clientDataHash:)")
    }

    open func generateAssertion(_ keyId: String, clientDataHash: Data,
                                completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) {
        nashiUnimplemented("DCAppAttestService.generateAssertion(_:clientDataHash:completionHandler:)")
    }

    open func generateAssertion(_ keyId: String, clientDataHash: Data) async throws -> Data {
        nashiUnimplemented("DCAppAttestService.generateAssertion(_:clientDataHash:)")
    }
}

open class DCDevice: NSObject {
    open class var current: DCDevice { nashiUnimplemented("DCDevice.current") }

    open var isSupported: Bool { nashiUnimplemented("DCDevice.isSupported") }

    open func generateToken(completionHandler completion: @escaping @Sendable (Data?, (any Error)?) -> Void) {
        nashiUnimplemented("DCDevice.generateToken(completionHandler:)")
    }

    open func generateToken() async throws -> Data {
        nashiUnimplemented("DCDevice.generateToken()")
    }
}

public var DCErrorDomain: String { nashiUnimplemented("DCErrorDomain") }

public struct DCError: CustomNSError, Hashable, Sendable {
    public enum Code: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case unknownSystemFailure
        case featureUnsupported
        case invalidInput
        case invalidKey
        case serverUnavailable

        public init?(rawValue: Int) { nashiUnimplemented("DCError.Code.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("DCError.Code.rawValue") }
    }

    public static var unknownSystemFailure: DCError.Code { nashiUnimplemented("DCError.unknownSystemFailure") }
    public static var featureUnsupported: DCError.Code { nashiUnimplemented("DCError.featureUnsupported") }
    public static var invalidInput: DCError.Code { nashiUnimplemented("DCError.invalidInput") }
    public static var invalidKey: DCError.Code { nashiUnimplemented("DCError.invalidKey") }
    public static var serverUnavailable: DCError.Code { nashiUnimplemented("DCError.serverUnavailable") }

    public static var errorDomain: String { nashiUnimplemented("DCError.errorDomain") }

    public init(_ code: DCError.Code, userInfo: [String: Any] = [:]) {
        nashiUnimplemented("DCError.init(_:userInfo:)")
    }

    public var code: DCError.Code { nashiUnimplemented("DCError.code") }
    public var errorCode: Int { nashiUnimplemented("DCError.errorCode") }
    public var userInfo: [String: Any] { nashiUnimplemented("DCError.userInfo") }
}
