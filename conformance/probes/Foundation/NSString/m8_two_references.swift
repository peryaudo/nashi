// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m8_two_references(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let a = NSMutableString(string: "abc")
    let b = a
    b.append("d")
    r.record("through_first", units(a))
}
