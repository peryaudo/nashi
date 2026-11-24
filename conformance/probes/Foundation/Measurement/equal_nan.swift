// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_equal_nan(_ r: Recorder) {
    let nan = Measurement(value: Double.nan, unit: UnitLength.meters)
    let far = Measurement(value: Double.nan, unit: UnitLength.kilometers)
    r.record("sameUnit", nan == nan)
    r.record("mixedUnits", nan == far)
}
