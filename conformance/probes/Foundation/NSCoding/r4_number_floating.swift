// SPDX-License-Identifier: Apache-2.0
// R4: NSNumber of Float(1.5), 0.1 and Double.nan round-tripped: objCType, stringValue and ==.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_r4_number_floating(_ r: Recorder) {
    let numbers: [(String, NSNumber)] = [("float", NSNumber(value: Float(1.5))), ("double", NSNumber(value: 0.1)), ("nan", NSNumber(value: Double.nan))]

    var out: [[String: Any]] = []
    for (name, number) in numbers {
        let data = (try? NSKeyedArchiver.archivedData(withRootObject: number, requiringSecureCoding: true)) ?? Data()
        guard let decoded = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSNumber.self, from: data) else {
            out.append(["name": name, "decoded": false])
            continue
        }
        out.append(["name": name, "decoded": true, "objc_type": String(cString: decoded.objCType),
                    "string_value": decoded.stringValue, "equal": decoded == number])
    }
    r.record("numbers", out)
}
