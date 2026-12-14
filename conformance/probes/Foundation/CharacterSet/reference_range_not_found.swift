// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_reference_range_not_found(_ r: Recorder) {
    let set = NSCharacterSet(range: NSRange(location: NSNotFound, length: 1))
    let points: [UInt32] = [0, 0xD7FF, 0xD800, 0xDFFF, 0xE000, 0x10FFFF]
    r.record("membership", points.map { set.longCharacterIsMember($0) })
}
