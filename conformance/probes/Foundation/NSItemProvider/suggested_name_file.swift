// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_suggested_name_file(_ r: Recorder) {
    let fm = FileManager.default
    let url = fm.temporaryDirectory.appendingPathComponent("nashi-provider-name.txt")
    defer { try? fm.removeItem(at: url) }
    try! Data([1]).write(to: url)
    r.record("name", NSItemProvider(contentsOf: url)?.suggestedName)
}
