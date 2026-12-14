// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_resource_exact_region(_ r: Recorder) {
    let manager = FileManager.default
    let root = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    let directory = root.appendingPathComponent("Fixture.bundle", isDirectory: true)
    try! manager.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try! manager.removeItem(at: root) }

    let info = ["CFBundleDevelopmentRegion": "en"]
    let plist = try! PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
    try! plist.write(to: directory.appendingPathComponent("Info.plist"))
    for (language, translation) in [("en", "English"), ("fr", "French"), ("fr-CA", "Canadian French")] {
        let localization = directory.appendingPathComponent(language + ".lproj", isDirectory: true)
        try! manager.createDirectory(at: localization, withIntermediateDirectories: false)
        let entry = "\"greeting\" = \"" + translation + "\";"
        try! Data(entry.utf8).write(to: localization.appendingPathComponent("Localizable.strings"))
    }

    let resource = LocalizedStringResource(
        "greeting", locale: Locale(identifier: "fr-CA"), bundle: .atURL(directory))
    r.record("translation", String(localized: resource))
}
