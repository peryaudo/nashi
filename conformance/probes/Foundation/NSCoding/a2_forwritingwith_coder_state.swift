// SPDX-License-Identifier: Apache-2.0
// A2: decodingFailurePolicy, allowedClasses, error and systemVersion of a new archiver from
// NSKeyedArchiver(forWritingWith: NSMutableData()).
import Foundation
import ProbeKit

private func policyName(_ policy: NSCoder.DecodingFailurePolicy) -> String {
    switch policy {
    case .raiseException: return "raiseException"
    case .setErrorAndReturn: return "setErrorAndReturn"
    @unknown default: return "rawValue \(policy.rawValue)"
    }
}

func probe_Foundation_NSCoding_a2_forwritingwith_coder_state(_ r: Recorder) {
    let archiver = NSKeyedArchiver(forWritingWith: NSMutableData())
    r.record("decoding_failure_policy", policyName(archiver.decodingFailurePolicy))
    let allowed: Set<AnyHashable>? = archiver.allowedClasses
    r.record("allowed_classes", allowed.map { set in set.compactMap { ($0.base as? AnyClass).map { NSStringFromClass($0) } }.sorted() })
    r.record("error_is_nil", archiver.error == nil)
    r.record("system_version", archiver.systemVersion)
}
