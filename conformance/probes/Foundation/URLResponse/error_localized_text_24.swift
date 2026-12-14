// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_localized_text_24(_ r: Recorder) {
    // The oracle runs localized text probes with its configured en_US_POSIX locale.
    let url = URL(string: "https://example.com/a/b.txt")!
    let codes = [
        URLError.Code.dnsLookupFailed.rawValue,
        URLError.Code.downloadDecodingFailedMidStream.rawValue,
        URLError.Code.downloadDecodingFailedToComplete.rawValue,
        URLError.Code.fileDoesNotExist.rawValue,
        URLError.Code.fileIsDirectory.rawValue,
        URLError.Code.httpTooManyRedirects.rawValue,
        URLError.Code.internationalRoamingOff.rawValue,
        URLError.Code.networkConnectionLost.rawValue,
        URLError.Code.noPermissionsToReadFile.rawValue,
        URLError.Code.notConnectedToInternet.rawValue,
        URLError.Code.redirectToNonExistentLocation.rawValue,
        URLError.Code.requestBodyStreamExhausted.rawValue,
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
