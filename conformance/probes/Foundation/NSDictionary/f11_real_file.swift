// SPDX-License-Identifier: Apache-2.0
// F11: fileSize() and fileType() of the attributes FileManager gives for a file of 7 bytes the probe wrote.
import Foundation
import ProbeKit

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSDictionary_f11_real_file(_ r: Recorder) {
    let url = tempURL("Foundation_NSDictionary_f11_real_file.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    try? Data("1234567".utf8).write(to: url)
    let attributes = (try? FileManager.default.attributesOfItem(atPath: url.path)) ?? [:]
    let d = attributes as NSDictionary
    r.record("size", d.fileSize())
    r.record("type_is_regular", d.fileType() == FileAttributeType.typeRegular.rawValue)
}
