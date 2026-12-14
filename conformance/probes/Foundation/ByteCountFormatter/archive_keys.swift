// SPDX-License-Identifier: Apache-2.0
// The class name and keys of a formatter in a keyed archive.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_archive_keys(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowedUnits = [.useKB, .useMB]
    f.isAdaptive = false
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: false)
        let plist = try PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any]
        let objects = plist?["$objects"] as? [Any] ?? []
        let dictionaries = objects.compactMap { $0 as? [String: Any] }
        r.record("classes", dictionaries.compactMap { $0["$classname"] as? String }.sorted())
        r.record("keys", dictionaries.filter { $0["$classname"] == nil }.map { $0.keys.sorted().joined(separator: ",") }.sorted())
    } catch {
        r.record("threw", true)
    }
}
