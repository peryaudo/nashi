// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_l4_init_characters_reversed_pair_other(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let u: [UInt16] = [0xDC00, 0xDBFF]
    let x = NSString(characters: u, length: u.count)
    r.record("units", units(x))
}
