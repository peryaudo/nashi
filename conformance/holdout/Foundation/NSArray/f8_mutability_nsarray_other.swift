// SPDX-License-Identifier: Apache-2.0
// F8: mutability of each level read back with NSArray(contentsOfFile:), from an array of a dictionary, an array and a string, by isKind(of:) and by whether copy() answers the very object.
import Foundation
import ProbeKit

/// Whether an object is an NSMutableArray.
private func isMutable(_ x: Any?) -> Bool { (x as? NSObject)?.isKind(of: NSMutableArray.self) ?? false }

/// Whether copy() of an object answers that very object, the reading by which an immutable object differs from a mutable one (Q6); both stay alive until compared.
private func copyIsSelf(_ x: Any?) -> Bool {
    guard let o = x as? NSObject else { return false }
    let c = o.copy() as AnyObject
    return c === o
}

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

func probe_Foundation_NSArray_f8_mutability_nsarray_other(_ r: Recorder) {
    let url = tempURL("Foundation_NSArray_f8_mutability_nsarray_other.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    let src = NSArray(array: [NSDictionary(object: "w", forKey: NSString(string: "z")), NSArray(array: ["p", "q"]), "t \u{E9}l\u{E9}ment read back from the file"])
    _ = src.write(to: url, atomically: true)
    let a = NSArray(contentsOfFile: url.path)
    r.record("is_nil", a == nil)
    r.record("array_mutable", a.map { $0.isKind(of: NSMutableArray.self) })
    r.record("dictionary_mutable", a.map { ($0.object(at: 0) as? NSObject)?.isKind(of: NSMutableDictionary.self) ?? false })
    r.record("nested_mutable", a.map { isMutable($0.object(at: 1)) })
    r.record("string_mutable", a.map { ($0.object(at: 2) as? NSObject)?.isKind(of: NSMutableString.self) ?? false })
    r.record("array_copy_is_self", a.map { copyIsSelf($0) })
    r.record("nested_copy_is_self", a.map { copyIsSelf($0.object(at: 1)) })
    r.record("dictionary_copy_is_self", a.map { copyIsSelf($0.object(at: 0)) })
    r.record("string_copy_is_self", a.map { copyIsSelf($0.object(at: 2)) })
}
