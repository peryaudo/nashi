// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_type(_ r: Recorder) {
    let type: Measurement<UnitLength>.Type = Measurement<UnitLength>.self
    _ = type
    let general: Measurement<Unit>.Type = Measurement<Unit>.self
    _ = general
    r.record("compiled", true)
}
