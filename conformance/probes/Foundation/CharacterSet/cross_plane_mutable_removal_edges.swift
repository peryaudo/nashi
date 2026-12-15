// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_cross_plane_mutable_removal_edges(_ r: Recorder) {
    let points: [UInt32] = [
        0x1FFFF, 0x20000, 0x20001, 0x20002, 0x2FFFD, 0x2FFFE, 0x2FFFF,
        0x30000, 0x30001, 0x30002, 0x3FFFD, 0x3FFFE, 0x3FFFF, 0x40000,
    ]
    let inputs: [(String, ClosedRange<Int>, String)] = [
        ("singleton", 0x2FFFF...0x2FFFF, "\u{2FFFF}"),
        ("adjacent", 0x2FFFF...0x30000, "\u{2FFFF}\u{30000}"),
        ("gappedString", 0x2FFFF...0x30001, "\u{2FFFF}\u{30001}"),
        ("longer", 0x2FFFE...0x30000, "\u{2FFFE}\u{2FFFF}\u{30000}"),
    ]

    func makeReceiver() -> NSMutableCharacterSet {
        let set = NSMutableCharacterSet(charactersIn: "ab")
        set.invert()
        set.addCharacters(in: "\u{1FFFF}\u{20000}")
        return set
    }

    func record(_ set: NSCharacterSet, key: String) {
        r.record("\(key).membership", points.map { set.longCharacterIsMember($0) })
        let bitmap = set.bitmapRepresentation
        let headers = stride(from: 8192, to: bitmap.count, by: 8193)
        for plane in 2...3 {
            let runs = headers.first { Int(bitmap[$0]) == plane }.map { header in
                // Each pair starts a run of identical bytes in the complete plane block.
                let bytes = Array(bitmap[(header + 1)..<(header + 8193)])
                return bytes.indices.compactMap { index -> [Int]? in
                    guard index == 0 || bytes[index] != bytes[index - 1] else { return nil }
                    return [index, Int(bytes[index])]
                }
            }
            r.record("\(key).plane\(plane)ByteRuns", runs)
        }
    }

    record(makeReceiver(), key: "before")
    for (key, bounds, text) in inputs {
        let byRange = makeReceiver()
        let range = NSRange(location: bounds.lowerBound, length: bounds.upperBound - bounds.lowerBound + 1)
        byRange.removeCharacters(in: range)
        record(byRange, key: key + ".range")

        let byString = makeReceiver()
        byString.removeCharacters(in: text)
        record(byString, key: key + ".string")
    }
}
