// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b1_as_nsstring_u_umlaut_h(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    let s: String = "u\u{308}"
    let x = s as NSString
    r.record("units", units(x))
    r.record("equal_utf16", units(x) == u16(s))
}
