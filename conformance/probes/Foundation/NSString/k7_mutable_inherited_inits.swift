// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k7_mutable_inherited_inits(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let a = NSMutableString()
    a.append("x")
    r.record("init", units(a))
    let b = NSMutableString(string: "abc")
    b.append("d")
    r.record("init_string", units(b))
    let c = NSMutableString(utf8String: "abc")
    c?.append("d")
    r.record("init_utf8String_nil", c == nil)
    if let c { r.record("init_utf8String", units(c)) }
}
