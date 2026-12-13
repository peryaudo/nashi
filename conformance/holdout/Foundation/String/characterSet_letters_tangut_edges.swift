// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_characterSet_letters_tangut_edges(_ r: Recorder) {
    let samples: [UInt32] = [0x17001, 0x17ABC, 0x187F6, 0x18801, 0x18CD4, 0x18D01, 0x18D07]
    r.record("members", samples.map { CharacterSet.letters.contains(Unicode.Scalar($0)!) })
}
