// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_linear_init_distinct(_ r: Recorder) {
    let first = UnitConverterLinear(coefficient: 3, constant: 4)
    let second = UnitConverterLinear(coefficient: 3, constant: 4)
    r.record("identical", first === second)
    r.record("isEqual", first.isEqual(second))
    r.record("hashEqual", first.hash == second.hash)
}
