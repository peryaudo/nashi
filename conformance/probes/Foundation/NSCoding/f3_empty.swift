// SPDX-License-Identifier: Apache-2.0
// F3: the deprecated unarchiveTopLevelObjectWithData(_:) with empty Data: threw (domain and code)
// or nil.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_f3_empty(_ r: Recorder) {
    let input = Data()

    var threw = false
    var caught: (any Error)? = nil
    var result: Any? = nil
    do {
        result = try NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(input)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("result_is_nil", result == nil)
}
