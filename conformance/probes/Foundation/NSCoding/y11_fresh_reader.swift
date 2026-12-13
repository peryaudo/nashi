// SPDX-License-Identifier: Apache-2.0
// Y11: systemVersion of a reader from init(forReadingFrom:) before and after the first decode.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_y11_fresh_reader(_ r: Recorder) {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: "s" as NSString, requiringSecureCoding: true),
          let u = try? NSKeyedUnarchiver(forReadingFrom: data) else {
        r.record("opened", false)
        return
    }
    r.record("opened", true)
    r.record("before", Int(u.systemVersion))
    let v = u.decodeObject(of: NSString.self, forKey: NSKeyedArchiveRootObjectKey)
    r.record("decoded", v as String?)
    r.record("after", Int(u.systemVersion))
    r.record("error", errorInfo(u.error))
}
