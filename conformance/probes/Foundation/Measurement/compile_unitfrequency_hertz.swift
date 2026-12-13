// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_unitfrequency_hertz(_ r: Recorder) {
    let unit: UnitFrequency = UnitFrequency.hertz
    _ = unit
    r.record("compiled", true)
}
