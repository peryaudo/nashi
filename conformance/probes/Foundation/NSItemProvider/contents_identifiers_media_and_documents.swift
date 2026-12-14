// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_contents_identifiers_media_and_documents(_ r: Recorder) {
    let fm = FileManager.default
    let directory = fm.temporaryDirectory.appendingPathComponent("nashi-provider-media-and-documents")
    try? fm.removeItem(at: directory)
    try! fm.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try? fm.removeItem(at: directory) }

    for name in ["a.gif", "a.tiff", "a.bmp", "a.mp3", "a.mp4", "a.zip", "a.xml"] {
        let url = directory.appendingPathComponent(name)
        try! Data([1, 2, 3]).write(to: url)
        r.record(name, NSItemProvider(contentsOf: url)?.registeredTypeIdentifiers)
    }
}
