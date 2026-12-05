// SPDX-License-Identifier: Apache-2.0
// F9: an empty array written and read back (toFile, contentsOfFile): count and not nil.
import Foundation
import ProbeKit

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSArray_f9_empty_toFile_contentsOfFile(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f9_empty_toFile_contentsOfFile.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let e = NSArray()
    _ = e.write(toFile: url.path, atomically: true)
    let back = NSArray(contentsOfFile: url.path)
    r.record("is_nil", back == nil)
    r.record("count", back?.count)
}
