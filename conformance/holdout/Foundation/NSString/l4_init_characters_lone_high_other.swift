// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l4_init_characters_lone_high_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let u: [UInt16] = [0x78, 0xD800, 0x79]
    let x = NSString(characters: u, length: u.count)
    r.record("units", units(x))
}
