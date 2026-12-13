// SPDX-License-Identifier: Apache-2.0
// Y1: unarchiveObject(withFile:) of a file whose root reference is valid and whose archived array holds a member whose init(coder:) returns nil.
import Foundation
import ProbeKit

final class NSC_y1_file_corrupt_member_Fails: NSObject, NSCoding {
    override init() {
        super.init()
    }
    init?(coder: NSCoder) {
        guard coder.containsValue(forKey: "must") else { return nil }
        super.init()
    }
    func encode(with coder: NSCoder) {
        coder.encode(Int(1), forKey: "other")
    }
}

func probe_Foundation_NSCoding_y1_file_corrupt_member(_ r: Recorder) {
    let dir = (NSTemporaryDirectory() as NSString).appendingPathComponent("nashi_probe_NSCoding_y1_file_corrupt_member")
    try? FileManager.default.removeItem(atPath: dir)
    try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(atPath: dir) }
    let path = (dir as NSString).appendingPathComponent("member.archive")
    let root = NSArray(array: [NSString(string: "kept"), NSC_y1_file_corrupt_member_Fails()])
    r.record("written", NSKeyedArchiver.archiveRootObject(root, toFile: path))
    let result = NSKeyedUnarchiver.unarchiveObject(withFile: path)
    r.record("is_nil", result == nil)
    let array = result as? NSArray
    r.record("count", array?.count)
    r.record("kinds", array.map { $0.map { element -> String in
        if element is NSString { return "string" }
        if element is NSNull { return "null" }
        if element is NSC_y1_file_corrupt_member_Fails { return "fails" }
        return "other"
    } })
}
