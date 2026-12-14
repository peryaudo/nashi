// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_inverted_string_insertion_neighbors_mutable(_ r: Recorder) {
    let receivers = [
        ("bmp", "ab"),
        ("mixed", "a\u{1F600}"),
        ("supplementary", "\u{1F600}\u{10400}"),
    ]
    let inputs = [
        ("bmpFirst", "!\u{1F600}"),
        ("supplementaryFirst", "\u{1F600}!"),
        ("repeatedFirst", "\u{1F600}\u{10400}\u{1F600}"),
        ("receiverBMPFirst", "a\u{1F601}"),
        ("receiverSupplementaryFirst", "\u{1F600}\u{1F601}"),
    ]

    for (receiverKind, source) in receivers {
        for (inputKind, text) in inputs {
            let key = "\(receiverKind).\(inputKind)"
            let incoming = Array(text.unicodeScalars)
            let projections = incoming.map { Unicode.Scalar($0.value & 0xFFFF)! }
            let mutable = NSMutableCharacterSet(charactersIn: source)
            mutable.invert()
            r.record("\(key).before", incoming.map { mutable.longCharacterIsMember($0.value) })
            r.record("\(key).beforeProjections", projections.map { mutable.longCharacterIsMember($0.value) })
            mutable.addCharacters(in: text)
            let reference: NSCharacterSet = mutable
            let result = reference as CharacterSet
            r.record("\(key).membership", incoming.map { reference.longCharacterIsMember($0.value) })
            r.record("\(key).projectionMembership", projections.map { reference.longCharacterIsMember($0.value) })
            r.record("\(key).description", result.description)
            let bytes = reference.bitmapRepresentation
            let headers = stride(from: 8192, to: bytes.count, by: 8193)
            let planeOne = headers.first { bytes[$0] == 1 }.map { offset in
                // Each pair starts a run of identical bytes in the 8192-byte block.
                let block = Array(bytes[(offset + 1)..<(offset + 8193)])
                return block.indices.compactMap { index -> [Int]? in
                    guard index == 0 || block[index] != block[index - 1] else { return nil }
                    return [index, Int(block[index])]
                }
            }
            r.record("\(key).planeOneByteRuns", planeOne)
            do {
                let payload = try NSKeyedArchiver.archivedData(withRootObject: reference, requiringSecureCoding: true)
                let plist = try PropertyListSerialization.propertyList(from: payload, options: [], format: nil)
                let objects = (plist as? [String: Any])?["$objects"] as? [Any] ?? []
                let dictionaries = objects.compactMap { $0 as? [String: Any] }
                r.record("\(key).archiveKeys", dictionaries.filter { $0["$class"] != nil }.map { $0.keys.sorted() })
            } catch {
                r.record("\(key).archiveSucceeded", false)
            }
        }
    }
}
