// SPDX-License-Identifier: Apache-2.0
// A8: as the public probe a8_unarchive_object_with, with an NSNumber root of 42.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_a8_unarchive_object_with_other(_ r: Recorder) {
    let data = NSKeyedArchiver.archivedData(withRootObject: NSNumber(value: 42))
    let root = NSKeyedUnarchiver.unarchiveObject(with: data)
    r.record("is_nsnumber", root is NSNumber)
    r.record("value", (root as? NSNumber)?.intValue)
}
