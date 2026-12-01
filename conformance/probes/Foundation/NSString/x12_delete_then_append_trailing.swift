// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x12_delete_then_append_trailing(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = ns("/a/b/")
    let back = ns(x.deletingLastPathComponent).appendingPathComponent(x.lastPathComponent)
    r.record("back", back)
    r.record("equal", back == (x as String))
}
