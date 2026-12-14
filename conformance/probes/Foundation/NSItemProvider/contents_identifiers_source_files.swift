// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_contents_identifiers_source_files(_ r: Recorder) {
    let files = FileManager.default
    let directory = files.temporaryDirectory.appendingPathComponent("nashi-provider-source-files")
    try! files.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try? files.removeItem(at: directory) }

    for name in ["sample.c", "sample.CPP", "sample.mm"] {
        let url = directory.appendingPathComponent(name)
        try! Data("/* sample */".utf8).write(to: url)
        r.record(name, NSItemProvider(contentsOf: url)?.registeredTypeIdentifiers)
    }
}
