// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m9_init_string_nsstring_copies_h(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "hello")
    let x = NSString(string: m)
    m.setString("x")
    r.record("copy", units(x))
    r.record("original", units(m))
}
