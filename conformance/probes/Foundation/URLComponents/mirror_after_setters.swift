// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_mirror_after_setters(_ r: Recorder) {
    var c = URLComponents()
    c.scheme = "https"
    c.user = "user"
    c.password = "pass"
    c.host = "example.com"
    c.port = 8443
    c.path = "/a/b c"
    c.query = "q=1&r=two words"
    c.fragment = "frag/x"
    let m = c.customMirror
    r.record("labels", m.children.map { $0.label })
    r.record("values", m.children.map { String(describing: $0.value) })
    r.record("displayStyle", m.displayStyle.map { String(describing: $0) })
}
