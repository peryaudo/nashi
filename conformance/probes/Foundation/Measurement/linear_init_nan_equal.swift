// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_linear_init_nan_equal(_ r: Recorder) {
    let first = UnitConverterLinear(coefficient: .nan, constant: 0)
    let second = UnitConverterLinear(coefficient: .nan, constant: 0)
    r.record("twoConverters", first.isEqual(second))
    r.record("sameConverter", first.isEqual(first))
}
