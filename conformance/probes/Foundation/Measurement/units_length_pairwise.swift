// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_units_length_pairwise(_ r: Recorder) {
    let pairs: [(String, Double, UnitLength, UnitLength)] = [
        ("milesTofeet", 1, UnitLength.miles, UnitLength.feet),
        ("inchesTocentimeters", 1, UnitLength.inches, UnitLength.centimeters),
        ("nauticalMilesTokilometers", 1, UnitLength.nauticalMiles, UnitLength.kilometers),
        ("parsecsTolightyears", 1, UnitLength.parsecs, UnitLength.lightyears),
        ("astronomicalUnitsTokilometers", 1, UnitLength.astronomicalUnits, UnitLength.kilometers),
        ("scandinavianMilesTomiles", 1, UnitLength.scandinavianMiles, UnitLength.miles),
        ("furlongsToyards", 1, UnitLength.furlongs, UnitLength.yards),
        ("fathomsTofeet", 1, UnitLength.fathoms, UnitLength.feet),
        ("micrometersTonanometers", 1, UnitLength.micrometers, UnitLength.nanometers),
        ("megametersTohectometers", 1, UnitLength.megameters, UnitLength.hectometers),
        ("decametersTodecimeters", 1, UnitLength.decameters, UnitLength.decimeters),
        ("millimetersTopicometers", 1, UnitLength.millimeters, UnitLength.picometers),
        ("metersTocentimeters", 1, UnitLength.meters, UnitLength.centimeters),
    ]
    for (name, value, from, to) in pairs {
        r.record(name, bits(Measurement(value: value, unit: from).converted(to: to).value))
    }
}
