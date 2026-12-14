// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_explicit_plane_codable(_ r: Recorder) {
    var bitmap = Data(repeating: 0, count: 16385)
    bitmap[8192] = 1

    do {
        let original = CharacterSet(bitmapRepresentation: bitmap)
        let payload = try JSONEncoder().encode(original)
        let set = try JSONDecoder().decode(CharacterSet.self, from: payload)
        r.record("decoded", true)
        r.record("bitmapMatchesInput", set.bitmapRepresentation == bitmap)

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
    } catch {
        r.record("decoded", false)
    }
}
