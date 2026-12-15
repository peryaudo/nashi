// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_cross_plane_bmp_offset_boundaries_mutable_intersection(_ r: Recorder) {
    let ranges: [(UInt32, UInt32)] = [
        (0x0063, 0x20100),
        (0x0063, 0x2FFFF),
        (0x0063, 0x20061),
        (0x0063, 0x20063),
        (0x0063, 0x20065),
        (0x0000, 0x20008),
        (0x0040, 0x20008),
        (0xFFFF, 0x20008),
        (0x0063, 0x30008),
        (0x0063, 0x40100),
        (0x0063, 0x10008),
        (0x0063, 0x1FFFF),
    ]

    func byteNeighbors(_ offset: UInt32) -> [UInt32] {
        let base = Int(offset) & ~7
        let value = Int(offset)
        return [base - 1, base, value - 1, value, value + 1, base + 7, base + 8]
            .filter { (0...0xFFFF).contains($0) }
            .map { UInt32($0) }
    }

    func record(_ bitmap: Data, key: String, points: [UInt32], contains: (UInt32) -> Bool) {
        r.record("\(key).points", points)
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

    for (start, end) in ranges {
        let lowEnd = end & 0xFFFF
        let offsets = Set(byteNeighbors(start) + byteNeighbors(lowEnd)).union([0, 0xFFFF]).sorted()
        let points = (0...max(2, end >> 16)).flatMap { plane in
            offsets.map { (plane << 16) + $0 }
        }
        let bounds = Unicode.Scalar(start)!...Unicode.Scalar(end)!
        let operand = CharacterSet(charactersIn: bounds)
        let key = "\(start).\(end)"
        let result = NSMutableCharacterSet(charactersIn: "ab")
        result.invert()
        result.addCharacters(in: "\u{1FFFF}\u{20000}")
        result.formIntersection(with: operand.inverted)
        record(result.bitmapRepresentation, key: key, points: points, contains: result.longCharacterIsMember)
    }
}
