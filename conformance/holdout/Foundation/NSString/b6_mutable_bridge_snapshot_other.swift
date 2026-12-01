// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b6_mutable_bridge_snapshot_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    let m = NSMutableString(string: "\u{1F600}")
    let s = m as String
    m.setString("other")
    r.record("string", u16(s))
    r.record("object", units(m))
}
