// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_debug_description_nonfinite(_ r: Recorder) {
    r.record("nan", Measurement(value: Double.nan, unit: UnitLength.meters).debugDescription)
    r.record("infinite", Measurement(value: Double.infinity, unit: UnitLength.meters).debugDescription)
}
