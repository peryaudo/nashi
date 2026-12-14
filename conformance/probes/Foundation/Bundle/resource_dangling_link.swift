// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_resource_dangling_link(_ r: Recorder) {
    let fm = FileManager.default
    let directory = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    try! fm.createDirectory(at: directory, withIntermediateDirectories: false)
    defer { try! fm.removeItem(at: directory) }
    let plist = directory.appendingPathComponent("Info.plist")
    let info = try! PropertyListSerialization.data(
        fromPropertyList: ["CFBundleDevelopmentRegion": "en"], format: .xml, options: 0)
    try! info.write(to: plist)
    let target = directory.appendingPathComponent("target.dat")
    try! Data("fixture".utf8).write(to: target)
    try! fm.createSymbolicLink(at: directory.appendingPathComponent("alias.txt"), withDestinationURL: target)
    try! fm.removeItem(at: target)
    let bundle = Bundle(url: directory)!
    r.record("single", bundle.url(forResource: "alias", withExtension: "txt")?.lastPathComponent)
    let paths = bundle.paths(forResourcesOfType: "txt", inDirectory: nil)
    let members = paths.map { String($0.dropFirst(bundle.bundlePath.count + 1)) }
    r.record("paths", members)
    r.record("sorted", members.sorted())
}
