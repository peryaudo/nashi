// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_units_mass_convert_twin(_ r: Recorder) {
    let units: [(String, UnitMass)] = [
        ("kilograms", UnitMass.kilograms),
        ("grams", UnitMass.grams),
        ("decigrams", UnitMass.decigrams),
        ("centigrams", UnitMass.centigrams),
        ("milligrams", UnitMass.milligrams),
        ("micrograms", UnitMass.micrograms),
        ("nanograms", UnitMass.nanograms),
        ("picograms", UnitMass.picograms),
        ("ounces", UnitMass.ounces),
        ("pounds", UnitMass.pounds),
        ("stones", UnitMass.stones),
        ("metricTons", UnitMass.metricTons),
        ("shortTons", UnitMass.shortTons),
        ("carats", UnitMass.carats),
        ("ouncesTroy", UnitMass.ouncesTroy),
        ("slugs", UnitMass.slugs),
    ]
    for (name, unit) in units {
        r.record(name + ".toBase", bits(Measurement(value: 7.5, unit: unit).converted(to: UnitMass.kilograms).value))
        r.record(name + ".fromBase", bits(Measurement(value: 12345, unit: UnitMass.kilograms).converted(to: unit).value))
    }
}
