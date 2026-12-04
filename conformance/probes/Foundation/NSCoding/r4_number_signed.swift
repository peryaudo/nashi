// SPDX-License-Identifier: Apache-2.0
// R4: NSNumber of Int8(-3), Int16(300), Int32(-70000) and Int64.max round-tripped: objCType,
// stringValue and ==.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_r4_number_signed(_ r: Recorder) {
    let numbers: [(String, NSNumber)] = [("int8", NSNumber(value: Int8(-3))), ("int16", NSNumber(value: Int16(300))), ("int32", NSNumber(value: Int32(-70000))), ("int64_max", NSNumber(value: Int64.max))]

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
