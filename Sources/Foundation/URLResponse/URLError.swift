// SPDX-License-Identifier: Apache-2.0
// The structure URLError with its codes, reasons and user-info accessors, and the global constants
// of the URL error domain, from https://developer.apple.com/documentation/foundation/urlerror,
// https://developer.apple.com/documentation/foundation/url-loading-system-error-info-keys and the
// pages of their members (docs/spec/Foundation/URLResponse.md). The order of the cases of the two
// reason enumerations is that of the Foundation overlay of swift-5.4-RELEASE (memo S4, U20).
// failureURLPeerTrust is not declared: Nashi has no SecTrust (docs/known-gaps.md).

import FoundationEssentials

public struct URLError: CustomNSError, Hashable, Sendable {
    public struct Code: RawRepresentable, Hashable, Sendable {
        public let rawValue: Int

        public init(rawValue: Int) {
            self.rawValue = rawValue
        }
    }

    public enum BackgroundTaskCancelledReason: Int, Sendable {
        case userForceQuitApplication
        case backgroundUpdatesDisabled
        case insufficientSystemResources
    }

    public enum NetworkUnavailableReason: Int, Sendable {
        case cellular
        case expensive
        case constrained
        case ultraConstrained
    }

    private let _nsError: NSError

    public init(_ code: URLError.Code, userInfo: [String: Any] = [:]) {
        _nsError = NSError(domain: NSURLErrorDomain, code: code.rawValue, userInfo: userInfo)
    }

    public static var errorDomain: String {
        NSURLErrorDomain
    }

    public var code: URLError.Code {
        Code(rawValue: _nsError.code)
    }

    public var errorCode: Int {
        _nsError.code
    }

    public var userInfo: [String: Any] {
        _nsError.userInfo
    }

    public var errorUserInfo: [String: Any] {
        userInfo
    }

    public var failingURL: URL? {
        userInfo[NSURLErrorFailingURLErrorKey] as? URL
    }

    public var failureURLString: String? {
        userInfo[NSURLErrorFailingURLStringErrorKey] as? String
    }

    public var downloadTaskResumeData: Data? {
        userInfo["NSURLSessionDownloadTaskResumeData"] as? Data
    }

    public var uploadTaskResumeData: Data? {
        userInfo["NSURLSessionUploadTaskResumeData"] as? Data
    }

    public var backgroundTaskCancelledReason: URLError.BackgroundTaskCancelledReason? {
        (userInfo[NSURLErrorBackgroundTaskCancelledReasonKey] as? Int)
            .flatMap(BackgroundTaskCancelledReason.init(rawValue:))
    }

    public var networkUnavailableReason: URLError.NetworkUnavailableReason? {
        (userInfo[NSURLErrorNetworkUnavailableReasonKey] as? Int)
            .flatMap(NetworkUnavailableReason.init(rawValue:))
    }

    public static func == (lhs: URLError, rhs: URLError) -> Bool {
        lhs.errorCode == rhs.errorCode && ErrorValues.equal(lhs.userInfo, rhs.userInfo)
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(errorCode)
    }
}

extension URLError.Code {
    public static var appTransportSecurityRequiresSecureConnection: URLError.Code {
        .init(rawValue: -1022)
    }

    public static var backgroundSessionInUseByAnotherProcess: URLError.Code {
        .init(rawValue: -996)
    }

    public static var backgroundSessionRequiresSharedContainer: URLError.Code {
        .init(rawValue: -995)
    }

    public static var backgroundSessionWasDisconnected: URLError.Code {
        .init(rawValue: -997)
    }

    public static var badServerResponse: URLError.Code {
        .init(rawValue: -1011)
    }

    public static var badURL: URLError.Code {
        .init(rawValue: -1000)
    }

    public static var callIsActive: URLError.Code {
        .init(rawValue: -1019)
    }

    public static var cancelled: URLError.Code {
        .init(rawValue: -999)
    }

    public static var cannotCloseFile: URLError.Code {
        .init(rawValue: -3002)
    }

    public static var cannotConnectToHost: URLError.Code {
        .init(rawValue: -1004)
    }

    public static var cannotCreateFile: URLError.Code {
        .init(rawValue: -3000)
    }

    public static var cannotDecodeContentData: URLError.Code {
        .init(rawValue: -1016)
    }

    public static var cannotDecodeRawData: URLError.Code {
        .init(rawValue: -1015)
    }

    public static var cannotFindHost: URLError.Code {
        .init(rawValue: -1003)
    }

    public static var cannotLoadFromNetwork: URLError.Code {
        .init(rawValue: -2000)
    }

    public static var cannotMoveFile: URLError.Code {
        .init(rawValue: -3005)
    }

    public static var cannotOpenFile: URLError.Code {
        .init(rawValue: -3001)
    }

    public static var cannotParseResponse: URLError.Code {
        .init(rawValue: -1017)
    }

    public static var cannotRemoveFile: URLError.Code {
        .init(rawValue: -3004)
    }

    public static var cannotWriteToFile: URLError.Code {
        .init(rawValue: -3003)
    }

    public static var clientCertificateRejected: URLError.Code {
        .init(rawValue: -1205)
    }

    public static var clientCertificateRequired: URLError.Code {
        .init(rawValue: -1206)
    }

    public static var dataLengthExceedsMaximum: URLError.Code {
        .init(rawValue: -1103)
    }

    public static var dataNotAllowed: URLError.Code {
        .init(rawValue: -1020)
    }

    public static var dnsLookupFailed: URLError.Code {
        .init(rawValue: -1006)
    }

    public static var downloadDecodingFailedMidStream: URLError.Code {
        .init(rawValue: -3006)
    }

    public static var downloadDecodingFailedToComplete: URLError.Code {
        .init(rawValue: -3007)
    }

    public static var fileDoesNotExist: URLError.Code {
        .init(rawValue: -1100)
    }

    public static var fileIsDirectory: URLError.Code {
        .init(rawValue: -1101)
    }

    public static var httpTooManyRedirects: URLError.Code {
        .init(rawValue: -1007)
    }

    public static var internationalRoamingOff: URLError.Code {
        .init(rawValue: -1018)
    }

    public static var networkConnectionLost: URLError.Code {
        .init(rawValue: -1005)
    }

    public static var noPermissionsToReadFile: URLError.Code {
        .init(rawValue: -1102)
    }

    public static var notConnectedToInternet: URLError.Code {
        .init(rawValue: -1009)
    }

    public static var redirectToNonExistentLocation: URLError.Code {
        .init(rawValue: -1010)
    }

    public static var requestBodyStreamExhausted: URLError.Code {
        .init(rawValue: -1021)
    }

    public static var resourceUnavailable: URLError.Code {
        .init(rawValue: -1008)
    }

    public static var secureConnectionFailed: URLError.Code {
        .init(rawValue: -1200)
    }

    public static var serverCertificateHasBadDate: URLError.Code {
        .init(rawValue: -1201)
    }

    public static var serverCertificateHasUnknownRoot: URLError.Code {
        .init(rawValue: -1203)
    }

    public static var serverCertificateNotYetValid: URLError.Code {
        .init(rawValue: -1204)
    }

    public static var serverCertificateUntrusted: URLError.Code {
        .init(rawValue: -1202)
    }

    public static var timedOut: URLError.Code {
        .init(rawValue: -1001)
    }

    public static var unknown: URLError.Code {
        .init(rawValue: -1)
    }

    public static var unsupportedURL: URLError.Code {
        .init(rawValue: -1002)
    }

    public static var userAuthenticationRequired: URLError.Code {
        .init(rawValue: -1013)
    }

    public static var userCancelledAuthentication: URLError.Code {
        .init(rawValue: -1012)
    }

    public static var zeroByteResource: URLError.Code {
        .init(rawValue: -1014)
    }
}

extension URLError {
    public static var appTransportSecurityRequiresSecureConnection: URLError.Code {
        .appTransportSecurityRequiresSecureConnection
    }

    public static var backgroundSessionInUseByAnotherProcess: URLError.Code {
        .backgroundSessionInUseByAnotherProcess
    }

    public static var backgroundSessionRequiresSharedContainer: URLError.Code {
        .backgroundSessionRequiresSharedContainer
    }

    public static var backgroundSessionWasDisconnected: URLError.Code {
        .backgroundSessionWasDisconnected
    }

    public static var badServerResponse: URLError.Code {
        .badServerResponse
    }

    public static var badURL: URLError.Code {
        .badURL
    }

    public static var callIsActive: URLError.Code {
        .callIsActive
    }

    public static var cancelled: URLError.Code {
        .cancelled
    }

    public static var cannotCloseFile: URLError.Code {
        .cannotCloseFile
    }

    public static var cannotConnectToHost: URLError.Code {
        .cannotConnectToHost
    }

    public static var cannotCreateFile: URLError.Code {
        .cannotCreateFile
    }

    public static var cannotDecodeContentData: URLError.Code {
        .cannotDecodeContentData
    }

    public static var cannotDecodeRawData: URLError.Code {
        .cannotDecodeRawData
    }

    public static var cannotFindHost: URLError.Code {
        .cannotFindHost
    }

    public static var cannotLoadFromNetwork: URLError.Code {
        .cannotLoadFromNetwork
    }

    public static var cannotMoveFile: URLError.Code {
        .cannotMoveFile
    }

    public static var cannotOpenFile: URLError.Code {
        .cannotOpenFile
    }

    public static var cannotParseResponse: URLError.Code {
        .cannotParseResponse
    }

    public static var cannotRemoveFile: URLError.Code {
        .cannotRemoveFile
    }

    public static var cannotWriteToFile: URLError.Code {
        .cannotWriteToFile
    }

    public static var clientCertificateRejected: URLError.Code {
        .clientCertificateRejected
    }

    public static var clientCertificateRequired: URLError.Code {
        .clientCertificateRequired
    }

    public static var dataLengthExceedsMaximum: URLError.Code {
        .dataLengthExceedsMaximum
    }

    public static var dataNotAllowed: URLError.Code {
        .dataNotAllowed
    }

    public static var dnsLookupFailed: URLError.Code {
        .dnsLookupFailed
    }

    public static var downloadDecodingFailedMidStream: URLError.Code {
        .downloadDecodingFailedMidStream
    }

    public static var downloadDecodingFailedToComplete: URLError.Code {
        .downloadDecodingFailedToComplete
    }

    public static var fileDoesNotExist: URLError.Code {
        .fileDoesNotExist
    }

    public static var fileIsDirectory: URLError.Code {
        .fileIsDirectory
    }

    public static var httpTooManyRedirects: URLError.Code {
        .httpTooManyRedirects
    }

    public static var internationalRoamingOff: URLError.Code {
        .internationalRoamingOff
    }

    public static var networkConnectionLost: URLError.Code {
        .networkConnectionLost
    }

    public static var noPermissionsToReadFile: URLError.Code {
        .noPermissionsToReadFile
    }

    public static var notConnectedToInternet: URLError.Code {
        .notConnectedToInternet
    }

    public static var redirectToNonExistentLocation: URLError.Code {
        .redirectToNonExistentLocation
    }

    public static var requestBodyStreamExhausted: URLError.Code {
        .requestBodyStreamExhausted
    }

    public static var resourceUnavailable: URLError.Code {
        .resourceUnavailable
    }

    public static var secureConnectionFailed: URLError.Code {
        .secureConnectionFailed
    }

    public static var serverCertificateHasBadDate: URLError.Code {
        .serverCertificateHasBadDate
    }

    public static var serverCertificateHasUnknownRoot: URLError.Code {
        .serverCertificateHasUnknownRoot
    }

    public static var serverCertificateNotYetValid: URLError.Code {
        .serverCertificateNotYetValid
    }

    public static var serverCertificateUntrusted: URLError.Code {
        .serverCertificateUntrusted
    }

    public static var timedOut: URLError.Code {
        .timedOut
    }

    public static var unknown: URLError.Code {
        .unknown
    }

    public static var unsupportedURL: URLError.Code {
        .unsupportedURL
    }

    public static var userAuthenticationRequired: URLError.Code {
        .userAuthenticationRequired
    }

    public static var userCancelledAuthentication: URLError.Code {
        .userCancelledAuthentication
    }

    public static var zeroByteResource: URLError.Code {
        .zeroByteResource
    }
}

public let NSURLErrorDomain = "NSURLErrorDomain"

public let NSURLErrorFailingURLErrorKey = "NSErrorFailingURLKey"

public let NSURLErrorFailingURLStringErrorKey = "NSErrorFailingURLStringKey"

public let NSURLErrorFailingURLPeerTrustErrorKey = "NSURLErrorFailingURLPeerTrustErrorKey"

public let NSURLErrorBackgroundTaskCancelledReasonKey = "NSURLErrorBackgroundTaskCancelledReasonKey"

public let NSURLErrorNetworkUnavailableReasonKey = "NSURLErrorNetworkUnavailableReasonKey"

// docs/spec/Foundation/URLResponse.md O19 (error_other_integers).
public var NSURLErrorCancelledReasonUserForceQuitApplication: Int {
    0
}

// docs/spec/Foundation/URLResponse.md O19 (error_other_integers).
public var NSURLErrorCancelledReasonBackgroundUpdatesDisabled: Int {
    1
}

// docs/spec/Foundation/URLResponse.md O19 (error_other_integers).
public var NSURLErrorCancelledReasonInsufficientSystemResources: Int {
    2
}

public var NSURLErrorAppTransportSecurityRequiresSecureConnection: Int {
    URLError.Code.appTransportSecurityRequiresSecureConnection.rawValue
}

public var NSURLErrorBackgroundSessionInUseByAnotherProcess: Int {
    URLError.Code.backgroundSessionInUseByAnotherProcess.rawValue
}

public var NSURLErrorBackgroundSessionRequiresSharedContainer: Int {
    URLError.Code.backgroundSessionRequiresSharedContainer.rawValue
}

public var NSURLErrorBackgroundSessionWasDisconnected: Int {
    URLError.Code.backgroundSessionWasDisconnected.rawValue
}

public var NSURLErrorBadServerResponse: Int {
    URLError.Code.badServerResponse.rawValue
}

public var NSURLErrorBadURL: Int {
    URLError.Code.badURL.rawValue
}

public var NSURLErrorCallIsActive: Int {
    URLError.Code.callIsActive.rawValue
}

public var NSURLErrorCancelled: Int {
    URLError.Code.cancelled.rawValue
}

public var NSURLErrorCannotCloseFile: Int {
    URLError.Code.cannotCloseFile.rawValue
}

public var NSURLErrorCannotConnectToHost: Int {
    URLError.Code.cannotConnectToHost.rawValue
}

public var NSURLErrorCannotCreateFile: Int {
    URLError.Code.cannotCreateFile.rawValue
}

public var NSURLErrorCannotDecodeContentData: Int {
    URLError.Code.cannotDecodeContentData.rawValue
}

public var NSURLErrorCannotDecodeRawData: Int {
    URLError.Code.cannotDecodeRawData.rawValue
}

public var NSURLErrorCannotFindHost: Int {
    URLError.Code.cannotFindHost.rawValue
}

public var NSURLErrorCannotLoadFromNetwork: Int {
    URLError.Code.cannotLoadFromNetwork.rawValue
}

public var NSURLErrorCannotMoveFile: Int {
    URLError.Code.cannotMoveFile.rawValue
}

public var NSURLErrorCannotOpenFile: Int {
    URLError.Code.cannotOpenFile.rawValue
}

public var NSURLErrorCannotParseResponse: Int {
    URLError.Code.cannotParseResponse.rawValue
}

public var NSURLErrorCannotRemoveFile: Int {
    URLError.Code.cannotRemoveFile.rawValue
}

public var NSURLErrorCannotWriteToFile: Int {
    URLError.Code.cannotWriteToFile.rawValue
}

public var NSURLErrorClientCertificateRejected: Int {
    URLError.Code.clientCertificateRejected.rawValue
}

public var NSURLErrorClientCertificateRequired: Int {
    URLError.Code.clientCertificateRequired.rawValue
}

public var NSURLErrorDataLengthExceedsMaximum: Int {
    URLError.Code.dataLengthExceedsMaximum.rawValue
}

public var NSURLErrorDataNotAllowed: Int {
    URLError.Code.dataNotAllowed.rawValue
}

public var NSURLErrorDNSLookupFailed: Int {
    URLError.Code.dnsLookupFailed.rawValue
}

public var NSURLErrorDownloadDecodingFailedMidStream: Int {
    URLError.Code.downloadDecodingFailedMidStream.rawValue
}

public var NSURLErrorDownloadDecodingFailedToComplete: Int {
    URLError.Code.downloadDecodingFailedToComplete.rawValue
}

public var NSURLErrorFileDoesNotExist: Int {
    URLError.Code.fileDoesNotExist.rawValue
}

public var NSURLErrorFileIsDirectory: Int {
    URLError.Code.fileIsDirectory.rawValue
}

// docs/spec/Foundation/URLResponse.md O19 (error_other_integers).
public var NSURLErrorFileOutsideSafeArea: Int {
    -1104
}

public var NSURLErrorHTTPTooManyRedirects: Int {
    URLError.Code.httpTooManyRedirects.rawValue
}

public var NSURLErrorInternationalRoamingOff: Int {
    URLError.Code.internationalRoamingOff.rawValue
}

public var NSURLErrorNetworkConnectionLost: Int {
    URLError.Code.networkConnectionLost.rawValue
}

public var NSURLErrorNoPermissionsToReadFile: Int {
    URLError.Code.noPermissionsToReadFile.rawValue
}

public var NSURLErrorNotConnectedToInternet: Int {
    URLError.Code.notConnectedToInternet.rawValue
}

public var NSURLErrorRedirectToNonExistentLocation: Int {
    URLError.Code.redirectToNonExistentLocation.rawValue
}

public var NSURLErrorRequestBodyStreamExhausted: Int {
    URLError.Code.requestBodyStreamExhausted.rawValue
}

public var NSURLErrorResourceUnavailable: Int {
    URLError.Code.resourceUnavailable.rawValue
}

public var NSURLErrorSecureConnectionFailed: Int {
    URLError.Code.secureConnectionFailed.rawValue
}

public var NSURLErrorServerCertificateHasBadDate: Int {
    URLError.Code.serverCertificateHasBadDate.rawValue
}

public var NSURLErrorServerCertificateHasUnknownRoot: Int {
    URLError.Code.serverCertificateHasUnknownRoot.rawValue
}

public var NSURLErrorServerCertificateNotYetValid: Int {
    URLError.Code.serverCertificateNotYetValid.rawValue
}

public var NSURLErrorServerCertificateUntrusted: Int {
    URLError.Code.serverCertificateUntrusted.rawValue
}

public var NSURLErrorTimedOut: Int {
    URLError.Code.timedOut.rawValue
}

public var NSURLErrorUnknown: Int {
    URLError.Code.unknown.rawValue
}

public var NSURLErrorUnsupportedURL: Int {
    URLError.Code.unsupportedURL.rawValue
}

public var NSURLErrorUserAuthenticationRequired: Int {
    URLError.Code.userAuthenticationRequired.rawValue
}

public var NSURLErrorUserCancelledAuthentication: Int {
    URLError.Code.userCancelledAuthentication.rawValue
}

public var NSURLErrorZeroByteResource: Int {
    URLError.Code.zeroByteResource.rawValue
}

// Swift's cast uses the Objective-C bridge. Only errors in the URL loading domain
// can produce a URLError (memo O25).
@_spi(Nashi) extension URLError: _ObjectiveCBridgeable {
    public func _bridgeToObjectiveC() -> NSError { _nsError }

    public static func _conditionallyBridgeFromObjectiveC(_ source: NSError, result: inout URLError?) -> Bool {
        guard source.domain == NSURLErrorDomain else {
            result = nil
            return false
        }
        result = URLError(source)
        return true
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSError, result: inout URLError?) {
        guard _conditionallyBridgeFromObjectiveC(source, result: &result) else {
            preconditionFailure("URLError requires NSURLErrorDomain")
        }
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSError?) -> URLError {
        guard let source else { preconditionFailure("URLError requires an NSError") }
        var result: URLError?
        _forceBridgeFromObjectiveC(source, result: &result)
        return result!
    }

    private init(_ source: NSError) {
        _nsError = source
    }
}
