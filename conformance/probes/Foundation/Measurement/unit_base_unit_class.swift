// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_base_unit_class(_ r: Recorder) {
    r.record("length", UnitLength.baseUnit().symbol)
    r.record("mass", UnitMass.baseUnit().symbol)
    r.record("duration", UnitDuration.baseUnit().symbol)
    r.record("temperature", UnitTemperature.baseUnit().symbol)
}
