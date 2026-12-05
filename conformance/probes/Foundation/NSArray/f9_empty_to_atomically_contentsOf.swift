// SPDX-License-Identifier: Apache-2.0
// F9: an empty array written and read back (to, atomically, contentsOf): count and not nil.
import Foundation
import ProbeKit

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSArray_f9_empty_to_atomically_contentsOf(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f9_empty_to_atomically_contentsOf.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let e = NSArray()
    _ = e.write(to: url, atomically: true)
    let back = NSArray(contentsOf: url)
    r.record("is_nil", back == nil)
    r.record("count", back?.count)
}
