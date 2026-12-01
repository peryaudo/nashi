// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c11_operator_mutable(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let a: NSString = ns("abc")
    let m: NSString = NSMutableString(string: "abc")
    r.record("immutable_left", a == m)
    r.record("mutable_left", m == a)
}
