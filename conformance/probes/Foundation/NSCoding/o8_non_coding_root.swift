// SPDX-License-Identifier: Apache-2.0
// O8: a plain NSObject root through archivedData(withRootObject:requiringSecureCoding: false):
// threw (domain and code) or data. May end the process.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_o8_non_coding_root(_ r: Recorder) {
    var threw = false
    var caught: (any Error)? = nil
    var data: Data? = nil
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: NSObject(), requiringSecureCoding: false)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("data_length_positive", data.map { $0.count > 0 })
}
