// SPDX-License-Identifier: Apache-2.0
// Reads of a real keyed archive of meters in which only the binary property-list scalar type and
// value of NS.specifier are chosen. A Swift Int is written back as an integer and a Double as a
// real; the type of each input is read from its bytes and recorded.
import Foundation
import ProbeKit

/// The type and byte width of the value stored under `NS.specifier` in a binary property list:
/// `int1`, `int8`, `real4`, `real8`, or nil where no dictionary has the key.
private func specifierType(of data: Data) -> String? {
    let bytes = [UInt8](data)
    guard bytes.count > 40, bytes.starts(with: Array("bplist00".utf8)) else { return nil }
    func number(at start: Int, width: Int) -> Int {
        bytes[start..<start + width].reduce(0) { $0 << 8 | Int($1) }
    }
    let trailer = bytes.count - 32
    let offsetWidth = Int(bytes[trailer + 6])
    let refWidth = Int(bytes[trailer + 7])
    let objectCount = number(at: trailer + 8, width: 8)
    let table = number(at: trailer + 24, width: 8)
    func offset(_ ref: Int) -> Int { number(at: table + ref * offsetWidth, width: offsetWidth) }
    let key = [UInt8(0x5C)] + Array("NS.specifier".utf8)
    for object in 0..<objectCount {
        var position = offset(object)
        guard bytes[position] >> 4 == 0xD else { continue }
        var count = Int(bytes[position] & 0x0F)
        position += 1
        if count == 0x0F {
            let width = 1 << Int(bytes[position] & 0x0F)
            count = number(at: position + 1, width: width)
            position += 1 + width
        }
        for index in 0..<count {
            let name = offset(number(at: position + index * refWidth, width: refWidth))
            guard bytes[name...].starts(with: key) else { continue }
            let marker = bytes[offset(number(at: position + (count + index) * refWidth, width: refWidth))]
            let width = 1 << Int(marker & 0x0F)
            switch marker >> 4 {
            case 0x1: return "int\(width)"
            case 0x2: return "real\(width)"
            default: return "other"
            }
        }
    }
    return nil
}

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

private func read(_ r: Recorder, _ label: String, _ original: Data, _ replacement: Any?) {
    guard var entry = unitEntry(original), var fields = entry.objects[entry.index] as? [String: Any] else {
        r.record(label + ".parsed", false)
        return
    }
    if let replacement { fields["NS.specifier"] = replacement }
    entry.objects[entry.index] = fields
    entry.top["$objects"] = entry.objects
    do {
        let data = try PropertyListSerialization.data(fromPropertyList: entry.top, format: .binary, options: 0)
        r.record(label + ".inputType", specifierType(of: data))
        r.record(label + ".inputSpecifier", specifier(of: data))
        let classes: [AnyClass] = [UnitLength.self, UnitConverterLinear.self]
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: data) as? UnitLength
        r.record(label + ".read", decoded != nil)
        guard let unit = decoded else { return }
        r.record(label + ".symbol", unit.symbol)
        r.record(label + ".coefficient", (unit.converter as? UnitConverterLinear)?.coefficient)
        r.record(label + ".isSingleton", unit === UnitLength.meters)
        let again = try NSKeyedArchiver.archivedData(withRootObject: unit, requiringSecureCoding: false)
        r.record(label + ".type", specifierType(of: again))
        r.record(label + ".specifier", specifier(of: again))
    } catch {
        let ns = error as NSError
        r.record(label + ".error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}

func probe_Foundation_Measurement_unit_coder_reread_specifier_type(_ r: Recorder) {
    guard let original = try? NSKeyedArchiver.archivedData(withRootObject: UnitLength.meters, requiringSecureCoding: false) else {
        r.record("archived", false)
        return
    }
    r.record("originalType", specifierType(of: original))
    r.record("originalSpecifier", specifier(of: original))
    read(r, "unchanged", original, nil)
    read(r, "integerOwn", original, 1280 as Int)
    read(r, "realOwn", original, 1280.0 as Double)
    read(r, "integerZero", original, 0 as Int)
    read(r, "integerMass", original, 1536 as Int)
    read(r, "integerUnknown", original, 9999 as Int)
}
