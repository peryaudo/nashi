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

func probe_Foundation_LocalizedStrings_stringsdict_format_regional_locale(_ r: Recorder) {
    let dictionary = [
        "parcels": [
            "NSStringLocalizedFormatKey": "%#@quantity@",
            "quantity": [
                "NSStringFormatSpecTypeKey": "NSStringPluralRuleType",
                "NSStringFormatValueTypeKey": "d",
                "one": "%d one",
                "few": "%d few",
                "many": "%d many",
                "other": "%d other"
            ]
        ] as [String: Any]
    ]
    let data = try! PropertyListSerialization.data(fromPropertyList: dictionary, format: .xml, options: 0)
    withBundle(["en.lproj/Localizable.stringsdict": data]) { bundle in
        let format = bundle.localizedString(forKey: "parcels", value: nil, table: nil)
        let locale = Locale(identifier: "ru-RU")
        let counts: [Int32] = [11, 22, 25, 31]
        r.record("formatted", counts.map { String(format: format, locale: locale, $0) })
    }
}
