// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_info_first_read_after_rewrite(_ r: Recorder) {
    let fm = FileManager.default
    let directory = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try! fm.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try! fm.removeItem(at: directory) }
    let plist = directory.appendingPathComponent("Info.plist")
    let info = try! PropertyListSerialization.data(
        fromPropertyList: ["FixtureMarker": "before"], format: .xml, options: 0)
    try! info.write(to: plist)
    let bundle = Bundle(url: directory)!
    let replacement = try! PropertyListSerialization.data(
        fromPropertyList: ["FixtureMarker": "after"], format: .xml, options: 0)
    try! replacement.write(to: plist, options: .atomic)
    r.record("firstRead", bundle.infoDictionary?["FixtureMarker"] as? String)
}
