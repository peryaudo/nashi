// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m1_init_capacity_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let a = NSMutableString(capacity: 1)
    r.record("one", a.length)
    let b = NSMutableString(capacity: 1000)
    r.record("thousand", b.length)
    b.append(String(repeating: "x", count: 1500))
    r.record("thousand_after_append", b.length)
    a.append("\u{1F600}")
    r.record("one_after_append", units(a))
}
