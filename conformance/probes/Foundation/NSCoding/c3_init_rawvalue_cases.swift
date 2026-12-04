// SPDX-License-Identifier: Apache-2.0
// C3: init(rawValue:) with the raw value of each case gives that case (by name).
import Foundation
import ProbeKit

private func policyName(_ policy: NSCoder.DecodingFailurePolicy) -> String {
    switch policy {
    case .raiseException: return "raiseException"
    case .setErrorAndReturn: return "setErrorAndReturn"
    @unknown default: return "rawValue \(policy.rawValue)"
    }
}

func probe_Foundation_NSCoding_c3_init_rawvalue_cases(_ r: Recorder) {
    let raise = NSCoder.DecodingFailurePolicy(rawValue: NSCoder.DecodingFailurePolicy.raiseException.rawValue)
    let set = NSCoder.DecodingFailurePolicy(rawValue: NSCoder.DecodingFailurePolicy.setErrorAndReturn.rawValue)
    r.record("from_raise_exception", raise.map(policyName))
    r.record("from_set_error_and_return", set.map(policyName))
}
