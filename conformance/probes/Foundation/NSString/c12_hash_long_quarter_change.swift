// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c12_hash_long_quarter_change(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let a = String(repeating: "a", count: 200)
    var chars = Array(a)
    chars[50] = "b"
    let b = String(chars)
    r.record("equal", ns(a).hash == ns(b).hash)
}
