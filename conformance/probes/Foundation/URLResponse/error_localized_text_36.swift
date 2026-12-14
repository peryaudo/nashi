// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_localized_text_36(_ r: Recorder) {
    // The oracle runs localized text probes with its configured en_US_POSIX locale.
    let url = URL(string: "https://example.com/a/b.txt")!
    let codes = [
        URLError.Code.resourceUnavailable.rawValue,
        URLError.Code.secureConnectionFailed.rawValue,
        URLError.Code.serverCertificateHasBadDate.rawValue,
        URLError.Code.serverCertificateHasUnknownRoot.rawValue,
        URLError.Code.serverCertificateNotYetValid.rawValue,
        URLError.Code.serverCertificateUntrusted.rawValue,
        URLError.Code.timedOut.rawValue,
        URLError.Code.unknown.rawValue,
        URLError.Code.unsupportedURL.rawValue,
        URLError.Code.userAuthenticationRequired.rawValue,
        URLError.Code.userCancelledAuthentication.rawValue,
        URLError.Code.zeroByteResource.rawValue,
    ]
    let samples: [[String: Any]] = [
        [:], [NSLocalizedDescriptionKey: "override"], [NSURLErrorFailingURLErrorKey: url],
    ]
    for code in codes {
        let fields: [[String?]] = samples.map { info in
            let error = URLError(URLError.Code(rawValue: code), userInfo: info)
            let bridged = error as NSError
            return [
                error.localizedDescription, bridged.localizedDescription,
                bridged.localizedFailureReason, bridged.localizedRecoverySuggestion,
            ]
        }
        r.record(String(code), fields)
    }
}
