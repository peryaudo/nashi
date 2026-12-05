// SPDX-License-Identifier: Apache-2.0
// F9: an empty NSMutableArray written with write(toFile:atomically: false) and read back with NSArray(contentsOfFile:): count and not nil.
import Foundation
import ProbeKit

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSArray_f9_empty_toFile_contentsOfFile_other(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f9_empty_toFile_contentsOfFile_other.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let e = NSMutableArray()
    _ = e.write(toFile: url.path, atomically: false)
    let back = NSArray(contentsOfFile: url.path)
    r.record("is_nil", back == nil)
    r.record("count", back?.count)
}
