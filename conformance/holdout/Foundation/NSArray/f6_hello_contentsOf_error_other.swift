// SPDX-License-Identifier: Apache-2.0
// F6: NSArray(contentsOf:error:) on a file of the bytes 'not a plist <': whether it threw, domain and code.
import Foundation
import ProbeKit

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

/// The domain and code of an error, never its text.
private func errorCode(_ error: Error) -> [String: Any] {
    let e = error as NSError
    return ["domain": e.domain, "code": e.code]
}

func probe_Foundation_NSArray_f6_hello_contentsOf_error_other(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f6_hello_contentsOf_error_other.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    try? Data("not a plist <".utf8).write(to: url)
    var error: [String: Any]?
    do { _ = try NSArray(contentsOf: url, error: ()) } catch let e { error = errorCode(e) }
    r.record("threw", error != nil)
    r.record("error", error)
}
