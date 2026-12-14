// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_contents_identifiers_unknownext(_ r: Recorder) {
    let fm = FileManager.default
    let url = fm.temporaryDirectory.appendingPathComponent("nashi-provider-contents.unknownext")
    try? fm.removeItem(at: url)
    defer { try? fm.removeItem(at: url) }
    try! Data([1, 2, 3]).write(to: url)
    r.record("identifiers", NSItemProvider(contentsOf: url)?.registeredTypeIdentifiers)
}
