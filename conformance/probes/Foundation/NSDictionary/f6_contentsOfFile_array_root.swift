// SPDX-License-Identifier: Apache-2.0
// F6: NSDictionary(contentsOfFile:) of a property list whose root is an array: nil or not.
import Foundation
import ProbeKit

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSDictionary_f6_contentsOfFile_array_root(_ r: Recorder) {
    let url = tempURL("Foundation_NSDictionary_f6_contentsOfFile_array_root.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let bytes = try? PropertyListSerialization.data(fromPropertyList: [1, 2], format: .xml, options: 0)
    try? bytes?.write(to: url)
    r.record("is_nil", NSDictionary(contentsOfFile: url.path) == nil)
}
