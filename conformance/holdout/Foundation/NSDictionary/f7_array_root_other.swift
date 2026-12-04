// SPDX-License-Identifier: Apache-2.0
// F7: NSDictionary(contentsOf:error:) of a binary property list whose root is an array of strings: whether it threw, and the error.
import Foundation
import ProbeKit

/// An error as its domain and code only.
private func errorInfo(_ error: any Error) -> [String: Any] {
    let ns = error as NSError
    return ["domain": ns.domain, "code": ns.code]
}

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSDictionary_f7_array_root_other(_ r: Recorder) {
    let url = tempURL("Foundation_NSDictionary_f7_array_root_other.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let bytes = try? PropertyListSerialization.data(fromPropertyList: ["p", "q", "r"], format: .binary, options: 0)
    try? bytes?.write(to: url)
    do {
        _ = try NSDictionary(contentsOf: url, error: ())
        r.record("threw", false)
    } catch {
        r.record("threw", true)
        r.record("error", errorInfo(error))
    }
}
