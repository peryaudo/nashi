// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class FixtureBundle: Bundle, @unchecked Sendable {}

func probe_Foundation_Bundle_path_subclass_reuse(_ r: Recorder) {
    let fm = FileManager.default
    let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try! fm.createDirectory(at: root, withIntermediateDirectories: false)
    defer { try! fm.removeItem(at: root) }

    let directory = root.appendingPathComponent("Sample.bundle", isDirectory: true)
    try! fm.createDirectory(at: directory, withIntermediateDirectories: false)
    let info = try! PropertyListSerialization.data(
        fromPropertyList: ["CFBundleIdentifier": "org.nashi.bundle.subclass"], format: .xml, options: 0)
    try! info.write(to: directory.appendingPathComponent("Info.plist"))

    let first: Bundle? = FixtureBundle(path: directory.path)
    let second: Bundle? = FixtureBundle(path: directory.path)
    r.record("firstIsSubclass", first.map { type(of: $0) == FixtureBundle.self })
    r.record("secondIsSubclass", second.map { type(of: $0) == FixtureBundle.self })
    if let first, let second {
        r.record("sameObject", first === second)
    } else {
        r.record("sameObject", nil)
    }
}
