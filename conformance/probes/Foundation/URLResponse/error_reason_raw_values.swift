// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_reason_raw_values(_ r: Recorder) {
    typealias Background = URLError.BackgroundTaskCancelledReason
    typealias Network = URLError.NetworkUnavailableReason
    r.record("background", [Background.userForceQuitApplication, .backgroundUpdatesDisabled, .insufficientSystemResources].map { $0.rawValue })
    r.record("network", [Network.cellular, .expensive, .constrained].map { $0.rawValue })
    if #available(iOS 26.1, macOS 26.1, *) {
        r.record("ultraConstrained", Network.ultraConstrained.rawValue)
    }
    r.record("backgroundFromRaw", (-1...5).map { Background(rawValue: $0)?.rawValue })
    r.record("networkFromRaw", (-1...5).map { Network(rawValue: $0)?.rawValue })
}
