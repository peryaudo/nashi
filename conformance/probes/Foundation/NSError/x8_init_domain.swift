// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_x8_init_domain(_ r: Recorder) {
    r.record("before", true)
    let e = NSError()
    let domain = e.domain
    r.record("domain", domain)
    r.record("domain_is_empty", domain.isEmpty)
}
