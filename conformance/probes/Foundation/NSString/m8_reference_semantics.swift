// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m8_reference_semantics(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "ab")
    let alias = m
    alias.append("c")
    r.record("both_show", [units(m), units(alias)])
    func addBang(_ x: NSMutableString) { x.append("!") }
    addBang(m)
    r.record("after_call", units(m))
}
