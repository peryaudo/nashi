// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_code_values_36(_ r: Recorder) {
    r.record("resourceUnavailable", [URLError.Code.resourceUnavailable.rawValue, URLError.resourceUnavailable.rawValue, NSURLErrorResourceUnavailable])
    r.record("secureConnectionFailed", [URLError.Code.secureConnectionFailed.rawValue, URLError.secureConnectionFailed.rawValue, NSURLErrorSecureConnectionFailed])
    r.record("serverCertificateHasBadDate", [URLError.Code.serverCertificateHasBadDate.rawValue, URLError.serverCertificateHasBadDate.rawValue, NSURLErrorServerCertificateHasBadDate])
    r.record("serverCertificateHasUnknownRoot", [URLError.Code.serverCertificateHasUnknownRoot.rawValue, URLError.serverCertificateHasUnknownRoot.rawValue, NSURLErrorServerCertificateHasUnknownRoot])
    r.record("serverCertificateNotYetValid", [URLError.Code.serverCertificateNotYetValid.rawValue, URLError.serverCertificateNotYetValid.rawValue, NSURLErrorServerCertificateNotYetValid])
    r.record("serverCertificateUntrusted", [URLError.Code.serverCertificateUntrusted.rawValue, URLError.serverCertificateUntrusted.rawValue, NSURLErrorServerCertificateUntrusted])
    r.record("timedOut", [URLError.Code.timedOut.rawValue, URLError.timedOut.rawValue, NSURLErrorTimedOut])
    r.record("unknown", [URLError.Code.unknown.rawValue, URLError.unknown.rawValue, NSURLErrorUnknown])
    r.record("unsupportedURL", [URLError.Code.unsupportedURL.rawValue, URLError.unsupportedURL.rawValue, NSURLErrorUnsupportedURL])
    r.record("userAuthenticationRequired", [URLError.Code.userAuthenticationRequired.rawValue, URLError.userAuthenticationRequired.rawValue, NSURLErrorUserAuthenticationRequired])
    r.record("userCancelledAuthentication", [URLError.Code.userCancelledAuthentication.rawValue, URLError.userCancelledAuthentication.rawValue, NSURLErrorUserCancelledAuthentication])
    r.record("zeroByteResource", [URLError.Code.zeroByteResource.rawValue, URLError.zeroByteResource.rawValue, NSURLErrorZeroByteResource])
}
