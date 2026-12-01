// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_c10_provider_before_bridging_Counter: @unchecked Sendable {
    var calls = 0
}

enum PE_c10_provider_before_bridging_E: CustomNSError, LocalizedError {
    case a
    static var errorDomain: String { "probe.NSError.c10_provider_before_bridging" }
    var errorDescription: String? { "FROM-PROTOCOL" }
}

func probe_Foundation_NSError_c10_provider_before_bridging(_ r: Recorder) {
    let d = "probe.NSError.c10_provider_before_bridging"
    let counter = PE_c10_provider_before_bridging_Counter()
    NSError.setUserInfoValueProvider(forDomain: d) { _, key in
        guard key == NSLocalizedDescriptionKey else { return nil }
        counter.calls += 1
        return "PROBE-PROVIDER"
    }
    let n = PE_c10_provider_before_bridging_E.a as NSError
    r.record("localizedDescription", n.localizedDescription)
    r.record("calls", counter.calls)
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
}
