// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p7_failure_keys_text(_ r: Recorder) {
    let reason = NSError(domain: "probe.NSError.p7_failure_keys_text", code: 7, userInfo: [NSLocalizedFailureReasonErrorKey: "REASON."])
    let failure = NSError(domain: "probe.NSError.p7_failure_keys_text", code: 7, userInfo: [NSLocalizedFailureErrorKey: "FAILURE."])
    let both = NSError(domain: "probe.NSError.p7_failure_keys_text", code: 7, userInfo: [NSLocalizedFailureReasonErrorKey: "REASON.", NSLocalizedFailureErrorKey: "FAILURE."])
    let neither = NSError(domain: "probe.NSError.p7_failure_keys_text", code: 7)
    let errors = [reason, failure, both, neither]
    r.record("descriptions", errors.map { $0.localizedDescription })
}
