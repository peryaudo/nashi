// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c12_hash_literal_vs_mutable(_ r: Recorder) {
    let a: NSString = "abc"
    let m = NSMutableString(string: "ab")
    m.append("c")
    r.record("equal", a.hash == m.hash)
}
