// SPDX-License-Identifier: Apache-2.0
// R4: an archive of an array holding a string, unarchived allowing only NSArray: whether it threw, domain and code.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The domain and code of an error, never its text.
private func errorCode(_ error: Error) -> [String: Any] {
    let e = error as NSError
    return ["domain": e.domain, "code": e.code]
}

func probe_Foundation_NSArray_r4_unarchive_only_nsarray(_ r: Recorder) {
    var error: [String: Any]?
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: strs(["a"]), requiringSecureCoding: true)
        _ = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSArray.self], from: data)
    } catch let e {
        error = errorCode(e)
    }
    r.record("threw", error != nil)
    r.record("error", error)
}
