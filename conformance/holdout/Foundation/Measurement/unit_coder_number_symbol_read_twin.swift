// SPDX-License-Identifier: Apache-2.0
// The symbol of a unit securely read from an archive whose NS.symbol is a number.
// The input archive is written by a stand-in class under the archive name NSUnitMass, so that
// its fields are chosen freely.
import Foundation
import ProbeKit

final class MeasurementNumberSymbolReadTwin: NSObject, NSCoding {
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

/// The unit that a secure read gives for a forged archive with this symbol field.
private func forgedUnit(_ symbol: NSObject) throws -> UnitMass? {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.setClassName("NSUnitMass", for: MeasurementNumberSymbolReadTwin.self)
    archiver.encode(MeasurementNumberSymbolReadTwin(symbol: symbol), forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    let classes: [AnyClass] = [UnitMass.self, UnitConverterLinear.self]
    return try NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: archiver.encodedData) as? UnitMass
}

private func read(_ r: Recorder, _ label: String, symbol: NSObject) {
    do {
        guard let unit = try forgedUnit(symbol) else {
            r.record(label + ".isNil", true)
            return
        }
        let text = unit.symbol
        r.record(label + ".symbol", text)
        r.record(label + ".count", text.count)
    } catch {
        let ns = error as NSError
        r.record(label + ".error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}

func probe_Foundation_Measurement_unit_coder_number_symbol_read_twin(_ r: Recorder) {
    read(r, "string", symbol: "sack" as NSString)
    read(r, "integer", symbol: NSNumber(value: -40))
    read(r, "fraction", symbol: NSNumber(value: 0.125))
}
