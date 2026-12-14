// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_inverted_supplementary_operand_mutable_union(_ r: Recorder) {
    var bitmap = Data(repeating: 0, count: 16385)
    bitmap[8192] = 1
    bitmap[8193 + 0x0400 / 8] = 1 << (0x0400 % 8)
    let operandLengths = [1, 2, 31, 32, 33]

    let constructors: [(String, () -> NSMutableCharacterSet)] = [
        ("predefined", { NSMutableCharacterSet.letter() }),
        ("range", { NSMutableCharacterSet(range: NSRange(location: 0x10400, length: 1)) }),
        ("bitmap", { NSMutableCharacterSet(bitmapRepresentation: bitmap) }),
        ("string", { NSMutableCharacterSet(charactersIn: "ab") }),
    ]

    for (kind, makeReceiver) in constructors {
        for count in operandLengths {
            let mutable = makeReceiver()
            mutable.invert()
            let before = mutable as CharacterSet
            let incoming = [Unicode.Scalar(0x1F600)!] + (0..<(count - 1)).map {
                Unicode.Scalar(0x10400 + $0)!
            }
            let text = String(String.UnicodeScalarView(incoming))
            mutable.formUnion(with: CharacterSet(charactersIn: text))
            let result = mutable as CharacterSet
            let reference: NSCharacterSet = mutable
            let key = "\(kind).\(text.utf16.count)"
            r.record("\(key).before", incoming.map { before.contains($0) })
            r.record("\(key).membership", incoming.map { result.contains($0) })
            r.record("\(key).description", result.description)
            let bytes = result.bitmapRepresentation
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
