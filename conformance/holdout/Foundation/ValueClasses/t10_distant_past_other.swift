// SPDX-License-Identifier: Apache-2.0
// T10: distantPast read through a bridged NSDate: the interval, below 0.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t10_distant_past_other(_ r: Recorder) {
    let v = (NSDate.distantPast as NSDate).timeIntervalSinceReferenceDate
    r.record("value", v)
    r.record("below_zero", v < 0)
}
