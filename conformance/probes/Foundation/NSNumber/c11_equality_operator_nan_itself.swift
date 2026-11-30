// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_c11_equality_operator_nan_itself(_ r: Recorder) {
    let nan = NSNumber(value: Double.nan)
    let same = nan
    r.record("equal", nan == same)
    r.record("notEqual", nan != same)
    r.record("isEqual", nan.isEqual(same))
}
