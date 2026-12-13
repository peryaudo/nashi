// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

/// The dictionary of the unit inside a keyed archive: the one that has `NS.symbol`.
private func unitDictionary(_ root: Unit) -> [String: Any]? {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: false),
          let top = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any],
          let objects = top["$objects"] as? [Any] else { return nil }
    return objects.compactMap { $0 as? [String: Any] }.first { $0["NS.symbol"] != nil }
}

func probe_Foundation_Measurement_unit_coder_specifier_table(_ r: Recorder) {
    var units: [(String, Unit)] = [
        ("UnitLength.megameters", UnitLength.megameters),
        ("UnitLength.kilometers", UnitLength.kilometers),
        ("UnitLength.hectometers", UnitLength.hectometers),
        ("UnitLength.decameters", UnitLength.decameters),
        ("UnitLength.meters", UnitLength.meters),
        ("UnitLength.decimeters", UnitLength.decimeters),
        ("UnitLength.centimeters", UnitLength.centimeters),
        ("UnitLength.millimeters", UnitLength.millimeters),
        ("UnitLength.micrometers", UnitLength.micrometers),
        ("UnitLength.nanometers", UnitLength.nanometers),
        ("UnitLength.picometers", UnitLength.picometers),
        ("UnitLength.inches", UnitLength.inches),
        ("UnitLength.feet", UnitLength.feet),
        ("UnitLength.yards", UnitLength.yards),
        ("UnitLength.miles", UnitLength.miles),
        ("UnitLength.scandinavianMiles", UnitLength.scandinavianMiles),
        ("UnitLength.lightyears", UnitLength.lightyears),
        ("UnitLength.nauticalMiles", UnitLength.nauticalMiles),
        ("UnitLength.fathoms", UnitLength.fathoms),
        ("UnitLength.furlongs", UnitLength.furlongs),
        ("UnitLength.astronomicalUnits", UnitLength.astronomicalUnits),
        ("UnitLength.parsecs", UnitLength.parsecs),
        ("UnitMass.kilograms", UnitMass.kilograms),
        ("UnitMass.grams", UnitMass.grams),
        ("UnitMass.decigrams", UnitMass.decigrams),
        ("UnitMass.centigrams", UnitMass.centigrams),
        ("UnitMass.milligrams", UnitMass.milligrams),
        ("UnitMass.micrograms", UnitMass.micrograms),
        ("UnitMass.nanograms", UnitMass.nanograms),
        ("UnitMass.picograms", UnitMass.picograms),
        ("UnitMass.ounces", UnitMass.ounces),
        ("UnitMass.pounds", UnitMass.pounds),
        ("UnitMass.stones", UnitMass.stones),
        ("UnitMass.metricTons", UnitMass.metricTons),
        ("UnitMass.shortTons", UnitMass.shortTons),
        ("UnitMass.carats", UnitMass.carats),
        ("UnitMass.ouncesTroy", UnitMass.ouncesTroy),
        ("UnitMass.slugs", UnitMass.slugs),
        ("UnitDuration.hours", UnitDuration.hours),
        ("UnitDuration.minutes", UnitDuration.minutes),
        ("UnitDuration.seconds", UnitDuration.seconds),
        ("UnitDuration.milliseconds", UnitDuration.milliseconds),
        ("UnitDuration.microseconds", UnitDuration.microseconds),
        ("UnitDuration.nanoseconds", UnitDuration.nanoseconds),
        ("UnitDuration.picoseconds", UnitDuration.picoseconds),
        ("UnitTemperature.kelvin", UnitTemperature.kelvin),
        ("UnitTemperature.celsius", UnitTemperature.celsius),
        ("UnitTemperature.fahrenheit", UnitTemperature.fahrenheit),
    ]
    units.append(("customLength", UnitLength(symbol: "hand", converter: UnitConverterLinear(coefficient: 0.1016))))
    units.append(("plain", Unit(symbol: "pts")))
    for (name, unit) in units {
        let dictionary = unitDictionary(unit)
        r.record(name + ".keys", dictionary.map { $0.keys.sorted() })
        r.record(name + ".specifier", (dictionary?["NS.specifier"] as? NSNumber)?.doubleValue)
    }
}
