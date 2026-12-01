// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c11_isEqual_object_and_operator(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let one = ns("1")
    r.record("number", one.isEqual(NSNumber(value: 1)))
    r.record("nil", one.isEqual(nil))
    let a: NSString = ns("abc")
    let b: NSString = ns("abc")
    let c: NSString = ns("ABC")
    let d: NSString = ns("\u{E9}")
    let e: NSString = ns("e\u{301}")
    let f: NSString = ns("")
    let g: NSString = ns("")
    let m: NSString = NSMutableString(string: "abc")
    r.record("equal_op", [a == b, a == c, d == e, f == g, a == m, m == a])
}
