// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_Measurement_units_coder_class_length(_ r: Recorder) {
    let units: [(String, Dimension, AnyClass)] = [
        ("megameters", UnitLength.megameters, UnitLength.self),
        ("kilometers", UnitLength.kilometers, UnitLength.self),
        ("hectometers", UnitLength.hectometers, UnitLength.self),
        ("decameters", UnitLength.decameters, UnitLength.self),
        ("meters", UnitLength.meters, UnitLength.self),
        ("decimeters", UnitLength.decimeters, UnitLength.self),
        ("centimeters", UnitLength.centimeters, UnitLength.self),
        ("millimeters", UnitLength.millimeters, UnitLength.self),
        ("micrometers", UnitLength.micrometers, UnitLength.self),
        ("nanometers", UnitLength.nanometers, UnitLength.self),
        ("picometers", UnitLength.picometers, UnitLength.self),
        ("inches", UnitLength.inches, UnitLength.self),
        ("feet", UnitLength.feet, UnitLength.self),
        ("yards", UnitLength.yards, UnitLength.self),
        ("miles", UnitLength.miles, UnitLength.self),
        ("scandinavianMiles", UnitLength.scandinavianMiles, UnitLength.self),
        ("lightyears", UnitLength.lightyears, UnitLength.self),
        ("nauticalMiles", UnitLength.nauticalMiles, UnitLength.self),
        ("fathoms", UnitLength.fathoms, UnitLength.self),
        ("furlongs", UnitLength.furlongs, UnitLength.self),
        ("astronomicalUnits", UnitLength.astronomicalUnits, UnitLength.self),
        ("parsecs", UnitLength.parsecs, UnitLength.self),
    ]
    let allowed = [UnitLength.self, UnitConverterLinear.self] as [AnyClass]
    for (name, original, declared) in units {
        do {
            let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
            let read = try NSKeyedUnarchiver.unarchivedObject(ofClasses: allowed, from: data) as? Dimension
            r.record(name + ".originalIsDeclared", type(of: original) == declared)
            r.record(name + ".readIsDeclared", read.map { type(of: $0) == declared })
            r.record(name + ".sameClass", read.map { type(of: $0) == type(of: original) })
        } catch {
            r.record(name + ".error", errorInfo(error))
        }
    }
}
