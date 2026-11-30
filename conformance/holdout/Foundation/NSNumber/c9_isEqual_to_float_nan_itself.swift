// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c9_isEqual_to_float_nan_itself(_ r: Recorder) {
    let nan = NSNumber(value: Float.nan)
    let other = NSNumber(value: Float.nan)
    r.record("nanOther", nan.isEqual(to: other))
    r.record("nanItself", nan.isEqual(to: nan))
}
