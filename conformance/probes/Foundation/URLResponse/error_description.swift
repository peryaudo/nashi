// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_error_description(_ r: Recorder) {
    func texts<T>(_ value: T) -> [String] {
        [String(describing: value), String(reflecting: value)]
    }
    r.record("error", texts(URLError(.cancelled)))
    r.record("code", texts(URLError.Code.cancelled))
    r.record("networkReason", texts(URLError.NetworkUnavailableReason.cellular))
}
