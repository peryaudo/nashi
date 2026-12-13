// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_unitarea_squaremeters(_ r: Recorder) {
    let unit: UnitArea = UnitArea.squareMeters
    _ = unit
    r.record("compiled", true)
}
