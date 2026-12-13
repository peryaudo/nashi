// SPDX-License-Identifier: Apache-2.0
// Y19: an NSCountedSet with members of multiplicity 2 and 3 archived and read back.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_y19_counted_set_unequal_counts(_ r: Recorder) {
    let set = NSCountedSet()
    set.add("a"); set.add("a")
    set.add("b"); set.add("b"); set.add("b")
    let data = try? NSKeyedArchiver.archivedData(withRootObject: set, requiringSecureCoding: true)
    r.record("archived", data != nil)
    guard let data = data,
          let back = try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSCountedSet.self, NSString.self], from: data) as? NSCountedSet
    else { r.record("decoded", false); return }
    r.record("decoded", true)
    r.record("count", back.count)
    r.record("a", back.count(for: "a"))
    r.record("b", back.count(for: "b"))
}
