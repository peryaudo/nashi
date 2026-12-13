// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_mirror_labels_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    var q = URLRequest(url: u)
    q.url = nil
    r.record("labels", q.customMirror.children.map { $0.label ?? "<nil>" })
    r.record("style", String(describing: q.customMirror.displayStyle))
}
