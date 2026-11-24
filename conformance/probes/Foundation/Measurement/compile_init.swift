// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_init(_ r: Recorder) {
    let make: (Double, UnitLength) -> Measurement<UnitLength> = Measurement<UnitLength>.init(value:unit:)
    _ = make
    r.record("compiled", true)
}
