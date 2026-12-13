// SPDX-License-Identifier: Apache-2.0
// N11: the keys of the archive object of an absolute URL without a base.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_n11_archive_keys_no_base(_ r: Recorder) {
    guard let u = URL(string: "https://example.com/a/b") else {
        r.record("unwrapped", false)
        return
    }
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: u as NSURL, requiringSecureCoding: true),
          let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any],
          let objects = plist["$objects"] as? [Any] else {
        r.record("archived", false)
        return
    }
    var keySets: [[String]] = []
    for o in objects {
        if let d = o as? [String: Any], d["$class"] != nil {
            keySets.append(d.keys.sorted())
        }
    }
    r.record("object_key_sets", keySets)
}
