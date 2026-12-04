// SPDX-License-Identifier: Apache-2.0
// R4: NSNumber(value: true) round-tripped: objCType, stringValue, ==, and whether the result is
// === NSNumber(value: true).
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_r4_number_bool(_ r: Recorder) {
    let original = NSNumber(value: true)
    let numbers: [(String, NSNumber)] = [("true", original)]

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

    let data = (try? NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)) ?? Data()
    let decoded = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSNumber.self, from: data)
    let reference = NSNumber(value: true)
    r.record("identical_to_true", decoded.map { $0 === reference })
}
