// SPDX-License-Identifier: Apache-2.0
// R4: as the public probe r4_number_signed, with Int8(127), Int16(-1), Int32(5) and Int64.min.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_r4_number_signed_other(_ r: Recorder) {
    let numbers: [(String, NSNumber)] = [("int8", NSNumber(value: Int8(127))), ("int16", NSNumber(value: Int16(-1))), ("int32", NSNumber(value: Int32(5))), ("int64_min", NSNumber(value: Int64.min))]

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
