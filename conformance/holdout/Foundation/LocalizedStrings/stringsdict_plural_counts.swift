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

func probe_Foundation_LocalizedStrings_stringsdict_plural_counts(_ r: Recorder) {
    let dictionary = [
        "k": [
            "NSStringLocalizedFormatKey": "%#@count@",
            "count": [
                "NSStringFormatSpecTypeKey": "NSStringPluralRuleType",
                "NSStringFormatValueTypeKey": "d",
                "one": "%d item",
                "other": "%d items"
            ]
        ] as [String: Any]
    ]
    let data = try! PropertyListSerialization.data(fromPropertyList: dictionary, format: .xml, options: 0)
    let files = ["en.lproj/Localizable.stringsdict": data]
    withBundle(files) { bundle in
        let answer = NSLocalizedString("k", bundle: bundle, value: "D", comment: "")
        r.record("raw", answer)
        r.record("formatted", [1, 3, 8].map { String.localizedStringWithFormat(answer, $0) })
    }
}
