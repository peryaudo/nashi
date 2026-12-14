// SPDX-License-Identifier: Apache-2.0

import Foundation
import ProbeKit

func probe_Foundation_FileManager_enumerator_url_documented_package_case(_ r: Recorder) {
    let manager = FileManager.default
    let root = manager.temporaryDirectory.appendingPathComponent("nashi_FM_documented_package_case")
    try! manager.createDirectory(at: root, withIntermediateDirectories: false, attributes: nil)
    defer { try! manager.removeItem(at: root) }

    for directory in ["theme.KTH", "widget.WDGT", "plain.TXT"] {
        let child = root.appendingPathComponent(directory).appendingPathComponent("entry")
        try! manager.createDirectory(at: child, withIntermediateDirectories: true, attributes: nil)
    }

    let enumerator = manager.enumerator(
        at: root, includingPropertiesForKeys: [], options: [.skipsPackageDescendants], errorHandler: nil
    )!
    var descended: [String] = []
    while let url = enumerator.nextObject() as? URL {
        if url.lastPathComponent == "entry" {
            descended.append(url.deletingLastPathComponent().lastPathComponent)
        }
    }
    r.record("descended", descended.sorted())
}
