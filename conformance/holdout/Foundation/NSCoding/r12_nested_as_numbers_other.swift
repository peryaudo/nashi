// SPDX-License-Identifier: Apache-2.0
// R12: as the public probe r12_nested_as_numbers, with [[4, 5], [6]] read with
// unarchivedArrayOfObjects(ofClass: NSNumber.self): threw or nil, domain and code.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: (any Error)?) -> [String: Any]? {
    guard let error = error else { return nil }
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

func probe_Foundation_NSCoding_r12_nested_as_numbers_other(_ r: Recorder) {
    let root: Any = [[4, 5], [6]]

    var archived = false
    var data = Data()
    do {
        data = try NSKeyedArchiver.archivedData(withRootObject: root, requiringSecureCoding: true)
        archived = true
    } catch {
        r.record("archive_error", errorInfo(error))
    }
    r.record("archived", archived)
    var threw = false
    var caught: (any Error)? = nil
    var result: Any? = nil
    do {
        result = try NSKeyedUnarchiver.unarchivedArrayOfObjects(ofClass: NSNumber.self, from: data)
    } catch {
        threw = true
        caught = error
    }
    r.record("threw", threw)
    r.record("error", errorInfo(caught))
    r.record("result_is_nil", result == nil)
}
