// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_supplementary_removed_range_bitmap(_ r: Recorder) {
    var set = CharacterSet(charactersIn: "\u{1F600}\u{1F602}")
    set.remove(charactersIn: "\u{1F600}"..."\u{1F602}")
    let lowPoints = [0xF600, 0xF601, 0xF602]
    r.record("bmpMembers", lowPoints.filter { set.contains(Unicode.Scalar($0)!) })
    r.record("planeOne", set.hasMember(inPlane: 1))
    r.record("equalsEmpty", set == CharacterSet())
    let bitmap = set.bitmapRepresentation
    r.record("length", bitmap.count)
    r.record("planes", stride(from: 8192, to: bitmap.count, by: 8193).map { Int(bitmap[$0]) })
    r.record("nonzeroBytes", bitmap.enumerated().compactMap {
        $0.element == 0 ? nil : [$0.offset, Int($0.element)]
    })
}
