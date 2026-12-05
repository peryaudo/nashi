// SPDX-License-Identifier: Apache-2.0
// F7: NSArray(contentsOfFile:) of a text property list in the old style ( a, b, "c d" ).
import Foundation
import ProbeKit

/// The elements of an NSArray in its order, each as a Swift string or nil.
private func texts(_ a: NSArray) -> [String?] { (0..<a.count).map { a.object(at: $0) as? String } }

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSArray_f7_old_style(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f7_old_style.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    try? Data("( a, b, \"c d\" )".utf8).write(to: url)
    let a = NSArray(contentsOfFile: url.path)
    r.record("is_nil", a == nil)
    r.record("texts", a.map { texts($0) })
}
