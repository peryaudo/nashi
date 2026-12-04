// SPDX-License-Identifier: Apache-2.0
// F10: an archiver one step short of failWithError(_:), which ended the process under its policy:
// the policy, error after an encode, and whether encodedData is produced.
import Foundation
import ProbeKit

private func policyName(_ policy: NSCoder.DecodingFailurePolicy) -> String {
    switch policy {
    case .raiseException: return "raiseException"
    case .setErrorAndReturn: return "setErrorAndReturn"
    @unknown default: return "rawValue \(policy.rawValue)"
    }
}

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_f10_archiver_before_fail(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    r.record("policy", policyName(archiver.decodingFailurePolicy))
    archiver.encode(Int(1), forKey: "x")
    r.record("error", errorInfo(archiver.error))
    archiver.finishEncoding()
    r.record("data_length_positive", archiver.encodedData.count > 0)
}
