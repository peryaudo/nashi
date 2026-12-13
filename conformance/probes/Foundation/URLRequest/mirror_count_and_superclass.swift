// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_mirror_count_and_superclass(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = URLRequest(url: u)
    let m = q.customMirror
    r.record("count", m.children.count)
    r.record("has_super", m.superclassMirror != nil)
}
