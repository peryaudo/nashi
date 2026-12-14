// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_contents_identifiers_non_ascii(_ r: Recorder) {
    let fm = FileManager.default
    let url = fm.temporaryDirectory.appendingPathComponent("nashi-provider-non_ascii.CAFÉ")
    defer { try? fm.removeItem(at: url) }
    try! Data([65]).write(to: url)
    r.record("identifiers", NSItemProvider(contentsOf: url)?.registeredTypeIdentifiers)
}
