// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b4_lone_surrogate_back(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let u: [UInt16] = [0x61, 0xD83D, 0x62]
    let x = NSString(characters: u, length: 3)
    let back = (x as String) as NSString
    r.record("units", units(back))
}
