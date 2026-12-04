// SPDX-License-Identifier: Apache-2.0
// A8: the deprecated unarchiveObject(with:) reads back the root of the deprecated
// archivedData(withRootObject:).
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_a8_unarchive_object_with(_ r: Recorder) {
    let data = NSKeyedArchiver.archivedData(withRootObject: NSString(string: "abc"))
    let root = NSKeyedUnarchiver.unarchiveObject(with: data)
    r.record("is_nsstring", root is NSString)
    r.record("value", (root as? NSString).map { $0 as String })
}
