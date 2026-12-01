// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m9_init_string_nsstring_copies(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "abc")
    let x = NSString(string: m)
    m.append("d")
    r.record("copy", units(x))
    r.record("original", units(m))
}
