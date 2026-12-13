// SPDX-License-Identifier: Apache-2.0
// Y1: unarchiveObject(withFile:) of a readable file holding bytes that are not an archive.
import Foundation
import ProbeKit

private func freshDir(_ name: String) -> String {
    let path = (NSTemporaryDirectory() as NSString).appendingPathComponent(name)
    try? FileManager.default.removeItem(atPath: path)
    try? FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
    return path
}

private func inside(_ dir: String, _ name: String) -> String { (dir as NSString).appendingPathComponent(name) }

func probe_Foundation_NSCoding_y1_file_malformed_data(_ r: Recorder) {
    let dir = freshDir("nashi_probe_NSCoding_y1_file_malformed_data")
    let path = inside(dir, "bad.archive")
    let created = FileManager.default.createFile(atPath: path, contents: Data([0x61, 0x62, 0x63]))
    r.record("created", created)
    let root = NSKeyedUnarchiver.unarchiveObject(withFile: path)
    r.record("is_nil", root == nil)
    try? FileManager.default.removeItem(atPath: dir)
}
