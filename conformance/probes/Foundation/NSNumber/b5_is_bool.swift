// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_b5_is_bool(_ r: Recorder) {
    let fits = NSNumber(value: true)
    let misses = NSNumber(value: Int(2))
    r.record("fitsIs", fits is Bool)
    r.record("fitsCast", (fits as? Bool) != nil)
    r.record("missesIs", misses is Bool)
    r.record("missesCast", (misses as? Bool) != nil)
}
