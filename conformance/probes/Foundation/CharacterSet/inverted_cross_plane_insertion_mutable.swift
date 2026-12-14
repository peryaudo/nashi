// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_inverted_cross_plane_insertion_mutable(_ r: Recorder) {
    let inputs: [(String, String, Int)] = [
        ("adjacentPlaneOneToTwo", "\u{1FFFF}\u{20000}", 1),
        ("gappedPlaneOneToTwo", "\u{1FFFF}\u{20001}", 1),
        ("adjacentPlaneTwoToThree", "\u{2FFFF}\u{30000}", 2),
    ]
    let points: [UInt32] = [
        0x1FFFD, 0x1FFFE, 0x1FFFF, 0x20000, 0x20001, 0x20002,
        0x2FFFD, 0x2FFFE, 0x2FFFF, 0x30000, 0x30001, 0x30002,
    ]

    for (key, text, firstPlane) in inputs {
        let set = NSMutableCharacterSet(charactersIn: "ab")
        set.invert()
        set.addCharacters(in: text)
        r.record("\(key).membership", points.map { set.longCharacterIsMember($0) })
        let bitmap = set.bitmapRepresentation
        let headers = stride(from: 8192, to: bitmap.count, by: 8193)
        for plane in firstPlane...(firstPlane + 1) {
            let runs = headers.first { Int(bitmap[$0]) == plane }.map { header in
                // Each pair starts a run of identical bytes in the 8192-byte block.
                let bytes = Array(bitmap[(header + 1)..<(header + 8193)])
                return bytes.indices.compactMap { index -> [Int]? in
                    guard index == 0 || bytes[index] != bytes[index - 1] else { return nil }
                    return [index, Int(bytes[index])]
                }
            }
            r.record("\(key).plane\(plane)ByteRuns", runs)
        }
    }
}
