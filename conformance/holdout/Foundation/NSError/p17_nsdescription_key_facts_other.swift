// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p17_nsdescription_key_facts_other(_ r: Recorder) {
    let d = "probe.NSError.p17_nsdescription_key_facts_other"
    let value = "ZETA-SEVEN"
    let only = NSError(domain: d, code: 17, userInfo: ["NSDescription": value])
    let withReason = NSError(domain: d, code: 17, userInfo: ["NSDescription": value, NSLocalizedFailureReasonErrorKey: "REASON."])
    let none = NSError(domain: d, code: 17)
    let base = none.localizedDescription
    let errors = [only, withReason, none]
    r.record("contains_value", errors.map { $0.localizedDescription.contains(value) })
    r.record("equals_value", errors.map { $0.localizedDescription == value })
    r.record("equals_none", errors.map { $0.localizedDescription == base })
    r.record("only_failureReason", only.localizedFailureReason.map { [$0] } ?? [])
    r.record("only_description_contains_value", only.description.contains(value))
}
