// SPDX-License-Identifier: Apache-2.0
// A1: decodingFailurePolicy, allowedClasses, error and systemVersion of a new archiver from
// NSKeyedArchiver(requiringSecureCoding: false).
import Foundation
import ProbeKit

private func policyName(_ policy: NSCoder.DecodingFailurePolicy) -> String {
    switch policy {
    case .raiseException: return "raiseException"
    case .setErrorAndReturn: return "setErrorAndReturn"
    @unknown default: return "rawValue \(policy.rawValue)"
    }
}

func probe_Foundation_NSCoding_a1_secure_false_coder_state(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    r.record("decoding_failure_policy", policyName(archiver.decodingFailurePolicy))
    let allowed: Set<AnyHashable>? = archiver.allowedClasses
    r.record("allowed_classes", allowed.map { set in set.compactMap { ($0.base as? AnyClass).map { NSStringFromClass($0) } }.sorted() })
    r.record("error_is_nil", archiver.error == nil)
    r.record("system_version", archiver.systemVersion)
}
