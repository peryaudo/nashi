// SPDX-License-Identifier: Apache-2.0
// Y1: archiveRootObject(_:toFile:) of an NSString, then unarchiveObject(withFile:) of the same file.
import Foundation
import ProbeKit

private func freshDir(_ name: String) -> String {
    let path = (NSTemporaryDirectory() as NSString).appendingPathComponent(name)
    try? FileManager.default.removeItem(atPath: path)
    try? FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
    return path
}

private func inside(_ dir: String, _ name: String) -> String { (dir as NSString).appendingPathComponent(name) }

func probe_Foundation_NSCoding_y1_file_round_trip(_ r: Recorder) {
    let dir = freshDir("nashi_probe_NSCoding_y1_file_round_trip")
    let path = inside(dir, "a.archive")
    let ok = NSKeyedArchiver.archiveRootObject(NSString(string: "abc"), toFile: path)
    r.record("written", ok)
    r.record("exists", FileManager.default.fileExists(atPath: path))
    let data = FileManager.default.contents(atPath: path) ?? Data()
    var format = PropertyListSerialization.PropertyListFormat.xml
    let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: &format)
    r.record("file_is_plist", plist is [String: Any])
    let root = NSKeyedUnarchiver.unarchiveObject(withFile: path)
    r.record("is_nsstring", root is NSString)
    r.record("value", (root as? NSString).map { $0 as String })
    try? FileManager.default.removeItem(atPath: dir)
}
