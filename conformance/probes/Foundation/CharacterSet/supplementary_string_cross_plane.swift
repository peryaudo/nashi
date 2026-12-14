// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_supplementary_string_cross_plane(_ r: Recorder) {
    let text = "\u{1F600}\u{20400}"
    let points: [UInt32] = [0x61, 0xF600, 0xF601, 0x400, 0x1F600, 0x1F601, 0x10400, 0x20400]
    func members(_ set: CharacterSet) -> [UInt32] {
        points.filter { set.contains(Unicode.Scalar($0)!) }
    }
    let initial = CharacterSet(charactersIn: text)
    r.record("initialized", members(initial))
    var inserted = CharacterSet()
    inserted.insert(charactersIn: text)
    r.record("inserted", members(inserted))
    var removed = CharacterSet()
    for point in points {
        removed.insert(Unicode.Scalar(point)!)
    }
    removed.remove(charactersIn: text)
    r.record("remainingAfterStringRemoval", members(removed))
}
