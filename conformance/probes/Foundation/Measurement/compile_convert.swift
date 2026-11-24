// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_convert(_ r: Recorder) {
    var length = Measurement(value: 1, unit: UnitLength.meters)
    let nothing: Void = length.convert(to: UnitLength.meters)
    _ = nothing
    r.record("compiled", true)
}
