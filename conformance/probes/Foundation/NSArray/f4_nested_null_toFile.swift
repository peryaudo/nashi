// SPDX-License-Identifier: Apache-2.0
// F4: write(toFile:atomically:) of an array holding NSNull() at the nested level: the Bool and whether a file exists.
import Foundation
import ProbeKit

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSArray_f4_nested_null_toFile(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f4_nested_null_toFile.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let a = NSArray(array: ["a", NSArray(array: [NSNull()])])
    r.record("answered", a.write(toFile: url.path, atomically: true))
    r.record("exists", FileManager.default.fileExists(atPath: url.path))
}
