// SPDX-License-Identifier: Apache-2.0
// The converter of a unit securely read from an archive whose NS.symbol is a number; the
// unit's symbol is not read.
// The input archive is written by a stand-in class under the archive name NSUnitMass, so that
// its fields are chosen freely.
import Foundation
import ProbeKit

final class MeasurementNumberSymbolUnreadTwin: NSObject, NSCoding {
    let symbol: NSObject
    init(symbol: NSObject) {
        self.symbol = symbol
        super.init()
    }
    required init?(coder: NSCoder) { return nil }
    func encode(with coder: NSCoder) {
        coder.encode(symbol, forKey: "NS.symbol")
        coder.encode(UnitConverterLinear(coefficient: 12.5), forKey: "NS.converter")
        coder.encode(0 as Int, forKey: "NS.specifier")
    }
}

private func read(_ r: Recorder, _ label: String, symbol: NSObject) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.setClassName("NSUnitMass", for: MeasurementNumberSymbolUnreadTwin.self)
    archiver.encode(MeasurementNumberSymbolUnreadTwin(symbol: symbol), forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    do {
        let classes: [AnyClass] = [UnitMass.self, UnitConverterLinear.self]
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: archiver.encodedData)
        guard let unit = decoded as? UnitMass else {
            r.record(label + ".isNil", true)
            return
        }
        let converter = unit.converter as? UnitConverterLinear
        r.record(label + ".coefficient", converter?.coefficient ?? -1)
        r.record(label + ".base", unit.converter.baseUnitValue(fromValue: 2))
    } catch {
        let ns = error as NSError
        r.record(label + ".error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}

func probe_Foundation_Measurement_unit_coder_number_symbol_unread_twin(_ r: Recorder) {
    read(r, "integer", symbol: NSNumber(value: -40))
    read(r, "fraction", symbol: NSNumber(value: 0.125))
}
