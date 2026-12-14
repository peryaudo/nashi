// SPDX-License-Identifier: Apache-2.0
// F6: NSMutableDictionary(contentsOf:) of a path where no file is: nil or not.
import Foundation
import ProbeKit

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSDictionary_f6_mutable_contentsOf_missing(_ r: Recorder) {
    let url = tempURL("Foundation_NSDictionary_f6_mutable_contentsOf_missing.plist")
    defer { try? FileManager.default.removeItem(at: url) }

    r.record("is_nil", NSMutableDictionary(contentsOf: url) == nil)
}
