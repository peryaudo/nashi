// SPDX-License-Identifier: Apache-2.0
// F8a: NSMutableDictionary(contentsOfFile:) of the file F1 writes: whether the result and the containers inside are mutable.
import Foundation
import ProbeKit

/// A file of this probe's own in the temporary directory, removed if it is there.
private func tempURL(_ name: String) -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
    try? FileManager.default.removeItem(at: url)
    return url
}

/// A dictionary of every kind of property-list object, made with init(objects:forKeys:).
private func propertyListDictionary() -> NSDictionary {
    let inner = NSDictionary(objects: [NSString(string: "v")], forKeys: [NSString(string: "k")])
    let objects: [Any] = [
        NSString(string: "text"), NSNumber(value: 7), NSNumber(value: 1.5), NSNumber(value: true),
        NSData(data: Data([1, 2])), NSDate(timeIntervalSinceReferenceDate: 0),
        NSArray(array: [NSNumber(value: 1), NSNumber(value: 2)]), inner,
    ]
    let keys = ["string", "int", "double", "bool", "data", "date", "array", "dict"]
    return NSDictionary(objects: objects, forKeys: keys.map { NSString(string: $0) as any NSCopying })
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

func probe_Foundation_NSDictionary_f8a_mutable_contentsOfFile(_ r: Recorder) {
    let url = tempURL("Foundation_NSDictionary_f8a_mutable_contentsOfFile.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    try? propertyListDictionary().write(to: url)
    recordMutability(r, NSMutableDictionary(contentsOfFile: url.path))
}
