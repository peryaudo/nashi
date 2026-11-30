// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b5_is_int_other(_ r: Recorder) {
    let fits = NSNumber(value: UInt8(9))
    let misses = NSNumber(value: Double(1e30))
    r.record("fitsIs", fits is Int)
    r.record("fitsCast", (fits as? Int) != nil)
    r.record("missesIs", misses is Int)
    r.record("missesCast", (misses as? Int) != nil)
}
