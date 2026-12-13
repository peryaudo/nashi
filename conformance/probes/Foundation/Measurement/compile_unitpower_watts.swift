// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_unitpower_watts(_ r: Recorder) {
    let unit: UnitPower = UnitPower.watts
    _ = unit
    r.record("compiled", true)
}
