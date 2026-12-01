// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p4_domain_spaces_nonascii(_ r: Recorder) {
    let domain = "probe NSError p4 \u{00E9}\u{65E5}\u{672C}"
    let e = NSError(domain: domain, code: 1)
    r.record("domain", e.domain)
    r.record("description_nonempty", !e.localizedDescription.isEmpty)
}
