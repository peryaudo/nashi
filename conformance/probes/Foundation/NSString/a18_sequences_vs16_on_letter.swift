// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a18_sequences_vs16_on_letter(_ r: Recorder) {
    func fromu(_ u: [UInt16]) -> NSString { NSString(characters: u, length: u.count) }
    let x = fromu([0x61, 0xFE0F, 0x62])
    var out: [[Int]] = []
    for i in 0..<x.length {
        let s = x.rangeOfComposedCharacterSequence(at: i)
        out.append([s.location, s.length])
    }
    r.record("sequences", out)
}
