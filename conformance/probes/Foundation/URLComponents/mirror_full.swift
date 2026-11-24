// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_mirror_full(_ r: Recorder) {
    guard let c = URLComponents(string: "https://user:pass@example.com:8443/a/b%20c?q=1&r=two%20words#frag%2Fx") else {
        r.record("parsed", false)
        return
    }
    let m = c.customMirror
    r.record("labels", m.children.map { $0.label })
    r.record("values", m.children.map { String(describing: $0.value) })
    r.record("displayStyle", m.displayStyle.map { String(describing: $0) })
}
