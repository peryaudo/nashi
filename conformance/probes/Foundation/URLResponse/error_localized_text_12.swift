// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_localized_text_12(_ r: Recorder) {
    // The oracle runs localized text probes with its configured en_US_POSIX locale.
    let url = URL(string: "https://example.com/a/b.txt")!
    let codes = [
        URLError.Code.cannotDecodeRawData.rawValue,
        URLError.Code.cannotFindHost.rawValue,
        URLError.Code.cannotLoadFromNetwork.rawValue,
        URLError.Code.cannotMoveFile.rawValue,
        URLError.Code.cannotOpenFile.rawValue,
        URLError.Code.cannotParseResponse.rawValue,
        URLError.Code.cannotRemoveFile.rawValue,
        URLError.Code.cannotWriteToFile.rawValue,
        URLError.Code.clientCertificateRejected.rawValue,
        URLError.Code.clientCertificateRequired.rawValue,
        URLError.Code.dataLengthExceedsMaximum.rawValue,
        URLError.Code.dataNotAllowed.rawValue,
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
