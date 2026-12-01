// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c12_hash_long_middle_change_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let a = String(repeating: "q", count: 200)
    var chars = Array(a)
    chars[90] = "r"
    let b = String(chars)
    r.record("equal", ns(a).hash == ns(b).hash)
}
