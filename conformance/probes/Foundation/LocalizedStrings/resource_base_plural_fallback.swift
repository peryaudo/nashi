// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_resource_base_plural_fallback(_ r: Recorder) {
    let manager = FileManager.default
    let root = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    let directory = root.appendingPathComponent("Fixture.bundle", isDirectory: true)
    let regional = directory.appendingPathComponent("fr-CA.lproj", isDirectory: true)
    let base = directory.appendingPathComponent("Base.lproj", isDirectory: true)
    try! manager.createDirectory(at: regional, withIntermediateDirectories: true)
    defer { try! manager.removeItem(at: root) }
    try! manager.createDirectory(at: base, withIntermediateDirectories: false)

    let info = ["CFBundleDevelopmentRegion": "en"]
    let plist = try! PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
    try! plist.write(to: directory.appendingPathComponent("Info.plist"))
    try! Data(#""regionalCount" = "regional %d";"#.utf8)
        .write(to: regional.appendingPathComponent("Localizable.strings"))

    let dictionary = [
        "baseCount": [
            "NSStringLocalizedFormatKey": "%#@items@",
            "items": [
                "NSStringFormatSpecTypeKey": "NSStringPluralRuleType",
                "NSStringFormatValueTypeKey": "d",
                "one": "base singular %d",
                "other": "base plural %d"
            ]
        ] as [String: Any]
    ]
    let data = try! PropertyListSerialization.data(fromPropertyList: dictionary, format: .xml, options: 0)
    try! data.write(to: base.appendingPathComponent("Localizable.stringsdict"))

    let locale = Locale(identifier: "fr-CA")
    let resource = LocalizedStringResource("baseCount", locale: locale, bundle: .atURL(directory))
    let answer = String(localized: resource)
    r.record("raw", answer)
    r.record("formatted", String(format: answer, locale: locale, 2))
}
