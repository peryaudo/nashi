// SPDX-License-Identifier: Apache-2.0
// Y15: NSError with no, an empty and a non-empty userInfo archived and read back.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_y15_error_empty_user_info(_ r: Recorder) {
    let cases: [(String, [String: Any]?)] = [("nil", nil), ("empty", [:]), ("one", ["k": "v"])]
    for (name, info) in cases {
        let e = NSError(domain: "probe.y15", code: 2, userInfo: info)
        let data = try? NSKeyedArchiver.archivedData(withRootObject: e, requiringSecureCoding: true)
        guard let data = data,
              let back = try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSError.self, NSString.self, NSDictionary.self], from: data) as? NSError
        else { r.record(name + "_decoded", false); continue }
        r.record(name + "_decoded", true)
        r.record(name + "_info_count", back.userInfo.count)
        r.record(name + "_domain", back.domain)
        r.record(name + "_code", back.code)
    }
}
