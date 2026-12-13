// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_linear_init_coefficient_equal(_ r: Recorder) {
    let short = UnitConverterLinear(coefficient: 2.5)
    let positive = UnitConverterLinear(coefficient: 2.5, constant: 0)
    let negative = UnitConverterLinear(coefficient: 2.5, constant: -0.0)
    r.record("positive.isEqual", short.isEqual(positive))
    r.record("positive.hashEqual", short.hash == positive.hash)
    r.record("negative.isEqual", short.isEqual(negative))
    r.record("negative.hashEqual", short.hash == negative.hash)
}
