// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p8_failure_reason_without_key(_ r: Recorder) {
    let none = NSError(domain: "probe.NSError.p8_failure_reason_without_key", code: 8)
    let described = NSError(domain: "probe.NSError.p8_failure_reason_without_key", code: 8, userInfo: [NSLocalizedDescriptionKey: "P8-DESC"])
    r.record("none_is_nil", none.localizedFailureReason == nil)
    r.record("none", none.localizedFailureReason ?? "")
    r.record("described_is_nil", described.localizedFailureReason == nil)
    r.record("described", described.localizedFailureReason ?? "")
}
