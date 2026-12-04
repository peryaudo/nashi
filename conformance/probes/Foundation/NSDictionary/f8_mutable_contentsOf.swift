// SPDX-License-Identifier: Apache-2.0
// F8: NSMutableDictionary(contentsOf:) of the file F1 writes: whether it and the nested dictionary are mutable.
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

func probe_Foundation_NSDictionary_f8_mutable_contentsOf(_ r: Recorder) {
    let url = tempURL("Foundation_NSDictionary_f8_mutable_contentsOf.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    try? propertyListDictionary().write(to: url)
    let m = NSMutableDictionary(contentsOf: url)
    r.record("read", m != nil)
    r.record("is_mutable", m?.isKind(of: NSMutableDictionary.self) ?? false)
    let inner = m?.object(forKey: str("dict")) as AnyObject?
    r.record("inner_is_mutable", inner?.isKind(of: NSMutableDictionary.self) ?? false)
}
