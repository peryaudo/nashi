// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c12_hash_literal_vs_characters_other(_ r: Recorder) {
    let a: NSString = "xyz"
    let u: [UInt16] = [0x78, 0x79, 0x7A]
    let b = NSString(characters: u, length: 3)
    r.record("equal", a.hash == b.hash)
}
