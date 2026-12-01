// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l4_init_characters_lone_surrogates_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let high: [UInt16] = [0xD800]
    let low: [UInt16] = [0xDFFF, 0x41]
    let reversed: [UInt16] = [0x41, 0xDC00, 0xD800, 0x42]
    let a = NSString(characters: high, length: high.count)
    let b = NSString(characters: low, length: low.count)
    let c = NSString(characters: reversed, length: reversed.count)
    let d = NSString(characters: high, length: 0)
    r.record("lone_high", units(a))
    r.record("lone_low", units(b))
    r.record("reversed_pair", units(c))
    r.record("length_zero", units(d))
}
