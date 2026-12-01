// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k7_mutable_init_string(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let b = NSMutableString(string: "abc")
    b.append("d")
    r.record("units", units(b))
}
