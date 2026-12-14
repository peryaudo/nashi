// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_inverted_supplementary_runs_mutable(_ r: Recorder) {
    let alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
    let receivers = [
        ("short", "ab"),
        ("length64", String(alphabet.prefix(64))),
        ("length66", alphabet),
    ]
    let inputs = [
        ("longRun", "\u{1F600}\u{1F601}\u{1F602}\u{1F603}"),
        ("interrupted", "\u{1F600}!\u{1F601}"),
        ("wordBoundary", "\u{1F63F}\u{1F640}"),
        ("planeBoundary", "\u{1FFFF}\u{20000}"),
        ("repeatedPair", "\u{1F600}\u{1F601}\u{1F605}\u{1F600}\u{1F601}"),
        ("overlappingPair", "\u{1F600}\u{1F601}\u{1F605}\u{1F601}\u{1F602}"),
    ]

    for (receiverKind, source) in receivers {
        for (inputKind, text) in inputs {
            let key = "\(receiverKind).\(inputKind)"
            let incoming = Array(text.unicodeScalars)
            let set = NSMutableCharacterSet(charactersIn: source)
            set.invert()
            set.addCharacters(in: text)
            r.record("\(key).membership", incoming.map { set.longCharacterIsMember($0.value) })
            let bitmap = set.bitmapRepresentation
            let planes = Set(incoming.map { Int($0.value >> 16) }).union([0])
            let offsets = stride(from: 8192, to: bitmap.count, by: 8193)
            for plane in planes.sorted() {
                let start = plane == 0 ? 0 : offsets.first { Int(bitmap[$0]) == plane }.map { $0 + 1 }
                let runs = start.map { offset in
                    // Each pair gives the start and byte value of a run in this plane.
                    let block = Array(bitmap[offset..<(offset + 8192)])
                    return block.indices.compactMap { index -> [Int]? in
                        guard index == 0 || block[index] != block[index - 1] else { return nil }
                        return [index, Int(block[index])]
                    }
                }
                r.record("\(key).plane\(plane)ByteRuns", runs)
            }
        }
    }
}
