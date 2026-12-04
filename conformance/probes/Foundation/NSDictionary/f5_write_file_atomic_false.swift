// SPDX-License-Identifier: Apache-2.0
// F5: write(toFile: path, atomically: false) of a dictionary of property-list objects: the answer, and whether NSDictionary(contentsOf:) reads back an equal one.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSDictionary_f5_write_file_atomic_false(_ r: Recorder) {
    let url = tempURL("Foundation_NSDictionary_f5_write_file_atomic_false.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let d = native([("a", num(1)), ("b", str("x"))])
    r.record("written", d.write(toFile: url.path, atomically: false))
    r.record("equal", NSDictionary(contentsOf: url)?.isEqual(d) ?? false)
}
