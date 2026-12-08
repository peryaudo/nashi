// SPDX-License-Identifier: Apache-2.0
// X4: the dates of init(timeIntervalSince1970: 978307200) and init(timeIntervalSinceReferenceDate: 0): equal, compare, hashes.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_x4_two_initializers(_ r: Recorder) {
    let a = NSDate(timeIntervalSince1970: 978307200)
    let b = NSDate(timeIntervalSinceReferenceDate: 0)
    r.record("equal", a.isEqual(to: b as Date))
    r.record("compare", a.compare(b as Date).rawValue)
    r.record("equal_hash", a.hash == b.hash)
}
