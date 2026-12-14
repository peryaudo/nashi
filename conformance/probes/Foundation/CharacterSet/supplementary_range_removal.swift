// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_supplementary_range_removal(_ r: Recorder) {
    let points: [UInt32] = [0xF600, 0xF601, 0x1F600, 0x1F601, 0x20400]
    var set = CharacterSet()
    for point in points {
        set.insert(Unicode.Scalar(point)!)
    }
    set.remove(charactersIn: "\u{1F600}"..."\u{1F601}")
    r.record("remaining", points.filter { set.contains(Unicode.Scalar($0)!) })
}
