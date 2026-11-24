// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_converted(_ r: Recorder) {
    let convert: (Measurement<UnitLength>) -> (UnitLength) -> Measurement<UnitLength> = Measurement<UnitLength>.converted(to:)
    _ = convert
    r.record("compiled", true)
}
