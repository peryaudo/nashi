// SPDX-License-Identifier: Apache-2.0
// H5: NSDate.hash of 1.25 and of 1.75: equal or not.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_h5_fractions_equal(_ r: Recorder) {
    let a = NSDate(timeIntervalSinceReferenceDate: 1.25)
    let b = NSDate(timeIntervalSinceReferenceDate: 1.75)
    r.record("equal_hash", a.hash == b.hash)
}
