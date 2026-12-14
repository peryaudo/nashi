// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_contents_identifiers_directory(_ r: Recorder) {
    let fm = FileManager.default
    let url = fm.temporaryDirectory.appendingPathComponent("nashi-provider-contents.directory")
    try? fm.removeItem(at: url)
    defer { try? fm.removeItem(at: url) }
    try! fm.createDirectory(at: url, withIntermediateDirectories: false)
    r.record("identifiers", NSItemProvider(contentsOf: url)?.registeredTypeIdentifiers)
}
