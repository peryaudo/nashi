// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b5_is_int(_ r: Recorder) {
    let fits = NSNumber(value: Int(42))
    let misses = NSNumber(value: Double(42.5))
    r.record("fitsIs", fits is Int)
    r.record("fitsCast", (fits as? Int) != nil)
    r.record("missesIs", misses is Int)
    r.record("missesCast", (misses as? Int) != nil)
}
