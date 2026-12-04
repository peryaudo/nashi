// SPDX-License-Identifier: Apache-2.0
// F2: unarchivedObject(ofClass: NSString.self, from:) with the bytes of "hello": threw or nil,
// domain and code.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_f2_ascii(_ r: Recorder) {
    let input = Data("hello".utf8)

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
}
