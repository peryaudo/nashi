// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_units_length_across_units_other_amount(_ r: Recorder) {
    let units: [(name: String, unit: UnitLength)] = [
        ("megameters", .megameters),
        ("kilometers", .kilometers),
        ("hectometers", .hectometers),
        ("decameters", .decameters),
        ("meters", .meters),
        ("decimeters", .decimeters),
        ("centimeters", .centimeters),
        ("millimeters", .millimeters),
        ("micrometers", .micrometers),
        ("nanometers", .nanometers),
        ("picometers", .picometers),
        ("inches", .inches),
        ("feet", .feet),
        ("yards", .yards),
        ("miles", .miles),
        ("scandinavianMiles", .scandinavianMiles),
        ("lightyears", .lightyears),
        ("nauticalMiles", .nauticalMiles),
        ("fathoms", .fathoms),
        ("furlongs", .furlongs),
        ("astronomicalUnits", .astronomicalUnits),
        ("parsecs", .parsecs),
    ]
    for index in units.indices {
        let source = units[index]
        let destination = units[(index + 2) % units.count]
        let result = Measurement(value: -0.375, unit: source.unit).converted(to: destination.unit)
        r.record(source.name + "To" + destination.name, String(result.value.bitPattern, radix: 16))
    }
}
