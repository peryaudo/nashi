// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_units_mass_pairwise(_ r: Recorder) {
    let pairs: [(String, Double, UnitMass, UnitMass)] = [
        ("poundsToounces", 1, UnitMass.pounds, UnitMass.ounces),
        ("stonesTopounds", 1, UnitMass.stones, UnitMass.pounds),
        ("shortTonsTometricTons", 1, UnitMass.shortTons, UnitMass.metricTons),
        ("ouncesTroyTograms", 1, UnitMass.ouncesTroy, UnitMass.grams),
        ("caratsTomilligrams", 1, UnitMass.carats, UnitMass.milligrams),
        ("slugsTopounds", 1, UnitMass.slugs, UnitMass.pounds),
        ("decigramsTocentigrams", 1, UnitMass.decigrams, UnitMass.centigrams),
        ("microgramsTonanograms", 1, UnitMass.micrograms, UnitMass.nanograms),
        ("picogramsTonanograms", 1, UnitMass.picograms, UnitMass.nanograms),
        ("kilogramsTopounds", 1, UnitMass.kilograms, UnitMass.pounds),
    ]
    for (name, value, from, to) in pairs {
        r.record(name, bits(Measurement(value: value, unit: from).converted(to: to).value))
    }
}
