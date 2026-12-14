// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_url_file_directory(_ r: Recorder) {
    let fm = FileManager.default
    let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    let input = root.appendingPathComponent("x", isDirectory: true)
    try! fm.createDirectory(at: input, withIntermediateDirectories: true)
    defer { try! fm.removeItem(at: root) }

    r.record("created", Bundle(url: input) != nil)
}
