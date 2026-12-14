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

func probe_Foundation_Bundle_localizations_other_declared_languages(_ r: Recorder) {
    withFixture { root in
        let directory = makeBundle(at: root, files: ["en.lproj/a", "ja.lproj/a", "Base.lproj/a", "es-419.lproj/a", "it.lproj"], info: ["CFBundleDevelopmentRegion": "ja", "CFBundleLocalizations": ["pt", "ja", "de"]])
        let bundle = Bundle(path: directory.path)!
        r.record("localizations", bundle.localizations)
        r.record("sorted", bundle.localizations.sorted())
        r.record("preferred", bundle.preferredLocalizations)
        r.record("development", bundle.developmentLocalization)
    }
}
