// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_less(_ r: Recorder) {
    let less: (Measurement<UnitLength>, Measurement<UnitMass>) -> Bool = (<)
    _ = less
    r.record("compiled", true)
}
