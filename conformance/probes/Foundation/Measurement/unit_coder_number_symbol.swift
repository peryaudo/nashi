// SPDX-License-Identifier: Apache-2.0
// Secure read of a length archive whose NS.symbol is a number, beside a string control.
// The input archive is written by a stand-in class under the archive name NSUnitLength, so that
// its fields are chosen freely.
import Foundation
import ProbeKit

final class MeasurementForgedNumberSymbol: NSObject, NSCoding {
    let symbol: NSObject?
    init(symbol: NSObject?) {
        self.symbol = symbol
        super.init()
    }
    required init?(coder: NSCoder) { return nil }
    func encode(with coder: NSCoder) {
        if let symbol { coder.encode(symbol, forKey: "NS.symbol") }
        coder.encode(UnitConverterLinear(coefficient: 2.5), forKey: "NS.converter")
        coder.encode(0 as Int, forKey: "NS.specifier")
    }
}

private func read(_ r: Recorder, _ label: String, symbol: NSObject?) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.setClassName("NSUnitLength", for: MeasurementForgedNumberSymbol.self)
    archiver.encode(MeasurementForgedNumberSymbol(symbol: symbol), forKey: NSKeyedArchiveRootObjectKey)
    archiver.finishEncoding()
    do {
        let classes: [AnyClass] = [UnitLength.self, UnitConverterLinear.self]
        let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: archiver.encodedData)
        r.record(label + ".isNil", decoded == nil)
        r.record(label + ".isUnit", decoded is UnitLength)
    } catch {
        let ns = error as NSError
        r.record(label + ".error", ["domain": ns.domain, "code": ns.code] as [String: Any])
    }
}

func probe_Foundation_Measurement_unit_coder_number_symbol(_ r: Recorder) {
    read(r, "string", symbol: "zz" as NSString)
    read(r, "number", symbol: NSNumber(value: 7))
}
