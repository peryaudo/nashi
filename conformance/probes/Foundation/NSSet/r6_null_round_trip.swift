// SPDX-License-Identifier: Apache-2.0
// R6: NSNull() archived and unarchived with ofClass: NSNull.self: is nil and identity with NSNull().
import Foundation
import ProbeKit

/// Archives an object with secure coding; nil when archiving throws.
private func archive(_ o: Any) -> Data? { try? NSKeyedArchiver.archivedData(withRootObject: o, requiringSecureCoding: true) }

func probe_Foundation_NSSet_r6_null_round_trip(_ r: Recorder) {
    let data = archive(NSNull())
    r.record("archived", data != nil)
    guard let data else { return }
    let back = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSNull.self, from: data)
    r.record("is_nil", back == nil)
    r.record("identical", back.map { $0 === NSNull() } ?? false)
}
