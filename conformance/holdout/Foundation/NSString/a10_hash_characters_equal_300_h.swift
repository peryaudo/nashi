// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a10_hash_characters_equal_300_h(_ r: Recorder) {
    let u: [UInt16] = (0..<300).map { UInt16(0x61 + $0 % 26) }
    let s = String(decoding: u, as: UTF16.self)
    r.record("equal", NSString(string: s).hash == NSString(characters: u, length: u.count).hash)
}
