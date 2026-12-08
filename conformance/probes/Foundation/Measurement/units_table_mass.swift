// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_units_table_mass(_ r: Recorder) {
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
        let linear = unit.converter as? UnitConverterLinear
        r.record(name + ".symbol", unit.symbol)
        r.record(name + ".coefficientBits", linear.map { String($0.coefficient.bitPattern, radix: 16) })
        r.record(name + ".constantBits", linear.map { String($0.constant.bitPattern, radix: 16) })
    }
}
