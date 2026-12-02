// SPDX-License-Identifier: Apache-2.0
// D41: Timer takes equality, hashing, and its descriptions from NSObject: two distinct timers are
// unequal, one timer equals itself, and the description relations, recorded as Booleans because
// the strings hold addresses.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_d41_timer_object_protocols(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 4_000_000_000)
    let a = Timer(fire: date, interval: 5, repeats: true) { _ in }
    let b = Timer(fire: date, interval: 5, repeats: true) { _ in }
    r.record("equal_self", a == a)
    r.record("equal_same_settings", a == b)
    r.record("hash_matches_hashValue", a.hash == a.hashValue)
    r.record("set_count", Set([a, b, a]).count)
    r.record("describing_is_description", String(describing: a) == a.description)
    r.record("reflecting_is_debugDescription", String(reflecting: a) == a.debugDescription)
    r.record("format_object_is_description", String(format: "%@", a) == a.description)
    r.record("description_empty", a.description.isEmpty)
    a.invalidate()
    b.invalidate()
}
