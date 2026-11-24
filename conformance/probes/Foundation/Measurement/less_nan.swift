// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_less_nan(_ r: Recorder) {
    let nan = Measurement(value: Double.nan, unit: UnitLength.meters)
    let one = Measurement(value: 1, unit: UnitLength.meters)
    let far = Measurement(value: 1, unit: UnitLength.kilometers)
    r.record("nanLessOne", nan < one)
    r.record("oneLessNan", one < nan)
    r.record("nanLessFar", nan < far)
    r.record("farLessNan", far < nan)
}
