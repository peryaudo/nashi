// SPDX-License-Identifier: Apache-2.0
// F5: write(toFile:atomically:) and write(to:atomically:) to a file inside a directory that does not exist: the Bools.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_f5_unwritable_atomically(_ r: Recorder) {
    let dir = FileManager.default.temporaryDirectory.appendingPathComponent("Foundation_NSArray_f5_unwritable_atomically_dir")
    try? FileManager.default.removeItem(at: dir)
    defer { try? FileManager.default.removeItem(at: dir) }
    let url = dir.appendingPathComponent("f.plist")
    let a = strs(["a"])
    r.record("toFile", a.write(toFile: url.path, atomically: true))
    r.record("to", a.write(to: url, atomically: true))
}
