// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p4_domain_long(_ r: Recorder) {
    let domain = "probe.NSError.p4_domain_long." + String(repeating: "x", count: 1_000 - 29)
    let e = NSError(domain: domain, code: 1)
    r.record("length", e.domain.count)
    r.record("domain_matches", e.domain == domain)
    r.record("description_nonempty", !e.localizedDescription.isEmpty)
}
