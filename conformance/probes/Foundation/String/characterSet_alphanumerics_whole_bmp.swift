// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_characterSet_alphanumerics_whole_bmp(_ r: Recorder) {
    var members: [Int] = []
    for v in 0...0xFFFF where !(0xD800...0xDFFF).contains(v) {
        if CharacterSet.alphanumerics.contains(Unicode.Scalar(UInt32(v))!) { members.append(v) }
    }
    r.record("members", members)
}
