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

func probe_Foundation_Bundle_resource_symbolic_link(_ r: Recorder) {
    withFixture { root in
        let directory = makeBundle(at: root, files: ["target.txt"], info: ["CFBundleDevelopmentRegion": "en"])

        try! FileManager.default.createSymbolicLink(
            at: directory.appendingPathComponent("link.txt"),
            withDestinationURL: directory.appendingPathComponent("target.txt"))
        let bundle = Bundle(path: directory.path)!
        let name: String? = "link"
        let ext: String? = "txt"
        let sub: String? = nil
        let path = bundle.path(forResource: name, ofType: ext)
        let url = bundle.url(forResource: name, withExtension: ext)
        r.record("topLevelPath", relative(path, to: root))
        r.record("topLevelURL", relative(url?.path, to: root))
        let nestedPath = bundle.path(forResource: name, ofType: ext, inDirectory: sub)
        let nestedURL = bundle.url(forResource: name, withExtension: ext, subdirectory: sub)
        r.record("path", relative(nestedPath, to: root))
        r.record("url", relative(nestedURL?.path, to: root))
        r.record("isFileURL", nestedURL?.isFileURL)
        r.record("urlHasDirectoryMarker", nestedURL?.absoluteString.hasSuffix("/"))
        r.record("urlMatchesPath", nestedURL?.path == nestedPath)
        r.record("urlKeepsBundlePrefix", nestedURL.map { $0.path.hasPrefix(bundle.bundlePath + "/") })
    }
}
