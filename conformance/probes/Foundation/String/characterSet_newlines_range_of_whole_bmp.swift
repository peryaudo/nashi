// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_characterSet_newlines_range_of_whole_bmp(_ r: Recorder) {
    var members: [Int] = []
    for v in 0...0xFFFF where !(0xD800...0xDFFF).contains(v) {
        let s = "a" + String(Unicode.Scalar(UInt32(v))!) + "b"
        if s.rangeOfCharacter(from: .newlines) != nil { members.append(v) }
    }
    r.record("members", members)
}
