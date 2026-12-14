// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_explicit_plane_nonzero(_ r: Recorder) {
    var bitmap = Data(repeating: 0, count: 16385)
    bitmap[8192] = 1

    bitmap[8193 + 8] = 2
    let set = CharacterSet(bitmapRepresentation: bitmap)
    let member = Unicode.Scalar(0x10041)!
    r.record("containsMember", set.contains(member))
    r.record("equalsSingleton", set == CharacterSet(charactersIn: member...member))

    let result = set.bitmapRepresentation
    let blocks = stride(from: 8192, to: result.count, by: 8193)
    r.record("bitmapSize", result.count)
    r.record("blockPlanes", blocks.map { Int(result[$0]) })
    r.record("populatedBlocks", blocks.map { offset in
        result[(offset + 1)..<(offset + 8193)].contains { $0 != 0 }
    })
    r.record("hasMembers", (UInt8(0)...16).map { set.hasMember(inPlane: $0) })
    r.record("empty", set.isEmpty)
    r.record("equalsEmpty", set == CharacterSet())
}
