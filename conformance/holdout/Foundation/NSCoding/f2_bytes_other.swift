// SPDX-License-Identifier: Apache-2.0
// F2: as the public probes f2_empty and f2_ascii, with the four bytes [0, 1, 2, 3]: threw or
// nil, domain and code, and the sorted keys of userInfo.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_f2_bytes_other(_ r: Recorder) {
    let input = Data([0, 1, 2, 3])

    var threw = false
    var caught: (any Error)? = nil
    var result: NSString? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSString.self, from: input)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("result_is_nil", result == nil)
    r.record("user_info_keys", caught.map { ($0 as NSError).userInfo.keys.sorted() })
}
