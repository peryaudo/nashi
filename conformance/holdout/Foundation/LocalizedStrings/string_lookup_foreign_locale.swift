// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func withBundle(
    _ files: [String: Data],
    developmentRegion: String? = "en",
    _ observe: (Bundle) -> Void
) {
    let manager = FileManager.default
    let root = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    let directory = root.appendingPathComponent("Fixture.bundle", isDirectory: true)
    try! manager.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try! manager.removeItem(at: root) }

    if let developmentRegion {
        let info = ["CFBundleDevelopmentRegion": developmentRegion]
        let data = try! PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
        try! data.write(to: directory.appendingPathComponent("Info.plist"))
    }
    for (path, data) in files.sorted(by: { $0.key < $1.key }) {
        let file = directory.appendingPathComponent(path)
        try! manager.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try! data.write(to: file)
    }
    observe(Bundle(path: directory.path)!)
}

func probe_Foundation_LocalizedStrings_string_lookup_foreign_locale(_ r: Recorder) {
    withBundle([
        "en.lproj/Localizable.strings": Data(#""label" = "en";"#.utf8),
        "fr.lproj/Localizable.strings": Data(#""label" = "fr";"#.utf8)
    ]) { bundle in
        let locale = Locale(identifier: "fr-CA")
        r.record("key", String(localized: "label", bundle: bundle, locale: locale))
        r.record("withDefault", String(localized: "label", defaultValue: "fallback", bundle: bundle, locale: locale))
    }
}
