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

func probe_Foundation_LocalizedStrings_stringsdict_equal_format_text(_ r: Recorder) {
    let dictionary: [String: [String: Any]] = [
        "first": [
            "NSStringLocalizedFormatKey": "%#@n@",
            "n": [
                "NSStringFormatSpecTypeKey": "NSStringPluralRuleType",
                "NSStringFormatValueTypeKey": "d",
                "one": "first-one:%d",
                "other": "first-other:%d"
            ]
        ],
        "second": [
            "NSStringLocalizedFormatKey": "%#@n@",
            "n": [
                "NSStringFormatSpecTypeKey": "NSStringPluralRuleType",
                "NSStringFormatValueTypeKey": "d",
                "one": "second-one:%d",
                "other": "second-other:%d"
            ]
        ]
    ]
    let data = try! PropertyListSerialization.data(fromPropertyList: dictionary, format: .xml, options: 0)
    withBundle(["en.lproj/Localizable.stringsdict": data]) { bundle in
        let first = bundle.localizedString(forKey: "first", value: nil, table: nil)
        let second = bundle.localizedString(forKey: "second", value: nil, table: nil)
        let independent = ["%#", "@n@"].joined()
        r.record("sameRawText", first == independent && second == independent)
        let locale = Locale(identifier: "en")
        let counts: [Int32] = [1, 2]
        for (label, format) in [("first", first), ("second", second), ("independent", independent)] {
            r.record(label + ".localized", counts.map { String.localizedStringWithFormat(format, $0) })
            r.record(label + ".explicitLocale", counts.map { String(format: format, locale: locale, $0) })
        }
    }
}
