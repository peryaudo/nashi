// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c11_isEqual_object_and_operator_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let one = ns("2.5")
    r.record("number", one.isEqual(NSNumber(value: 2.5)))
    r.record("nil", one.isEqual(nil))
    let a: NSString = ns("hi")
    let b: NSString = ns("hi")
    let c: NSString = ns("HI")
    let d: NSString = ns("\u{F1}")
    let e: NSString = ns("n\u{303}")
    let f: NSString = ns("")
    let g: NSString = ns("")
    let m: NSString = NSMutableString(string: "hi")
    r.record("equal_op", [a == b, a == c, d == e, f == g, a == m, m == a])
}
