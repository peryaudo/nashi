// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_description_full(_ r: Recorder) {
    guard let c = URLComponents(string: "https://user:pass@example.com:8443/a/b%20c?q=1&r=two%20words#frag%2Fx") else {
        r.record("parsed", false)
        return
    }
    r.record("description", c.description)
    r.record("interpolated", "\(c)")
}
