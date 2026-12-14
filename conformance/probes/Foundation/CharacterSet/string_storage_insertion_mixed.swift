// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_string_storage_insertion_mixed(_ r: Recorder) {
    let alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"
    for length in 3...66 {
        let text = String(alphabet.prefix(length - 2)) + "\u{1F600}"
        var set = CharacterSet()
        set.insert(charactersIn: text)
        let reference = set as NSCharacterSet
        let points: [UInt32] = [0x41, 0x61, 0x7E, 0xF600, 0x1F600]
        let bitmap = reference.bitmapRepresentation
        let blocks = stride(from: 8192, to: bitmap.count, by: 8193)
        r.record("\(length).length", text.utf16.count)
        r.record("\(length).description", set.description)
        r.record("\(length).referenceIsMutableClass", reference is NSMutableCharacterSet)
        r.record("\(length).membership", points.map { set.contains(Unicode.Scalar($0)!) })
        r.record("\(length).referenceMembership", points.map { reference.longCharacterIsMember($0) })
        r.record("\(length).bitmapSize", bitmap.count)
        r.record("\(length).blockPlanes", blocks.map { Int(bitmap[$0]) })
        r.record("\(length).nonzeroBytes", bitmap.enumerated().compactMap {
            $0.element == 0 ? nil : [$0.offset, Int($0.element)]
        })
        do {
            let payload = try NSKeyedArchiver.archivedData(withRootObject: reference, requiringSecureCoding: true)
            let plist = try PropertyListSerialization.propertyList(from: payload, options: [], format: nil)
            let objects = (plist as? [String: Any])?["$objects"] as? [Any] ?? []
            let dictionaries = objects.compactMap { $0 as? [String: Any] }
            r.record("\(length).archiveKeys", dictionaries.filter { $0["$class"] != nil }.map { $0.keys.sorted() })
        } catch {
            r.record("\(length).archiveSucceeded", false)
        }
    }
}
