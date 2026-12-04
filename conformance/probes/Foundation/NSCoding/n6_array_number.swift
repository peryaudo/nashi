// SPDX-License-Identifier: Apache-2.0
// N6: the $classname and $classes of every class dictionary in $objects of the archive of an
// NSArray of one NSNumber.
import Foundation
import ProbeKit

/// Each class dictionary of $objects as its $classname and $classes, in order.
private func classDictionaries(_ data: Data) -> [[String: Any]] {
    guard let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
          let top = plist as? [String: Any], let objects = top["$objects"] as? [Any] else { return [] }
    return objects.compactMap { element -> [String: Any]? in
        guard let dictionary = element as? [String: Any], let name = dictionary["$classname"] as? String else { return nil }
        return ["classname": name, "classes": (dictionary["$classes"] as? [Any])?.map { ($0 as? String) ?? "other" } as Any]
    }
}

func probe_Foundation_NSCoding_n6_array_number(_ r: Recorder) {
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: NSArray(array: [NSNumber(value: 1)]), requiringSecureCoding: true)) ?? Data()
    r.record("classes", classDictionaries(data))
}
