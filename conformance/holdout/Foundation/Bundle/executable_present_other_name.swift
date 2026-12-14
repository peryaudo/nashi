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

func probe_Foundation_Bundle_executable_present_other_name(_ r: Recorder) {
    withFixture { root in
        let directory = makeBundle(at: root, files: ["Tool", "Companion"], info: ["CFBundleExecutable": "Tool"])
        for name in ["Tool", "Companion"] {
            try! FileManager.default.setAttributes([.posixPermissions: 0o755],
                                                   ofItemAtPath: directory.appendingPathComponent(name).path)
        }
        let bundle = Bundle(path: directory.path)!
        let path = bundle.path(forAuxiliaryExecutable: "Companion")
        let url = bundle.url(forAuxiliaryExecutable: "Companion")
        r.record("executablePath", relative(bundle.executablePath, to: root))
        r.record("executableURL", relative(bundle.executableURL?.path, to: root))
        r.record("auxiliaryPath", relative(path, to: root))
        r.record("auxiliaryURL", relative(url?.path, to: root))
    }
}
