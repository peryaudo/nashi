// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_units_length_convert_twin(_ r: Recorder) {
    let units: [(String, UnitLength)] = [
        ("megameters", UnitLength.megameters),
        ("kilometers", UnitLength.kilometers),
        ("hectometers", UnitLength.hectometers),
        ("decameters", UnitLength.decameters),
        ("meters", UnitLength.meters),
        ("decimeters", UnitLength.decimeters),
        ("centimeters", UnitLength.centimeters),
        ("millimeters", UnitLength.millimeters),
        ("micrometers", UnitLength.micrometers),
        ("nanometers", UnitLength.nanometers),
        ("picometers", UnitLength.picometers),
        ("inches", UnitLength.inches),
        ("feet", UnitLength.feet),
        ("yards", UnitLength.yards),
        ("miles", UnitLength.miles),
        ("scandinavianMiles", UnitLength.scandinavianMiles),
        ("lightyears", UnitLength.lightyears),
        ("nauticalMiles", UnitLength.nauticalMiles),
        ("fathoms", UnitLength.fathoms),
        ("furlongs", UnitLength.furlongs),
        ("astronomicalUnits", UnitLength.astronomicalUnits),
        ("parsecs", UnitLength.parsecs),
    ]
    for (name, unit) in units {
        r.record(name + ".toBase", bits(Measurement(value: 7.5, unit: unit).converted(to: UnitLength.meters).value))
        r.record(name + ".fromBase", bits(Measurement(value: 12345, unit: UnitLength.meters).converted(to: unit).value))
    }
}
