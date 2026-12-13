// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_dimension_base_unit(_ r: Recorder) {
    let base: UnitLength = UnitLength.baseUnit()
    _ = base
    r.record("compiled", true)
}
