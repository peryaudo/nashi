// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_layout_empty_contents(_ r: Recorder) {
    let fm = FileManager.default
    let directory = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try! fm.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try! fm.removeItem(at: directory) }
    let plist = directory.appendingPathComponent("Info.plist")
    let info = try! PropertyListSerialization.data(
        fromPropertyList: ["LayoutMarker": "flat"], format: .xml, options: 0)
    try! info.write(to: plist)
    try! fm.createDirectory(at: directory.appendingPathComponent("Contents"), withIntermediateDirectories: false)
    let bundle = Bundle(url: directory)!
    r.record("rootInfo", bundle.infoDictionary?["LayoutMarker"] as? String)
    r.record("resourceDirectory", bundle.resourcePath.map {
        $0 == bundle.bundlePath ? "." : String($0.dropFirst(bundle.bundlePath.count + 1))
    })
}
