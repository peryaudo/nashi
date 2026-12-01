// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_r8_second_provider_and_nil_Counts: @unchecked Sendable {
    var first = 0
    var second = 0
}

func probe_Foundation_NSError_r8_second_provider_and_nil(_ r: Recorder) {
    let d = "probe.NSError.r8_second_provider_and_nil"
    let counts = PE_r8_second_provider_and_nil_Counts()
    let e = NSError(domain: d, code: 8)
    let other = NSError(domain: d + ".without_provider", code: 8)
    let expected = other.localizedDescription.replacingOccurrences(of: d + ".without_provider", with: d)
    NSError.setUserInfoValueProvider(forDomain: d) { _, key in
        guard key == NSLocalizedDescriptionKey else { return nil }
        counts.first += 1
        return "R8-FIRST"
    }
    NSError.setUserInfoValueProvider(forDomain: d) { _, key in
        guard key == NSLocalizedDescriptionKey else { return nil }
        counts.second += 1
        return "R8-SECOND"
    }
    r.record("two_description", e.localizedDescription)
    r.record("two_counts", [counts.first, counts.second])
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
    r.record("nil_provider_is_nil", NSError.userInfoValueProvider(forDomain: d) == nil)
    let after = e.localizedDescription
    r.record("nil_description_is_first", after == "R8-FIRST")
    r.record("nil_description_is_second", after == "R8-SECOND")
    r.record("nil_description_is_default", after == expected)
    r.record("nil_counts", [counts.first, counts.second])
}
