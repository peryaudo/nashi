// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_reason_accessors(_ r: Recorder) {
    let values: [Any?] = [nil, 0, 2, 3, 99, NSNumber(value: 1), "1"]
    for (index, value) in values.enumerated() {
        var info: [String: Any] = [:]
        info[NSURLErrorBackgroundTaskCancelledReasonKey] = value
        info[NSURLErrorNetworkUnavailableReasonKey] = value
        let cancelled = URLError(.cancelled, userInfo: info)
        let offline = URLError(.notConnectedToInternet, userInfo: info)
        let unrelated = URLError(.badURL, userInfo: info)
        let background = cancelled.backgroundTaskCancelledReason?.rawValue
        let network = offline.networkUnavailableReason?.rawValue
        let unrelatedBackground = unrelated.backgroundTaskCancelledReason?.rawValue
        let unrelatedNetwork = unrelated.networkUnavailableReason?.rawValue
        r.record("case\(index)", [background, unrelatedBackground, network, unrelatedNetwork])
    }
}
