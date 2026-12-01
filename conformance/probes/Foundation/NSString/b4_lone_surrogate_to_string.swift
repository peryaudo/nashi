// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b4_lone_surrogate_to_string(_ r: Recorder) {
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    func scal(_ s: String) -> [Int] { s.unicodeScalars.map { Int($0.value) } }
    let u: [UInt16] = [0x61, 0xD83D, 0x62]
    let x = NSString(characters: u, length: 3)
    let s = x as String
    r.record("utf16", u16(s))
    r.record("scalars", scal(s))
}
