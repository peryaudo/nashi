// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_units_pairwise_twin(_ r: Recorder) {
    r.record("yardsToInches", bits(Measurement(value: 3, unit: UnitLength.yards).converted(to: .inches).value))
    r.record("kilometersToMiles", bits(Measurement(value: 10, unit: UnitLength.kilometers).converted(to: .miles).value))
    r.record("ouncesToGrams", bits(Measurement(value: 12, unit: UnitMass.ounces).converted(to: .grams).value))
    r.record("minutesToHours", bits(Measurement(value: 90, unit: UnitDuration.minutes).converted(to: .hours).value))
    r.record("fahrenheitToKelvin", bits(Measurement(value: 451, unit: UnitTemperature.fahrenheit).converted(to: .kelvin).value))
    r.record("celsiusToFahrenheit", bits(Measurement(value: 37, unit: UnitTemperature.celsius).converted(to: .fahrenheit).value))
}
