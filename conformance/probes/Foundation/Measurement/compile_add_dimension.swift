// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_add_dimension(_ r: Recorder) {
    let add: (Measurement<UnitLength>, Measurement<UnitLength>) -> Measurement<UnitLength> = (+)
    _ = add
    r.record("compiled", true)
}
