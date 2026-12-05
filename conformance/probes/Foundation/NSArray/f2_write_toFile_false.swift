// SPDX-License-Identifier: Apache-2.0
// F2: a.write(toFile: url.path, atomically: false) on a, b: the Bool answered and the contents read back with NSArray(contentsOfFile:).
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSArray_f2_write_toFile_false(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f2_write_toFile_false.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let a = strs(["a", "b"])
    r.record("answered", a.write(toFile: url.path, atomically: false))
    r.record("read", NSArray(contentsOfFile: url.path).map { texts($0) })
}
