// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_mirror_child_values_changed(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.httpMethod = "POST"
    q.timeoutInterval = 9
    q.httpBody = Data([1, 2])
    var out: [String] = []
    for c in q.customMirror.children { out.append((c.label ?? "<nil>") + "=" + String(describing: c.value)) }
    r.record("children", out)
}
