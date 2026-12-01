// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c12_hash_literal_vs_copy(_ r: Recorder) {
    let a: NSString = "abc"
    let m = NSMutableString(string: "abc")
    let c = m.copy() as! NSString
    r.record("equal", a.hash == c.hash)
}
