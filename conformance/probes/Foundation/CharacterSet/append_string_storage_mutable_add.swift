// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_append_string_storage_mutable_add(_ r: Recorder) {
    func record(_ left: String, _ right: String, key: String) {
        let mutable = NSMutableCharacterSet(charactersIn: left)
        mutable.addCharacters(in: right)
        let reference: NSCharacterSet = mutable
        let set = reference as CharacterSet
        let points: [UInt32] = [0x41, 0x61, 0x62, 0x63, 0x7E, 0xF600, 0x1F600]
        let bitmap = reference.bitmapRepresentation
        let blocks = stride(from: 8192, to: bitmap.count, by: 8193)
        r.record("\(key).inputLengths", [left.utf16.count, right.utf16.count])
        r.record("\(key).description", set.description)
        r.record("\(key).referenceIsMutableClass", reference is NSMutableCharacterSet)
        r.record("\(key).membership", points.map { set.contains(Unicode.Scalar($0)!) })
        r.record("\(key).referenceMembership", points.map { reference.longCharacterIsMember($0) })
        r.record("\(key).bitmapSize", bitmap.count)
        r.record("\(key).valueBitmapMatches", set.bitmapRepresentation == bitmap)
        r.record("\(key).blockPlanes", blocks.map { Int(bitmap[$0]) })
        r.record("\(key).nonzeroBytes", bitmap.enumerated().compactMap {
            $0.element == 0 ? nil : [$0.offset, Int($0.element)]
        })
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

    record("ab", "cd", key: "short")
    let alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
    let boundaryLengths = [60, 61, 62, 63, 64, 65, 66]
    for length in boundaryLengths {
        let split = length / 2
        let left = String(alphabet.prefix(split))
        let right = String(alphabet.dropFirst(split).prefix(length - split))
        record(left, right, key: "distinct.\(length)")

        let repeatedLeft = String(repeating: "a", count: split - 1) + "b"
        let repeatedRight = String(repeating: "a", count: length - split - 1) + "c"
        record(repeatedLeft, repeatedRight, key: "repeated.\(length)")

        let supplementary = "\u{1F600}"
        let bmp = String(alphabet.prefix(length - 2))
        record(bmp, supplementary, key: "bmpFirst.\(length)")
        record(supplementary, bmp, key: "supplementaryFirst.\(length)")
    }
}
