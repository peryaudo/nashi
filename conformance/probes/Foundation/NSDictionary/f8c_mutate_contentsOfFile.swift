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

func probe_Foundation_NSDictionary_f8c_mutate_contentsOfFile(_ r: Recorder) {
    let url = tempURL("Foundation_NSDictionary_f8c_mutate_contentsOfFile.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let original = NSDictionary(objects: [NSString(string: "x"), NSString(string: "y")], forKeys: [NSString(string: "a"), NSString(string: "b")])
    try? original.write(to: url)
    let m = NSMutableDictionary(contentsOfFile: url.path)
    r.record("read", m != nil)
    m?.setObject(str("z"), forKey: str("c"))
    m?.removeObject(forKey: str("a"))
    r.record("count", m?.count)
    r.record("added", m?.object(forKey: str("c")) as? String)
    r.record("removed_is_nil", m?.object(forKey: str("a")) == nil)
    let second = NSDictionary(contentsOfFile: url.path)
    r.record("file_unchanged", second?.isEqual(original) ?? false)
}
