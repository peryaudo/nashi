// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b4_lone_surrogate_to_string_h(_ r: Recorder) {
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    func scal(_ s: String) -> [Int] { s.unicodeScalars.map { Int($0.value) } }
    let u: [UInt16] = [0x7A, 0xDC00]
    let x = NSString(characters: u, length: 2)
    let s = x as String
    r.record("utf16", u16(s))
    r.record("scalars", scal(s))
}
