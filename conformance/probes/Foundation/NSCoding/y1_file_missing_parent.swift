// SPDX-License-Identifier: Apache-2.0
// Y1: archiveRootObject(_:toFile:) into a directory that does not exist.
import Foundation
import ProbeKit

private func freshDir(_ name: String) -> String {
    let path = (NSTemporaryDirectory() as NSString).appendingPathComponent(name)
    try? FileManager.default.removeItem(atPath: path)
    try? FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
    return path
}

private func inside(_ dir: String, _ name: String) -> String { (dir as NSString).appendingPathComponent(name) }

func probe_Foundation_NSCoding_y1_file_missing_parent(_ r: Recorder) {
    let dir = freshDir("nashi_probe_NSCoding_y1_file_missing_parent")
    let path = inside(inside(dir, "absent"), "a.archive")
    let ok = NSKeyedArchiver.archiveRootObject(NSString(string: "abc"), toFile: path)
    r.record("written", ok)
    r.record("file_exists", FileManager.default.fileExists(atPath: path))
    r.record("parent_exists", FileManager.default.fileExists(atPath: inside(dir, "absent")))
    r.record("dir_listing", ((try? FileManager.default.contentsOfDirectory(atPath: dir)) ?? []).sorted())
    try? FileManager.default.removeItem(atPath: dir)
}
