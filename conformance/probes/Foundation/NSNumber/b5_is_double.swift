// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b5_is_double(_ r: Recorder) {
    let fits = NSNumber(value: Double(1.5))
    let misses = NSNumber(value: UInt64.max)
    r.record("fitsIs", fits is Double)
    r.record("fitsCast", (fits as? Double) != nil)
    r.record("missesIs", misses is Double)
    r.record("missesCast", (misses as? Double) != nil)
}
