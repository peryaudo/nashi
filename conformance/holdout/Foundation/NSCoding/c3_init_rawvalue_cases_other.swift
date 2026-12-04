// SPDX-License-Identifier: Apache-2.0
// C3: as the public probe c3_init_rawvalue_cases, through the cases' rawValue read in the opposite
// order.
import Foundation
import ProbeKit

private func policyName(_ policy: NSCoder.DecodingFailurePolicy) -> String {
    switch policy {
    case .raiseException: return "raiseException"
    case .setErrorAndReturn: return "setErrorAndReturn"
    @unknown default: return "rawValue \(policy.rawValue)"
    }
}

func probe_Foundation_NSCoding_c3_init_rawvalue_cases_other(_ r: Recorder) {
    let set = NSCoder.DecodingFailurePolicy(rawValue: NSCoder.DecodingFailurePolicy.setErrorAndReturn.rawValue)
    let raise = NSCoder.DecodingFailurePolicy(rawValue: NSCoder.DecodingFailurePolicy.raiseException.rawValue)
    r.record("from_set_error_and_return", set.map(policyName))
    r.record("from_raise_exception", raise.map(policyName))
}
