// SPDX-License-Identifier: Apache-2.0
// Y18(d): an empty NSCountedSet archived and read back.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_y19_counted_set_empty_roundtrip(_ r: Recorder) {
    let data = try? NSKeyedArchiver.archivedData(withRootObject: NSCountedSet(), requiringSecureCoding: true)
    r.record("archived", data != nil)
    guard let data = data,
          let back = try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSCountedSet.self], from: data) as? NSCountedSet
    else { r.record("decoded", false); return }
    r.record("decoded", true)
    r.record("count", back.count)
}
