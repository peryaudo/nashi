// SPDX-License-Identifier: Apache-2.0
// R1: an empty NSSet archived and unarchived: the count.
import Foundation
import ProbeKit

/// Archives an object with secure coding; nil when archiving throws.
private func archive(_ o: Any) -> Data? { try? NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true) }

func probe_Foundation_NSSet_r1_round_trip_empty(_ r: Recorder) {
    let data = archive(NSSet())
    r.record("archived", data != nil)
    guard let data else { return }
    let back = try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSSet.self], from: data)
    r.record("count", (back as? NSSet)?.count)
}
