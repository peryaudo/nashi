// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_localized_text_48(_ r: Recorder) {
    // The oracle runs localized text probes with its configured en_US_POSIX locale.
    let url = URL(string: "https://example.com/a/b.txt")!
    let codes = [
        NSURLErrorFileOutsideSafeArea,
        0,
        -2,
        -998,
        -1023,
        -9999,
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
