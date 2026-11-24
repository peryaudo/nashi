// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_less_derived_operators(_ r: Recorder) {
    let meters = Measurement(value: 1500, unit: UnitLength.meters)
    let kilometers = Measurement(value: 1, unit: UnitLength.kilometers)
    r.record("greater", meters > kilometers)
    r.record("lessOrEqual", meters <= kilometers)
    r.record("greaterOrEqual", meters >= kilometers)
    r.record("selfLessOrEqual", meters <= meters)
}
