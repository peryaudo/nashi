// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_characterSet_contains_high_urlFragmentAllowed(_ r: Recorder) {
    var members: [Int] = []
    for v in [0x80, 0xA0, 0xE9, 0xFF, 0x100, 0x3042, 0xFFFD, 0x10000, 0x1F600, 0x10FFFF] {
        if CharacterSet.urlFragmentAllowed.contains(Unicode.Scalar(UInt32(v))!) { members.append(v) }
    }
    r.record("members", members)
}
