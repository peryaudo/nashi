// SPDX-License-Identifier: Apache-2.0
// C3: as the public probe c3_init_rawvalue_outside, with 7, 100 and Int.min.
import Foundation
import ProbeKit

private func policyName(_ policy: NSCoder.DecodingFailurePolicy) -> String {
    switch policy {
    case .raiseException: return "raiseException"
    case .setErrorAndReturn: return "setErrorAndReturn"
    @unknown default: return "rawValue \(policy.rawValue)"
    }
}

func probe_Foundation_NSCoding_c3_init_rawvalue_outside_other(_ r: Recorder) {
    r.record("from_7", NSCoder.DecodingFailurePolicy(rawValue: 7).map(policyName))
    r.record("from_100", NSCoder.DecodingFailurePolicy(rawValue: 100).map(policyName))
    r.record("from_int_min", NSCoder.DecodingFailurePolicy(rawValue: Int.min).map(policyName))
}
