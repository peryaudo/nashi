// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_divide_by_zero(_ r: Recorder) {
    let infinite = Measurement(value: 1, unit: UnitLength.meters) / 0
    let negative = Measurement(value: -1, unit: UnitLength.meters) / 0
    let undefined = Measurement(value: 0, unit: UnitLength.meters) / 0
    r.record("infinite", infinite.value)
    r.record("negative", negative.value)
    r.record("isNaN", undefined.value.isNaN)
}
