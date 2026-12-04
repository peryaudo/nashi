// SPDX-License-Identifier: Apache-2.0
// F6: NSDictionary(contentsOfFile:) of a file of the bytes "hello": nil or not.
import Foundation
import ProbeKit

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSDictionary_f6_contentsOfFile_hello(_ r: Recorder) {
    let url = tempURL("Foundation_NSDictionary_f6_contentsOfFile_hello.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    try? Data("hello".utf8).write(to: url)
    r.record("is_nil", NSDictionary(contentsOfFile: url.path) == nil)
}
