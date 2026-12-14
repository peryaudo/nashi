// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_resources_duplicate_localized_names(_ r: Recorder) {
    let fm = FileManager.default
    let directory = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try! fm.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try! fm.removeItem(at: directory) }
    let plist = directory.appendingPathComponent("Info.plist")
    let info = try! PropertyListSerialization.data(
        fromPropertyList: ["CFBundleDevelopmentRegion": "de"], format: .xml, options: 0)
    try! info.write(to: plist)
    for name in ["duplicate.txt", "en.lproj/duplicate.txt", "fr.lproj/duplicate.txt", "de.lproj/duplicate.txt", "Base.lproj/duplicate.txt"] {
        let file = directory.appendingPathComponent(name)
        try! fm.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try! Data("fixture".utf8).write(to: file)
    }
    let bundle = Bundle(url: directory)!
    let paths = bundle.paths(forResourcesOfType: "txt", inDirectory: nil)
    let members = paths.map { String($0.dropFirst(bundle.bundlePath.count + 1)) }
    r.record("paths", members)
    r.record("sorted", members.sorted())
    let explicit = bundle.paths(forResourcesOfType: "txt", inDirectory: nil, forLocalization: "fr")
    let membersExplicit = explicit.map { String($0.dropFirst(bundle.bundlePath.count + 1)) }
    r.record("explicit", membersExplicit)
    r.record("explicitSorted", membersExplicit.sorted())
}
