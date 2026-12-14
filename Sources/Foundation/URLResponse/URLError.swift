// SPDX-License-Identifier: Apache-2.0
// The structure URLError with its codes, reasons and user-info accessors, and the global constants
// of the URL error domain, from https://developer.apple.com/documentation/foundation/urlerror,
// https://developer.apple.com/documentation/foundation/url-loading-system-error-info-keys and the
// pages of their members (docs/spec/Foundation/URLResponse.md). The order of the cases of the two
// reason enumerations is that of the Foundation overlay of swift-5.4-RELEASE (memo S4, U20).
// failureURLPeerTrust is not declared: Nashi has no SecTrust (docs/known-gaps.md).

import FoundationEssentials
internal import NashiRuntime

public struct URLError: CustomNSError, Hashable, Sendable {
    public struct Code: RawRepresentable, Hashable, Sendable {
        public let rawValue: Int

        public init(rawValue: Int) {
            nashiUnimplemented("URLError.Code.init(rawValue:)")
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

    public init(_ code: URLError.Code, userInfo: [String: Any] = [:]) {
        nashiUnimplemented("URLError.init(_:userInfo:)")
    }

    public static var errorDomain: String {
        nashiUnimplemented("URLError.errorDomain")
    }

    public var code: URLError.Code {
        nashiUnimplemented("URLError.code")
    }

    public var errorCode: Int {
        nashiUnimplemented("URLError.errorCode")
    }

    public var userInfo: [String: Any] {
        nashiUnimplemented("URLError.userInfo")
    }

    public var errorUserInfo: [String: Any] {
        nashiUnimplemented("URLError.errorUserInfo")
    }

    public var failingURL: URL? {
        nashiUnimplemented("URLError.failingURL")
    }

    public var failureURLString: String? {
        nashiUnimplemented("URLError.failureURLString")
    }

    public var downloadTaskResumeData: Data? {
        nashiUnimplemented("URLError.downloadTaskResumeData")
    }

    public var uploadTaskResumeData: Data? {
        nashiUnimplemented("URLError.uploadTaskResumeData")
    }

    public var backgroundTaskCancelledReason: URLError.BackgroundTaskCancelledReason? {
        nashiUnimplemented("URLError.backgroundTaskCancelledReason")
    }

    public var networkUnavailableReason: URLError.NetworkUnavailableReason? {
        nashiUnimplemented("URLError.networkUnavailableReason")
    }

    public static func == (lhs: URLError, rhs: URLError) -> Bool {
        nashiUnimplemented("URLError.==(_:_:)")
    }

    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("URLError.hash(into:)")
    }
}

extension URLError.Code {
    public static var appTransportSecurityRequiresSecureConnection: URLError.Code {
        nashiUnimplemented("URLError.Code.appTransportSecurityRequiresSecureConnection")
    }

    public static var backgroundSessionInUseByAnotherProcess: URLError.Code {
        nashiUnimplemented("URLError.Code.backgroundSessionInUseByAnotherProcess")
    }

    public static var backgroundSessionRequiresSharedContainer: URLError.Code {
        nashiUnimplemented("URLError.Code.backgroundSessionRequiresSharedContainer")
    }

    public static var backgroundSessionWasDisconnected: URLError.Code {
        nashiUnimplemented("URLError.Code.backgroundSessionWasDisconnected")
    }

    public static var badServerResponse: URLError.Code {
        nashiUnimplemented("URLError.Code.badServerResponse")
    }

    public static var badURL: URLError.Code {
        nashiUnimplemented("URLError.Code.badURL")
    }

    public static var callIsActive: URLError.Code {
        nashiUnimplemented("URLError.Code.callIsActive")
    }

    public static var cancelled: URLError.Code {
        nashiUnimplemented("URLError.Code.cancelled")
    }

    public static var cannotCloseFile: URLError.Code {
        nashiUnimplemented("URLError.Code.cannotCloseFile")
    }

    public static var cannotConnectToHost: URLError.Code {
        nashiUnimplemented("URLError.Code.cannotConnectToHost")
    }

    public static var cannotCreateFile: URLError.Code {
        nashiUnimplemented("URLError.Code.cannotCreateFile")
    }

    public static var cannotDecodeContentData: URLError.Code {
        nashiUnimplemented("URLError.Code.cannotDecodeContentData")
    }

    public static var cannotDecodeRawData: URLError.Code {
        nashiUnimplemented("URLError.Code.cannotDecodeRawData")
    }

    public static var cannotFindHost: URLError.Code {
        nashiUnimplemented("URLError.Code.cannotFindHost")
    }

    public static var cannotLoadFromNetwork: URLError.Code {
        nashiUnimplemented("URLError.Code.cannotLoadFromNetwork")
    }

    public static var cannotMoveFile: URLError.Code {
        nashiUnimplemented("URLError.Code.cannotMoveFile")
    }

    public static var cannotOpenFile: URLError.Code {
        nashiUnimplemented("URLError.Code.cannotOpenFile")
    }

    public static var cannotParseResponse: URLError.Code {
        nashiUnimplemented("URLError.Code.cannotParseResponse")
    }

    public static var cannotRemoveFile: URLError.Code {
        nashiUnimplemented("URLError.Code.cannotRemoveFile")
    }

    public static var cannotWriteToFile: URLError.Code {
        nashiUnimplemented("URLError.Code.cannotWriteToFile")
    }

    public static var clientCertificateRejected: URLError.Code {
        nashiUnimplemented("URLError.Code.clientCertificateRejected")
    }

    public static var clientCertificateRequired: URLError.Code {
        nashiUnimplemented("URLError.Code.clientCertificateRequired")
    }

    public static var dataLengthExceedsMaximum: URLError.Code {
        nashiUnimplemented("URLError.Code.dataLengthExceedsMaximum")
    }

    public static var dataNotAllowed: URLError.Code {
        nashiUnimplemented("URLError.Code.dataNotAllowed")
    }

    public static var dnsLookupFailed: URLError.Code {
        nashiUnimplemented("URLError.Code.dnsLookupFailed")
    }

    public static var downloadDecodingFailedMidStream: URLError.Code {
        nashiUnimplemented("URLError.Code.downloadDecodingFailedMidStream")
    }

    public static var downloadDecodingFailedToComplete: URLError.Code {
        nashiUnimplemented("URLError.Code.downloadDecodingFailedToComplete")
    }

    public static var fileDoesNotExist: URLError.Code {
        nashiUnimplemented("URLError.Code.fileDoesNotExist")
    }

    public static var fileIsDirectory: URLError.Code {
        nashiUnimplemented("URLError.Code.fileIsDirectory")
    }

    public static var httpTooManyRedirects: URLError.Code {
        nashiUnimplemented("URLError.Code.httpTooManyRedirects")
    }

    public static var internationalRoamingOff: URLError.Code {
        nashiUnimplemented("URLError.Code.internationalRoamingOff")
    }

    public static var networkConnectionLost: URLError.Code {
        nashiUnimplemented("URLError.Code.networkConnectionLost")
    }

    public static var noPermissionsToReadFile: URLError.Code {
        nashiUnimplemented("URLError.Code.noPermissionsToReadFile")
    }

    public static var notConnectedToInternet: URLError.Code {
        nashiUnimplemented("URLError.Code.notConnectedToInternet")
    }

    public static var redirectToNonExistentLocation: URLError.Code {
        nashiUnimplemented("URLError.Code.redirectToNonExistentLocation")
    }

    public static var requestBodyStreamExhausted: URLError.Code {
        nashiUnimplemented("URLError.Code.requestBodyStreamExhausted")
    }

    public static var resourceUnavailable: URLError.Code {
        nashiUnimplemented("URLError.Code.resourceUnavailable")
    }

    public static var secureConnectionFailed: URLError.Code {
        nashiUnimplemented("URLError.Code.secureConnectionFailed")
    }

    public static var serverCertificateHasBadDate: URLError.Code {
        nashiUnimplemented("URLError.Code.serverCertificateHasBadDate")
    }

    public static var serverCertificateHasUnknownRoot: URLError.Code {
        nashiUnimplemented("URLError.Code.serverCertificateHasUnknownRoot")
    }

    public static var serverCertificateNotYetValid: URLError.Code {
        nashiUnimplemented("URLError.Code.serverCertificateNotYetValid")
    }

    public static var serverCertificateUntrusted: URLError.Code {
        nashiUnimplemented("URLError.Code.serverCertificateUntrusted")
    }

    public static var timedOut: URLError.Code {
        nashiUnimplemented("URLError.Code.timedOut")
    }

    public static var unknown: URLError.Code {
        nashiUnimplemented("URLError.Code.unknown")
    }

    public static var unsupportedURL: URLError.Code {
        nashiUnimplemented("URLError.Code.unsupportedURL")
    }

    public static var userAuthenticationRequired: URLError.Code {
        nashiUnimplemented("URLError.Code.userAuthenticationRequired")
    }

    public static var userCancelledAuthentication: URLError.Code {
        nashiUnimplemented("URLError.Code.userCancelledAuthentication")
    }

    public static var zeroByteResource: URLError.Code {
        nashiUnimplemented("URLError.Code.zeroByteResource")
    }
}

extension URLError {
    public static var appTransportSecurityRequiresSecureConnection: URLError.Code {
        nashiUnimplemented("URLError.appTransportSecurityRequiresSecureConnection")
    }

    public static var backgroundSessionInUseByAnotherProcess: URLError.Code {
        nashiUnimplemented("URLError.backgroundSessionInUseByAnotherProcess")
    }

    public static var backgroundSessionRequiresSharedContainer: URLError.Code {
        nashiUnimplemented("URLError.backgroundSessionRequiresSharedContainer")
    }

    public static var backgroundSessionWasDisconnected: URLError.Code {
        nashiUnimplemented("URLError.backgroundSessionWasDisconnected")
    }

    public static var badServerResponse: URLError.Code {
        nashiUnimplemented("URLError.badServerResponse")
    }

    public static var badURL: URLError.Code {
        nashiUnimplemented("URLError.badURL")
    }

    public static var callIsActive: URLError.Code {
        nashiUnimplemented("URLError.callIsActive")
    }

    public static var cancelled: URLError.Code {
        nashiUnimplemented("URLError.cancelled")
    }

    public static var cannotCloseFile: URLError.Code {
        nashiUnimplemented("URLError.cannotCloseFile")
    }

    public static var cannotConnectToHost: URLError.Code {
        nashiUnimplemented("URLError.cannotConnectToHost")
    }

    public static var cannotCreateFile: URLError.Code {
        nashiUnimplemented("URLError.cannotCreateFile")
    }

    public static var cannotDecodeContentData: URLError.Code {
        nashiUnimplemented("URLError.cannotDecodeContentData")
    }

    public static var cannotDecodeRawData: URLError.Code {
        nashiUnimplemented("URLError.cannotDecodeRawData")
    }

    public static var cannotFindHost: URLError.Code {
        nashiUnimplemented("URLError.cannotFindHost")
    }

    public static var cannotLoadFromNetwork: URLError.Code {
        nashiUnimplemented("URLError.cannotLoadFromNetwork")
    }

    public static var cannotMoveFile: URLError.Code {
        nashiUnimplemented("URLError.cannotMoveFile")
    }

    public static var cannotOpenFile: URLError.Code {
        nashiUnimplemented("URLError.cannotOpenFile")
    }

    public static var cannotParseResponse: URLError.Code {
        nashiUnimplemented("URLError.cannotParseResponse")
    }

    public static var cannotRemoveFile: URLError.Code {
        nashiUnimplemented("URLError.cannotRemoveFile")
    }

    public static var cannotWriteToFile: URLError.Code {
        nashiUnimplemented("URLError.cannotWriteToFile")
    }

    public static var clientCertificateRejected: URLError.Code {
        nashiUnimplemented("URLError.clientCertificateRejected")
    }

    public static var clientCertificateRequired: URLError.Code {
        nashiUnimplemented("URLError.clientCertificateRequired")
    }

    public static var dataLengthExceedsMaximum: URLError.Code {
        nashiUnimplemented("URLError.dataLengthExceedsMaximum")
    }

    public static var dataNotAllowed: URLError.Code {
        nashiUnimplemented("URLError.dataNotAllowed")
    }

    public static var dnsLookupFailed: URLError.Code {
        nashiUnimplemented("URLError.dnsLookupFailed")
    }

    public static var downloadDecodingFailedMidStream: URLError.Code {
        nashiUnimplemented("URLError.downloadDecodingFailedMidStream")
    }

    public static var downloadDecodingFailedToComplete: URLError.Code {
        nashiUnimplemented("URLError.downloadDecodingFailedToComplete")
    }

    public static var fileDoesNotExist: URLError.Code {
        nashiUnimplemented("URLError.fileDoesNotExist")
    }

    public static var fileIsDirectory: URLError.Code {
        nashiUnimplemented("URLError.fileIsDirectory")
    }

    public static var httpTooManyRedirects: URLError.Code {
        nashiUnimplemented("URLError.httpTooManyRedirects")
    }

    public static var internationalRoamingOff: URLError.Code {
        nashiUnimplemented("URLError.internationalRoamingOff")
    }

    public static var networkConnectionLost: URLError.Code {
        nashiUnimplemented("URLError.networkConnectionLost")
    }

    public static var noPermissionsToReadFile: URLError.Code {
        nashiUnimplemented("URLError.noPermissionsToReadFile")
    }

    public static var notConnectedToInternet: URLError.Code {
        nashiUnimplemented("URLError.notConnectedToInternet")
    }

    public static var redirectToNonExistentLocation: URLError.Code {
        nashiUnimplemented("URLError.redirectToNonExistentLocation")
    }

    public static var requestBodyStreamExhausted: URLError.Code {
        nashiUnimplemented("URLError.requestBodyStreamExhausted")
    }

    public static var resourceUnavailable: URLError.Code {
        nashiUnimplemented("URLError.resourceUnavailable")
    }

    public static var secureConnectionFailed: URLError.Code {
        nashiUnimplemented("URLError.secureConnectionFailed")
    }

    public static var serverCertificateHasBadDate: URLError.Code {
        nashiUnimplemented("URLError.serverCertificateHasBadDate")
    }

    public static var serverCertificateHasUnknownRoot: URLError.Code {
        nashiUnimplemented("URLError.serverCertificateHasUnknownRoot")
    }

    public static var serverCertificateNotYetValid: URLError.Code {
        nashiUnimplemented("URLError.serverCertificateNotYetValid")
    }

    public static var serverCertificateUntrusted: URLError.Code {
        nashiUnimplemented("URLError.serverCertificateUntrusted")
    }

    public static var timedOut: URLError.Code {
        nashiUnimplemented("URLError.timedOut")
    }

    public static var unknown: URLError.Code {
        nashiUnimplemented("URLError.unknown")
    }

    public static var unsupportedURL: URLError.Code {
        nashiUnimplemented("URLError.unsupportedURL")
    }

    public static var userAuthenticationRequired: URLError.Code {
        nashiUnimplemented("URLError.userAuthenticationRequired")
    }

    public static var userCancelledAuthentication: URLError.Code {
        nashiUnimplemented("URLError.userCancelledAuthentication")
    }

    public static var zeroByteResource: URLError.Code {
        nashiUnimplemented("URLError.zeroByteResource")
    }
}

public var NSURLErrorDomain: String {
    nashiUnimplemented("NSURLErrorDomain")
}

public var NSURLErrorFailingURLErrorKey: String {
    nashiUnimplemented("NSURLErrorFailingURLErrorKey")
}

public var NSURLErrorFailingURLStringErrorKey: String {
    nashiUnimplemented("NSURLErrorFailingURLStringErrorKey")
}

public var NSErrorFailingURLStringKey: String {
    nashiUnimplemented("NSErrorFailingURLStringKey")
}

public var NSURLErrorFailingURLPeerTrustErrorKey: String {
    nashiUnimplemented("NSURLErrorFailingURLPeerTrustErrorKey")
}

public var NSURLErrorBackgroundTaskCancelledReasonKey: String {
    nashiUnimplemented("NSURLErrorBackgroundTaskCancelledReasonKey")
}

public var NSURLErrorNetworkUnavailableReasonKey: String {
    nashiUnimplemented("NSURLErrorNetworkUnavailableReasonKey")
}

public var NSURLErrorCancelledReasonUserForceQuitApplication: Int {
    nashiUnimplemented("NSURLErrorCancelledReasonUserForceQuitApplication")
}

public var NSURLErrorCancelledReasonBackgroundUpdatesDisabled: Int {
    nashiUnimplemented("NSURLErrorCancelledReasonBackgroundUpdatesDisabled")
}

public var NSURLErrorCancelledReasonInsufficientSystemResources: Int {
    nashiUnimplemented("NSURLErrorCancelledReasonInsufficientSystemResources")
}

public var NSURLErrorAppTransportSecurityRequiresSecureConnection: Int {
    nashiUnimplemented("NSURLErrorAppTransportSecurityRequiresSecureConnection")
}

public var NSURLErrorBackgroundSessionInUseByAnotherProcess: Int {
    nashiUnimplemented("NSURLErrorBackgroundSessionInUseByAnotherProcess")
}

public var NSURLErrorBackgroundSessionRequiresSharedContainer: Int {
    nashiUnimplemented("NSURLErrorBackgroundSessionRequiresSharedContainer")
}

public var NSURLErrorBackgroundSessionWasDisconnected: Int {
    nashiUnimplemented("NSURLErrorBackgroundSessionWasDisconnected")
}

public var NSURLErrorBadServerResponse: Int {
    nashiUnimplemented("NSURLErrorBadServerResponse")
}

public var NSURLErrorBadURL: Int {
    nashiUnimplemented("NSURLErrorBadURL")
}

public var NSURLErrorCallIsActive: Int {
    nashiUnimplemented("NSURLErrorCallIsActive")
}

public var NSURLErrorCancelled: Int {
    nashiUnimplemented("NSURLErrorCancelled")
}

public var NSURLErrorCannotCloseFile: Int {
    nashiUnimplemented("NSURLErrorCannotCloseFile")
}

public var NSURLErrorCannotConnectToHost: Int {
    nashiUnimplemented("NSURLErrorCannotConnectToHost")
}

public var NSURLErrorCannotCreateFile: Int {
    nashiUnimplemented("NSURLErrorCannotCreateFile")
}

public var NSURLErrorCannotDecodeContentData: Int {
    nashiUnimplemented("NSURLErrorCannotDecodeContentData")
}

public var NSURLErrorCannotDecodeRawData: Int {
    nashiUnimplemented("NSURLErrorCannotDecodeRawData")
}

public var NSURLErrorCannotFindHost: Int {
    nashiUnimplemented("NSURLErrorCannotFindHost")
}

public var NSURLErrorCannotLoadFromNetwork: Int {
    nashiUnimplemented("NSURLErrorCannotLoadFromNetwork")
}

public var NSURLErrorCannotMoveFile: Int {
    nashiUnimplemented("NSURLErrorCannotMoveFile")
}

public var NSURLErrorCannotOpenFile: Int {
    nashiUnimplemented("NSURLErrorCannotOpenFile")
}

public var NSURLErrorCannotParseResponse: Int {
    nashiUnimplemented("NSURLErrorCannotParseResponse")
}

public var NSURLErrorCannotRemoveFile: Int {
    nashiUnimplemented("NSURLErrorCannotRemoveFile")
}

public var NSURLErrorCannotWriteToFile: Int {
    nashiUnimplemented("NSURLErrorCannotWriteToFile")
}

public var NSURLErrorClientCertificateRejected: Int {
    nashiUnimplemented("NSURLErrorClientCertificateRejected")
}

public var NSURLErrorClientCertificateRequired: Int {
    nashiUnimplemented("NSURLErrorClientCertificateRequired")
}

public var NSURLErrorDataLengthExceedsMaximum: Int {
    nashiUnimplemented("NSURLErrorDataLengthExceedsMaximum")
}

public var NSURLErrorDataNotAllowed: Int {
    nashiUnimplemented("NSURLErrorDataNotAllowed")
}

public var NSURLErrorDNSLookupFailed: Int {
    nashiUnimplemented("NSURLErrorDNSLookupFailed")
}

public var NSURLErrorDownloadDecodingFailedMidStream: Int {
    nashiUnimplemented("NSURLErrorDownloadDecodingFailedMidStream")
}

public var NSURLErrorDownloadDecodingFailedToComplete: Int {
    nashiUnimplemented("NSURLErrorDownloadDecodingFailedToComplete")
}

public var NSURLErrorFileDoesNotExist: Int {
    nashiUnimplemented("NSURLErrorFileDoesNotExist")
}

public var NSURLErrorFileIsDirectory: Int {
    nashiUnimplemented("NSURLErrorFileIsDirectory")
}

public var NSURLErrorFileOutsideSafeArea: Int {
    nashiUnimplemented("NSURLErrorFileOutsideSafeArea")
}

public var NSURLErrorHTTPTooManyRedirects: Int {
    nashiUnimplemented("NSURLErrorHTTPTooManyRedirects")
}

public var NSURLErrorInternationalRoamingOff: Int {
    nashiUnimplemented("NSURLErrorInternationalRoamingOff")
}

public var NSURLErrorNetworkConnectionLost: Int {
    nashiUnimplemented("NSURLErrorNetworkConnectionLost")
}

public var NSURLErrorNoPermissionsToReadFile: Int {
    nashiUnimplemented("NSURLErrorNoPermissionsToReadFile")
}

public var NSURLErrorNotConnectedToInternet: Int {
    nashiUnimplemented("NSURLErrorNotConnectedToInternet")
}

public var NSURLErrorRedirectToNonExistentLocation: Int {
    nashiUnimplemented("NSURLErrorRedirectToNonExistentLocation")
}

public var NSURLErrorRequestBodyStreamExhausted: Int {
    nashiUnimplemented("NSURLErrorRequestBodyStreamExhausted")
}

public var NSURLErrorResourceUnavailable: Int {
    nashiUnimplemented("NSURLErrorResourceUnavailable")
}

public var NSURLErrorSecureConnectionFailed: Int {
    nashiUnimplemented("NSURLErrorSecureConnectionFailed")
}

public var NSURLErrorServerCertificateHasBadDate: Int {
    nashiUnimplemented("NSURLErrorServerCertificateHasBadDate")
}

public var NSURLErrorServerCertificateHasUnknownRoot: Int {
    nashiUnimplemented("NSURLErrorServerCertificateHasUnknownRoot")
}

public var NSURLErrorServerCertificateNotYetValid: Int {
    nashiUnimplemented("NSURLErrorServerCertificateNotYetValid")
}

public var NSURLErrorServerCertificateUntrusted: Int {
    nashiUnimplemented("NSURLErrorServerCertificateUntrusted")
}

public var NSURLErrorTimedOut: Int {
    nashiUnimplemented("NSURLErrorTimedOut")
}

public var NSURLErrorUnknown: Int {
    nashiUnimplemented("NSURLErrorUnknown")
}

public var NSURLErrorUnsupportedURL: Int {
    nashiUnimplemented("NSURLErrorUnsupportedURL")
}

public var NSURLErrorUserAuthenticationRequired: Int {
    nashiUnimplemented("NSURLErrorUserAuthenticationRequired")
}

public var NSURLErrorUserCancelledAuthentication: Int {
    nashiUnimplemented("NSURLErrorUserCancelledAuthentication")
}

public var NSURLErrorZeroByteResource: Int {
    nashiUnimplemented("NSURLErrorZeroByteResource")
}
