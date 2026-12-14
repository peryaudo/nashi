// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_append_supplementary_receiver_mutable_add(_ r: Recorder) {
    func record(_ left: String, _ right: String, key: String) {
        let mutable = NSMutableCharacterSet(charactersIn: left)
        mutable.addCharacters(in: right)
        let reference: NSCharacterSet = mutable
        let set = reference as CharacterSet
        let points: [UInt32] = [
            0, 1, 0x61, 0x62, 0xF600, 0xF601, 0x10000, 0x1F600, 0x1F601, 0x20001
        ]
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

    let receivers = [
        ("mixed", "a\u{1F600}"),
        ("supplementary", "\u{10000}\u{20001}"),
    ]
    let alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
    let extraScalar = "\u{1F601}"
    for (kind, left) in receivers {
        record(left, "b", key: "\(kind).shortBMP")
        record(left, extraScalar, key: "\(kind).shortSupplementary")
        for length in 63...65 {
            let suffixLength = length - left.utf16.count
            let bmp = String(alphabet.prefix(suffixLength))
            let mixed = String(alphabet.prefix(suffixLength - 2)) + extraScalar
            record(left, bmp, key: "\(kind).bmpSuffix.\(length)")
            record(left, mixed, key: "\(kind).mixedSuffix.\(length)")
        }
    }
}
