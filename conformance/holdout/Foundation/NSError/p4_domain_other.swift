// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p4_domain_other(_ r: Recorder) {
    let domain = "probe\tNSError\u{1F600}."
    let e = NSError(domain: domain, code: 1)
    r.record("domain", e.domain)
    r.record("description_nonempty", !e.localizedDescription.isEmpty)
}
