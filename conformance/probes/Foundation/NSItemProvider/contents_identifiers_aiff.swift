// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_contents_identifiers_aiff(_ r: Recorder) {
    let files = FileManager.default
    let directory = files.temporaryDirectory.appendingPathComponent("nashi-provider-aiff")
    try! files.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try? files.removeItem(at: directory) }

    // One silent 8-bit mono sample at 44100 Hz.
    let audio = Data([
        70, 79, 82, 77, 0, 0, 0, 48, 65, 73, 70, 70,
        67, 79, 77, 77, 0, 0, 0, 18, 0, 1, 0, 0, 0, 1, 0, 8,
        0x40, 0x0e, 0xac, 0x44, 0, 0, 0, 0, 0, 0,
        83, 83, 78, 68, 0, 0, 0, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    ])
    let url = directory.appendingPathComponent("sample.aiff")
    try! audio.write(to: url)
    r.record("identifiers", NSItemProvider(contentsOf: url)?.registeredTypeIdentifiers)
}
