// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_units_mass(_ r: Recorder) {
    let units: [UnitMass] = [
        UnitMass.kilograms,
        UnitMass.grams,
        UnitMass.decigrams,
        UnitMass.centigrams,
        UnitMass.milligrams,
        UnitMass.micrograms,
        UnitMass.nanograms,
        UnitMass.picograms,
        UnitMass.ounces,
        UnitMass.pounds,
        UnitMass.stones,
        UnitMass.metricTons,
        UnitMass.shortTons,
        UnitMass.carats,
        UnitMass.ouncesTroy,
        UnitMass.slugs,
    ]
    r.record("count", units.count)
}
