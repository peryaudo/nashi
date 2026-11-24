// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_equal(_ r: Recorder) {
    let equal: (Measurement<UnitLength>, Measurement<UnitMass>) -> Bool = (==)
    _ = equal
    r.record("compiled", true)
}
