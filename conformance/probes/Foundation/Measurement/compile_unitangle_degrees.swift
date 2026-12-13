// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_unitangle_degrees(_ r: Recorder) {
    let unit: UnitAngle = UnitAngle.degrees
    _ = unit
    r.record("compiled", true)
}
