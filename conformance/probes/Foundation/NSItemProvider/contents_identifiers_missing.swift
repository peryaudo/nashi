// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_contents_identifiers_missing(_ r: Recorder) {
    let fm = FileManager.default
    let url = fm.temporaryDirectory.appendingPathComponent("nashi-provider-contents.missing")
    try? fm.removeItem(at: url)
    defer { try? fm.removeItem(at: url) }
    r.record("identifiers", NSItemProvider(contentsOf: url)?.registeredTypeIdentifiers)
}
