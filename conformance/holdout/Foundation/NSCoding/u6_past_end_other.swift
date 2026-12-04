// SPDX-License-Identifier: Apache-2.0
// U6: as the public probe u6_past_end, with the one string "single": decodeObject() past
// the last sequential value, the second result and error. May end the process.
import Foundation
import ProbeKit

/// An unarchiver from init(forReadingFrom:), or nil if it threw.
private func reader(_ data: Data) -> NSKeyedUnarchiver? {
    try? NSKeyedUnarchiver(forReadingFrom: data)
}

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_u6_past_end_other(_ r: Recorder) {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encode(NSString(string: "single") as Any?)
    archiver.finishEncoding()
    let data = archiver.encodedData
    guard let u = reader(data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    let first = u.decodeObject()
    r.record("first", (first as? NSString).map { $0 as String })
    let second = u.decodeObject()
    r.record("second_is_nil", second == nil)
    r.record("error", errorInfo(u.error))
}
