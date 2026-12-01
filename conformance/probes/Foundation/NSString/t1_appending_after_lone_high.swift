// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t1_appending_after_lone_high(_ r: Recorder) {
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    let u: [UInt16] = [0x61, 0xD83D]
    let x = NSString(characters: u, length: 2)
    r.record("utf16", u16(x.appending("x")))
}
