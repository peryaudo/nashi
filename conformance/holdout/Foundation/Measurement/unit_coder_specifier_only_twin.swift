// SPDX-License-Identifier: Apache-2.0
// Reads of a real keyed archive of kilograms in which only NS.specifier is changed. The archive is
// parsed and written again as a property list, so every class record and other field stays.
import Foundation
import ProbeKit

/// The `$objects` of a keyed archive and the index of the unit's dictionary, the one with `NS.symbol`.
private func unitEntry(_ data: Data) -> (top: [String: Any], objects: [Any], index: Int)? {
    guard let top = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any],
          let objects = top["$objects"] as? [Any],
          let index = objects.firstIndex(where: { ($0 as? [String: Any])?["NS.symbol"] != nil }) else { return nil }
    return (top, objects, index)
}

private func specifier(of data: Data) -> Double? {
    guard let entry = unitEntry(data), let unit = entry.objects[entry.index] as? [String: Any] else { return nil }
    return (unit["NS.specifier"] as? NSNumber)?.doubleValue
}

private func read(_ r: Recorder, _ label: String, _ original: Data, _ change: (inout [String: Any]) -> Void) {
    guard var entry = unitEntry(original), var fields = entry.objects[entry.index] as? [String: Any] else {
        r.record(label + ".parsed", false)
        return
    }
    change(&fields)
    entry.objects[entry.index] = fields
    entry.top["$objects"] = entry.objects
    do {
        let data = try PropertyListSerialization.data(fromPropertyList: entry.top, format: .binary, options: 0)
        r.record(label + ".inputKeys", (unitEntry(data)?.objects[entry.index] as? [String: Any])?.keys.sorted())
        r.record(label + ".inputSpecifier", specifier(of: data))
        let classes: [AnyClass] = [UnitMass.self, UnitConverterLinear.self]
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: data) as? UnitMass
        r.record(label + ".read", decoded != nil)
        guard let unit = decoded else { return }
        r.record(label + ".symbol", unit.symbol)
        r.record(label + ".coefficient", (unit.converter as? UnitConverterLinear)?.coefficient)
        r.record(label + ".isSingleton", unit === UnitMass.kilograms)
        let again = try NSKeyedArchiver.archivedData(withRootObject: unit, requiringSecureCoding: false)
        r.record(label + ".specifier", specifier(of: again))
    } catch {
        let ns = error as NSError
        r.record(label + ".error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}

func probe_Foundation_Measurement_unit_coder_specifier_only_twin(_ r: Recorder) {
    guard let original = try? NSKeyedArchiver.archivedData(withRootObject: UnitMass.kilograms, requiringSecureCoding: false) else {
        r.record("archived", false)
        return
    }
    r.record("originalSpecifier", specifier(of: original))
    read(r, "unchanged", original) { _ in }
    read(r, "removed", original) { $0["NS.specifier"] = nil }
    read(r, "zero", original) { $0["NS.specifier"] = 0.0 }
    read(r, "own", original) { $0["NS.specifier"] = 1536.0 }
    read(r, "length", original) { $0["NS.specifier"] = 1280.0 }
    read(r, "unknown", original) { $0["NS.specifier"] = 7777.0 }
}
