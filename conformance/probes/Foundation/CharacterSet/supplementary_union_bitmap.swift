// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_supplementary_union_bitmap(_ r: Recorder) {
    var set = CharacterSet(charactersIn: "a\u{1F600}")
    set.remove(charactersIn: "\u{1F600}"..."\u{1F600}")
    let points: [UInt32] = [0x61, 0xF600, 0xF601, 0x1F600, 0x1F601, 0x1F602]
    func members(_ value: CharacterSet) -> [UInt32] {
        points.filter { value.contains(Unicode.Scalar($0)!) }
    }
    r.record("remainingAfterRangeRemoval", members(set))

    var bitmap = Data(repeating: 0, count: 16385)
    bitmap[8192] = 1
    bitmap[8193 + 0xF601 / 8] = 2
    let result = set.union(CharacterSet(bitmapRepresentation: bitmap))
    let bytes = result.bitmapRepresentation
    r.record("unionMembers", members(result))
    r.record("planeOne", result.hasMember(inPlane: 1))
    r.record("bitmapLength", bytes.count)
    r.record("nonzeroBytes", bytes.enumerated().compactMap { $0.element == 0 ? nil : [$0.offset, Int($0.element)] })
}
