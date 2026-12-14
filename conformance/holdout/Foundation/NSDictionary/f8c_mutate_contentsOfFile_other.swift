// SPDX-License-Identifier: Apache-2.0
// F8c: setObject and removeObject on NSMutableDictionary(contentsOfFile:): its contents, and whether the file still reads as before.
import Foundation
import ProbeKit

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSDictionary_f8c_mutate_contentsOfFile_other(_ r: Recorder) {
    let url = tempURL("Foundation_NSDictionary_f8c_mutate_contentsOfFile_other.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let original = NSDictionary(objects: [NSString(string: "1"), NSString(string: "2"), NSString(string: "3")], forKeys: [NSString(string: "one"), NSString(string: "two"), NSString(string: "three")])
    try? original.write(to: url)
    let m = NSMutableDictionary(contentsOfFile: url.path)
    r.record("read", m != nil)
    m?.setObject(str("4"), forKey: str("four"))
    m?.removeObject(forKey: str("two"))
    r.record("count", m?.count)
    r.record("added", m?.object(forKey: str("four")) as? String)
    r.record("removed_is_nil", m?.object(forKey: str("two")) == nil)
    let second = NSDictionary(contentsOfFile: url.path)
    r.record("file_unchanged", second?.isEqual(original) ?? false)
}
