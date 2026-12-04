// SPDX-License-Identifier: Apache-2.0
// F10: failWithError(_:) on an archiver, under its own policy (read first): error afterwards, and
// whether encodedData is produced. May end the process.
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

func probe_Foundation_NSCoding_f10_archiver_fail(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    r.record("policy", policyName(archiver.decodingFailurePolicy))
    archiver.encode(Int(1), forKey: "x")
    archiver.failWithError(NSError(domain: "probe.f10", code: 1))
    r.record("error", errorInfo(archiver.error))
    archiver.finishEncoding()
    r.record("data_length_positive", archiver.encodedData.count > 0)
}
