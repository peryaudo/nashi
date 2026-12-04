// SPDX-License-Identifier: Apache-2.0
// O8: as the public probe o8_non_coding_root, with a root of a probe class that inherits
// from NSObject and does not adopt NSCoding: threw (domain and code) or data. May end the
// process.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

final class NSC_o8_non_coding_root_other_Plain: NSObject {
    let tag = 1
}

func probe_Foundation_NSCoding_o8_non_coding_root_other(_ r: Recorder) {
    var threw = false
    var caught: (any Error)? = nil
    var data: Data? = nil
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: NSC_o8_non_coding_root_other_Plain(), requiringSecureCoding: false)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("data_length_positive", data.map { $0.count > 0 })
}
