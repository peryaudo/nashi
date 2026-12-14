// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_contents_identifiers_mixed_case_unknown(_ r: Recorder) {
    let fm = FileManager.default
    let url = fm.temporaryDirectory.appendingPathComponent("nashi-provider-mixed_case_unknown.NasHiProbe")
    defer { try? fm.removeItem(at: url) }
    try! Data([65]).write(to: url)
    r.record("identifiers", NSItemProvider(contentsOf: url)?.registeredTypeIdentifiers)
}
