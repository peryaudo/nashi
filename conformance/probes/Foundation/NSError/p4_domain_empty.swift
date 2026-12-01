// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p4_domain_empty(_ r: Recorder) {
    r.record("before", true)
    let e = NSError(domain: "", code: 1)
    r.record("domain", e.domain)
    r.record("description_nonempty", !e.localizedDescription.isEmpty)
}
