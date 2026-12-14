// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_reason_variant(_ r: Recorder) {
    let values: [Any] = [1, NSNumber(value: 2), -2, 5, "2"]
    for (index, value) in values.enumerated() {
        let info = [NSURLErrorBackgroundTaskCancelledReasonKey: value, NSURLErrorNetworkUnavailableReasonKey: value]
        let error = URLError(.networkConnectionLost, userInfo: info)
        r.record("case\(index)", [error.backgroundTaskCancelledReason?.rawValue, error.networkUnavailableReason?.rawValue])
    }
}
