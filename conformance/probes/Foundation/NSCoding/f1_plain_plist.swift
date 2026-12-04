// SPDX-License-Identifier: Apache-2.0
// F1: init(forReadingFrom:) with a property list that is not an archive: whether it threw (domain
// and code), and where it did not, the root and error afterwards.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_f1_plain_plist(_ r: Recorder) {
    let input = (try? PropertyListSerialization.data(fromPropertyList: ["a": 1], format: .binary, options: 0)) ?? Data()

    var threw = false
    var caught: (any Error)? = nil
    var u: NSKeyedUnarchiver? = nil
    do {
        u = try NSKeyedUnarchiver(forReadingFrom: input)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    if let u = u {
        let root = u.decodeObject(of: NSString.self, forKey: "root")
        r.record("root", root.map { $0 as String })
        r.record("error_after", errorInfo(u.error))
    }
}
