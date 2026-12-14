// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_contents_identifiers_declared_extensions(_ r: Recorder) {
    let fm = FileManager.default
    let directory = fm.temporaryDirectory.appendingPathComponent("nashi-provider-declared-extensions")
    try? fm.removeItem(at: directory)
    try! fm.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try? fm.removeItem(at: directory) }

    for name in ["a.jpg", "a.jpeg", "a.htm", "a.html", "a.pdf", "a.rtf"] {
        let url = directory.appendingPathComponent(name)
        try! Data([1, 2, 3]).write(to: url)
        r.record(name, NSItemProvider(contentsOf: url)?.registeredTypeIdentifiers)
    }
}
