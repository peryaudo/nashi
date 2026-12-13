// SPDX-License-Identifier: Apache-2.0
// What NS.symbol holds when a unit read from a numeric-symbol archive is archived again.
// The input archive is written by a stand-in class under the archive name NSUnitDuration, so that
// its fields are chosen freely.
import Foundation
import ProbeKit

final class MeasurementNumberSymbolRearchiveTwin: NSObject, NSCoding {
    let symbol: NSObject
    init(symbol: NSObject) {
        self.symbol = symbol
        super.init()
    }
    required init?(coder: NSCoder) { return nil }
    func encode(with coder: NSCoder) {
        coder.encode(symbol, forKey: "NS.symbol")
        coder.encode(UnitConverterLinear(coefficient: 28800), forKey: "NS.converter")
        coder.encode(0 as Int, forKey: "NS.specifier")
    }
}

/// The unit that a secure read gives for a forged archive with this symbol field.
private func forgedUnit(_ symbol: NSObject) throws -> UnitDuration? {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.setClassName("NSUnitDuration", for: MeasurementNumberSymbolRearchiveTwin.self)
    archiver.encode(MeasurementNumberSymbolRearchiveTwin(symbol: symbol), forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    let classes: [AnyClass] = [UnitDuration.self, UnitConverterLinear.self]
    return try NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: archiver.encodedData) as? UnitDuration
}

/// Stands in for the archived unit and keeps the object stored under NS.symbol.
final class MeasurementNumberSymbolRearchiveTwinReader: NSObject, NSCoding {
    let field: Any?
    required init?(coder: NSCoder) {
        field = coder.decodeObject(forKey: "NS.symbol")
        super.init()
    }
    func encode(with coder: NSCoder) {}
}

private func rearchive(_ r: Recorder, _ label: String, symbol: NSObject) {
    do {
        guard let unit = try forgedUnit(symbol) else {
            r.record(label + ".isNil", true)
            return
        }
        let data = try NSKeyedArchiver.archivedData(withRootObject: unit, requiringSecureCoding: false)
        let unarchiver = try NSKeyedUnarchiver(forReadingFrom: data)
        unarchiver.requiresSecureCoding = false
        unarchiver.setClass(MeasurementNumberSymbolRearchiveTwinReader.self, forClassName: "NSUnitDuration")
        let reader = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? MeasurementNumberSymbolRearchiveTwinReader
        unarchiver.finishDecoding()
        guard let field = reader?.field else {
            r.record(label + ".type", "missing")
            return
        }
        if let text = field as? String {
            r.record(label + ".type", "string")
            r.record(label + ".value", text)
        } else if let number = field as? NSNumber {
            let encoding = String(cString: number.objCType)
            r.record(label + ".type", "number")
            r.record(label + ".isFloating", encoding == "d" || encoding == "f")
            r.record(label + ".value", number.doubleValue)
        } else {
            r.record(label + ".type", "other")
        }
    } catch {
        let ns = error as NSError
        r.record(label + ".error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}

func probe_Foundation_Measurement_unit_coder_number_symbol_rearchive_twin(_ r: Recorder) {
    rearchive(r, "string", symbol: "shift" as NSString)
    rearchive(r, "integer", symbol: NSNumber(value: -40))
    rearchive(r, "fraction", symbol: NSNumber(value: 0.125))
}
