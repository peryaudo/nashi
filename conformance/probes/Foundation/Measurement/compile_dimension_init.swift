// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_dimension_init(_ r: Recorder) {
    let make: (String, UnitConverter) -> Dimension = Dimension.init(symbol:converter:)
    _ = make
    r.record("compiled", true)
}
