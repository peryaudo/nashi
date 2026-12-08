// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_units_table_length(_ r: Recorder) {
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
        let linear = unit.converter as? UnitConverterLinear
        r.record(name + ".symbol", unit.symbol)
        r.record(name + ".coefficientBits", linear.map { String($0.coefficient.bitPattern, radix: 16) })
        r.record(name + ".constantBits", linear.map { String($0.constant.bitPattern, radix: 16) })
    }
}
