// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_cross_plane_bmp_start_offsets(_ r: Recorder) {
    let offsets: [UInt32] = [0, 1, 7, 8, 9, 0x62, 0x63, 0x64, 0xFF, 0x100, 0x101, 0xFFFE, 0xFFFF]
    let points = offsets.map { 0x10000 + $0 } + offsets.map { 0x20000 + $0 }
    var original = CharacterSet(charactersIn: "ab").inverted
    original.insert(charactersIn: "\u{1FFFF}\u{20000}")

    func record(_ set: CharacterSet, key: String) {
        r.record("\(key).membership", points.map { set.contains(Unicode.Scalar($0)!) })
        let bitmap = set.bitmapRepresentation
        let headers = stride(from: 8192, to: bitmap.count, by: 8193)
        for plane in 1...2 {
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

    record(original, key: "before")
    for start in [UInt32(0x63), 0x100] {
        for end in [UInt32(0x20000), 0x20008] {
            let bounds = Unicode.Scalar(start)!...Unicode.Scalar(end)!
            let operand = CharacterSet(charactersIn: bounds)
            let key = "\(start).\(end)"
            record(original.subtracting(operand), key: key + ".subtract")
            record(original.intersection(operand.inverted), key: key + ".intersection")
        }
    }
}
