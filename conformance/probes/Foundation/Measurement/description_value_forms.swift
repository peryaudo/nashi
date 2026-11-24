// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_description_value_forms(_ r: Recorder) {
    let unit = UnitLength.meters
    r.record("fraction", Measurement(value: 0.1, unit: unit).description)
    r.record("large", Measurement(value: 1e21, unit: unit).description)
    r.record("small", Measurement(value: 1.5e-7, unit: unit).description)
    r.record("nan", Measurement(value: Double.nan, unit: unit).description)
    r.record("infinite", Measurement(value: -Double.infinity, unit: unit).description)
    r.record("negativeZero", Measurement(value: -0.0, unit: unit).description)
}
