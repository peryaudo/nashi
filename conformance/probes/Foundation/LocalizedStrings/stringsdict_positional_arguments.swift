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

func probe_Foundation_LocalizedStrings_stringsdict_positional_arguments(_ r: Recorder) {
    let dictionary: [String: [String: Any]] = [
        "k": [
            "NSStringLocalizedFormatKey": "before=%3$d plural=%1$#@n@ after=%2$d",
            "n": [
                "NSStringFormatSpecTypeKey": "NSStringPluralRuleType",
                "NSStringFormatValueTypeKey": "d",
                "one": "one:%d",
                "other": "other:%d"
            ]
        ]
    ]
    let data = try! PropertyListSerialization.data(fromPropertyList: dictionary, format: .xml, options: 0)
    withBundle(["en.lproj/Localizable.stringsdict": data]) { bundle in
        let format = bundle.localizedString(forKey: "k", value: nil, table: nil)
        let locale = Locale(identifier: "en")
        r.record("localized", String.localizedStringWithFormat(format, Int32(1), Int32(29), Int32(17)))
        r.record("explicitLocale", String(format: format, locale: locale, Int32(1), Int32(29), Int32(17)))
    }
}
