// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p16_reason_int_failureReason(_ r: Recorder) {
    let d = "probe.NSError.p16_reason_int_failureReason"
    let e = NSError(domain: d, code: 16, userInfo: [NSLocalizedFailureReasonErrorKey: 5])
    r.record("domain_matches", e.domain == d)
    r.record("code", e.code)
    r.record("failureReason", e.localizedFailureReason.map { [$0] } ?? [])
}
