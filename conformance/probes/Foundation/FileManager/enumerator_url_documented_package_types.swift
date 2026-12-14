// SPDX-License-Identifier: Apache-2.0

import Foundation
import ProbeKit

func probe_Foundation_FileManager_enumerator_url_documented_package_types(_ r: Recorder) {
    let manager = FileManager.default
    let root = manager.temporaryDirectory.appendingPathComponent("nashi_FM_documented_package_types")
    try! manager.createDirectory(at: root, withIntermediateDirectories: false, attributes: nil)
    defer { try! manager.removeItem(at: root) }

    // The archived Apple UTI table supplies the package suffixes. Bundle and txt are controls.
    let suffixes = ["app", "plugin", "rtfd", "framework", "mdimporter", "wdgt", "key", "kth", "bundle", "txt"]
    for suffix in suffixes {
        let directory = root.appendingPathComponent("sample." + suffix)
        let child = directory.appendingPathComponent("child")
        try! manager.createDirectory(at: child, withIntermediateDirectories: true, attributes: nil)
    }

    let enumerator = manager.enumerator(
        at: root, includingPropertiesForKeys: [], options: [.skipsPackageDescendants], errorHandler: nil
    )!
    var descended: Set<String> = []
    while let url = enumerator.nextObject() as? URL {
        if url.lastPathComponent == "child" {
            descended.insert(url.deletingLastPathComponent().pathExtension)
        }
    }
    for suffix in suffixes {
        r.record(suffix, descended.contains(suffix))
    }
}
