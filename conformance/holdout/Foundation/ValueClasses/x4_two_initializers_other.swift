// SPDX-License-Identifier: Apache-2.0
// X4: the dates of init(timeIntervalSince1970: 978307260.5) and init(timeIntervalSinceReferenceDate: 60.5): equal, compare, hashes.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_x4_two_initializers_other(_ r: Recorder) {
    let a = NSDate(timeIntervalSince1970: 978307260.5)
    let b = NSDate(timeIntervalSinceReferenceDate: 60.5)
    r.record("equal", a.isEqual(to: b as Date))
    r.record("compare", a.compare(b as Date).rawValue)
    r.record("equal_hash", a.hash == b.hash)
}
