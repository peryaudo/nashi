// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_LocalizedStrings_string_interpolated_translation(_ r: Recorder) {
    let manager = FileManager.default
    let root = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    let directory = root.appendingPathComponent("Fixture.bundle", isDirectory: true)
    try! manager.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try! manager.removeItem(at: root) }

    let info = ["CFBundleDevelopmentRegion": "en"]
    let infoData = try! PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
    try! infoData.write(to: directory.appendingPathComponent("Info.plist"))
    let table = ["Guest %@ has %lld tickets": "%2$lld tickets for %1$@"]
    let tableData = try! PropertyListSerialization.data(fromPropertyList: table, format: .binary, options: 0)
    try! tableData.write(to: directory.appendingPathComponent("Localizable.strings"))

    let bundle = Bundle(path: directory.path)!
    let name: String = "Mina"
    let count: Int = 7
    let value: String.LocalizationValue = "Guest \(name) has \(count) tickets"
    r.record("localized", String(localized: value, bundle: bundle, locale: Locale(identifier: "en_US")))
}
