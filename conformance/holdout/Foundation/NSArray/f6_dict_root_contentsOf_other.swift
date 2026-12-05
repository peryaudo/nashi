// SPDX-License-Identifier: Apache-2.0
// F6: NSArray(contentsOf:) on a file holding a property list whose root is a string: whether nil.
import Foundation
import ProbeKit

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSArray_f6_dict_root_contentsOf_other(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f6_dict_root_contentsOf_other.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    if let data = try? PropertyListSerialization.data(fromPropertyList: "root", format: .xml, options: 0) {
        try? data.write(to: url)
    }
    r.record("is_nil", NSArray(contentsOf: url) == nil)
}
