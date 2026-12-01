// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b2_to_string_nul_h(_ r: Recorder) {
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    let u: [UInt16] = [0x0, 0x78, 0x79]
    let x = NSString(characters: u, length: u.count)
    let a = x as String
    let b = String(x)
    r.record("cast", u16(a))
    r.record("init", u16(b))
    r.record("equal", a == b && a == "\u{0}xy")
}
