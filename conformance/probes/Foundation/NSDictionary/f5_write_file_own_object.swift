// SPDX-License-Identifier: Apache-2.0
// F5: write(toFile: path, atomically: true) of a dictionary holding an object of the probe's class: the answer.
import Foundation
import ProbeKit

/// A dictionary made with init(objects:forKeys:) from NSString keys, in the order given.
private func native(_ pairs: [(String, Any)]) -> NSDictionary {
    NSDictionary(objects: pairs.map { $0.1 }, forKeys: pairs.map { NSString(string: $0.0) as any NSCopying })
}

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

/// An object of the probe's own class, which is not a property-list object.
private final class Thing: NSObject {}

func probe_Foundation_NSDictionary_f5_write_file_own_object(_ r: Recorder) {
    let url = tempURL("Foundation_NSDictionary_f5_write_file_own_object.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let d = native([("a", Thing())])
    r.record("written", d.write(toFile: url.path, atomically: true))
}
