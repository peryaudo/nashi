// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_bitmap_only_zero_supplementary_plane(_ r: Recorder) {
    var bitmap = Data(repeating: 0, count: 16385)
    bitmap[8192] = 1
    let set = CharacterSet(bitmapRepresentation: bitmap)
    r.record("empty", set.isEmpty)
    let planes: [UInt8] = [0, 1, 2]
    r.record("hasMembers", planes.map { set.hasMember(inPlane: $0) })
    r.record("equalsEmpty", set == CharacterSet())
}
