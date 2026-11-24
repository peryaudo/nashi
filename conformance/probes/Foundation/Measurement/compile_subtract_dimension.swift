// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_subtract_dimension(_ r: Recorder) {
    let subtract: (Measurement<UnitLength>, Measurement<UnitLength>) -> Measurement<UnitLength> = (-)
    _ = subtract
    r.record("compiled", true)
}
