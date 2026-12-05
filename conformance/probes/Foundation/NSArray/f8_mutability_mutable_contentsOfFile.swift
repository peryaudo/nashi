// SPDX-License-Identifier: Apache-2.0
// F8: mutability of each level read back with NSMutableArray(contentsOfFile:).
import Foundation
import ProbeKit

/// Whether an object is an NSMutableArray.
private func isMutable(_ x: Any?) -> Bool { (x as? NSObject)?.isKind(of: NSMutableArray.self) ?? false }

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSArray_f8_mutability_mutable_contentsOfFile(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f8_mutability_mutable_contentsOfFile.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let src = NSArray(array: [NSArray(array: ["x"]), NSDictionary(object: "v", forKey: NSString(string: "k")), "s"])
    _ = src.write(to: url, atomically: true)
    let a: NSArray? = NSMutableArray(contentsOfFile: url.path)
    r.record("is_nil", a == nil)
    r.record("array_mutable", a.map { $0.isKind(of: NSMutableArray.self) })
    r.record("nested_mutable", a.map { isMutable($0.object(at: 0)) })
    r.record("dictionary_mutable", a.map { ($0.object(at: 1) as? NSObject)?.isKind(of: NSMutableDictionary.self) ?? false })
    r.record("string_mutable", a.map { ($0.object(at: 2) as? NSObject)?.isKind(of: NSMutableString.self) ?? false })
}
