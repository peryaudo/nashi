// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_characterSet_contains_ascii_urlPasswordAllowed(_ r: Recorder) {
    var members: [Int] = []
    for v in 0...0x7F {
        if CharacterSet.urlPasswordAllowed.contains(Unicode.Scalar(UInt8(v))) { members.append(v) }
    }
    r.record("members", members)
}
