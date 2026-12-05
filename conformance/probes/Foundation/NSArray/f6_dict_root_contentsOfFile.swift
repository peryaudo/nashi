// SPDX-License-Identifier: Apache-2.0
// F6: NSArray(contentsOfFile:) on a file that is a property list whose root is a dictionary: whether nil.
import Foundation
import ProbeKit

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSArray_f6_dict_root_contentsOfFile(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f6_dict_root_contentsOfFile.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    _ = NSDictionary(object: "v", forKey: NSString(string: "k")).write(to: url, atomically: true)
    r.record("is_nil", NSArray(contentsOfFile: url.path) == nil)
}
