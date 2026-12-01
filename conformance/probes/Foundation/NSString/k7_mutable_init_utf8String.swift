// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k7_mutable_init_utf8String(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let c = NSMutableString(utf8String: "abc")
    r.record("nil", c == nil)
    c?.append("d")
    if let c { r.record("units", units(c)) }
}
