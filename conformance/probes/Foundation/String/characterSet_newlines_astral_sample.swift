// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_characterSet_newlines_astral_sample(_ r: Recorder) {
    let samples: [UInt32] = [0x10000, 0x1F600, 0xE0001, 0x10FFFF]
    r.record("members", samples.map { CharacterSet.newlines.contains(Unicode.Scalar($0)!) })
}
