// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_long_input_insertion_mixed(_ r: Recorder) {
    let text = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~\u{1F600}\u{20001}"
    var set = CharacterSet()
    set.insert(charactersIn: text)
    let reference = set as NSCharacterSet
    r.record("utf16Count", text.utf16.count)
    r.record("description", set.description)
    r.record("referenceIsMutableClass", reference is NSMutableCharacterSet)
    let points: [UInt32] = [0x41, 0xF600, 0x1, 0x1F600, 0x20001]
    r.record("membership", points.map { set.contains(Unicode.Scalar($0)!) })
    r.record("referenceMembership", points.map { reference.longCharacterIsMember($0) })
    let bitmap = reference.bitmapRepresentation

    let copy = reference.copy() as? NSCharacterSet
    r.record("copyIsMutableClass", copy.map { $0 is NSMutableCharacterSet })
    r.record("copyMembership", copy.map { copy in points.map { copy.longCharacterIsMember($0) } })
    r.record("copyBitmapMatches", copy.map { $0.bitmapRepresentation == bitmap })
    r.record("bitmapSize", bitmap.count)
    r.record("nonzeroBytes", bitmap.enumerated().compactMap {
        $0.element == 0 ? nil : [$0.offset, Int($0.element)]
    })
    do {
        let payload = try NSKeyedArchiver.archivedData(withRootObject: reference, requiringSecureCoding: true)
        let plist = try PropertyListSerialization.propertyList(from: payload, options: [], format: nil)
        let objects = (plist as? [String: Any])?["$objects"] as? [Any] ?? []
        let dictionaries = objects.compactMap { $0 as? [String: Any] }
        r.record("archiveKeys", dictionaries.filter { $0["$class"] != nil }.map { $0.keys.sorted() })
    } catch {
        r.record("archiveSucceeded", false)
    }
}
