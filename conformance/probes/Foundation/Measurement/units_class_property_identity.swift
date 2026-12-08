// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_units_class_property_identity(_ r: Recorder) {
    r.record("lengthSame", UnitLength.meters === UnitLength.meters)
    r.record("massSame", UnitMass.grams === UnitMass.grams)
    r.record("temperatureSame", UnitTemperature.celsius === UnitTemperature.celsius)
    r.record("durationSame", UnitDuration.minutes === UnitDuration.minutes)
    r.record("lengthEqual", UnitLength.meters.isEqual(UnitLength.meters))
}
