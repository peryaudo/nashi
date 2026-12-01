// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m3_insert_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "wxyz")
    m.insert("<", at: 0)
    r.record("at_0", units(m))
    m.insert("--", at: 3)
    r.record("middle", units(m))
    m.insert(">", at: m.length)
    r.record("at_length", units(m))
    m.insert("", at: 5)
    r.record("empty_argument", units(m))
    let p = NSMutableString(string: "a\u{1F44D}")
    p.insert("\u{E9}", at: 2)
    r.record("inside_pair", units(p))
}
