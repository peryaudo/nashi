// SPDX-License-Identifier: Apache-2.0
// C4: the keys of the archived object.
import Foundation
import ProbeKit

func probe_Foundation_NSRegularExpression_c4_archive_keys(_ r: Recorder) {
    func mk(_ p: String, _ o: NSRegularExpression.Options = []) -> NSRegularExpression? { try? NSRegularExpression(pattern: p, options: o) }
    guard let re = mk("a|b", .caseInsensitive) else { r.record("created", false); return }
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: re, requiringSecureCoding: true) else { r.record("archived", false); return }
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any],
          let objects = plist["$objects"] as? [Any], objects.count > 1,
          let root = objects[1] as? [String: Any] else { r.record("read", false); return }
    r.record("keys", root.keys.sorted())
}
