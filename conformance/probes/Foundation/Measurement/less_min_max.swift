// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_less_min_max(_ r: Recorder) {
    let meters = Measurement(value: 1200, unit: UnitLength.meters)
    let kilometers = Measurement(value: 1, unit: UnitLength.kilometers)
    r.record("minSymbol", min(meters, kilometers).unit.symbol)
    r.record("maxSymbol", max(meters, kilometers).unit.symbol)
}
