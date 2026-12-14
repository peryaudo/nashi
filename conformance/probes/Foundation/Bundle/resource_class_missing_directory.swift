// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func withFixture(_ body: (URL) -> Void) {
    let fm = FileManager.default
    let root = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try! fm.createDirectory(at: root, withIntermediateDirectories: false)
    defer { try! fm.removeItem(at: root) }
    body(root)
}

private func relative(_ path: String?, to root: URL) -> String? {
    guard let path else { return nil }
    let prefix = root.path
    if path == prefix { return "." }
    if path.hasPrefix(prefix + "/") { return String(path.dropFirst(prefix.count + 1)) }
    let resolved = root.resolvingSymlinksInPath().path
    if path == resolved { return "." }
    if path.hasPrefix(resolved + "/") { return String(path.dropFirst(resolved.count + 1)) }
    return "(outside fixture)"
}

private func recordPaths(_ key: String, _ paths: [String]?, to root: URL, on r: Recorder) {
    let members = paths?.compactMap { relative($0, to: root) }
    r.record(key, members)
    r.record(key + "Sorted", members?.sorted())
}

func probe_Foundation_Bundle_resource_class_missing_directory(_ r: Recorder) {
    withFixture { root in
        let directory = root.appendingPathComponent("Missing.bundle", isDirectory: true)
        r.record("classURL", Bundle.url(forResource: "a", withExtension: "txt", subdirectory: nil, in: directory) == nil)
        r.record("classPath", Bundle.path(forResource: "a", ofType: "txt", inDirectory: directory.path) == nil)
        recordPaths("classURLs", Bundle.urls(forResourcesWithExtension: "txt", subdirectory: nil, in: directory)?.map { $0.path }, to: root, on: r)
        recordPaths("classPaths", Bundle.paths(forResourcesOfType: "txt", inDirectory: directory.path), to: root, on: r)
    }
}
