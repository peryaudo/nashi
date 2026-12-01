// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m8_function_appends(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func addBang(_ x: NSMutableString) { x.append("!") }
    let m = NSMutableString(string: "abc")
    addBang(m)
    r.record("after_call", units(m))
}
