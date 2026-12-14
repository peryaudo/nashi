// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_keyed_archive_1(_ r: Recorder) {
    let set = NSCharacterSet(range: NSRange(location: 97, length: 3))
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: set, requiringSecureCoding: true)
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSCharacterSet.self, from: data)
        let plist = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
        let archive = plist as? [String: Any]
        let objects = archive?["$objects"] as? [Any] ?? []
        let dictionaries = objects.compactMap { $0 as? [String: Any] }
        let classes = dictionaries.compactMap { $0["$classes"] as? [String] }
        let keys = dictionaries.filter { $0.keys.contains("$class") }.map { $0.keys.sorted() }
        r.record("objectKeys", keys)
        r.record("classes", classes)
        r.record("supportsSecureCoding", NSCharacterSet.supportsSecureCoding)
        r.record("equal", decoded.map { set.isEqual($0) })
        r.record("membership", decoded.map { value in [97, 120, 0x1F600].map { value.longCharacterIsMember(UInt32($0)) } })
    } catch {
        r.record("archiveRoundTrip", false)
    }
}
