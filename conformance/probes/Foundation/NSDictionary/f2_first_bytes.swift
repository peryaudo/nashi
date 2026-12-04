// SPDX-License-Identifier: Apache-2.0
// F2: the first eight bytes, as text, of the file write(to:) makes of F1's dictionary.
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

func probe_Foundation_NSDictionary_f2_first_bytes(_ r: Recorder) {
    let url = tempURL("Foundation_NSDictionary_f2_first_bytes.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    try? propertyListDictionary().write(to: url)
    let data = (try? Data(contentsOf: url)) ?? Data()
    r.record("prefix", String(decoding: data.prefix(8), as: UTF8.self))
}
