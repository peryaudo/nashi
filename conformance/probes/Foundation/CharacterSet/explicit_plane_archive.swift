// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_explicit_plane_archive(_ r: Recorder) {
    var bitmap = Data(repeating: 0, count: 16385)
    bitmap[8192] = 1

    do {
        let original = NSCharacterSet(bitmapRepresentation: bitmap)
        let payload = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        guard let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSCharacterSet.self, from: payload) else {
            r.record("decoded", false)
            return
        }
        let set = decoded as CharacterSet
        r.record("referenceBitmapMatchesInput", decoded.bitmapRepresentation == bitmap)
        r.record("referencePlaneZero", decoded.hasMemberInPlane(0))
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
