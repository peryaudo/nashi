// SPDX-License-Identifier: Apache-2.0
// Y1: unarchiveObject(withFile:) of a path where no file is.
import Foundation
import ProbeKit

private func freshDir(_ name: String) -> String {
    let path = (NSTemporaryDirectory() as NSString).appendingPathComponent(name)
    try? FileManager.default.removeItem(atPath: path)
    try? FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
    return path
}

private func inside(_ dir: String, _ name: String) -> String { (dir as NSString).appendingPathComponent(name) }

func probe_Foundation_NSCoding_y1_file_missing_input(_ r: Recorder) {
    let dir = freshDir("nashi_probe_NSCoding_y1_file_missing_input")
    let root = NSKeyedUnarchiver.unarchiveObject(withFile: inside(dir, "absent.archive"))
    r.record("is_nil", root == nil)
    try? FileManager.default.removeItem(atPath: dir)
}
