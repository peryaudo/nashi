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

private func write(_ data: Data, to file: URL) {
    try! FileManager.default.createDirectory(
        at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
    try! data.write(to: file)
}

private func plist(_ values: [String: Any], to file: URL,
                   format: PropertyListSerialization.PropertyListFormat = .xml) {
    write(try! PropertyListSerialization.data(fromPropertyList: values, format: format, options: 0),
          to: file)
}

private func makeBundle(at root: URL, files: [String] = [],
                        info: [String: Any] = ["CFBundleDevelopmentRegion": "en"]) -> URL {
    let directory = root.appendingPathComponent("Sample.bundle", isDirectory: true)
    plist(info, to: directory.appendingPathComponent("Info.plist"))
    for file in files {
        write(Data("fixture".utf8), to: directory.appendingPathComponent(file))
    }
    return directory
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

func probe_Foundation_Bundle_resources_other_missing_extension(_ r: Recorder) {
    withFixture { root in
        let directory = makeBundle(at: root, files: ["assets/a.txt", "ja.lproj/assets/a.txt"])
        let bundle = Bundle(url: directory)!
        let ext: String? = "dat"
        let sub: String? = "assets"
        let language: String? = "ja"
        let urls = bundle.urls(forResourcesWithExtension: ext, subdirectory: sub)
        let paths = bundle.paths(forResourcesOfType: ext, inDirectory: sub)
        let localizedURLs = bundle.urls(forResourcesWithExtension: ext, subdirectory: sub, localization: language)
        let localizedPaths = bundle.paths(forResourcesOfType: ext, inDirectory: sub, forLocalization: language)
        recordPaths("urls", urls?.map { $0.path }, to: root, on: r)
        recordPaths("paths", paths, to: root, on: r)
        recordPaths("localizedURLs", localizedURLs?.map { $0.path }, to: root, on: r)
        recordPaths("localizedPaths", localizedPaths, to: root, on: r)
        let classURLs = Bundle.urls(forResourcesWithExtension: ext, subdirectory: sub, in: directory)
        let classPaths = Bundle.paths(forResourcesOfType: ext, inDirectory: directory.path)
        recordPaths("classURLs", classURLs?.map { $0.path }, to: root, on: r)
        recordPaths("classPaths", classPaths, to: root, on: r)
    }
}
