// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_bundle_missing_diagnostic(_ r: Recorder) {
    let manager = FileManager.default
    let root = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    let directory = root.appendingPathComponent("Fixture.bundle", isDirectory: true)
    let localization = directory.appendingPathComponent("en.lproj", isDirectory: true)
    try! manager.createDirectory(at: localization, withIntermediateDirectories: true)
    defer { try! manager.removeItem(at: root) }

    let info = ["CFBundleDevelopmentRegion": "en"]
    let plist = try! PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
    try! plist.write(to: directory.appendingPathComponent("Info.plist"))
    try! Data(#""present" = "translation";"#.utf8)
        .write(to: localization.appendingPathComponent("Localizable.strings"))

    let defaults = UserDefaults.standard
    let setting = "NSShowNonLocalizedStrings"
    let previous = Bundle.main.bundleIdentifier.flatMap {
        defaults.persistentDomain(forName: $0)?[setting]
    }
    defaults.set(true, forKey: setting)
    defer {
        if let previous {
            defaults.set(previous, forKey: setting)
        } else {
            defaults.removeObject(forKey: setting)
        }
    }

    let bundle = Bundle(path: directory.path)!
    let key = "nashi.fixture.missing.localization"
    let file = tmpfile()!
    defer { fclose(file) }
    let descriptor = fileno(file)
    let saved = dup(2)
    precondition(saved >= 0)
    defer { close(saved) }

    let answer: String
    do {
        let redirected = dup2(descriptor, 2)
        precondition(redirected >= 0)
        defer { _ = dup2(saved, 2) }
        answer = bundle.localizedString(forKey: key, value: "default", table: nil)
    }
    let offset = lseek(descriptor, 0, SEEK_SET)
    precondition(offset == 0)
    var bytes = [UInt8](repeating: 0, count: 4096)
    let count = read(descriptor, &bytes, bytes.count)
    precondition(count >= 0)
    let message = String(decoding: bytes.prefix(count), as: UTF8.self)
    r.record("answer", answer)
    r.record("diagnostic_on_stderr", message.lowercased().contains(key))
}
