// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a18_sequences_three_regional_indicators_jpu_h(_ r: Recorder) {
    func fromu(_ u: [UInt16]) -> NSString { NSString(characters: u, length: u.count) }
    let x = fromu([0xD83C, 0xDDEF, 0xD83C, 0xDDF5, 0xD83C, 0xDDFA])
    var out: [[Int]] = []
    for i in 0..<x.length {
        let s = x.rangeOfComposedCharacterSequence(at: i)
        out.append([s.location, s.length])
    }
    r.record("sequences", out)
}
