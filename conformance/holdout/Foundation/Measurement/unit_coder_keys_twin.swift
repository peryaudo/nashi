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

func probe_Foundation_Measurement_unit_coder_keys_twin(_ r: Recorder) {
    let units: [(String, Unit)] = [("custom", UnitDuration(symbol: "shift", converter: UnitConverterLinear(coefficient: 28_800))),
                                   ("plain", Unit(symbol: "goals")),
                                   ("pounds", UnitMass.pounds)]
    for (name, unit) in units {
        let dictionary = unitDictionary(unit)
        r.record(name + ".keys", dictionary.map { $0.keys.sorted() })
        r.record(name + ".specifier", (dictionary?["NS.specifier"] as? NSNumber)?.doubleValue)
    }
}
