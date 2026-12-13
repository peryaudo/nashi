// SPDX-License-Identifier: Apache-2.0
// Y10: a hand-made UnitLength with the converter of meters, archived and read back, against meters itself.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_y10_custom_unit_roundtrip(_ r: Recorder) {
    let custom = UnitLength(symbol: "m", converter: UnitConverterLinear(coefficient: 1.0))
    for (name, unit) in [("custom", custom), ("meters", UnitLength.meters)] {
        let data = try? NSKeyedArchiver.archivedData(withRootObject: unit, requiringSecureCoding: true)
        r.record(name + "_archived", data != nil)
        guard let data = data,
              let back = try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [UnitLength.self, NSString.self, UnitConverterLinear.self], from: data) as? UnitLength
        else { r.record(name + "_decoded", false); continue }
        r.record(name + "_decoded", true)
        r.record(name + "_symbol", back.symbol)
        r.record(name + "_equal_meters", back == UnitLength.meters)
        r.record(name + "_km", back.converter.baseUnitValue(fromValue: 1000))
    }
}
