// SPDX-License-Identifier: Apache-2.0
// C3: init(rawValue:) with 2 and with -1: nil, or the case it gives.
import Foundation
import ProbeKit

private func policyName(_ policy: NSCoder.DecodingFailurePolicy) -> String {
    switch policy {
    case .raiseException: return "raiseException"
    case .setErrorAndReturn: return "setErrorAndReturn"
    @unknown default: return "rawValue \(policy.rawValue)"
    }
}

func probe_Foundation_NSCoding_c3_init_rawvalue_outside(_ r: Recorder) {
    r.record("from_2", NSCoder.DecodingFailurePolicy(rawValue: 2).map(policyName))
    r.record("from_minus_1", NSCoder.DecodingFailurePolicy(rawValue: -1).map(policyName))
}
