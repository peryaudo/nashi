// SPDX-License-Identifier: Apache-2.0
// F6: NSArray(contentsOfFile:) on a file that is empty: whether nil.
import Foundation
import ProbeKit

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSArray_f6_empty_contentsOfFile(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f6_empty_contentsOfFile.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    try? Data().write(to: url)
    r.record("is_nil", NSArray(contentsOfFile: url.path) == nil)
}
