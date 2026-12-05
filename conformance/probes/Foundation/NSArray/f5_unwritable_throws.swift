// SPDX-License-Identifier: Apache-2.0
// F5: write(to:) to a file inside a directory that does not exist: whether it threw, domain and code.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The domain and code of an error, never its text.
private func errorCode(_ error: Error) -> [String: Any] {
    let e = error as NSError
    return ["domain": e.domain, "code": e.code]
}

func probe_Foundation_NSArray_f5_unwritable_throws(_ r: Recorder) {
    let dir = FileManager.default.temporaryDirectory.appendingPathComponent("Foundation_NSArray_f5_unwritable_throws_dir")
    try? FileManager.default.removeItem(at: dir)
    defer { try? FileManager.default.removeItem(at: dir) }
    let url = dir.appendingPathComponent("f.plist")
    var error: [String: Any]?
    do { try strs(["a"]).write(to: url) } catch let e { error = errorCode(e) }
    r.record("threw", error != nil)
    r.record("error", error)
}
