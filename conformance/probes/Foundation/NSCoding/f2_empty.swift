// SPDX-License-Identifier: Apache-2.0
// F2: unarchivedObject(ofClass: NSString.self, from:) with empty Data: threw or nil, domain and
// code, and the sorted keys of userInfo.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_f2_empty(_ r: Recorder) {
    let input = Data()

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
