// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_code_values_0(_ r: Recorder) {
    r.record("appTransportSecurityRequiresSecureConnection", [URLError.Code.appTransportSecurityRequiresSecureConnection.rawValue, URLError.appTransportSecurityRequiresSecureConnection.rawValue, NSURLErrorAppTransportSecurityRequiresSecureConnection])
    r.record("backgroundSessionInUseByAnotherProcess", [URLError.Code.backgroundSessionInUseByAnotherProcess.rawValue, URLError.backgroundSessionInUseByAnotherProcess.rawValue, NSURLErrorBackgroundSessionInUseByAnotherProcess])
    r.record("backgroundSessionRequiresSharedContainer", [URLError.Code.backgroundSessionRequiresSharedContainer.rawValue, URLError.backgroundSessionRequiresSharedContainer.rawValue, NSURLErrorBackgroundSessionRequiresSharedContainer])
    r.record("backgroundSessionWasDisconnected", [URLError.Code.backgroundSessionWasDisconnected.rawValue, URLError.backgroundSessionWasDisconnected.rawValue, NSURLErrorBackgroundSessionWasDisconnected])
    r.record("badServerResponse", [URLError.Code.badServerResponse.rawValue, URLError.badServerResponse.rawValue, NSURLErrorBadServerResponse])
    r.record("badURL", [URLError.Code.badURL.rawValue, URLError.badURL.rawValue, NSURLErrorBadURL])
    r.record("callIsActive", [URLError.Code.callIsActive.rawValue, URLError.callIsActive.rawValue, NSURLErrorCallIsActive])
    r.record("cancelled", [URLError.Code.cancelled.rawValue, URLError.cancelled.rawValue, NSURLErrorCancelled])
    r.record("cannotCloseFile", [URLError.Code.cannotCloseFile.rawValue, URLError.cannotCloseFile.rawValue, NSURLErrorCannotCloseFile])
    r.record("cannotConnectToHost", [URLError.Code.cannotConnectToHost.rawValue, URLError.cannotConnectToHost.rawValue, NSURLErrorCannotConnectToHost])
    r.record("cannotCreateFile", [URLError.Code.cannotCreateFile.rawValue, URLError.cannotCreateFile.rawValue, NSURLErrorCannotCreateFile])
    r.record("cannotDecodeContentData", [URLError.Code.cannotDecodeContentData.rawValue, URLError.cannotDecodeContentData.rawValue, NSURLErrorCannotDecodeContentData])
}
