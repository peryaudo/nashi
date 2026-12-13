// SPDX-License-Identifier: Apache-2.0
// Y10: NS.specifier, symbol and coefficient of the remaining predefined UnitLength units in their archives.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_y10_specifiers_length(_ r: Recorder) {
    let units: [(String, Dimension)] = [
        ("megameters", UnitLength.megameters),
        ("hectometers", UnitLength.hectometers),
        ("decameters", UnitLength.decameters),
        ("decimeters", UnitLength.decimeters),
        ("millimeters", UnitLength.millimeters),
        ("micrometers", UnitLength.micrometers),
        ("nanometers", UnitLength.nanometers),
        ("picometers", UnitLength.picometers),
        ("inches", UnitLength.inches),
        ("feet", UnitLength.feet),
        ("yards", UnitLength.yards),
        ("scandinavianMiles", UnitLength.scandinavianMiles),
        ("lightyears", UnitLength.lightyears),
        ("nauticalMiles", UnitLength.nauticalMiles),
        ("fathoms", UnitLength.fathoms),
        ("furlongs", UnitLength.furlongs),
        ("astronomicalUnits", UnitLength.astronomicalUnits),
        ("parsecs", UnitLength.parsecs),
    ]
    for (name, unit) in units {
        guard let data = try? NSKeyedArchiver.archivedData(withRootObject: NSMeasurement(doubleValue: 1, unit: unit), requiringSecureCoding: false) else {
            r.record(name, "archive failed")
            continue
        }
        var format = PropertyListSerialization.PropertyListFormat.xml
        guard let top = try? PropertyListSerialization.propertyList(from: data, options: [], format: &format) as? [String: Any],
              let objects = top["$objects"] as? [Any] else {
            r.record(name, "read failed")
            continue
        }
        var specifier: Double? = nil
        var coefficient: Double? = nil
        var constant: Double? = nil
        for case let d as [String: Any] in objects {
            if let n = d["NS.specifier"] as? NSNumber { specifier = n.doubleValue }
            if let n = d["NS.coefficient"] as? NSNumber { coefficient = n.doubleValue }
            if let n = d["NS.constant"] as? NSNumber { constant = n.doubleValue }
        }
        r.record(name, [specifier ?? -999, coefficient ?? -999, constant ?? -999])
    }
}
