// SPDX-License-Identifier: Apache-2.0
// H5: NSDate.hash of two objects of the same interval: equal.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_h5_same_interval(_ r: Recorder) {
    let a = NSDate(timeIntervalSinceReferenceDate: 1234.5)
    let b = NSDate(timeIntervalSinceReferenceDate: 1234.5)
    r.record("equal_hash", a.hash == b.hash)
}
