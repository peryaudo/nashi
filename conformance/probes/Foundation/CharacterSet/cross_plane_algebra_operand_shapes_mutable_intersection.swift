// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_cross_plane_algebra_operand_shapes_mutable_intersection(_ r: Recorder) {
    let points: [UInt32] = [
        0x61, 0x63, 0x10400, 0x1FFFE, 0x1FFFF, 0x20000, 0x20001, 0x20002,
        0x10000, 0x2A000, 0x2FFFF, 0x30000, 0x30001, 0xE0001, 0x10FFFD,
    ] + (4...16).map { UInt32($0) << 16 | 0x1234 }

    func record(_ bitmap: Data, key: String, contains: (UInt32) -> Bool) {
        r.record("\(key).membership", points.map(contains))
        let bytes = Array(bitmap)
        let headers = stride(from: 8192, to: bytes.count, by: 8193)
        r.record("\(key).planeHeaders", headers.map { Int(bytes[$0]) })
        for header in headers {
            let plane = bytes[header]
            // Each pair gives the starting offset and byte value of a run in the full block.
            let block = bytes[(header + 1)..<(header + 8193)]
            var previous: UInt8?
            var runs: [[Int]] = []
            for (offset, byte) in block.enumerated() where byte != previous {
                runs.append([offset, Int(byte)])
                previous = byte
            }
            r.record("\(key).plane\(plane)ByteRuns", runs)
        }
    }

    func bitmapSet(_ supplementary: [UInt32], includesC: Bool = false) -> CharacterSet {
        var bitmap = Data(repeating: 0, count: 8192)
        if includesC {
            bitmap[0x63 / 8] = 1 << (0x63 % 8)
        }
        let planes = Set(supplementary.map { $0 >> 16 })
        for plane in planes.sorted() {
            bitmap.append(UInt8(plane))
            var block = Data(repeating: 0, count: 8192)
            for point in supplementary where point >> 16 == plane {
                let offset = Int(point & 0xFFFF)
                block[offset / 8] |= 1 << (offset % 8)
            }
            bitmap.append(block)
        }
        return CharacterSet(bitmapRepresentation: bitmap)
    }

    let operands = [
        ("bitmapPlaneOne", bitmapSet([0x10400])),
        ("bitmapPlaneFour", bitmapSet([0x41234])),
        ("bitmapPlanesOneAndFour", bitmapSet([0x10400, 0x41234])),
        ("bitmapPlanesTwoAndFour", bitmapSet([0x20000, 0x41234])),
        ("bitmapBMPAndPlaneTwo", bitmapSet([0x20000], includesC: true)),
        ("stringBMPAndPlaneTwo", CharacterSet(charactersIn: "c\u{20000}")),
        ("rangeBMPToPlaneTwo", CharacterSet(charactersIn: "c"..."\u{20000}")),
    ]

    func makeReceiver() -> NSMutableCharacterSet {
        let set = NSMutableCharacterSet(charactersIn: "ab")
        set.invert()
        set.addCharacters(in: "\u{1FFFF}\u{20000}")
        return set
    }

    let original = makeReceiver()
    record(original.bitmapRepresentation, key: "before", contains: original.longCharacterIsMember)
    for (key, operand) in operands {
        let set = makeReceiver()
        set.formIntersection(with: operand.inverted)
        record(set.bitmapRepresentation, key: key, contains: set.longCharacterIsMember)
    }
}
