// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a11_decimalValue_nonfinite(_ r: Recorder) {
    let nan = NSNumber(value: Double.nan).decimalValue
    let inf = NSNumber(value: Double.infinity).decimalValue
    r.record("nanIsNaN", nan.isNaN)
    r.record("nanDescription", nan.description)
    r.record("infinityIsNaN", inf.isNaN)
    r.record("infinityDescription", inf.description)
}
