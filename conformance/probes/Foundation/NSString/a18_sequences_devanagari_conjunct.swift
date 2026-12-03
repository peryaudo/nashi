// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a18_sequences_devanagari_conjunct(_ r: Recorder) {
    func fromu(_ u: [UInt16]) -> NSString { NSString(characters: u, length: u.count) }
    let x = fromu([0x0915, 0x094D, 0x0937])
    var out: [[Int]] = []
    for i in 0..<x.length {
        let s = x.rangeOfComposedCharacterSequence(at: i)
        out.append([s.location, s.length])
    }
    r.record("sequences", out)
}
