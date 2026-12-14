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

func probe_Foundation_LocalizedStrings_stringsdict_floating_counts(_ r: Recorder) {
    let dictionary: [String: [String: Any]] = [
        "k": [
            "NSStringLocalizedFormatKey": "%#@n@",
            "n": [
                "NSStringFormatSpecTypeKey": "NSStringPluralRuleType",
                "NSStringFormatValueTypeKey": "f",
                "zero": "zero",
                "one": "one",
                "other": "other"
            ]
        ]
    ]
    let data = try! PropertyListSerialization.data(fromPropertyList: dictionary, format: .xml, options: 0)
    withBundle(["en.lproj/Localizable.stringsdict": data]) { bundle in
        let format = bundle.localizedString(forKey: "k", value: nil, table: nil)
        let locale = Locale(identifier: "en")
        let counts: [Double] = [0, 1.5, -1, .nan, .infinity, -.infinity]
        r.record("localized", counts.map { String.localizedStringWithFormat(format, $0) })
        r.record("explicitLocale", counts.map { String(format: format, locale: locale, $0) })
    }
}
