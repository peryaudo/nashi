// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_characterSet_alphanumerics_astral_sample(_ r: Recorder) {
    var todhri: [Int] = []
    for v in 0x105B8...0x105F8 where CharacterSet.alphanumerics.contains(Unicode.Scalar(UInt32(v))!) {
        todhri.append(v)
    }
    r.record("todhriNeighbourhood", todhri)
    let samples: [UInt32] = [0x10000, 0x1D7CE, 0x1F600, 0x20000, 0xE0001, 0x10FFFF]
    r.record("samples", samples.map { CharacterSet.alphanumerics.contains(Unicode.Scalar($0)!) })
}
