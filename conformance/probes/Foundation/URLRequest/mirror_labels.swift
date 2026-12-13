// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_mirror_labels(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = URLRequest(url: u)
    r.record("labels", q.customMirror.children.map { $0.label ?? "<nil>" })
}
