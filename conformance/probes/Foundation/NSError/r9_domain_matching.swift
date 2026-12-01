// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class PE_r9_domain_matching_Log: @unchecked Sendable {
    var keys: [String] = []
    var errors: [NSError] = []
}

func probe_Foundation_NSError_r9_domain_matching(_ r: Recorder) {
    let d = "probe.NSError.r9_domain_matching"
    let log = PE_r9_domain_matching_Log()
    NSError.setUserInfoValueProvider(forDomain: d) { _, key in
        guard key == NSLocalizedDescriptionKey else { return nil }
        log.keys.append(key)
        return "R9-PROVIDER"
    }
    let domains: [String] = [d, d.uppercased(), d + ".suffix", "probe.NSError.r9_domain_matching_unrelated"]
    for (i, domain) in domains.enumerated() {
        log.keys = []
        let text = NSError(domain: domain, code: 9).localizedDescription
        r.record("\(i)_is_provider", text == "R9-PROVIDER")
        r.record("\(i)_calls", log.keys.count)
    }
    NSError.setUserInfoValueProvider(forDomain: d, provider: nil)
}
