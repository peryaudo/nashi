// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c12_hash_literal_vs_characters(_ r: Recorder) {
    let a: NSString = "abc"
    let u: [UInt16] = [0x61, 0x62, 0x63]
    let b = NSString(characters: u, length: 3)
    r.record("equal", a.hash == b.hash)
}
