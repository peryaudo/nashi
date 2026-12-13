// SPDX-License-Identifier: Apache-2.0
// Re-archive of a length read with an NS.specifier that no predefined unit writes.
// The input archive is written by a stand-in class under the archive name NSUnitLength, so that
// its fields are chosen freely.
import Foundation
import ProbeKit

final class MeasurementForgedUnknownSpecifier: NSObject, NSCoding {
    let symbol: String
    let coefficient: Double
    let specifier: Double?
    init(symbol: String, coefficient: Double, specifier: Double?) {
        self.symbol = symbol
        self.coefficient = coefficient
        self.specifier = specifier
        super.init()
    }
    required init?(coder: NSCoder) { return nil }
    func encode(with coder: NSCoder) {
        coder.encode(symbol as NSString, forKey: "NS.symbol")
        coder.encode(UnitConverterLinear(coefficient: coefficient), forKey: "NS.converter")
        if let specifier { coder.encode(specifier, forKey: "NS.specifier") }
    }
}

/// The dictionary of the unit inside a keyed archive: the one that has `NS.symbol`.
private func unitDictionary(_ data: Data) -> [String: Any]? {
    guard let top = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any],
          let objects = top["$objects"] as? [Any] else { return nil }
    return objects.compactMap { $0 as? [String: Any] }.first { $0["NS.symbol"] != nil }
}

private func reread(_ r: Recorder, _ label: String, symbol: String, coefficient: Double, specifier: Double?) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.setClassName("NSUnitLength", for: MeasurementForgedUnknownSpecifier.self)
    archiver.encode(MeasurementForgedUnknownSpecifier(symbol: symbol, coefficient: coefficient, specifier: specifier),
                    forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    let input = unitDictionary(archiver.encodedData)
    r.record(label + ".inputKeys", input.map { $0.keys.sorted() })
    do {
        let classes: [AnyClass] = [UnitLength.self, UnitConverterLinear.self]
        let read = try NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: archiver.encodedData) as? UnitLength
        r.record(label + ".read", read != nil)
        guard let unit = read else { return }
        r.record(label + ".symbol", unit.symbol)
        r.record(label + ".coefficient", (unit.converter as? UnitConverterLinear)?.coefficient)
        r.record(label + ".isMeters", unit === UnitLength.meters)
        let again = try NSKeyedArchiver.archivedData(withRootObject: unit, requiringSecureCoding: false)
        let output = unitDictionary(again)
        r.record(label + ".keys", output.map { $0.keys.sorted() })
        r.record(label + ".specifier", (output?["NS.specifier"] as? NSNumber)?.doubleValue)
    } catch {
        let ns = error as NSError
        r.record(label + ".error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}

func probe_Foundation_Measurement_unit_coder_reread_unknown_specifier(_ r: Recorder) {
    reread(r, "custom", symbol: "zz", coefficient: 2.5, specifier: 9999)
    reread(r, "metersContent", symbol: "m", coefficient: 1.0, specifier: 9999)
}
