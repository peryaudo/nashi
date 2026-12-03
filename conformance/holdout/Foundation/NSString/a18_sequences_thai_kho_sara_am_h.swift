// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a18_sequences_thai_kho_sara_am_h(_ r: Recorder) {
    func fromu(_ u: [UInt16]) -> NSString { NSString(characters: u, length: u.count) }
    let x = fromu([0x0E02, 0x0E33])
    var out: [[Int]] = []
    for i in 0..<x.length {
        let s = x.rangeOfComposedCharacterSequence(at: i)
        out.append([s.location, s.length])
    }
    r.record("sequences", out)
}
