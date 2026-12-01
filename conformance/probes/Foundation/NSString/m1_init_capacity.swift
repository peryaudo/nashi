// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m1_init_capacity(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let a = NSMutableString(capacity: 0)
    r.record("zero", a.length)
    let b = NSMutableString(capacity: 4)
    r.record("four", b.length)
    b.append(String(repeating: "x", count: 100))
    r.record("four_after_append", b.length)
    a.append("abc")
    r.record("zero_after_append", units(a))
}
