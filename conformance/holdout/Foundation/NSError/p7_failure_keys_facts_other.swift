// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p7_failure_keys_facts_other(_ r: Recorder) {
    let reason = NSError(domain: "probe.NSError.p7_failure_keys_facts_other", code: 7, userInfo: [NSLocalizedFailureReasonErrorKey: "WHY-IT-FAILED"])
    let failure = NSError(domain: "probe.NSError.p7_failure_keys_facts_other", code: 7, userInfo: [NSLocalizedFailureErrorKey: "WHAT-FAILED"])
    let both = NSError(domain: "probe.NSError.p7_failure_keys_facts_other", code: 7, userInfo: [NSLocalizedFailureReasonErrorKey: "WHY-IT-FAILED", NSLocalizedFailureErrorKey: "WHAT-FAILED"])
    let neither = NSError(domain: "probe.NSError.p7_failure_keys_facts_other", code: 7)
    let errors = [reason, failure, both, neither]
    let base = neither.localizedDescription
    r.record("contains_reason", errors.map { $0.localizedDescription.contains("WHY-IT-FAILED") })
    r.record("contains_failure", errors.map { $0.localizedDescription.contains("WHAT-FAILED") })
    r.record("equals_neither", errors.map { $0.localizedDescription == base })
    r.record("failureReason", errors.map { $0.localizedFailureReason.map { [$0] } ?? [] })
}
