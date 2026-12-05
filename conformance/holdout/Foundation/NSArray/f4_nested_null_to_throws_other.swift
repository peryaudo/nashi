// SPDX-License-Identifier: Apache-2.0
// F4: write(to:) of an array holding NSNull() two levels down: whether it threw, domain and code.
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

func probe_Foundation_NSArray_f4_nested_null_to_throws_other(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f4_nested_null_to_throws_other.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let a = NSArray(array: [NSArray(array: [NSArray(array: ["x", NSNull()])])])
    var error: [String: Any]?
    do { try a.write(to: url) } catch let e { error = errorCode(e) }
    r.record("threw", error != nil)
    r.record("error", error)
}
