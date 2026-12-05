// SPDX-License-Identifier: Apache-2.0
// F6: NSArray(contentsOf:error:) on a missing file in a missing directory: whether it threw, domain and code.
import Foundation
import ProbeKit

/// The domain and code of an error, never its text.
private func errorCode(_ error: Error) -> [String: Any] {
    let e = error as NSError
    return ["domain": e.domain, "code": e.code]
}

func probe_Foundation_NSArray_f6_missing_contentsOf_error_other(_ r: Recorder) {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("Foundation_NSArray_f6_missing_dir_other").appendingPathComponent("none.plist")
    var error: [String: Any]?
    do { _ = try NSArray(contentsOf: url, error: ()) } catch let e { error = errorCode(e) }
    r.record("threw", error != nil)
    r.record("error", error)
}
