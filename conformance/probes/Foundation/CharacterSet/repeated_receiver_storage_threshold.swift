// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_repeated_receiver_storage_threshold(_ r: Recorder) {
    let initial = CharacterSet(charactersIn: String(repeating: "a", count: 63))
    var inserted = initial
    inserted.insert(charactersIn: "b")
    var merged = initial
    merged.formUnion(CharacterSet(charactersIn: "b"))

    let points: [Unicode.Scalar] = ["a", "b", "c"]
    for (operation, set) in [("insert", inserted), ("formUnion", merged)] {
        r.record("\(operation).description", set.description)
        r.record("\(operation).membership", points.map { set.contains($0) })
        do {
            let data = try NSKeyedArchiver.archivedData(
                withRootObject: set as NSCharacterSet, requiringSecureCoding: true
            )
            let plist = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
            let objects = (plist as? [String: Any])?["$objects"] as? [Any] ?? []
            let dictionaries = objects.compactMap { $0 as? [String: Any] }
            r.record("\(operation).archiveKeys", dictionaries.filter { $0["$class"] != nil }.map { $0.keys.sorted() })
        } catch {
            r.record("\(operation).archiveSucceeded", false)
        }
    }
}
