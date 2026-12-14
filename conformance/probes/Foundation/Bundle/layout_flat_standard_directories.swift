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

func probe_Foundation_Bundle_layout_flat_standard_directories(_ r: Recorder) {
    withFixture { root in
        let directory = makeBundle(at: root, files: [
            "Frameworks/sample", "SharedFrameworks/sample", "SharedSupport/sample", "PlugIns/sample"
        ], info: ["LayoutMarker": "flat", "CFBundleIdentifier": "org.nashi.bundle.standard"])
        let bundle = Bundle(path: directory.path)!
        let base = URL(fileURLWithPath: bundle.bundlePath, isDirectory: true)
        r.record("bundleURLMatches", bundle.bundleURL.path == bundle.bundlePath)
        r.record("bundleIsFileURL", bundle.bundleURL.isFileURL)
        r.record("bundlePath", relative(bundle.bundlePath, to: root))
        r.record("inputPathMatches", bundle.bundlePath == directory.path)
        r.record("identifier", bundle.bundleIdentifier)
        r.record("infoMarker", bundle.infoDictionary?["LayoutMarker"] as? String)
        r.record("resource", relative(bundle.resourcePath, to: base))
        r.record("resourceURLMatches", bundle.resourceURL?.path == bundle.resourcePath)
        r.record("resourceURLPresent", bundle.resourceURL != nil)
        r.record("executable", relative(bundle.executablePath, to: base))
        r.record("executableURLMatches", bundle.executableURL?.path == bundle.executablePath)
        r.record("executableURLPresent", bundle.executableURL != nil)
        r.record("privateFrameworks", relative(bundle.privateFrameworksPath, to: base))
        r.record("privateFrameworksURLMatches", bundle.privateFrameworksURL?.path == bundle.privateFrameworksPath)
        r.record("privateFrameworksURLPresent", bundle.privateFrameworksURL != nil)
        r.record("sharedFrameworks", relative(bundle.sharedFrameworksPath, to: base))
        r.record("sharedFrameworksURLMatches", bundle.sharedFrameworksURL?.path == bundle.sharedFrameworksPath)
        r.record("sharedFrameworksURLPresent", bundle.sharedFrameworksURL != nil)
        r.record("sharedSupport", relative(bundle.sharedSupportPath, to: base))
        r.record("sharedSupportURLMatches", bundle.sharedSupportURL?.path == bundle.sharedSupportPath)
        r.record("sharedSupportURLPresent", bundle.sharedSupportURL != nil)
        r.record("builtInPlugIns", relative(bundle.builtInPlugInsPath, to: base))
        r.record("builtInPlugInsURLMatches", bundle.builtInPlugInsURL?.path == bundle.builtInPlugInsPath)
        r.record("builtInPlugInsURLPresent", bundle.builtInPlugInsURL != nil)
    }
}
