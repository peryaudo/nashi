// SPDX-License-Identifier: Apache-2.0
// The symbol of a unit securely read from an archive whose NS.symbol is text that spells a number.
// The input archive is written by a stand-in class under the archive name NSUnitLength, so that
// its fields are chosen freely.
import Foundation
import ProbeKit

final class MeasurementNumberTextSymbolRead: NSObject, NSCoding {
    let symbol: NSObject
    init(symbol: NSObject) {
        self.symbol = symbol
        super.init()
    }
    required init?(coder: NSCoder) { return nil }
    func encode(with coder: NSCoder) {
        coder.encode(symbol, forKey: "NS.symbol")
        coder.encode(UnitConverterLinear(coefficient: 2.5), forKey: "NS.converter")
        coder.encode(0 as Int, forKey: "NS.specifier")
    }
}

private func read(_ r: Recorder, _ label: String, symbol: NSObject) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.setClassName("NSUnitLength", for: MeasurementNumberTextSymbolRead.self)
    archiver.encode(MeasurementNumberTextSymbolRead(symbol: symbol), forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    do {
        let classes: [AnyClass] = [UnitLength.self, UnitConverterLinear.self]
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: archiver.encodedData)
        guard let unit = decoded as? UnitLength else {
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

func probe_Foundation_Measurement_unit_coder_number_text_symbol_read(_ r: Recorder) {
    read(r, "integer", symbol: "7" as NSString)
    read(r, "fraction", symbol: "-2.5" as NSString)
}
