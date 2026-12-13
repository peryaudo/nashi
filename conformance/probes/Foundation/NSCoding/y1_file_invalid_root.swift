// SPDX-License-Identifier: Apache-2.0
// Y1: unarchiveObject(withFile:) of a file with a valid archive envelope whose root reference is the integer 99.
import Foundation
import ProbeKit

private func freshDir(_ name: String) -> String {
    let path = (NSTemporaryDirectory() as NSString).appendingPathComponent(name)
    try? FileManager.default.removeItem(atPath: path)
    try? FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
    return path
}

func probe_Foundation_NSCoding_y1_file_invalid_root(_ r: Recorder) {
    let dir = freshDir("nashi_probe_NSCoding_y1_file_invalid_root")
    defer { try? FileManager.default.removeItem(atPath: dir) }
    let path = (dir as NSString).appendingPathComponent("badroot.archive")
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: "abc" as NSString, requiringSecureCoding: true) else {
        r.record("archived", false)
        return
    }
    var format = PropertyListSerialization.PropertyListFormat.binary
    guard let plist = (try? PropertyListSerialization.propertyList(from: data, options: [.mutableContainers], format: &format)) as? NSMutableDictionary,
          let top = plist["$top"] as? NSMutableDictionary else {
        r.record("read", false)
        return
    }
    top["root"] = 99
    r.record("edit_applied", (top["root"] as? Int) == 99)
    guard let edited = try? PropertyListSerialization.data(fromPropertyList: plist, format: .binary, options: 0) else {
        r.record("serialized", false)
        return
    }
    r.record("created", FileManager.default.createFile(atPath: path, contents: edited))
    let root = NSKeyedUnarchiver.unarchiveObject(withFile: path)
    r.record("is_nil", root == nil)
    r.record("description", root.map { String(describing: $0) })
}
