// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b4_lone_surrogate_bridge_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    func scal(_ s: String) -> [Int] { s.unicodeScalars.map { Int($0.value) } }
    let high: [UInt16] = [0xDE00, 0x41]
    let lone = NSString(characters: high, length: high.count)
    let s = lone as String
    r.record("utf16", u16(s))
    r.record("scalars", scal(s))
    r.record("back_units", units(s as NSString))
}
