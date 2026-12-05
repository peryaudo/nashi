// SPDX-License-Identifier: Apache-2.0
// F4: write(to:atomically:) of an array holding NSNull() at the top level: the Bool.
import Foundation
import ProbeKit

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSArray_f4_top_null_to_atomically(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f4_top_null_to_atomically.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let a = NSArray(array: ["a", NSNull()])
    r.record("answered", a.write(to: url, atomically: true))
}
