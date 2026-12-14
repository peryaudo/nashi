// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_cross_plane_algebra_operands_mutable_intersection(_ r: Recorder) {
    let points: [UInt32] = [
        0x61, 0x63, 0x10400, 0x1FFFE, 0x1FFFF, 0x20000, 0x20001, 0x20002,
        0x2A000, 0x2FFFF, 0x30000, 0xE0001, 0x10FFFD,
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

    let ranges: [(String, ClosedRange<UInt32>)] = [
        ("excludedSingleton", 0x20000...0x20000),
        ("samePlaneSingleton", 0x20001...0x20001),
        ("planeTwoRange", 0x20000...0x20002),
        ("planeOneSingleton", 0x10400...0x10400),
        ("crossPlaneRange", 0x1FFFF...0x20001),
    ]
    var bitmap = Data(repeating: 0, count: 16385)
    bitmap[8192] = 2
    bitmap[8193] = 1
    let operands = ranges.map { key, bounds in
        let lower = Unicode.Scalar(bounds.lowerBound)!
        let upper = Unicode.Scalar(bounds.upperBound)!
        return (key, CharacterSet(charactersIn: lower...upper))
    } + [
        ("stringSingleton", CharacterSet(charactersIn: "\u{20000}")),
        ("stringPair", CharacterSet(charactersIn: "\u{20000}\u{20001}")),
        ("bitmapSingleton", CharacterSet(bitmapRepresentation: bitmap)),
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
