// SPDX-License-Identifier: Apache-2.0
// F8a: NSDictionary(contentsOf:) of another nested property list: what is mutable.
import Foundation
import ProbeKit

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

/// A property list with a dictionary two levels down and an array, made with init(objects:forKeys:).
private func propertyListDictionary() -> NSDictionary {
    let deep = NSDictionary(objects: [NSNumber(value: 3)], forKeys: [NSString(string: "n")])
    let inner = NSDictionary(objects: [deep], forKeys: [NSString(string: "deep")])
    let array = NSArray(array: [NSString(string: "s")])
    return NSDictionary(objects: [inner, array], forKeys: [NSString(string: "dict"), NSString(string: "array")])
}

/// Records whether the dictionary read, the dictionary under "dict" and the array under "array" are mutable.
private func recordMutability(_ r: Recorder, _ d: NSDictionary?) {
    r.record("read", d != nil)
    r.record("is_mutable", d?.isKind(of: NSMutableDictionary.self) ?? false)
    let inner = d?.object(forKey: NSString(string: "dict")) as AnyObject?
    r.record("inner_is_mutable", inner?.isKind(of: NSMutableDictionary.self) ?? false)
    let array = d?.object(forKey: NSString(string: "array")) as AnyObject?
    r.record("array_is_mutable", array?.isKind(of: NSMutableArray.self) ?? false)
}

func probe_Foundation_NSDictionary_f8a_contentsOf_other(_ r: Recorder) {
    let url = tempURL("Foundation_NSDictionary_f8a_contentsOf_other.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    try? propertyListDictionary().write(to: url)
    recordMutability(r, NSDictionary(contentsOf: url))
}
