// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_x4_shared_domain_Counter: @unchecked Sendable {
    var calls = 0
}

enum PE_x4_shared_domain_E: CustomNSError {
    case a
    static var errorDomain: String { "probe.NSError.x4_shared_domain" }
    var errorUserInfo: [String: Any] { [NSLocalizedFailureReasonErrorKey: "X4-REASON"] }
}

func probe_Foundation_NSError_x4_shared_domain(_ r: Recorder) {
    let d = "probe.NSError.x4_shared_domain"
    let counter = PE_x4_shared_domain_Counter()
    NSError.setUserInfoValueProvider(forDomain: d) { _, key in
        guard key == NSLocalizedDescriptionKey else { return nil }
        counter.calls += 1
        return "X4-PROVIDER"
    }
    let n = PE_x4_shared_domain_E.a as NSError
    r.record("localizedDescription", n.localizedDescription)
    r.record("localizedFailureReason", n.localizedFailureReason.map { [$0] } ?? [])
    r.record("calls", counter.calls)
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
}
