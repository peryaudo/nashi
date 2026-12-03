// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a29_lowercased_lone_surrogate(_ r: Recorder) {
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    func fromu(_ u: [UInt16]) -> NSString { NSString(characters: u, length: u.count) }
    r.record("units", u16(fromu([0x41, 0xD800, 0x42]).lowercased))
}
